# وثيقة المعمارية وهندسة النظام - BeFahm
## معمارية Offline-First و Online-Ready لتطبيق تعلم اللغة الإنجليزية

---

## 1. الفلسفة المعمارية: Clean Architecture, Offline-First & Cloud-Optional

تم تصميم وهندسة تطبيق **BeFahm** وفق مبادئ **Clean Architecture** ونهج **Offline-First & Local-First** مع دعم اختياري للخدمات السحابية لضمان:
- تشغيل كافة وظائف التعلم الأساسية بالكامل دون الحاجة إلى إنترنت دون توقف أو تعليق.
- دعم الحسابات المحلية المشفرة وحساب الضيف مع حماية خصوصية المستخدم.
- عزل منطق الأعمال والتخزين المحلي عن خدمات الشبكة (`ConnectivityService`, `AiTutorRepository`, `SyncService`, `RemoteContentRepository`) مع تبديل صامت وآمن للمحرك المحلي عند انقطاع الاتصال.

```
       ┌────────────────────────────────────────────────────────┐
       │                   Presentation Layer                   │
       │       (Flutter Widgets, Riverpod Notifiers/Providers)  │
       └───────────────────────────▲────────────────────────────┘
                                   │ (يعتمد على)
       ┌───────────────────────────┴────────────────────────────┐
       │                      Domain Layer                      │
       │        (Entities, Enums, UseCases, Repositories API)   │
       └───────────────────────────▲────────────────────────────┘
                                   │ (ينفذ عقود)
       ┌───────────────────────────┴────────────────────────────┐
       │                       Data Layer                       │
       │   (SQLite / Drift, Local Assets, Repo Implementations) │
       └────────────────────────────────────────────────────────┘
```

### 1.1 طبقة العرض (Presentation Layer)
- مبنية بأطر عمل Flutter و Riverpod 2.x.
- تدعم واجهة عربية أصيلة كاملة (RTL) مع عرض المحتوى الإنجليزي بالاتجاه المناسب (LTR) ونظام خطوط مزدوج (Cairo للنصوص العربية و Roboto/JetBrains Mono للمحتوى الإنجليزي).
- خالية تماماً من الاستعلامات المباشرة لقاعدة البيانات؛ تتعامل فقط مع الـ Providers وحالات `AsyncValue`.

### 1.2 طبقة النطاق (Domain Layer - النواة الخالصة)
- تمثل قلب النظام، وتعتمد فقط على لغة Dart النقية بدون استيراد حزم خارجية أو `flutter/material.dart`.
- تحتوي على:
  - **النماذج المستقلة (Entities)**: أصناف Dart غير قابلة للتغيير (Immutable) تمثل 19 كياناً أساسياً.
  - **الأنواع المعددة (Enums)**: مستويات CEFR، أنواع المهارات، حالات الإتقان، أنواع الأهداف، وأنواع التمارين.
  - **الخوارزميات النواة**: محرك حساب الخطة والتوقع الواقعي (CEFR Prediction Engine) ونظام المراجعة المتباعدة (Leitner / SM-2).
  - **عقود المستودعات (Abstract Repositories)**: واجهات مجردة تعرّف العمليات المطلوبة دون التقيد بآلية التخزين.

### 1.3 طبقة البيانات (Data Layer)
- تنفذ عقود المستودعات محلياً 100% عبر SQLite (باستخدام Drift أو sqflite).
- تقرأ بذور البيانات (Seed Data) من ملفات JSON المحلية المدمجة داخل حزمة التطبيق.
- خالية من أي مفاتيح API أو استدعاءات شبكية إلزامية.

---

## 2. المقارنة المعمارية: لماذا اخترنا Riverpod بدلاً من BLoC؟

تم اختيار **Riverpod 2.x** كحل معتمد لإدارة الحالة وتمرير التبعيات للأسباب الهندسية التالية:

