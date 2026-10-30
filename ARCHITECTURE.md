# وثيقة المعمارية وهندسة النظام - English Journey 60 (رحلة الإنجليزية 60)

## 1. الفلسفة المعمارية: Clean Architecture & Offline-First

تم تصميم التطبيق وفق مبادئ **Clean Architecture** الصارمة لضمان تشغيله دون إنترنت بنسبة 100%، وقابلية التوسع مستقبلاً لإضافة مزامنة سحابية اختيارية أو ذكاء اصطناعي دون لمس واجهات المستخدم.

```
       ┌────────────────────────────────────────────────────────┐
       │                   Presentation Layer                   │
       │       (Flutter Widgets, Riverpod Notifiers/Providers)   │
       └───────────────────────────▲────────────────────────────┘
                                   │
       ┌───────────────────────────┴────────────────────────────┐
       │                      Domain Layer                      │
       │        (Entities, Enums, UseCases, Repositories API)    │
       └───────────────────────────▲────────────────────────────┘
                                   │
       ┌───────────────────────────┴────────────────────────────┐
       │                       Data Layer                       │
       │   (SQLite / Drift, Local Assets, Repo Implementations)  │
       └────────────────────────────────────────────────────────┘
```

---

## 2. المقارنة المعمارية: لماذا اخترنا Riverpod بدلاً من BLoC؟

تم اختيار **Riverpod 2.x (مع Notifier / AsyncNotifier)** للأسباب الجوهرية التالية:

| المعيار | Riverpod (الخيار المعتمد) | BLoC / Cubit |
| :--- | :--- | :--- |
| **الاعتماد على BuildContext** | **مستقل تماماً عن الـ Context**؛ يمكن قراءة وتحديث الحالات داخل الـ Repositories ومحركات التكرار المتباعد دون تمرير `BuildContext`. | يرتبط ارتباطاً وثيقاً بـ `BuildContext` عبر `BlocProvider.of(context)`. |
| **الأمان أثناء الترجمة (Compile Safety)** | لا يمكن حدوث `ProviderNotFoundException` في وقت التشغيل نهائياً. | قد يحدث خطأ شجري إذا لم يكن الـ Provider أعلى الـ Widget المطلوب. |
| **الاستجابة لبيانات SQLite غير المتزامنة** | يوفر `AsyncValue` المدمج معالجة ثلاثية فورية: `data` و `loading` و `error` مع تحكم تلقائي في التخزين المؤقت `autoDispose`. | يتطلب كتابة حالات متكررة لكل حدث (LoadingState, LoadedState, ErrorState). |
| **حجم الكود والأداء على الأجهزة الضعيفة** | كود خفيف بدون تكرار Boilerplate الأحداث (Events)، مما يوفر ذاكرة الوصول العشوائي (RAM) ويقلل حجم حزمة APK. | يحتاج 3 ملفات لكل ميزة (Bloc, Event, State) مع Mappers معقدة. |
| **سهولة اختبار الوحدة (Unit Testing)** | استبدال أي Provider بسهولة فائقة عبر `ProviderContainer(overrides: [...])` دون محاكاة قنوات Event stream. | يحتاج مكتبة `bloc_test` ومراقبة تسلسل تدفق الأحداث بدقة. |

---

## 3. شجرة الملفات الكاملة للمشروع (Flutter & Dart Directory Structure)

```text
english_journey_60/
├── pubspec.yaml
├── ARCHITECTURE.md
├── assets/
│   ├── audio/              # ملفات الصوت المحلية الأصلية (ogg/m4a منخفضة الحجم)
│   ├── data/
│   │   ├── placement_quiz_30.json   # 30 سؤالاً أصلياً لبنك الأسئلة
│   │   └── hobbies_seed.json        # دروس السفر، كرة القدم، التكنولوجيا
│   └── images/
├── lib/
│   ├── main.dart           # نقطة الانطلاق مع ProviderScope والتوجيه
│   ├── core/
│   │   ├── algorithms/
│   │   │   ├── cefr_prediction_engine.dart      # خوارزمية التوقع الواقعي
│   │   │   └── leitner_spaced_repetition.dart   # خوارزمية Leitner / SM-2
│   │   ├── enums/
│   │   │   ├── cefr_level.dart         # Pre-A1 -> C2
│   │   │   ├── skill_type.dart         # 6 مهارات منفصلة
│   │   │   ├── mastery_status.dart     # حالات الإتقان الست
│   │   │   ├── learning_goal_type.dart # الأهداف الثمانية
│   │   │   └── exercise_type.dart      # أنواع التمارين
│   │   ├── services/
│   │   │   ├── speech_service_interface.dart # واجهة النطق والتعرف
│   │   │   ├── offline_tts_service.dart      # محرك Text-to-Speech محلي
│   │   │   └── audio_player_service.dart     # مشغل الملفات المحلية
│   │   └── theme/
│   │       ├── app_colors.dart
│   │       └── app_typography.dart
│   ├── domain/
│   │   ├── models/
│   │   │   ├── user_models.dart        # UserProfile, StudyPlan, Goal
│   │   │   ├── content_models.dart     # Hobby, Lesson, Vocab, Phrase
│   │   │   ├── assessment_models.dart  # QuizQuestion, Attempt, SkillScore
│   │   │   ├── progress_models.dart    # ReviewCard, DailyProgress
│   │   │   └── tutor_models.dart       # ConversationSession, TutorMessage
│   │   └── repositories/
│   │       └── repository_interfaces.dart
│   ├── data/
│   │   ├── datasources/
│   │   │   └── local/
│   │   │       ├── database_schema.dart # SQL DDL مع 21 جدولاً والفهارس
│   │   │       └── database_helper.dart # إدارة الاتصال والعمليات
│   │   └── repositories/
│   │       ├── local_user_repository.dart
│   │       ├── local_lesson_repository.dart
│   │       ├── local_review_repository.dart
│   │       └── local_quiz_repository.dart
│   └── presentation/
│       ├── providers/        # Riverpod Notifiers
│       │   ├── user_plan_provider.dart
│       │   ├── lesson_runner_provider.dart
│       │   ├── spaced_review_provider.dart
│       │   └── quiz_engine_provider.dart
│       └── screens/          # الشاشات الـ 16 المطلوبة
│           ├── welcome_screen.dart
│           ├── duration_selection_screen.dart
│           ├── daily_time_selection_screen.dart
│           ├── goal_selection_screen.dart
│           ├── hobbies_selection_screen.dart
│           ├── placement_test_screen.dart
│           ├── test_result_screen.dart
│           ├── plan_dashboard_screen.dart
│           ├── lesson_screen.dart
│           ├── lesson_mastery_test_screen.dart
│           ├── spaced_review_screen.dart
│           ├── listening_speaking_screen.dart
│           ├── ai_tutor_screen.dart
│           ├── session_report_screen.dart
│           ├── stats_progress_screen.dart
│           └── settings_privacy_screen.dart
└── test/
    ├── unit/
    │   ├── cefr_prediction_test.dart
    │   ├── leitner_algorithm_test.dart
    │   └── mastery_score_test.dart
    └── widget/
```

