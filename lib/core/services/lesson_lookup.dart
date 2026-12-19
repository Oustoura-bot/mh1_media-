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
    return ComprehensiveCurriculumData.getLessonById(id) ??
        ExtraPracticeData.findById(id);
  }

  /// دروس التدريب الزايد (اختيارية، ما كايناش فمسار الأيام).
  static List<CurriculumLessonData> get extraLessons => ExtraPracticeData.lessons;
}