| المعيار الهندسي | Riverpod 2.x (الخيار المعتمد للمشروع) | BLoC / Cubit |
| :--- | :--- | :--- |
| **الاستقلال عن BuildContext** | **مستقل تماماً**: يمكن قراءة وتحديث الحالات داخل الـ Repositories ومحركات التكرار المتباعد والخوارزميات دون الحاجة لتمرير `BuildContext`. | يرتبط ارتباطاً وثيقاً بشجرة الـ Widget وعبر `BlocProvider.of(context)` مما يعقد العمليات الخلفية المستقلة. |
| **الأمان أثناء الترجمة (Compile Safety)** | **آمن بنسبة 100% وقت الـ Compilation**؛ يستحيل وقوع استثناء `ProviderNotFoundException` في وقت التشغيل. | قد يتعرض لتوقف مفاجئ (Runtime Exception) إذا تم استدعاء الـ Bloc من شاشة لا يقع في فرعها الشجري مزود مناسب. |
| **التعامل مع عمليات SQLite غير المتزامنة** | يوفر كائن `AsyncValue` المدمج معالجة ثلاثية فورية: `data` و `loading` و `error` مع تحكم تلقائي في التخزين المؤقت `autoDispose` لتوفير الذاكرة RAM. | يتطلب كتابة أصناف متكررة لكل حدث (LoadingState, ErrorState, LoadedState) وتتبعها يدوياً مع كل دالة. |
| **الأداء وحجم الحزمة على الأجهزة الضعيفة** | كود خفيف بدون تكرار Boilerplate الأحداث، مما يوفر ذاكرة الوصول العشوائي (RAM) ويقلل استهلاك المعالج وحجم الـ APK. | يولد مئات الأصناف والأحداث المتتالية مما يرفع حجم حزمة التطبيق ويستهلك ذاكرة إضافية في أجهزة Android القديمة. |
| **سهولة اختبار الوحدة (Unit Testing)** | تجاوز أي Provider في اختبارات الوحدة بسطر واحد عبر `ProviderContainer(overrides: [...])` دون الحاجة لأي مكتبات محاكاة معقدة. | يحتاج لمكتبة `bloc_test` ومراقبة تسلسل تدفق الأحداث بدقة وتتبع حالة الـ Stream. |

---

## 3. شجرة الملفات الكاملة للمشروع (Flutter & Dart Directory Tree)

