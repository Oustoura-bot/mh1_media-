import 'package:flutter_riverpod/flutter_riverpod.dart';

/// عدّاد كيتبدل كل مرة كيتسجل فيها نهاية جلسة يوم.
///
/// لوحة الخطة كتسمع ليه باش تعاود تقرا اليوم الحالي والدروس المكمّلة دغيا،
/// بلا ما يبقى المتعلم يشوف نفس درس الأمس حتى يعاود يدخل للتطبيق.
final planRevisionProvider = StateProvider<int>((ref) => 0);
