import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../../data/datasources/local/content/extra_practice_data.dart';

/// البحث على درس بالـid فبلايص جوج:
/// - دروس الخطة (`ComprehensiveCurriculumData.allLessons`)
/// - دروس «تدريب زايد» (`ExtraPracticeData.lessons`) اللي برا خطة 60 يوم
class LessonLookup {
  const LessonLookup._();

  static CurriculumLessonData? findById(String? id) {
    if (id == null || id.isEmpty) {
      return null;
    }
    // ملاحظة: ComprehensiveCurriculumData.getLessonById() كيرجع أول درس إلا ما
    // لقاش الـid، إذن كنقلبو حنا بالضبط باش ما نخلطوش درس بآخر.
    final extra = ExtraPracticeData.findById(id);
    if (extra != null) {
      return extra;
    }
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      if (lesson.id == id) {
        return lesson;
      }
    }
    return null;
  }

  /// دروس التدريب الزايد (اختيارية، ما كايناش فمسار الأيام).
  static List<CurriculumLessonData> get extraLessons => ExtraPracticeData.lessons;
}