```text
befahm/
├── pubspec.yaml                             # تعريف حزم Flutter (Riverpod, SQLite sqflite/drift, audioplayers)
├── ARCHITECTURE.md                          # التوثيق المعماري الشامل وقرارات التصميم
├── metadata.json                            # بيانات التطبيق وصلاحيات البيئة
├── android/                                 # إعدادات منصة Android الأصلية
│   ├── app/
│   │   ├── build.gradle                     # compileSdk 35, minSdk 24, targetSdk 35 (متوافق مع flutter_tts)
│   │   └── src/main/AndroidManifest.xml     # دعم كامل لـ RTL ووضع عدم الاتصال الافتراضي
│   └── build.gradle
├── assets/
│   ├── audio/                               # ملفات الصوت الأصلية خفيفة الحجم (ogg/m4a)
│   └── data/
│       ├── placement_quiz_30.json           # بنك أسئلة تحديد المستوى الأصلي متوازن الفهارس والمشتتات (30 سؤالاً)
│       └── hobbies_seed.json                # مناهج الهوايات المعتمدة (السفر، كرة القدم، التقنية، الطبخ، إلخ)
├── lib/
│   ├── main.dart                            # نقطة الانطلاق مع ProviderScope وضبط RTL
│   ├── core/
│   │   ├── algorithms/
│   │   │   ├── cefr_prediction_engine.dart  # خوارزمية التوقع الواقعي (محافظ، التزام عالي، هدف)
│   │   │   ├── leitner_spaced_repetition.dart# خوارزمية التكرار المتباعد (Leitner 5 صناديق)
│   │   │   ├── adaptive_quiz_engine.dart    # محرك الاختبار التكيفي
│   │   │   └── offline_nlp_tutor_engine.dart# محرك معالجة اللغة الطبيعية المحلي والمصحح النحوي
│   │   ├── enums/
│   │   │   ├── cefr_level.dart              # Pre-A1 إلى C2 مع ساعات التدريب الواقعية
│   │   │   ├── skill_type.dart              # 6 مهارات منفصلة (مفردات، قواعد، قراءة، استماع، كتابة، تحدث)
│   │   │   ├── mastery_status.dart          # حالات الإتقان الست وشرط تعدد الأيام والسياقات
│   │   │   ├── learning_goal_type.dart      # أنواع الأهداف الثمانية (سفر، وظيفة، محادثة، مخصص)
│   │   │   └── exercise_type.dart           # أنواع التمارين الثمانية
│   │   ├── services/
│   │   │   ├── speech_service_interface.dart# واجهة خدمات النطق (SpeechService)
│   │   │   └── offline_tts_service.dart     # محرك Text-to-Speech المحلي
│   │   └── theme/
│   │       └── app_theme.dart               # ألوان التطبيق (تركواز غامق #00e5b0، كحلي #070a12)
│   ├── domain/
│   │   ├── models/
│   │   │   ├── user_models.dart             # UserProfile, LearningGoal, StudyPlan, AppSettings
│   │   │   ├── content_models.dart          # Hobby, Lesson, VocabularyItem, Phrase, Dialogue, Exercise
│   │   │   ├── assessment_models.dart       # QuizQuestion, QuizAttempt, SkillScore, MasteryResult
│   │   │   ├── progress_models.dart         # ReviewCard, DailyProgress
│   │   │   └── tutor_models.dart            # ConversationSession, TutorMessage
│   │   └── repositories/
│   │       └── repository_interfaces.dart   # عقود المستودعات IUserRepository, ILessonRepository, إلخ
│   ├── data/
│   │   ├── datasources/
│   │   │   └── local/
│   │   │       ├── database_schema.dart     # مخطط SQLite DDL لـ 21 جدولاً والفهارس
│   │   │       └── drift/                   # تعريف جداول Drift ونوع AppDatabase
│   │   └── repositories/
│   └── presentation/
│       ├── navigation/
│       │   └── app_router.dart              # توجيه الشاشات باستخدام GoRouter
│       ├── providers/                       # Riverpod Providers
│       ├── screens/                         # الشاشات الـ 16 المطلوبة
│       │   ├── welcome_screen.dart          # 1. شاشة الترحيب وتوضيح العمل دون إنترنت
│       │   ├── duration_selection_screen.dart# 2. شاشة اختيار المدة (14، 30، 60، 90 يوماً)
│       │   ├── daily_time_selection_screen.dart# 3. وقت الدراسة (5 إلى 60 دقيقة)
│       │   ├── goal_selection_screen.dart   # 4. الهدف من التعلم
│       │   ├── hobbies_selection_screen.dart# 5. اختيار وتخصيص الهوايات
│       │   ├── placement_test_screen.dart   # 6. اختبار تحديد المستوى
│       │   ├── quiz_result_screen.dart      # 7. نتيجة الاختبار وتفصيل كل مهارة
│       │   ├── plan_dashboard_screen.dart   # 8. خطة الأيام والتوقع الثلاثي
│       │   ├── main_shell_screen.dart       # الغلاف الرئيسي مع شريط التنقل السفلي
│       └── widgets/
│           ├── custom_top_bar.dart
│           ├── custom_bottom_nav.dart
│           └── custom_modal_dialog.dart
└── test/
    └── unit/
        ├── cefr_prediction_test.dart        # اختبار خوارزمية التوقع الواقعي
        ├── leitner_spaced_repetition_test.dart# اختبار صناديق لايتنر وعودة الكلمات الصعبة
        └── planning_algorithm_test.dart     # اختبار حساب الدقائق وتوزيع أجزاء الدرس
```

---

## 4. مخطط قاعدة البيانات المحلية (21 كياناً وجدولاً مع العلاقات الكاملة)

تم تصميم قاعدة البيانات وفق النموذج العلائقي (Relational Model) مع تفعيل المفاتيح الأجنبية بالحذف المتتالي (`ON DELETE CASCADE`)، وفهارس تسريع الاستعلامات لضمان أداء لا يتعدى 2ms على أجهزة أندرويد الضعيفة:

