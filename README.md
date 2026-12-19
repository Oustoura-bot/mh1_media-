# BeFahm

تطبيق جوال تعليمي تفاعلي لتعلم اللغة الإنجليزية للمستخدم العربي بخطط تدريجية (من 14 إلى 90 يوماً)، مبني بإطار عمل **Flutter** وموجه لنظام **Android** وفق نهج **Offline-First & Online-Ready**.

---

## المزايا والقدرات الفعلية

1. **وضع عدم الاتصال (Offline-First — يعمل بالكامل دون إنترنت):**
   - إنشاء حساب محلي بكلمة مرور مشفّرة، تسجيل الدخول المحلي، والدخول السريع كضيف.
   - اختبار تحديد مستوى تكيفي (30 سؤالاً) مع حفظ النتيجة محلياً ومنع تكراره تلقائياً.
   - دروس يومية مخصصة حسب المستوى (CEFR) والهواية دون تكرار الكلمات المتعلَّمة.
   - مراجعة متباعدة بنظام لايتنر (5 صناديق)، تمارين إتقان، ونطق محلي عبر TTS.
   - مساعد لغوي محلي (Offline NLP) يغطي 10 سيناريوهات حياتية مع حفظ سجل المحادثات محلياً.

2. **وضع الاتصال الاختياري (Online-Ready & Cloud-Optional):**
   - فحص تلقائي لحالة الاتصال مع شريط حالة واضح وزر إعادة المحاولة.
   - دعم ربط المساعد الذكي السحابي عبر خادم وسيط آمن (`MH1_AI_PROXY_URL`) بدون أي مفاتيح API مدمجة داخل التطبيق، مع التحوّل الصامت للمساعد المحلي عند الانقطاع أو تعذر الخدمة.
   - خدمة مزامنة Local-First بطابور تغييرات يحفظ الطوابع الزمنية ويحل التعارضات دون حذف أي تقدم محلي.
   - قابلية تحميل وتخزين حزم دروس ومفردات إضافية للعمل بها لاحقاً بدون إنترنت.

---

## متطلبات وأوامر البناء والاختبار (Flutter / Android)

```bash
# 1. تثبيت الحزم
flutter pub get

# 2. توليد أكواد Drift والـ Providers
dart run build_runner build --delete-conflicting-outputs

# 3. التحقق من الكود
flutter analyze --no-fatal-infos

# 4. تشغيل جميع الاختبارات الآلية (الوحدة والواجهات)
flutter test

# 5. بناء ملف APK للإصدار
flutter build apk --release
```

### تمرير روابط الخادم الوسيط الاختيارية أثناء البناء (بدون تضمين أي أسرار):
```bash
flutter build apk --release \
  --dart-define=MH1_AI_PROXY_URL=https://api.example.com/tutor \
  --dart-define=MH1_CONTENT_URL=https://api.example.com/content \
  --dart-define=MH1_SYNC_URL=https://api.example.com/sync
```

### مفتاح Gemini لا يُوضع داخل نسخة الإنتاج
- نسخة الإنتاج (`release`) تستعمل `MH1_AI_PROXY_URL` فقط. لا يُمرَّر أي مفتاح إليها، وحتى لو مُرِّر
  `MH1_GEMINI_API_KEY` عند البناء فإن `AppConfig.geminiApiKey` يرجع فارغاً في الإنتاج.
- المفتاح المباشر مسموح فقط في نسخ المعاينة (preview) المبنية للاختبار، عبر
  `--dart-define=MH1_ALLOW_DIRECT_AI_KEY=true`.
- عند غياب الوكيل أو الإنترنت يعود التطبيق تلقائياً إلى المساعد المحلي (Offline Tutor).

## أسرار GitHub المطلوبة (Settings → Secrets and variables → Actions)
| السر | الاستعمال |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | ملف keystore الإنتاجي مشفَّراً بـ base64 (إجباري لبناء release) |
| `ANDROID_KEYSTORE_PASSWORD` | كلمة سر الـ keystore (إجباري) |
| `ANDROID_KEY_ALIAS` | اسم المفتاح داخل الـ keystore (إجباري) |
| `ANDROID_KEY_PASSWORD` | كلمة سر المفتاح (إجباري) |
| `MH1_AI_PROXY_URL` | رابط وكيل الذكاء الاصطناعي في الإنتاج (إجباري لبناء release) |
| `MH1_GEMINI_API_KEY` | مفتاح Gemini لنسخ المعاينة فقط، لا يدخل أي نسخة إنتاجية |

- بناء `release` يفشل برسالة واضحة إذا كان أي من الأسرار الإجبارية ناقصاً.
- بعد البناء يتحقق الـ workflow بـ `apksigner` أن الشهادة ليست `CN=Android Debug`، ويتأكد أن قيمة
  المفتاح غير موجودة داخل ملف APK.
