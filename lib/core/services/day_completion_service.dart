import 'package:flutter/foundation.dart';

import '../../data/repositories/content_repository.dart';
import '../../data/repositories/user_session_repository.dart';
import '../../domain/models/progress_models.dart';

/// نتيجة تسجيل نهاية جلسة اليوم.
class DayCompletionOutcome {
  const DayCompletionOutcome({
    required this.dayNumber,
    required this.lessonId,
    required this.lessonRecorded,
    this.nextActiveDay,
    this.errorMessage,
  });

  /// اليوم اللي تسجل.
  final int dayNumber;

  /// الدرس اللي كان مفتوح فالجلسة (ولا null إلا ما كانش محدد).
  final String? lessonId;

  /// واش تسجل الدرس كمكمّل (هادي اللي كتمنع تكرار نفس الدرس).
  final bool lessonRecorded;

  /// اليوم اللي غادي يلقاه المتعلم من بعد (ولا null إلا ما تسجلش اليوم).
  final int? nextActiveDay;

  /// رسالة خطأ واضحة إلا فشل شي حاجة (ما كنخفيوهاش).
  final String? errorMessage;

  bool get hasError => errorMessage != null;
}

/// تسجيل نهاية جلسة اليوم فبلاصة وحدة:
///
/// 1. تقدم الخطة (السلسلة، اليوم النشط، الدقائق)،
/// 2. الدرس كمكمّل فسجل الدروس، باش لوحة الخطة تعرض درس جديد غدا.
///
/// قبل هاد الخدمة كان غير `completeDayActivity`، والدرّس ما كانش كيتسجل
/// كمكمّل، فاليوم كان كيتحسب من رقم النهار بوحدو وكانت الخطة كتعاود
/// نفس الدروس (المبتدئ كان كيشوف 11 درس مختلف ف 60 يوم).
class DayCompletionService {
  DayCompletionService({
    UserSessionRepository? session,
    ContentRepository? content,
  })  : _session = session ?? UserSessionRepository(),
        _content = content ?? ContentRepository();

  final UserSessionRepository _session;
  final ContentRepository _content;

  Future<DayCompletionOutcome> completeDay({
    required String userId,
    required int dayNumber,
    required String? lessonId,
    int minutes = 15,
  }) async {
    UserLearningState? updated;
    String? error;

    try {
      updated = await _session.completeDayActivity(
        dayNumber: dayNumber,
        minutesLearned: minutes,
      );
    } catch (e) {
      // ما كنبلعوش الخطأ: كيرجع للشاشة باش توري للمتعلم بلي اليوم ما تسجلش.
      debugPrint('⚠️ [DayCompletion] تعذّر تسجيل اليوم: $e');
      error = 'تعذّر تسجيل تقدم اليوم فالتطبيق.';
    }

    var lessonRecorded = false;
    final id = lessonId?.trim() ?? '';
    if (id.isNotEmpty) {
      try {
        await _content.markLessonCompleted(userId, id);
        lessonRecorded = true;
      } catch (e) {
        debugPrint('⚠️ [DayCompletion] تعذّر تسجيل الدرس $id كمكمّل: $e');
        error ??= 'تعذّر تسجيل درس اليوم كمكمّل.';
      }
    }

    return DayCompletionOutcome(
      dayNumber: dayNumber,
      lessonId: id.isEmpty ? null : id,
      lessonRecorded: lessonRecorded,
      nextActiveDay: updated?.currentActiveDay,
      errorMessage: error,
    );
  }
}