### مجموعة 1: المستخدم والخطط (3 جداول)
1. **`user_profiles`**: الملف الشخصي للمتعلم، الاسم، مستواه الحالي، المستهدف، الدقائق، الأيام، السلسلة، والنقاط.
2. **`learning_goals`**: الأهداف المحددة والمخصصة وتاريخ الاستحقاق (`FOREIGN KEY -> user_profiles`).
3. **`study_plans`**: الخطة الدراسية، التوقع المحافظ، التوقع عند الالتزام العالي، الهدف، وسجل إعادة الحساب كل 7 أيام.

### مجموعة 2: المحتوى والدروس والهوايات (8 جداول)
4. **`hobbies`**: السفر، كرة القدم، التكنولوجيا، مع دعم الهوايات المخصصة.
5. **`user_hobbies`**: جدول ربط متعدد لمتعدد (`Many-to-Many`) بين المستخدم والهوايات.
6. **`audio_assets`**: ملفات الصوت المدمجة محلياً وتراخيصها وحجمها.
7. **`lessons`**: الدروس المرتبطة بالهوايات ومستوى CEFR والمهارة المستهدفة.
8. **`vocabulary_items`**: مفردات الدرس (أقصى حد 8) مع المثال والسياق و Collocation.
9. **`phrases`**: 5 عبارات عملية لكل درس.
10. **`dialogues`**: حوار الدرس المكون من 6 أسطر.
11. **`dialogue_lines`**: تفاصيل أسطر الحوار والمتحدثين وترجمتها وترتيبها.

### مجموعة 3: الاختبارات والتقييمات (4 جداول)
12. **`exercises`**: تمارين الاختيار، ترتيب الكلمات، الإملاء، الترديد، والتمييز الصوتي.
13. **`quiz_questions`**: بنك الأسئلة (30 سؤالاً أصلياً للنسخة الأولى) موزعة بسياقات واقعية.
14. **`quiz_attempts`**: سجل الاختبارات وتاريخها ونسب النجاح وزمنها.
15. **`skill_scores`**: تفصيل المهارات الست (مفردات، قواعد، قراءة، استماع، كتابة، تحدث) مع إبراز "غير مقاس" لما لم يُختبر بدقة دون اتصال.

### مجموعة 4: المراجعة المتباعدة والتقدم (2 جدولان)
16. **`review_cards`**: بطاقات Leitner الخمس، الفواصل الزمنية، ومعامل السهولة، والسياق الحالي.
17. **`daily_progress`**: الدقائق المستغرقة يومياً، الدروس المكتملة، الكلمات المراجعة، والسلسلة اليومية.

### مجموعة 5: الإتقان والمساعد الذكي والإعدادات (4 جداول)
18. **`mastery_results`**: حالة إتقان الكلمات عبر الحالات الست وشرط تعدد الأيام والسياقات.
19. **`conversation_sessions`**: جلسات المحادثة المحلية المبرمجة مسبقاً أو الاختيارية.
20. **`tutor_messages`**: رسائل المحادثة والتصحيحات اللطيفة والبدائل الأفضل.
21. **`app_settings`**: حفظ التفضيلات وحالة عدم الاتصال وإعدادات الصوت.

---

## 5. قواعد خوارزمية التوقع الواقعي (CEFR Prediction Rules)

وفقاً للمعايير الدولية للغات (ALTE / Cambridge English Scale):
- يحتاج المتعلم المبتدئ إلى **500 - 600 ساعة تدريبية موجهة** للوصول إلى مستوى B2 الحقيقي.
- إذا اختار المستخدم دراسة 15 دقيقة يومياً لمدة 60 يوماً، فإن إجمالي وقته هو **15 ساعة فقط**!
- **القاعدة الصارمة**: يمنع التطبيق تقديم أي وعد كاذب أو وهمي بالوصول إلى B2 في 60 يوماً لمبتدئ يدرس وقتاً قليلاً.

