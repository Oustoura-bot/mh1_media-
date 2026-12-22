import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/enums/placement_status.dart';
import 'package:befahm/data/repositories/user_session_repository.dart';

/// حالة اختبار المستوى كانت كتقرا بنوع String فقط. إلا كان المحفوظ bool
/// ولا int (نسخة قديمة / استرجاع نسخة احتياطية)، `getString` كترمي TypeError
/// وهذا كيوقع *من بعد* نجاح الدخول المحلي، فالرسالة كتبان «خطأ غير متوقع».
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // بلا هادشي، SharedPreferences كيبقى محافظ على القيم من الاختبار اللي قبل.
    SharedPreferences.resetStatic();
  });

  test('String عادي كيتقرا كيف كان', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ej60_placement_status': 'completed',
    });
    expect(await UserSessionRepository().getPlacementStatus(), PlacementStatus.completed);
  });

  test('bool محفوظ ما كيطرحش، وكيتفهم', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ej60_placement_status': true,
    });
    expect(await UserSessionRepository().getPlacementStatus(), PlacementStatus.completed);
  });

  test('int محفوظ ما كيطرحش', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'ej60_placement_status': 1,
    });
    expect(await UserSessionRepository().getPlacementStatus(), isA<PlacementStatus>());
  });

  test('مفتاح خاوي = ما بداش', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    expect(await UserSessionRepository().getPlacementStatus(), PlacementStatus.notStarted);
  });
}
