/// جلسة المحادثة مع المعلم الذكي (Offline Pre-scripted أو Online اختياري)
class ConversationSession {
  final String id;
  final String userId;
  final String topicAr;
  final String scenarioKey; // airport, hotel, restaurant, job_interview, football, tech, etc.
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool isOfflineScenario; // بدون اتصال عبر شجرة محادثات مبرمجة مسبقاً
  final String? reportSummaryJson; // التقرير النهائي (ما أتقنه، 3 أخطاء، تمرين، القرار)

  const ConversationSession({
    required this.id,
    required this.userId,
    required this.topicAr,
    required this.scenarioKey,
    required this.startedAt,
    this.endedAt,
    this.isOfflineScenario = true,
    this.reportSummaryJson,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'topic_ar': topicAr,
      'scenario_key': scenarioKey,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'is_offline_scenario': isOfflineScenario ? 1 : 0,
      'report_summary_json': reportSummaryJson,
    };
  }

  factory ConversationSession.fromMap(Map<String, dynamic> map) {
    return ConversationSession(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      topicAr: map['topic_ar'] as String,
      scenarioKey: map['scenario_key'] as String? ?? 'general',
      startedAt: DateTime.tryParse(map['started_at'] as String? ?? '') ?? DateTime.now(),
      endedAt: map['ended_at'] != null ? DateTime.tryParse(map['ended_at'] as String) : null,
      isOfflineScenario: (map['is_offline_scenario'] as int? ?? 1) == 1,
      reportSummaryJson: map['report_summary_json'] as String?,
    );
  }
}

/// رسالة داخل المحادثة
class TutorMessage {
  final String id;
  final String sessionId;
  final String sender; // 'user' أو 'tutor'
  final String textEn;
  final String? textArOptional;
  final String? audioAssetPath;
  final DateTime createdAt;
  final String? feedbackCorrectionJson; // إعادة الصياغة الأفضل، نوع الخطأ، الشرح العربي

  const TutorMessage({
    required this.id,
    required this.sessionId,
    required this.sender,
    required this.textEn,
    this.textArOptional,
    this.audioAssetPath,
    required this.createdAt,
    this.feedbackCorrectionJson,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'sender': sender,
      'text_en': textEn,
      'text_ar_optional': textArOptional,
      'audio_asset_path': audioAssetPath,
      'created_at': createdAt.toIso8601String(),
      'feedback_correction_json': feedbackCorrectionJson,
    };
  }

  factory TutorMessage.fromMap(Map<String, dynamic> map) {
    return TutorMessage(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      sender: map['sender'] as String,
      textEn: map['text_en'] as String,
      textArOptional: map['text_ar_optional'] as String?,
      audioAssetPath: map['audio_asset_path'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      feedbackCorrectionJson: map['feedback_correction_json'] as String?,
    );
  }
}
