import 'package:shared_preferences/shared_preferences.dart';

/// نتيجة أسئلة الفهم ديال البودكاست، محفوظة فالهاتف بوحدو (بلا خادم).
class PodcastQuizService {
  const PodcastQuizService();

  static const String _bestPrefix = 'befahm_podcast_best_';

  /// أحسن نتيجة محفوظة للحلقة، ولا null إلا ما تجاوباتش.
  Future<int?> bestScore(String episodeId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('$_bestPrefix$episodeId');
  }

  /// كيسجل النتيجة الجديدة وكيرجع الأحسن (الجديدة إلا كانت أحسن).
  Future<int> saveScore(String episodeId, int correct) async {
    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getInt('$_bestPrefix$episodeId') ?? -1;
    final best = correct > previous ? correct : previous;
    await prefs.setInt('$_bestPrefix$episodeId', best);
    return best;
  }

  /// كل النتائج المحفوظة: معرف الحلقة ← أحسن نتيجة.
  Future<Map<String, int>> allScores() async {
    final prefs = await SharedPreferences.getInstance();
    final results = <String, int>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_bestPrefix)) continue;
      final value = prefs.getInt(key);
      if (value == null) continue;
      results[key.substring(_bestPrefix.length)] = value;
    }
    return results;
  }
}
