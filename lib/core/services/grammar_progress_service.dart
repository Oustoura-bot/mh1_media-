import 'package:shared_preferences/shared_preferences.dart';

/// نتيجة التمرين ديال درس قواعد، محفوظة فالهاتف بوحدو (بلا خادم).
class GrammarProgressService {
  const GrammarProgressService();

  static const String _bestPrefix = 'befahm_grammar_best_';

  /// أحسن نتيجة محفوظة للدرس (عدد الأجوبة الصحيحة)، ولا null إلا ما تمّاش.
  Future<int?> bestScore(String lessonId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_bestPrefix$lessonId');
  }

  /// كيسجل النتيجة الجديدة، وكيرجع أحسن نتيجة (الجديدة إلا كانت أحسن).
  Future<int> saveScore(String lessonId, int correct) async {
    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getInt('$_bestPrefix$lessonId') ?? -1;
    final best = correct > previous ? correct : previous;
    await prefs.setInt('$_bestPrefix$lessonId', best);
    return best;
  }

  /// مجموع الدروس اللي تمّت فيهم التمارين بنجاح كامل (كل الأجوبة صحيحة).
  Future<int> completedCount(Map<String, int> totalPerLesson) async {
    final prefs = await SharedPreferences.getInstance();
    var done = 0;
    for (final entry in totalPerLesson.entries) {
      final best = prefs.getInt('$_bestPrefix${entry.key}');
      if (best != null && best >= entry.value) done++;
    }
    return done;
  }
}
