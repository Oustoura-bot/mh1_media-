import 'package:flutter_riverpod/flutter_riverpod.dart';

/// معرّف الدرس المختار من قائمة «مسار الدروس اليومية»
/// (null = وحدة الهواية الافتراضية في شاشة الدرس)
final selectedLessonIdProvider = StateProvider<String?>((ref) => null);