### العرض الثلاثي الإلزامي:
1. **المستوى المتوقع المحافظ (Conservative)**: يفترض التزاماً معتاداً واحتفاظاً قياسياً بالذاكرة.
2. **المستوى المتوقع عند الالتزام العالي (Optimistic)**: يفترض التزاماً يومياً 100% وإتقان التمارين ومراجعة كافة البطاقات في مواعيدها.
3. **المستوى المستهدف (Target)**: المستوى الذي اختاره المستخدم بنفسه.

### رسالة الإرشاد الودود:
- إذا كان المستخدم مبتدئاً (Pre-A1 أو A1) واختار هدف B2 في 60 يوماً، يوضح التطبيق بلطف:
  > "مستوى B2 يتطلب عادة أكثر من 500 ساعة تدريبية. بناءً على خطتك (15 دقيقة يومياً = 15 ساعة)، نقترح أن يكون هدفك المرحلي الأول هو إتقان مستوى A1 أو بداية A2، وهو إنجاز عظيم وواقعي ستحتفل به دون إحباط!"
- إذا كان المستخدم بالفعل عند مستوى B1 ولديه وقت كافٍ (45-60 دقيقة يومياً)، يمكن عرض B2 كـ **هدف مشروط بالالتزام العالي** وليس كضمان قطعي.

---

## 6. استراتيجية الصوت والنطق دون اتصال (Speech & Audio Strategy)

1. **الأولوية 1**: تشغيل ملفات الصوت الأصلية المدمجة في مجلد `assets/audio/` محلياً بدون استهلاك أي بيانات.
2. **الأولوية 2**: استخدام محرك `Android Text-to-Speech` المدمج بالنظام إذا لم يتوفر ملف صوتي مخصص.
3. **الأولوية 3**: إظهار رسالة إرشادية عربية لتثبيت حزمة الصوت الإنجليزية من إعدادات الهاتف إذا كان محرك TTS مفقوداً.
4. **تقييم النطق**: استخدام واجهة مجردة `SpeechService` تتيح إدماج Vosk محلياً لاحقاً، والاعتماد على تقييم تشجيعي تقريبي ("الكلمة مفهومة"، "راجع صوت th") دون إعطاء أرقام مضللة من 100 بدون نموذج محلي عالي الدقة.

---

## 7. الخصوصية والنزاهة الصارمة (Zero-Telemetry & Offline Guarantee)

- **لا تسجيل دخول**: يدخل المستخدم مباشرة للتعلم دون طلب بريد إلكتروني أو رقم هاتف.
- **صفر مفاتيح API في العميل**: لا يحتوي تطبيق الهاتف على أي مفاتيح API مدفوعة أو سرية.
- **تخزين محلي 100%**: جميع البيانات مخزنة في قاعدة بيانات SQLite المحلية على جهاز المستخدم، وتظل ملكاً له دائماً.
- **أمان الصوت**: لا يتم تسجيل أو إرسال صوت المستخدم إلى أي خادم خارجي دون موافقة صريحة مسبقة.

## 8. عقد المساعد الذكي بين Flutter والخادم (Tutor JSON Contract)

المرجع التنفيذي: `shared/tutor_contract.ts`، والاختبارات: `test/server/tutor_contract.test.ts` (`npm run test:contract`).

### المسار المعتمد: `POST /api/tutor`
يُمرَّر رابط الخادم للتطبيق عند البناء عبر `--dart-define=MH1_AI_PROXY_URL=https://<host>/api/tutor`.

الطلب (نفس ما يرسله `OnlineAiTutorService` في التطبيق):
```json
{
  "text": "I go to school yesterday",
  "scenario": "school",
  "cefrLevel": "A2",
  "turnCount": 3,
  "recentRepliesCount": 2,
  "history": [{ "sender": "user", "textEn": "Hello teacher" }]
}
```

