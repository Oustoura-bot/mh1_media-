import 'package:flutter_riverpod/flutter_riverpod.dart';

/// الموضوع المختار فـ«مسار الدروس اليومية» ('all' = بلا تصفية).
///
/// كيتشارك بين شاشة الدروس (اللي كتعرض اللائحة) وشاشة المواضيع (اللي فيها
/// الاختيار)، باش الاختيار يبقى محفوظ ملي كيرجع المستعمل للدروس.
final selectedLessonsTopicProvider = StateProvider<String>((ref) => 'all');
