import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/repositories/challenge_service.dart';

/// التحدي: الكود، بداية الأسبوع، والترتيب.
void main() {
  test('the code is six characters and avoids confusing letters', () {
    final random = Random(7);
    for (var i = 0; i < 50; i++) {
      final code = ChallengeService.generateCode(random);
      expect(code.length, 6);
      expect(RegExp(r'^[A-Z2-9]+$').hasMatch(code), isTrue);
      expect(code.contains('O'), isFalse);
      expect(code.contains('0'), isFalse);
      expect(code.contains('I'), isFalse);
      expect(code.contains('1'), isFalse);
    }
  });

  test('the week starts on Monday', () {
    // 19 Dec 2026 is a Saturday.
    final saturday = DateTime(2026, 12, 19);
    final start = ChallengeService.weekStart(saturday);
    expect(start.weekday, DateTime.monday);
    expect(start, DateTime(2026, 12, 14));

    // A Monday stays the same day.
    final monday = DateTime(2026, 12, 14);
    expect(ChallengeService.weekStart(monday), DateTime(2026, 12, 14));
  });

  test('the leaderboard is ranked by minutes then by name', () {
    final ranked = ChallengeService.rank(const [
      LeaderboardEntry(userId: 'a', displayName: 'zineb', minutes: 30),
      LeaderboardEntry(userId: 'b', displayName: 'mouh', minutes: 45),
      LeaderboardEntry(userId: 'c', displayName: 'adam', minutes: 30),
    ]);
    expect(ranked.map((e) => e.displayName).toList(), ['mouh', 'adam', 'zineb']);
    expect(ranked.first.minutes, 45);
  });
}
