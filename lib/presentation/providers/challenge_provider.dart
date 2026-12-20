import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/database_provider.dart';
import '../../data/repositories/challenge_hub.dart';
import '../../data/repositories/study_progress_repository.dart';
import 'session_provider.dart';

/// منطق التحدي (هوية الجهاز، الإنشاء، اللوحة) — كيتعوّض فالتستات.
final challengeHubProvider = Provider<ChallengeHub>((ref) {
  return ChallengeHub(
    loadDisplayName: () async {
      final profile = ref.read(sessionProvider).profile;
      return profile?.displayName ?? 'متعلم';
    },
    loadWeekMinutes: () async {
      final profile = ref.read(sessionProvider).profile;
      if (profile == null) {
        return 0;
      }
      try {
        final repository = StudyProgressRepository(ref.read(databaseProvider));
        return repository.minutesInWeek(profile.userId, DateTime.now());
      } catch (_) {
        return 0;
      }
    },
  );
});