الرد الناجح `200` — الحقول مطابقة تماماً لـ `AiTutorResponse` في `lib/domain/models/ai_tutor_models.dart`:
```json
{
  "success": true,
  "replyEn": "Almost! You should say: I went to school yesterday. What did you study?",
  "replyAr": "تقريباً! يجب أن تقول: I went to school yesterday.",
  "originalSentence": "I go to school yesterday",
  "correctedSentence": "I went to school yesterday",
  "explanationAr": "الفعل go في الماضي يصبح went.",
  "mistakeType": "grammar",
  "level": "A2",
  "suggestions": ["I studied English.", "I went by bus."],
  "encouragementAr": "أحسنت! استمر.",
  "bestPhraseEn": "went to school",
  "bestPhraseAr": "ذهبت إلى المدرسة"
}
```
- `correctedSentence` و`explanationAr` يكونان `null` عندما لا يوجد خطأ، و`mistakeType` يساوي `"none"`.
- `originalSentence` يعود دائماً (يُؤخذ من الطلب إن لم يرجعه النموذج).

### أخطاء العقد (لا نجاح زائف)
| الحالة | الرمز | الجسم |
| --- | --- | --- |
| جسم غير صالح أو نص فارغ أو أطول من 800 حرف | `400` | `{"success":false,"error":"..."}` |
| مفتاح Gemini غير مضبوط على الخادم | `503` | `{"success":false,"error":"AI service is not configured on the server."}` |
| رد النموذج غير قابل للتحليل أو بلا محتوى | `502` | `{"success":false,"error":"The AI service returned an unusable response."}` |

### توافق واجهة الويب: `POST /api/ai-tutor/chat`
يقبل نفس الحمولة (`text`/`cefrLevel`) أو الحمولة القديمة (`userMessage`/`targetLevel`)، ويعيد صيغة الويب
`{"success":true,"data":{"responseEn":...}}` مع إضافة حقول عقد Flutter في نفس المستوى، حتى يصلح هذا المسار
كـ proxy للتطبيق أيضاً. الأولوية دائماً لعقد `/api/tutor`.

### الحدود والتحقق
- حد جسم الطلب: `64kb` (middleware).
- حد نص المتعلم: 800 حرف، وحد سجل المحادثة: آخر 8 أدوار، وحد الاقتراحات: 5.
- لا تُسجَّل نصوص المتعلمين ولا المفاتيح في الـ logs.
## 9. عقد المزامنة والمحتوى (Sync & Content API)

كل ما في هذا القسم يعمل محلياً داخل نفس خادم `server.ts`، بلا أي نشر أو خدمة سحابية.
التخزين دائم في مجلد `BEFAHM_DATA_DIR` (افتراضياً `./data`): SQLite عبر وحدة Node المدمجة
`node:sqlite`، وبديل ملف JSON بكتابة ذرّية عند عدم توفرها (`BEFAHM_STORAGE=json` لفرضه).
المرجع التنفيذي: `shared/sync_contract.ts`, `shared/content_contract.ts`, `server/`.

### هوية الجهاز
```
POST /api/device/register   (بلا مصادقة، محدود بـ20 طلباً/ساعة لكل IP)
→ 201 { success: true, deviceId, deviceToken, serverTime }
```
- الخادم يحفظ **بصمة SHA-256** للرمز فقط، ولا يعرف الرمز نفسه بعد التسليم.
- التطبيق يخزّن `deviceId` و`deviceToken` محلياً ويعيد استعمالهما في كل مزامنة.
- الهوية في كل طلب مزامنة هي الرمز (`Authorization: Bearer <deviceToken>`). أي `userId`
  قادم من العميل يُحفظ للتوثيق فقط ولا يحدد نطاق البيانات، فلا يمكن انتحال حساب جهاز آخر.

