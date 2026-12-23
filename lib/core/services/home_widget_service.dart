import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_widget_plan.dart';

/// كتابة بيانات ودجت «كلمة اليوم» فـSharedPreferences + طلب إعادة رسمه.
///
/// المفاتيح هي نفسها اللي كتقراها `WordOfDayWidgetProvider.kt` (بالسابقة
/// `flutter.` اللي كتزيدها بلوغين shared_preferences).
class HomeWidgetService {
  const HomeWidgetService._();

  static const MethodChannel _channel = MethodChannel('befahm/widget');

  static const String keyWord = 'befahm_widget_word';
  static const String keyMeaning = 'befahm_widget_meaning';
  static const String keyExample = 'befahm_widget_example';
  static const String keyDue = 'befahm_widget_due';
  static const String keySchedule = 'befahm_widget_schedule';

  /// كتكتب الخطة وكتطلب من أندرويد يعاود يرسم الودجت.
  ///
  /// أي خطأ (منصة بلا الودجت، اختبارات، ما كاين حتى ودجت مضاف) كيتجاهل:
  /// هادشي ما خاصو يوقف التطبيق.
  static Future<void> syncPlan(HomeWidgetPlan plan) async {
    if (plan.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(keyWord, plan.todayWord);
      await prefs.setString(keyMeaning, plan.todayMeaning);
      await prefs.setString(keyExample, plan.todayExample);
      await prefs.setInt(keyDue, plan.dueCount);
      await prefs.setString(keySchedule, plan.encodeSchedule());
      await _channel.invokeMethod<bool>('refresh');
    } catch (_) {
      // بلا ودجت مضاف، ولا فاختبارات: ما كاين ما نديرو.
    }
  }
}