- نسخ المعاينة (preview) موقّعة بمفتاح debug واسمها واضح: `befahm-preview-apk`، وليست إصداراً للنشر.

---

## الخصوصية والأمان
- يتم الحفاظ على `applicationId` ومفاتيح التخزين المحلية لحماية بيانات المستخدمين وتقدمهم عند التحديث.
- لا يحتوي الكود المصدري أو ملف APK الإنتاجي على أي مفاتيح API أو كلمات سر؛ المفتاح المباشر محصور في نسخ المعاينة.
- لا تُغادر محادثات المتعلم الجهاز إلا إذا فعّل المستخدم وضع المساعد الذكي عبر الإنترنت وأرسل رسالة يدوياً.

## عقد المساعد الذكي (Tutor API)
- المسار المعتمد للتطبيق: `POST /api/tutor` بحمولة `{ text, scenario, cefrLevel, turnCount, history }`
  ورد مطابق لحقول `AiTutorResponse` في Flutter (`replyEn`, `replyAr`, `correctedSentence`, `explanationAr`,
  `mistakeType`, `level`, `suggestions`, `encouragementAr`, `bestPhraseEn`, `bestPhraseAr`).
- الأخطاء ترجع `success:false` مع رمز HTTP حقيقي (400 / 502 / 503)، بلا نجاح زائف.
- التفاصيل الكاملة والأمثلة: `ARCHITECTURE.md` (القسم 8)، والاختبارات: `npm run test:contract`.

## خادم المزامنة والمحتوى (محلي، بلا نشر)
- `POST /api/device/register` يعيد رمز جهاز يُحفظ على الهاتف؛ الخادم يحفظ بصمته فقط.
- `POST /api/sync` يزامن التقدم بهوية الجهاز (`Authorization: Bearer <deviceToken>`) ويحل التعارضات
  دون حذف أي تقدم؛ الحقول التراكمية لا تنقص أبداً.
- `GET /api/content` يعيد حزم الدروس (مطابقة لـ `RemoteLessonModel`)، و`POST /api/content` ينشرها
  ويتطلب `CONTENT_ADMIN_TOKEN`.
- التخزين دائم في `./data` (SQLite عبر `node:sqlite`، وبديل JSON تلقائي). لا يوجد أي نشر سحابي.
- التفاصيل الكاملة: `ARCHITECTURE.md` القسم 9. الاختبارات: `npm run test:contract`.

## الحساب والتزامن (Supabase)

التطبيق محلي أولاً: كل شي كيتقرا ويكتب فـSQLite ديال الجهاز، والمزامنة كتزيد فوق.

### كيفاش كيتفعّل

ما كيتفعلش بوحدو. خاصك تعطي الرابط والمفتاح العام وقت البناء:

```bash
flutter build apk --release \
  --dart-define=MH1_SUPABASE_URL=https://<project-ref>.supabase.co \
  --dart-define=MH1_SUPABASE_ANON_KEY=<anon key>
```

- **anon key فقط**. الـservice_role عمره ما كيدخل فالتطبيق ولا فالريبو؛ RLS هي اللي كتحمي البيانات.
- بلا هاد الجوج، التطبيق كيخدم محلياً بحال دايماً، بلا أي اتصال.

### الجداول

`supabase/migrations/0001_init.sql` كيصنع:

| الجدول | شنو فيه |
| --- | --- |
| profiles | صف لكل حساب (كيصنعو trigger من auth.users مع display_name) |
| progress | تقدم كل درس: mastery، best score، عدد المحاولات، الدقائق |
| sync_records | نسخة الخادم من صفوف التطبيق، مفتاحها (user_id, id) |

RLS مفعّلة على التلاتة، وكل policy كتقارن بـauth.uid(). anon ممنوع من الجداول، وauthenticated كيوصل غير لصفوفو.

### كيفاش نتأكدو بلي الحساب والتقدم كيرجعو بعد المسح

1. نصب نسخة فيها الـflags فوق، وسجل حساب (إيميل + باسورد + الاسم).
2. دير درس ولا تمرين إنتاج حتى يتسجل التقدم.
3. فـSupabase، Table editor، جدول sync_records: خاصك تشوف صف بـentity_type = progress للمستخدم.
4. امسح التطبيق من التيليفون.
5. عاود نصب نفس النسخة، وسجل الدخول بنفس الإيميل والباسورد.
6. حل الدرس: التقدم (mastery وعدد المحاولات) خاصو يرجع من السيرفر.

إلا ما رجعش: شوف `select * from sync_records;` فـSQL editor، وتأكد بلي الجلسة صحيحة (auth.uid() ماشي null).
