#!/usr/bin/env python3
"""Upload a signed APK to Firebase App Distribution and hand it to a tester group.

Flow (App Distribution v1):
  1. mint an OAuth token from a service-account key (RS256 JWT, openssl signs it)
  2. upload the APK -> returns an operation whose response holds the new release
  3. set the release notes (PATCH)
  4. distribute the release to the tester group (POST :distribute)

Only stdlib + the openssl binary are needed, so it runs on a bare GitHub runner.

Usage:
  python3 scripts/distribute_to_app_distribution.py \
      --service-account sa.json --apk app.apk --notes-file notes.md [--group befahm-testers]

Prints one JSON object with the release name and the invitation (testing) link.
No secret is ever printed.
"""
import argparse
import base64
import json
import os
import subprocess
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

PROJECT_ID = "befahm"
PROJECT_NUMBER = "906066546328"   # App Distribution API paths take the project number
PACKAGE = "com.englishjourney.english_journey_60"
GROUP = "befahm-testers"
SCOPE = "https://www.googleapis.com/auth/cloud-platform"
BASE = "https://firebaseappdistribution.googleapis.com"


def b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def access_token(sa: dict) -> str:
    now = int(time.time())
    claims = {
        "iss": sa["client_email"],
        "scope": SCOPE,
        "aud": "https://oauth2.googleapis.com/token",
        "iat": now,
        "exp": now + 3600,
    }
    signing_input = b64url(json.dumps({"alg": "RS256", "typ": "JWT"}).encode()) + "." + \
        b64url(json.dumps(claims).encode())
    with tempfile.NamedTemporaryFile("w", suffix=".pem", delete=False) as f:
        f.write(sa["private_key"])
        key_path = f.name
    try:
        sig = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", key_path],
            input=signing_input.encode(), capture_output=True, check=True,
        ).stdout
    finally:
        os.unlink(key_path)
    body = urllib.parse.urlencode({
        "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
        "assertion": signing_input + "." + b64url(sig),
    }).encode()
    req = urllib.request.Request(
        "https://oauth2.googleapis.com/token", data=body,
        headers={"Content-Type": "application/x-www-form-urlencoded"},
    )
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)["access_token"]


def call(url, token, data=None, ctype="application/json", method=None):
    headers = {"Authorization": "Bearer " + token}
    if data is not None:
        headers["Content-Type"] = ctype
    req = urllib.request.Request(
        url, data=data, headers=headers,
        method=method or ("POST" if data is not None else "GET"),
    )
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            raw = r.read()
            return json.loads(raw) if raw.strip() else {}
    except urllib.error.HTTPError as e:
        raise SystemExit("HTTP %s on %s: %s" % (e.code, url.split("?")[0], e.read().decode()[:500]))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--service-account", required=True)
    ap.add_argument("--apk", required=True)
    ap.add_argument("--notes-file")
    ap.add_argument("--group", default=GROUP)
    args = ap.parse_args()

    sa = json.load(open(args.service_account))
    token = access_token(sa)

    apps = call("https://firebase.googleapis.com/v1beta1/projects/%s/androidApps" % PROJECT_ID, token)
    ids = [a["appId"] for a in apps.get("apps", []) if a.get("packageName") == PACKAGE]
    if not ids:
        raise SystemExit("Android app %s not registered in project %s" % (PACKAGE, PROJECT_ID))
    app_id = ids[0]
    app_path = "projects/%s/apps/%s" % (PROJECT_NUMBER, app_id)

    with open(args.apk, "rb") as f:
        apk = f.read()
    up = call("%s/upload/v1/%s/releases:upload" % (BASE, app_path), token,
              data=apk, ctype="application/octet-stream")
    # The upload is processed asynchronously: poll the operation until it finishes.
    op = {}
    for _ in range(60):
        op = call("%s/v1/%s" % (BASE, up["name"]), token)
        if op.get("done"):
            break
        time.sleep(3)
    release = op.get("response", {}).get("release")
    if not release:
        raise SystemExit("Upload finished without a release: %s" % json.dumps(op)[:400])
    rel_name = release["name"]

    if args.notes_file:
        notes = open(args.notes_file, encoding="utf-8").read().strip()
        if notes:
            call("%s/v1/%s?updateMask=releaseNotes" % (BASE, rel_name), token,
                 data=json.dumps({"releaseNotes": {"text": notes}}).encode(), method="PATCH")

    # The API field is groupAliases (the group's alias, e.g. befahm-testers).
    # An unknown field such as groupIds is dropped silently, so the release would
    # upload without inviting anyone.
    call("%s/v1/%s:distribute" % (BASE, rel_name), token,
         data=json.dumps({"groupAliases": [args.group]}).encode())

    rel = call("%s/v1/%s" % (BASE, rel_name), token)
    print(json.dumps({
        "release": rel_name,
        "display_version": rel.get("displayVersion"),
        "build_version": rel.get("buildVersion"),
        "group": args.group,
        "testing_uri": rel.get("testingUri"),
        "console_uri": rel.get("firebaseConsoleUri"),
    }, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
