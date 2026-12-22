import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/enums/cefr_level.dart';
import 'package:befahm/core/services/whatsapp_channel_prompt.dart';
import 'package:befahm/domain/models/session_models.dart';

/// المستخدم القديم: عندو ملف من زمان، والخطة بدات قبل ما يتزاد حقل
/// `planStartedAt`. النافذة خاصها تبان ليه مرة وحدة، ماشي أبداً.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  LocalUserProfile profile({DateTime? planStartedAt, bool placementCompleted = true}) {
    final created = DateTime(2026, 9, 1);
    return LocalUserProfile(
      userId: 'usr_existing',
      displayName: 'المتعلم',
      email: 'mouhaitmbark@gmail.com',
      passwordHash: 'x',
      createdAt: created,
      lastActiveAt: created,
      currentCefrLevel: CefrLevel.a2,
      targetCefrLevel: CefrLevel.b1,
      dailyMinutes: 15,
      totalDays: 60,
      planStartedAt: planStartedAt,
      placementCompleted: placementCompleted,
    );
  }

  test('ملف قديم بلا planStartedAt: كتبان مرة وحدة', () async {
    var shown = 0;
    const controller = WhatsappPromptController();
    final first = await controller.runOnce(
      profile: profile(),
      show: () async => shown++,
    );
    expect(first, isTrue, reason: 'النافذة ما بانتش لمستخدم قديم عندو ملف');
    expect(shown, 1);

    final second = await controller.runOnce(
      profile: profile(),
      show: () async => shown++,
    );
    expect(second, isFalse, reason: 'النافذة عاودت بانت');
    expect(shown, 1);
  });

  test('ملف بخطة بدات: كتبان مرة وحدة', () async {
    var shown = 0;
    const controller = WhatsappPromptController();
    expect(
      await controller.runOnce(
        profile: profile(planStartedAt: DateTime(2026, 9, 2)),
        show: () async => shown++,
      ),
      isTrue,
    );
    expect(
      await controller.runOnce(
        profile: profile(planStartedAt: DateTime(2026, 9, 2)),
        show: () async => shown++,
      ),
      isFalse,
    );
    expect(shown, 1);
  });

  test('بلا ملف (قبل التسجيل) ما كتبانش', () async {
    var shown = 0;
    expect(
      await const WhatsappPromptController()
          .runOnce(profile: null, show: () async => shown++),
      isFalse,
    );
    expect(shown, 0);
  });
}
