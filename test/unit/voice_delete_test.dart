import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/repositories/voice_tutor_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const userId = 'user-test';
  final sessionsKey = 'ej60_voice_sessions_$userId';
  final attemptsKey = 'ej60_pronunciation_attempts_$userId';
  final otherKey = 'ej60_voice_sessions_other-user';

  late VoiceTutorRepository repo;

  setUp(() {
    repo = VoiceTutorRepository();
    SharedPreferences.setMockInitialValues({
      sessionsKey: jsonEncode([
        {'id': 'a', 'scenarioId': 's1', 'startedAt': '2026-01-01T00:00:00Z'},
        {'id': 'b', 'scenarioId': 's1', 'startedAt': '2026-01-02T00:00:00Z'},
      ]),
      attemptsKey: jsonEncode([
        {'word': 'hello', 'score': 80, 'attemptedAt': '2026-01-01T00:00:00Z'},
      ]),
      otherKey: jsonEncode([
        {'id': 'c', 'scenarioId': 's1', 'startedAt': '2026-01-03T00:00:00Z'},
      ]),
    });
  });

  test('deleting voice sessions reports the count and keeps other users', () async {
    final removed = await repo.deleteVoiceSessions(userId);
    expect(removed, 2);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(sessionsKey), isNull);
    expect(prefs.getString(otherKey), isNotNull, reason: 'other user data must survive');
    expect(await repo.getVoiceSessions(userId), isEmpty);
  });

  test('deleting pronunciation attempts reports the count', () async {
    final removed = await repo.deletePronunciationAttempts(userId);
    expect(removed, 1);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(attemptsKey), isNull);
    expect(await repo.getPronunciationAttempts(userId), isEmpty);
  });

  test('deleting when nothing is stored reports zero instead of failing', () async {
    expect(await repo.deletePronunciationAttempts('nobody'), 0);
    expect(await repo.deleteVoiceSessions('nobody'), 0);
  });
}
