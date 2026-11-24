import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/enums/placement_status.dart';
import '../../core/services/sync_service.dart';
import '../../domain/models/assessment_models.dart';
import '../../domain/models/progress_models.dart';
import '../../domain/models/user_models.dart';

/// مستودع إدارة جلسة المستخدم، واستمرارية اختبار تحديد المستوى،
/// وحالة التقدم اليومي والإعدادات دون اتصال بالإنترنت.
class UserSessionRepository {
  static const String _keyPlacementStatus = 'ej60_placement_status';
  static const String _keyActiveUserId = 'ej60_active_user_id';
  static const String _keyInProgressQuiz = 'ej60_in_progress_quiz_state';
  static const String _keyLastPlacementDate = 'ej60_last_placement_completed_date';
  static const String _keyUserProfilePrefix = 'ej60_user_profile_';
  static const String _keyLearningStatePrefix = 'ej60_learning_state_';
  static const String _keySavedProfilesList = 'ej60_local_profiles_list';
  static const String _keyUserSettingsPrefix = 'ej60_user_settings_';
  static const String _keyPlacementAttempts = 'ej60_placement_attempts';

  static final UserSessionRepository _instance = UserSessionRepository._internal();
  factory UserSessionRepository() => _instance;
  UserSessionRepository._internal();

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ==================== 1. إدارة حالة اختبار تحديد المستوى ====================

  Future<PlacementStatus> getPlacementStatus() async {
    final prefs = await _getPrefs();
    final statusStr = prefs.getString(_keyPlacementStatus);
    if (statusStr == null || statusStr.isEmpty) {
      return PlacementStatus.notStarted;
    }
    return PlacementStatus.fromString(statusStr);
  }

  Future<void> setPlacementStatus(PlacementStatus status) async {
    final prefs = await _getPrefs();
    await prefs.setString(_keyPlacementStatus, status.code);
  }

  // ==================== 2. حفظ واستئناف الاختبار قيد التقدم ====================

  Future<void> saveInProgressQuiz({
    required int questionIndex,
    required Map<String, int> answers,
    required String currentLevelCode,
    required String lastQuestionId,
    required List<String> answeredQuestionIds,
  }) async {
    final prefs = await _getPrefs();
    final payload = {
      'questionIndex': questionIndex,
      'answers': answers,
      'currentLevelCode': currentLevelCode,
      'lastQuestionId': lastQuestionId,
      'answeredQuestionIds': answeredQuestionIds,
      'savedAt': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_keyInProgressQuiz, jsonEncode(payload));
    await setPlacementStatus(PlacementStatus.inProgress);
  }

