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

---

## الخصوصية والأمان
- يتم الحفاظ على `applicationId` ومفاتيح التخزين المحلية لحماية بيانات المستخدمين وتقدمهم عند التحديث.
- لا يحتوي الكود المصدري أو ملف الـ APK على أي مفاتيح API أو كلمات سر.
- لا تُغادر محادثات المتعلم الجهاز إلا إذا فعّل المستخدم وضع المساعد الذكي عبر الإنترنت وأرسل رسالة يدوياً.

## عقد المساعد الذكي (Tutor API)
- المسار المعتمد للتطبيق: `POST /api/tutor` بحمولة `{ text, scenario, cefrLevel, turnCount, history }`
  ورد مطابق لحقول `AiTutorResponse` في Flutter (`replyEn`, `replyAr`, `correctedSentence`, `explanationAr`,
  `mistakeType`, `level`, `suggestions`, `encouragementAr`, `bestPhraseEn`, `bestPhraseAr`).
- الأخطاء ترجع `success:false` مع رمز HTTP حقيقي (400 / 502 / 503)، بلا نجاح زائف.
- التفاصيل الكاملة والأمثلة: `ARCHITECTURE.md` (القسم 8)، والاختبارات: `npm run test:contract`.
