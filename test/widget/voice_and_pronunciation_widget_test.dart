import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../lib/core/services/connectivity_service.dart';
import '../../lib/core/services/pronunciation_evaluation_service.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/domain/models/voice_tutor_models.dart';
import '../../lib/presentation/providers/network_status_provider.dart';
import '../../lib/presentation/providers/voice_tutor_provider.dart';
import '../../lib/presentation/screens/pronunciation_practice_screen.dart';
import '../../lib/presentation/screens/voice_tutor_screen.dart';
import '../../lib/presentation/widgets/connection_status_banner.dart';

class _StubDeniedVoiceController extends VoiceTutorController {
  _StubDeniedVoiceController(super.ref) {
    state = const VoiceTutorState(
      status: VoiceTutorStatus.permissionDenied,
      statusLabelAr: 'اضغط للحديث',
      errorMessageAr:
          'لم يتم السماح بالميكروفون. يمكنك التفعيل من الإعدادات أو المتابعة عبر الكتابة.',
      lastAiReplyEn: 'Welcome to the hotel! How can I help you?',
      lastAiReplyAr: 'أهلاً بك في الفندق! كيف أساعدك؟',
    );
  }

  @override
  Future<void> initSession({String? scenarioId}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('VoiceTutorScreen & PronunciationPracticeScreen Widget Tests', () {
    testWidgets('VoiceTutorScreen renders BeFahm, RTL/LTR layout, mic button, and consent dialog on first tap',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkStatusProvider.overrideWith(
              (ref) => NetworkStatusNotifier(
                connectivityService: ConnectivityService.withProbe(
                  ({required timeout}) async => false,
                ),
                autoCheck: false,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: VoiceTutorScreen(initialScenario: 'airport'),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.contains('befahm_header_logo')), findsOneWidget);
      expect(find.byType(ConnectionStatusBanner), findsOneWidget);
      expect(find.text('ابدأ التحدث'), findsOneWidget);
      expect(find.text('استخدام الكتابة'), findsOneWidget);

      // عند الضغط لأول مرة على ابدأ التحدث يظهر توضيح الميكروفون بالعربية أولاً
      await tester.tap(find.text('ابدأ التحدث'));
      await tester.pump();
      expect(find.text('إذن الميكروفون للتحدث'), findsOneWidget);

      // التحول إلى الكتابة يغلق الحوار ويظهر حقل الإدخال الإنجليزي
      await tester.tap(find.text('استخدام الكتابة').last);
      await tester.pump();
      expect(find.text('اكتب جملتك بالإنجليزية هنا...'), findsOneWidget);
    });

    testWidgets('VoiceTutorScreen displays listening and permission denied fallback cleanly without stuck spinner',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkStatusProvider.overrideWith(
              (ref) => NetworkStatusNotifier(
                connectivityService: ConnectivityService.withProbe(
                  ({required timeout}) async => false,
                ),
                autoCheck: false,
              ),
            ),
            voiceTutorProvider.overrideWith((ref) => _StubDeniedVoiceController(ref)),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: VoiceTutorScreen(initialScenario: 'hotel'),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('فتح الإعدادات'), findsOneWidget);
      expect(find.text('التحويل للكتابة'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('PronunciationPracticeScreen displays phoneme chips, listen/speak controls, and honest disclaimer',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkStatusProvider.overrideWith(
              (ref) => NetworkStatusNotifier(
                connectivityService: ConnectivityService.withProbe(
                  ({required timeout}) async => false,
                ),
                autoCheck: false,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: PronunciationPracticeScreen(),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('تدريب النطق • Pronunciation Practice'), findsOneWidget);
      expect(find.text('صوت /th/'), findsOneWidget);
      expect(find.text('استمع للجملة'), findsOneWidget);
      expect(find.text('ابدأ التحدث'), findsOneWidget);
      expect(
        find.text(PronunciationEvaluationService.honestDisclaimerAr),
        findsOneWidget,
      );
    });
  });
}
