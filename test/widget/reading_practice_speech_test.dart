import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/reading_speech_engine.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/screens/reading_practice_screen.dart';

/// محرك صوت وهمي: كيرجع نص محدد (ولا خطأ محدد) فبلاصة الميكروفون.
class _ScriptedReadingEngine implements ReadingSpeechEngine {
  @override
  bool usedNetworkRecogniser = false;

  _ScriptedReadingEngine({this.transcripts = const <String>[], this.errorAr});

  /// النصوص اللي كترجع فكل محاولة (بالترتيب). نص خاوي = ما سمعناش.
  final List<String> transcripts;

  /// إلا كان، المحرك كيعلن خطأ بدل ما يرجع نص.
  final String? errorAr;

  int attempts = 0;
  bool _listening = false;
  ReadingSpeechErrorCallback? _onError;

  @override
  bool get isListening => _listening;

  @override
  bool get isAvailable => true;

  @override
  Future<bool> initialize({
    ReadingSpeechErrorCallback? onError,
    void Function(String status)? onStatus,
  }) async {
    _onError = onError;
    return true;
  }

  @override
  Future<bool> start({
    required ReadingTranscriptCallback onResult,
    ReadingLevelCallback? onLevel,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    _listening = true;
    onLevel?.call(3.0);
    final error = errorAr;
    if (error != null) {
      _listening = false;
      _onError?.call(error);
      return true;
    }
    final index = attempts < transcripts.length ? attempts : transcripts.length - 1;
    final transcript = transcripts.isEmpty ? '' : transcripts[index];
    attempts++;
    onResult(transcript, true, 0.85);
    _listening = false;
    return true;
  }

  @override
  Future<void> stop() async {
    _listening = false;
  }

  @override
  Future<void> cancel() async {
    _listening = false;
  }
}

/// محرك بحال اللي فالهاتف: كيرجع النص كامل كنتيجة مؤقتة، ومن بعد كيسالي
/// بنتيجة نهائية خاوية. قبل، هاد التسلسل كان كيخلي التطبيق يقول «ما سمعتش»
/// على قراءة صحيحة.
class _PartialThenEmptyFinalEngine implements ReadingSpeechEngine {
  _PartialThenEmptyFinalEngine(this.transcript);

  final String transcript;
  bool _listening = false;

  @override
  bool get isListening => _listening;

  @override
  bool get isAvailable => true;

  @override
  bool get usedNetworkRecogniser => false;

  @override
  Future<bool> initialize({
    ReadingSpeechErrorCallback? onError,
    void Function(String status)? onStatus,
  }) async =>
      true;

  @override
  Future<bool> start({
    required ReadingTranscriptCallback onResult,
    ReadingLevelCallback? onLevel,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
  }) async {
    _listening = true;
    onLevel?.call(4.0);
    onResult(transcript, false, 0.3);
    onResult('', true, 0.3);
    _listening = false;
    return true;
  }

  @override
  Future<void> stop() async {
    _listening = false;
  }

  @override
  Future<void> cancel() async {
    _listening = false;
  }
}

Widget _wrap(ReadingSpeechEngine engine) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.darkTheme,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: ReadingPracticeScreen(
        storyId: 'story_a1_01',
        speechEngine: engine,
        ensureMicPermission: () async => true,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ما سمعناش كلام: ما كايناش نتيجة، رسالة واضحة وزر إعادة', (tester) async {
    final engine = _ScriptedReadingEngine(transcripts: const <String>['']);
    await tester.pumpWidget(_wrap(engine));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reading-record-button')));
    await tester.pumpAndSettle();

    // ما كايناش نتيجة ولا نسبة، غير حالة «ما سمعتش».
    expect(find.byKey(const Key('reading-no-speech')), findsOneWidget);
    expect(find.text('ما سمعتش مزيان، عاود'), findsOneWidget);
    expect(find.byKey(const Key('reading-score')), findsNothing);
    expect(find.textContaining('صحيحة ·'), findsNothing);
    expect(find.byKey(const Key('reading-retry-button')), findsOneWidget);
  });

  testWidgets('بعد «ما سمعتش»، إعادة التسجيل كتعطي نتيجة حقيقية', (tester) async {
    final engine = _ScriptedReadingEngine(
      transcripts: const <String>['', 'I wake up at seven every morning'],
    );
    await tester.pumpWidget(_wrap(engine));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reading-record-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reading-no-speech')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reading-retry-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reading-no-speech')), findsNothing);
    expect(find.byKey(const Key('reading-score')), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.textContaining('ما كاين حتى غلطة محسوبة'), findsOneWidget);
  });

  testWidgets('نتيجة مؤقتة فيها الكلام + نتيجة نهائية خاوية = نتيجة، ماشي «ما سمعتش»', (tester) async {
    final engine = _PartialThenEmptyFinalEngine("I'll make coffee and I eat bread with cheese");
    await tester.pumpWidget(_wrap(engine));
    await tester.pumpAndSettle();

    // الجملة 2 فالقصة هي اللي فالتقرير.
    await tester.tap(find.text('تخطى'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reading-record-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reading-no-speech')), findsNothing);
    expect(find.byKey(const Key('reading-score')), findsOneWidget);
    // «I'll» فبلاصة «I» = غلطة وحدة، ماشي 100%.
    expect(find.text('89%'), findsOneWidget);
    expect(find.byKey(const Key('reading-heard-text')), findsOneWidget);
  });

  testWidgets('خطأ فالمحرك (ما سمعناش كلام واضح) ما كيتحسبش غلطات', (tester) async {
    final engine = _ScriptedReadingEngine(
      errorAr: 'ما سمعناش كلام واضح. عاود الجملة بصوت عادي وقريب من الميكروفون.',
    );
    await tester.pumpWidget(_wrap(engine));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reading-record-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reading-no-speech')), findsOneWidget);
    expect(find.byKey(const Key('reading-score')), findsNothing);
    expect(find.textContaining('ما سمعناش كلام واضح'), findsOneWidget);
    expect(find.byKey(const Key('reading-retry-button')), findsOneWidget);
  });

  testWidgets('قراءة فيها غلطة وحدة كتتحسب، والكلمة القريبة كتولي مشكوك فيها', (tester) async {
    final engine = _ScriptedReadingEngine(
      transcripts: const <String>['I wake up at seven every morin'],
    );
    await tester.pumpWidget(_wrap(engine));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('reading-record-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reading-score')), findsOneWidget);
    expect(find.byKey(const Key('reading-no-speech')), findsNothing);
    expect(find.textContaining('ما كاين حتى غلطة محسوبة'), findsOneWidget);
    expect(find.textContaining('1 مشكوك فيها'), findsOneWidget);
  });
}
