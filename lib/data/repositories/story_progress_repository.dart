import 'package:shared_preferences/shared_preferences.dart';

/// تقدم القصص: شكون قريتيه. محلي 100% (SharedPreferences).
class StoryProgressRepository {
  static const String _key = 'stories_read_v1';

  Future<Set<String>> readStoryIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? const <String>[]).toSet();
  }

  Future<Set<String>> markAsRead(String storyId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = (prefs.getStringList(_key) ?? const <String>[]).toSet();
    ids.add(storyId);
    await prefs.setStringList(_key, ids.toList());
    return ids;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
