import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/study_reminder_service.dart';
import '../providers/database_provider.dart';
import '../repositories/study_progress_repository.dart';

/// مستودع وقت الدراسة والإنجازات، فوق قاعدة البيانات المحلية.
final studyProgressRepositoryProvider = Provider<StudyProgressRepository>((ref) {
  return StudyProgressRepository(ref.watch(databaseProvider));
});

/// خدمة التذكير اليومي (إشعارات محلية، بلا سيرفر).
final studyReminderServiceProvider = Provider<StudyReminderService>((ref) {
  return StudyReminderService(db: ref.watch(databaseProvider));
});