---

## 4. مخطط قاعدة البيانات المحلية (21 جدولاً مع العلاقات)

1. **user_profiles**: معرف المتعلم، الاسم، مستواه الحالي، المستهدف، الدقائق، الأيام، السلسلة، النقاط.
2. **learning_goals**: الأهداف المحددة والمخصصة وتاريخ الاستحقاق.
3. **study_plans**: التوقع المحافظ، التوقع عند الالتزام العالي، الهدف، وسجل إعادة الحساب الأسبوعي.
4. **hobbies**: السفر، كرة القدم، التكنولوجيا، مع دعم الهوايات المخصصة.
5. **user_hobbies**: جدول ربط (Many-to-Many).
6. **audio_assets**: ملفات الصوت المدمجة محلياً وتراخيصها وحجمها.
7. **lessons**: الدروس المرتبطة بالهوايات ومستوى CEFR والمهارة المستهدفة.
8. **vocabulary_items**: مفردات الدرس (أقصى حد 8) مع المثال والسياق و Collocation.
9. **phrases**: 5 عبارات عملية لكل درس.
10. **dialogues**: حوار الدرس المكون من 6 أسطر.
11. **dialogue_lines**: تفاصيل أسطر الحوار والمتحدثين وترجمتها.
12. **exercises**: تمارين الاختيار، ترتيب الكلمات، الإملاء، الترديد، التمييز الصوتي.
13. **quiz_questions**: بنك الأسئلة (30 سؤالاً أصلياً للنسخة الأولى) موزعة بسياقات واقعية.
14. **quiz_attempts**: سجل الاختبارات ونتائجها وزمنها.
15. **skill_scores**: تفصيل المهارات الست (مفردات، قواعد، قراءة، استماع، كتابة، تحدث) مع إبراز "غير مقاس" لما لم يُختبر بدقة دون اتصال.
16. **review_cards**: بطاقات Leitner الست، الفواصل، ومعامل السهولة.
17. **daily_progress**: الدقائق المستغرقة يومياً، الدروس، الكلمات، والسلسلة.
18. **mastery_results**: حالة إتقان الكلمات عبر الحالات الست وشرط تعدد الأيام والسياقات.
19. **conversation_sessions**: جلسات المحادثة المحلية أو الاختيارية.
20. **tutor_messages**: الرسائل والتصحيحات اللطيفة والبدائل الأفضل.
21. **app_settings**: حفظ التفضيلات وحالة عدم الاتصال.

---

## 5. قواعد خوارزمية التوقع الواقعي (CEFR Prediction Rules)

- **الحساب الصارم للساعات**: إجمالي الدقائق = عدد الأيام × الدقائق اليومية.
- **تنبيه B2 الودود**: وفقاً لمعايير ALTE/Cambridge، يحتاج الانتقال من مبتدئ إلى B2 حوالي 500-600 ساعة تدريبية. لا يقدم التطبيق أي وعد وهمي بالوصول إلى B2 في 60 يوماً لمن يدرس 15 دقيقة يومياً (15 ساعة فقط!).
- **العرض الثلاثي الإلزامي**:
  1. المستوى المتوقع المحافظ (Conservative).
  2. المستوى المتوقع عند الالتزام العالي والممارسة (Optimistic).
  3. المستوى المستهدف الذي طلبه المستخدم (Target).
- **الهدف المرحلي المقترح**: إذا كان المستخدم مبتدئاً وهدفه B2، يشرح التطبيق له أن الهدف المرحلي الصلب هو إتقان A1 أو A2، ليحتفل بإنجاز حقيقي بدلاً من الشعور بالإحباط.
