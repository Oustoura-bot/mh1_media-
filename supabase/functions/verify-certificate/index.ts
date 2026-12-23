// صفحة التحقق من الشهادات — Supabase Edge Function (Deno).
//
// النشر:
//   supabase functions deploy verify-certificate --project-ref yfhfqzuejsfrtmryhksa
// (بلا --no-verify-jwt، حيت الصفحة خاصها تكون مفتوحة لأي واحد عندو الكود)
//
// الرابط: https://yfhfqzuejsfrtmryhksa.supabase.co/functions/v1/verify-certificate?code=XXXXXX
// نفس الرابط هو اللي كيدخل ف الـ QR فالشهادة (شوف certificate_config.dart).

const CORS = {
  "access-control-allow-origin": "*",
  "access-control-allow-headers": "authorization, x-client-info, apikey, content-type",
};

type Certificate = {
  serial: string;
  learner_name: string;
  course_title: string;
  days_completed: number;
  total_days: number;
  level: string | null;
  words_mastered: number | null;
  status: string;
  issued_at: string;
};

function escapeHtml(value: unknown): string {
  return String(value ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function formatDate(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${pad(d.getUTCDate())}/${pad(d.getUTCMonth() + 1)}/${d.getUTCFullYear()}`;
}

function page(title: string, body: string): string {
  return `<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>${escapeHtml(title)}</title>
<style>
  :root { color-scheme: light; }
  * { box-sizing: border-box; }
  body {
    margin: 0; min-height: 100vh; display: grid; place-items: center;
    background: #F7F5F0; color: #1C1B1F; padding: 24px;
    font-family: "Segoe UI", "Noto Naskh Arabic", "Tahoma", system-ui, sans-serif;
  }
  .card {
    width: min(680px, 100%); background: #FFFFFF; border-radius: 24px;
    padding: 40px 32px; box-shadow: 0 18px 48px rgba(28, 27, 31, .10);
    border-top: 6px solid #F89808; text-align: center;
  }
  .brand { font-size: 13px; letter-spacing: .18em; color: #6B6B6B; text-transform: uppercase; }
  h1 { font-size: 26px; margin: 18px 0 6px; }
  .ok { color: #1B7F3B; }
  .bad { color: #B3261E; }
  .name { font-size: 30px; font-weight: 700; margin: 14px 0 4px; }
  .sub { color: #5A5A5A; font-size: 15px; line-height: 1.8; }
  dl { display: grid; grid-template-columns: auto 1fr; gap: 10px 18px; margin: 28px 0 0;
       text-align: right; font-size: 15px; }
  dt { color: #6B6B6B; }
  dd { margin: 0; font-weight: 600; }
  .foot { margin-top: 30px; font-size: 12.5px; color: #8A8A8A; line-height: 1.9; }
  .icon { width: 56px; height: 56px; border-radius: 50%; display: grid; place-items: center;
          margin: 0 auto 12px; font-size: 26px; }
  .icon.ok { background: #E7F5EB; }
  .icon.bad { background: #FBEAE8; }
</style>
</head>
<body>
  <main class="card">
    <div class="brand">novaPro · BeFahm</div>
    ${body}
    <div class="foot">
      هاد الصفحة كتتحقق من شهادة صادرة من تطبيق BeFahm.<br />
      novaPro لتطوير التطبيقات · المؤسس: mouh ait mbark
    </div>
  </main>
</body>
</html>`;
}

function notFoundPage(code: string): string {
  return page(
    "شهادة غير موجودة",
    `<div class="icon bad">✕</div>
     <h1 class="bad">ما لقيناش هاد الشهادة</h1>
     <p class="sub">الكود <strong>${escapeHtml(code || "—")}</strong> ما مطابق لحتى شهادة صادرة.</p>
     <p class="sub">تأكد من الكود اللي مكتوب فالشهادة (6 حروف/أرقام) أو من الرابط ف الـ QR.</p>`,
  );
}

function revokedPage(cert: Certificate): string {
  return page(
    "شهادة ملغاة",
    `<div class="icon bad">!</div>
     <h1 class="bad">هاد الشهادة ملغاة</h1>
     <p class="name">${escapeHtml(cert.learner_name)}</p>
     <p class="sub">رقم الشهادة: ${escapeHtml(cert.serial)}</p>
     <p class="sub">الشركة ما كتعترفش بهاد الشهادة دابا. إذا عندك سؤال، تواصل معانا.</p>`,
  );
}

function validPage(cert: Certificate): string {
  const done = Number(cert.days_completed) || 0;
  const total = Number(cert.total_days) || 60;
  return page(
    `شهادة صحيحة — ${cert.learner_name}`,
    `<div class="icon ok">✓</div>
     <h1 class="ok">شهادة صحيحة</h1>
     <p class="name">${escapeHtml(cert.learner_name)}</p>
     <p class="sub">أكمل(ت) ${done} من ${total} يوم فـ«${escapeHtml(cert.course_title)}».</p>
     <dl>
       <dt>رقم الشهادة</dt><dd>${escapeHtml(cert.serial)}</dd>
       <dt>تاريخ الإصدار</dt><dd>${escapeHtml(formatDate(cert.issued_at))}</dd>
       <dt>المستوى</dt><dd>${escapeHtml(cert.level || "—")}</dd>
       <dt>الكلمات المتحكم فيها</dt><dd>${escapeHtml(cert.words_mastered ?? "—")}</dd>
     </dl>`,
  );
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: CORS });
  }

  const url = new URL(req.url);
  const code = (url.searchParams.get("code") || "").trim().toUpperCase();

  const html = (body: string, status: number) =>
    new Response(body, {
      status,
      headers: { ...CORS, "content-type": "text/html; charset=utf-8", "cache-control": "no-store" },
    });

  if (!/^[A-Z0-9]{4,12}$/.test(code)) {
    return html(notFoundPage(code), 404);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceKey =
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? Deno.env.get("SUPABASE_ANON_KEY");

  if (!supabaseUrl || !serviceKey) {
    return html(
      page(
        "خطأ فالخدمة",
        `<h1 class="bad">التحقق ما خدامش دابا</h1>
         <p class="sub">حاول من بعد شوية.</p>`,
      ),
      500,
    );
  }

  try {
    const res = await fetch(`${supabaseUrl}/rest/v1/rpc/verify_certificate`, {
      method: "POST",
      headers: {
        "content-type": "application/json",
        apikey: serviceKey,
        authorization: `Bearer ${serviceKey}`,
      },
      body: JSON.stringify({ p_code: code }),
    });

    if (!res.ok) {
      return html(notFoundPage(code), 404);
    }

    const rows = (await res.json()) as Certificate[] | Certificate | null;
    const cert = Array.isArray(rows) ? rows[0] : rows;

    if (!cert || !cert.serial) {
      return html(notFoundPage(code), 404);
    }

    if (String(cert.status).toLowerCase() !== "valid") {
      return html(revokedPage(cert), 200);
    }

    return html(validPage(cert), 200);
  } catch (_err) {
    return html(
      page(
        "خطأ فالخدمة",
        `<h1 class="bad">ما قدرناش نتحققو دابا</h1>
         <p class="sub">عاود جرب من بعد شوية.</p>`,
      ),
      500,
    );
  }
});
