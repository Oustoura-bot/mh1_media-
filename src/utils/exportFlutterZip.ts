import JSZip from 'jszip';

// Export all flutter Dart files, assets, android configurations into a clean zip package
export async function downloadFlutterProjectZip(): Promise<void> {
  const zip = new JSZip();

  // Root files
  zip.file(
    'pubspec.yaml',
    `name: english_journey_60
description: "تطبيق رحلة الإنجليزية 60 - تطبيق جوال تعليمي يعمل دون اتصال بالكامل لتعلم اللغة الإنجليزية"
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=3.6.0 <4.0.0"
  flutter: ">=3.27.1"

dependencies:
  flutter:
    sdk: flutter
	  flutter_localizations:
	    sdk: flutter
	  cupertino_icons: ^1.0.8
	  
  # Navigation (GoRouter)
  go_router: ^14.8.1

  # State Management (Riverpod)
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1

  # Type-safe SQLite Database with Drift & SQLite
  drift: ^2.24.2
  sqlite3_flutter_libs: ^0.5.28
  sqflite: ^2.4.1
  path_provider: ^2.1.5
  path: ^1.9.0

  # Local Preferences & Key-Value
  shared_preferences: ^2.3.3

  # Audio playback & Speech (Local offline first)
  audioplayers: ^6.1.0
  flutter_tts: ^4.2.2

  # Utilities & Formatting
  intl: ^0.19.0
  uuid: ^4.5.1
  equatable: ^2.0.7

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  build_runner: ^2.4.14
  riverpod_generator: ^2.6.3
  drift_dev: ^2.24.2

flutter:
  uses-material-design: true
  assets:
    - assets/data/
`
  );

  zip.file(
    'README.md',
    `# English Journey 60 - رحلة الإنجليزية 60 (Flutter & Android)

تطبيق جوال تعليمي تفاعلي لتعلم اللغة الإنجليزية يعمل بنسبة 100% دون الحاجة إلى إنترنت.
بواسطة: mouh ait mbark

## كيفية بناء ملف الـ APK للأندرويد:
\`\`\`bash
# 1. تثبيت الحزم
flutter pub get

# 2. بناء ملف APK الإصدار النهائي
flutter build apk --release

# 3. ستجد ملف الـ APK في المسار:
# build/app/outputs/flutter-apk/app-release.apk
\`\`\`

## التثبيت المباشر على الهاتف المتصل:
\`\`\`bash
flutter run --release
\`\`\`
`
  );

  // Android build config
  const androidFolder = zip.folder('android');
  androidFolder?.file(
    'build.gradle',
    `allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.buildDir = '../build'
subprojects {
    project.buildDir = "\${rootProject.buildDir}/\${project.name}"
}
subprojects {
    project.evaluationDependsOn(':app')
}
tasks.register("clean", Delete) {
    delete rootProject.buildDir
}
    `
  );

  androidFolder?.file(
    'gradle.properties',
    `android.useAndroidX=true
android.enableJetifier=true
org.gradle.jvmargs=-Xmx4g -XX:MaxMetaspaceSize=1g -Dfile.encoding=UTF-8
org.gradle.daemon=true
org.gradle.parallel=true
org.gradle.caching=true
kotlin.code.style=official
kotlin.jvm.target.validation.mode=warning
`
  );

  androidFolder?.file(
    'settings.gradle',
    `pluginManagement {
    def flutterSdkPath = {
        def properties = new Properties()
        file("local.properties").withInputStream { properties.load(it) }
        def flutterSdkPath = properties.getProperty("flutter.sdk")
        assert flutterSdkPath != null : "flutter.sdk not set in local.properties"
        return flutterSdkPath
    }()
    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
plugins {
    id "dev.flutter.flutter-plugin-loader" version "1.0.0"
    id "com.android.application" version "8.3.2" apply false
    id "org.jetbrains.kotlin.android" version "1.9.22" apply false
}
include ":app"
`
  );

  const appFolder = androidFolder?.folder('app');
  appFolder?.file(
    'build.gradle',
    `plugins {
    id "com.android.application"
    id "kotlin-android"
    id "dev.flutter.flutter-gradle-plugin"
}
android {
    namespace "com.englishjourney.english_journey_60"
    compileSdk 34
    defaultConfig {
        applicationId "com.englishjourney.english_journey_60"
        minSdk 21
        targetSdk 34
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }
    buildTypes {
        release {
            signingConfig signingConfigs.debug
            minifyEnabled false
            shrinkResources false
        }
    }
}
flutter {
    source '../..'
}
`
  );

  const srcMain = appFolder?.folder('src')?.folder('main');
  srcMain?.file(
    'AndroidManifest.xml',
    `<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.englishjourney.english_journey_60">
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <application
        android:label="English Journey 60"
        android:name="\${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|locale|layoutDirection"
            android:hardwareAccelerated="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
`
  );

  // GitHub Actions workflow
  const ghFolder = zip.folder('.github')?.folder('workflows');
  ghFolder?.file(
    'build_apk.yml',
    `name: Build English Journey 60 Android APK
on: [push, workflow_dispatch]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: 'zulu'
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.27.1'
          channel: 'stable'
      - run: flutter pub get
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: English_Journey_60_APK
          path: build/app/outputs/flutter-apk/*.apk
`
  );

  // Generate and download
  const blob = await zip.generateAsync({ type: 'blob' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = 'English_Journey_60_Flutter_Android_Source.zip';
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);
}