### POST /api/sync
```json
{
  "records": [
    {
      "id": "progress-1",
      "userId": "local-1",
      "entityType": "progress",
      "payload": { "xpPoints": 120, "completedDaysCount": 4 },
      "version": 3,
      "updatedAt": "2026-12-13T10:00:00.000Z"
    }
  ],
  "clientTime": "2026-12-13T10:00:05.000Z"
}
```
الرد:
```json
{
  "success": true,
  "serverTime": "2026-12-13T10:00:06.000Z",
  "applied": 1,
  "duplicates": 0,
  "conflicts": [],
  "records": [],
  "storedRecords": 1
}
```
قواعد حل التعارض (بلا حذف أي تقدم):
| الحالة | النتيجة |
| --- | --- |
| لا يوجد سجل على الخادم | إدراج (`applied`) |
| نسخة العميل أكبر | تحديث مع دمج الحقول التراكمية |
| نسخة الخادم أكبر | يفوز الخادم، ويُعاد السجل في `records` و`conflicts` (`server-newer`) |
| نفس النسخة ونفس `updatedAt` | إعادة إرسال: تُقبل كـ`duplicates` بلا تعارض وبلا تغيير |
| نفس النسخة و`updatedAt` أحدث من الخادم | يُحدَّث السجل وترتفع النسخة |
| نفس النسخة و`updatedAt` أقدم من الخادم | يفوز الخادم (`server-newer-or-equal`) |

إعادة الإرسال ليست تعارضاً: إلا ضاع رد الخادم بعد ما قبل السجل، العميل كيعاود يبعثو بنفس النسخة ونفس
`updatedAt`، والخادم كيرجع `success: true` مع `duplicates: 1`، والعميل كيمسح السجل من الطابور.
الطابور كيتفرّغ دائماً إلا من السجلات اللي رجّعها الخادم كتعارض.

الحقول التراكمية (`xpPoints`, `completedDaysCount`, `wordsMasteredCount`, `totalStudyMinutes`, `streakDays`)
تأخذ **الأكبر** دائماً ولا تنقص أبداً. الحذف غير مدعوم: السجل يُعلَّم داخل `payload`.

أخطاء: `401` بلا رمز جهاز صالح، `400` جسم غير صالح (سجل ناقص، نوع كيان غير معروف، نسخة غير صحيحة،
حِزمة أكبر من 16KB، معرّفات مكررة، أكثر من 200 سجل)، `429` تجاوز الحد (60 مزامنة/دقيقة).

### GET /api/content
باراميترات اختيارية: `level` (CEFR)، `topic` أو `hobby`، `exclude` (معرّفات مفصولة بفواصل)، `version`.
```json
{
  "success": true,
  "notModified": false,
  "version": 3,
  "updatedAt": "2026-12-13T10:00:00.000Z",
  "lessons": [ { "id": "lsn_remote_01", "topicKey": "travel", "cefrLevel": "a2", "titleAr": "...", "titleEn": "...", "vocabulary": [ { "en": "gate", "ar": "بوابة" } ] } ],
  "vocabulary": [ { "en": "gate", "ar": "بوابة" } ]
}
```
- إذا طابق `version` النسخة الحالية يعيد `{ success: true, notModified: true }` بلا حزم.
- يُفلتر بالمستوى الأقرب، ويُستثنى ما طُلب استثناؤه، ولا يُرسل درس بلا معرّف أو بلا كلمات.
- الشكل مطابق لـ `RemoteLessonModel` في Flutter، فلا حاجة لتغيير التطبيق.

### POST /api/content
نشر حزمة محتوى يتطلب `CONTENT_ADMIN_TOKEN` على الخادم و`Authorization: Bearer <token>` في الطلب.
بدون ضبط المتغير يعيد `503` (النشر معطّل). التحقق: معرّف الدرس، موضوع معروف، مستوى CEFR معروف،
عناوين غير فارغة، 1..40 كلمة لكل درس، كل كلمة فيها `en` و`ar`، وبلا كلمات مكررة داخل الحزمة
(مقارنة موحّدة: حروف صغيرة وبلا فراغات زائدة). كل نشر ناجح يرفع `version`.

### الحدود والخصوصية
- جسم الطلب محدود بـ`64kb`، وكل مزامنة بـ200 سجل، وكل حزمة بـ50 درساً.
- تحديد معدل لكل IP/جهاز: 20 تسجيلاً/ساعة، 60 مزامنة/دقيقة، 120 قراءة محتوى/دقيقة، 10 نشرات/دقيقة.
- لا تُسجَّل نصوص المتعلمين ولا الرموز ولا المفاتيح في أي log.
- `GET /api/health` يعيد نوع التخزين والوقت فقط.