  Future<Map<String, dynamic>?> getInProgressQuiz() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_keyInProgressQuiz);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearInProgressQuiz() async {
    final prefs = await _getPrefs();
    await prefs.remove(_keyInProgressQuiz);
  }

  // ==================== 3. فحص وتطبيق إعادة الاختبار كل 30 يوماً ====================

  Future<Map<String, dynamic>> checkRetakeEligibility() async {
    final prefs = await _getPrefs();
    final dateStr = prefs.getString(_keyLastPlacementDate);
    if (dateStr == null) {
      return {'canRetake': true, 'daysRemaining': 0, 'lastDate': null};
    }

    final lastDate = DateTime.tryParse(dateStr);
    if (lastDate == null) {
      return {'canRetake': true, 'daysRemaining': 0, 'lastDate': null};
    }

    final diffDays = DateTime.now().difference(lastDate).inDays;
    const cooldownDays = 30;
    final daysRemaining = (cooldownDays - diffDays).clamp(0, cooldownDays);

    return {
      'canRetake': diffDays >= cooldownDays,
      'daysRemaining': daysRemaining,
      'lastDate': lastDate,
    };
  }

  Future<void> resetForRetake({bool bypassCooldown = false}) async {
    final eligibility = await checkRetakeEligibility();
    if (!bypassCooldown && eligibility['canRetake'] != true) {
      throw Exception(
        'لا يمكن إعادة الاختبار إلا بعد مرور 30 يوماً (متبقي ${eligibility['daysRemaining']} يوماً).',
      );
    }

    await clearInProgressQuiz();
    await setPlacementStatus(PlacementStatus.inProgress);
  }

  /// تسجيل اكتمال اختبار تحديد المستوى وحفظ النتائج
  Future<void> recordPlacementCompletion({
    required CefrLevel finalLevel,
    required List<SkillScore> skillScores,
    required double scorePercentage,
    String? customAttemptId,
  }) async {
    final prefs = await _getPrefs();
    final now = DateTime.now();
    final attemptId = customAttemptId ?? 'att_${const Uuid().v4().substring(0, 8)}';

    await prefs.setString(_keyLastPlacementDate, now.toIso8601String());
    await setPlacementStatus(PlacementStatus.completed);
    await clearInProgressQuiz();

    final currentProfile = await getUserProfile();
    final updatedProfile = currentProfile.copyWith(
      currentCefr: finalLevel,
      lastActiveAt: now,
    );
    await saveUserProfile(updatedProfile);

    // مزامنة حالة LocalUserProfile إن وجدت
    final activeId = await getActiveUserId();
    final localRaw = prefs.getString('ej60_local_profile_$activeId');
    if (localRaw != null && localRaw.isNotEmpty) {
      try {
        final localMap = jsonDecode(localRaw) as Map<String, dynamic>;
        localMap['placementCompleted'] = 1;
        localMap['currentCefrLevel'] = finalLevel.code;
        localMap['lastActiveAt'] = now.toIso8601String();
        await prefs.setString('ej60_local_profile_$activeId', jsonEncode(localMap));
      } catch (_) {}
    }

    final attemptsRaw = prefs.getStringList(_keyPlacementAttempts) ?? [];
    final attemptMap = {
      'id': attemptId,
      'date': now.toIso8601String(),
      'level': finalLevel.code,
      'percentage': scorePercentage,
      'skillScores': skillScores.map((s) => s.toMap()).toList(),
    };
    attemptsRaw.add(jsonEncode(attemptMap));
    await prefs.setStringList(_keyPlacementAttempts, attemptsRaw);

    await SyncService().enqueueMutation(
      SyncRecord(
        id: 'placement_$activeId',
        userId: activeId,
        entityType: 'placement',
        payload: {
          'level': finalLevel.code,
          'percentage': scorePercentage,
        },
        version: attemptsRaw.length,
        updatedAt: now,
      ),
    );
  }

  /// جلب آخر محاولة لاختبار تحديد المستوى
  Future<Map<String, dynamic>?> getLastPlacementAttempt() async {
    final prefs = await _getPrefs();
    final attemptsRaw = prefs.getStringList(_keyPlacementAttempts) ?? [];
    if (attemptsRaw.isEmpty) return null;
    try {
      return jsonDecode(attemptsRaw.last) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // ==================== 4. إدارة الملف الشخصي وحالة التعلم ====================

  Future<String> getActiveUserId() async {
    final prefs = await _getPrefs();
    return prefs.getString(_keyActiveUserId) ??
        prefs.getString('ej60_session_active_user_id') ??
        'user_guest_01';
  }

  Future<void> setActiveUserId(String userId) async {
    final prefs = await _getPrefs();
    await prefs.setString(_keyActiveUserId, userId);
  }

  Future<UserProfile> getUserProfile() async {
    final prefs = await _getPrefs();
    final userId = await getActiveUserId();
    final raw = prefs.getString('$_keyUserProfilePrefix$userId');
    if (raw != null && raw.isNotEmpty) {
      try {
        return UserProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {}
    }

    final now = DateTime.now();
    return UserProfile(
      id: userId,
      displayName: userId.contains('guest') || userId.startsWith('gst_') ? 'ضيف المتعلم' : 'المتعلم',
      currentCefr: CefrLevel.preA1,
      targetCefr: CefrLevel.b1,
      dailyMinutes: 15,
      totalDays: 60,
      createdAt: now,
      lastActiveAt: now,
      streakDays: 0,
      xpPoints: 0,
      isOfflineOnlyAccepted: true,
    );
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await _getPrefs();
    await prefs.setString('$_keyUserProfilePrefix${profile.id}', jsonEncode(profile.toMap()));
  }

  Future<UserLearningState> getUserLearningState() async {
    final prefs = await _getPrefs();
    final userId = await getActiveUserId();
    final raw = prefs.getString('$_keyLearningStatePrefix$userId');
    if (raw != null && raw.isNotEmpty) {
      try {
        final state = UserLearningState.fromMap(jsonDecode(raw) as Map<String, dynamic>);
        // التحقق مما إذا كان todayActivitiesCompleted يخص يوماً تقويمياً سابقاً
        if (state.lastActivityDate != null && state.todayActivitiesCompleted) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final last = DateTime(
            state.lastActivityDate!.year,
            state.lastActivityDate!.month,
            state.lastActivityDate!.day,
          );
          if (today.difference(last).inDays > 0) {
            return state.copyWith(todayActivitiesCompleted: false);
          }
        }
        return state;
      } catch (_) {}
    }

    final profile = await getUserProfile();
    return UserLearningState(
      userId: userId,
      currentActiveDay: 1,
      totalPlanDays: profile.totalDays,
      planStartDate: profile.createdAt,
      completedDaysCount: 0,
      completedDayNumbers: const [],
      streakDays: profile.streakDays,
      totalMinutesSpent: 0,
      wordsMasteredCount: 0,
      wordsInReviewCount: 0,
      todayActivitiesCompleted: false,
    );
  }

  Future<void> saveUserLearningState(UserLearningState state) async {
    final prefs = await _getPrefs();
    await prefs.setString('$_keyLearningStatePrefix${state.userId}', jsonEncode(state.toMap()));
  }

  /// إكمال نشاط اليوم وتقديم اليوم التالي بدقة:
  /// - لا يضاعف السلسلة (Streak) عند الدراسة أكثر من مرة في نفس اليوم التقويمي
  /// - لا يحتسب نفس رقم اليوم مرتين في completedDaysCount
  Future<UserLearningState> completeDayActivity({
    required int dayNumber,
    int minutesLearned = 15,
    DateTime? atDate,
  }) async {
    final currentState = await getUserLearningState();
    final now = atDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int newStreak = currentState.streakDays;
    if (currentState.lastActivityDate != null) {
      final last = DateTime(
        currentState.lastActivityDate!.year,
        currentState.lastActivityDate!.month,
        currentState.lastActivityDate!.day,
      );
      final daysDiff = today.difference(last).inDays;
      if (daysDiff == 0) {
        // نفس اليوم التقويمي: نحافظ على قيمة السلسلة الحالية بدون زيادة مزدوجة
        newStreak = currentState.streakDays > 0 ? currentState.streakDays : 1;
      } else if (daysDiff == 1) {
        newStreak = currentState.streakDays + 1;
      } else {
        newStreak = 1;
      }
    } else {
      newStreak = 1;
    }

    final updatedDays = List<int>.from(currentState.completedDayNumbers);
    final isNewDayCompleted = !updatedDays.contains(dayNumber);
    if (isNewDayCompleted) {
      updatedDays.add(dayNumber);
    }

    int nextActiveDay = currentState.currentActiveDay;
    if (isNewDayCompleted &&
        dayNumber >= currentState.currentActiveDay &&
        nextActiveDay < currentState.totalPlanDays) {
      nextActiveDay += 1;
    }

    final updated = currentState.copyWith(
      currentActiveDay: nextActiveDay,
      completedDaysCount: isNewDayCompleted
          ? currentState.completedDaysCount + 1
          : currentState.completedDaysCount,
      completedDayNumbers: updatedDays,
      streakDays: newStreak,
      totalMinutesSpent: currentState.totalMinutesSpent + minutesLearned,
      todayActivitiesCompleted: true,
      lastActivityDate: now,
    );

    await saveUserLearningState(updated);

    final profile = await getUserProfile();
    await saveUserProfile(
      profile.copyWith(
        streakDays: newStreak,
        xpPoints: profile.xpPoints + (minutesLearned * 10),
        lastActiveAt: now,
      ),
    );

    // تحديث سلسلة الأيام ونقاط الخبرة في LocalUserProfile أيضاً
    final prefs = await _getPrefs();
    final localRaw = prefs.getString('ej60_local_profile_${updated.userId}');
    if (localRaw != null && localRaw.isNotEmpty) {
      try {
        final localMap = jsonDecode(localRaw) as Map<String, dynamic>;
        localMap['streakDays'] = newStreak;
        localMap['xpPoints'] = ((localMap['xpPoints'] as int?) ?? 0) + (minutesLearned * 10);
        localMap['lastActiveAt'] = now.toIso8601String();
        await prefs.setString('ej60_local_profile_${updated.userId}', jsonEncode(localMap));
      } catch (_) {}
    }

    await SyncService().enqueueMutation(
      SyncRecord(
        id: 'progress_${updated.userId}',
        userId: updated.userId,
        entityType: 'progress',
        payload: {
          'currentActiveDay': updated.currentActiveDay,
          'completedDaysCount': updated.completedDaysCount,
          'totalMinutesSpent': updated.totalMinutesSpent,
          'streakDays': updated.streakDays,
        },
        version: updated.completedDaysCount + 1,
        updatedAt: now,
      ),
    );

    return updated;
  }

  // ==================== 5. الإعدادات وتفضيلات الصوت والخطة ====================

  Future<Map<String, dynamic>> getUserSettings() async {
    final prefs = await _getPrefs();
    final userId = await getActiveUserId();
    final raw = prefs.getString('$_keyUserSettingsPrefix$userId');
    if (raw != null && raw.isNotEmpty) {
      try {
        return jsonDecode(raw) as Map<String, dynamic>;
      } catch (_) {}
    }
    return {
      'durationDays': 60,
      'dailyMinutes': 15,
      'hobbyKey': 'travel',
      'autoPlayAudio': true,
      'speechRate': 1.0,
      'darkMode': true,
    };
  }

  Future<void> saveUserSettings({
    int? durationDays,
    int? dailyMinutes,
    String? hobbyKey,
    bool? autoPlayAudio,
    double? speechRate,
    bool? darkMode,
  }) async {
    final prefs = await _getPrefs();
    final userId = await getActiveUserId();
    final current = await getUserSettings();

    final merged = {
      'durationDays': durationDays ?? current['durationDays'] ?? 60,
      'dailyMinutes': dailyMinutes ?? current['dailyMinutes'] ?? 15,
      'hobbyKey': hobbyKey ?? current['hobbyKey'] ?? 'travel',
      'autoPlayAudio': autoPlayAudio ?? current['autoPlayAudio'] ?? true,
      'speechRate': speechRate ?? current['speechRate'] ?? 1.0,
      'darkMode': darkMode ?? current['darkMode'] ?? true,
    };

    await prefs.setString('$_keyUserSettingsPrefix$userId', jsonEncode(merged));

    if (durationDays != null || dailyMinutes != null) {
      final learningState = await getUserLearningState();
      await saveUserLearningState(
        learningState.copyWith(totalPlanDays: durationDays ?? learningState.totalPlanDays),
      );
      final profile = await getUserProfile();
      await saveUserProfile(
        profile.copyWith(
          totalDays: durationDays ?? profile.totalDays,
          dailyMinutes: dailyMinutes ?? profile.dailyMinutes,
        ),
      );
    }
  }

  // ==================== 6. وضع الحسابات المحلية ومسح البيانات ====================

  Future<void> switchProfile({
    required String userId,
    required String displayName,
    required int totalDays,
    required int dailyMinutes,
  }) async {
    final prefs = await _getPrefs();
    final profiles = prefs.getStringList(_keySavedProfilesList) ?? [];
    if (!profiles.contains(userId)) {
      profiles.add(userId);
      await prefs.setStringList(_keySavedProfilesList, profiles);
    }

    await setActiveUserId(userId);

    final existing = prefs.getString('$_keyUserProfilePrefix$userId');
    if (existing == null) {
      final now = DateTime.now();
      final newProfile = UserProfile(
        id: userId,
        displayName: displayName,
        currentCefr: CefrLevel.preA1,
        targetCefr: CefrLevel.b1,
        dailyMinutes: dailyMinutes,
        totalDays: totalDays,
        createdAt: now,
        lastActiveAt: now,
      );
      await saveUserProfile(newProfile);
    }
  }

  Future<void> clearAllUserData() async {
    final prefs = await _getPrefs();
    await prefs.clear();
  }
}
