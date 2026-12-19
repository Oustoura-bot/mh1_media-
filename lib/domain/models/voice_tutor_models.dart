/// حالات المساعد الصوتي التعليمي
enum VoiceTutorStatus {
  idle,
  requestingPermission,
  permissionDenied,
  listening,
  processingSpeech,
  waitingForAi,
  speaking,
  paused,
  offlineFallback,
  error,
  completed,
}

/// دور واحد في جلسة المحادثة الصوتية
class VoiceTutorTurn {
  final String id;
  final String speaker; // 'user' أو 'tutor'
  final String transcript;
  final String? correctedSentence;
  final String? explanationAr;
  final String? replyAr;
  final String? audioPath;
  final DateTime timestamp;
  final double? pronunciationScore;

  const VoiceTutorTurn({
    required this.id,
    required this.speaker,
    required this.transcript,
    this.correctedSentence,
    this.explanationAr,
    this.replyAr,
    this.audioPath,
    required this.timestamp,
    this.pronunciationScore,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'speaker': speaker,
      'transcript': transcript,
      'correctedSentence': correctedSentence,
      'explanationAr': explanationAr,
      'replyAr': replyAr,
      'audioPath': audioPath,
      'timestamp': timestamp.toIso8601String(),
      'pronunciationScore': pronunciationScore,
    };
  }

  factory VoiceTutorTurn.fromMap(Map<String, dynamic> map) {
    return VoiceTutorTurn(
      id: map['id']?.toString() ?? '',
      speaker: map['speaker']?.toString() ?? 'user',
      transcript: map['transcript']?.toString() ?? '',
      correctedSentence: map['correctedSentence']?.toString(),
      explanationAr: map['explanationAr']?.toString(),
      replyAr: map['replyAr']?.toString(),
      audioPath: map['audioPath']?.toString(),
      timestamp:
          DateTime.tryParse(map['timestamp']?.toString() ?? '') ?? DateTime.now(),
      pronunciationScore: (map['pronunciationScore'] as num?)?.toDouble(),
    );
  }
}

/// نموذج جلسة المحادثة الصوتية المتكاملة
class VoiceTutorSession {
  final String id;
  final String scenarioId;
  final String cefrLevel;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<VoiceTutorTurn> turns;
  final int correctionsCount;
  final int newWordsCount;
  final double? pronunciationScore;
  final bool usedOnlineAi;

  /// مدة الجلسة بالثواني، محسوبة من وقت البدء إلى النهاية أو إلى الآن.
  /// يحافظ هذا getter على توافق واجهة العرض دون إضافة حقل تخزين متكرر.
  int get durationSeconds {
    final end = endedAt ?? DateTime.now();
    final seconds = end.difference(startedAt).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  const VoiceTutorSession({
    required this.id,
    required this.scenarioId,
    required this.cefrLevel,
    required this.startedAt,
    this.endedAt,
    required this.turns,
    required this.correctionsCount,
    required this.newWordsCount,
    this.pronunciationScore,
    this.usedOnlineAi = false,
  });

  VoiceTutorSession copyWith({
    String? id,
    String? scenarioId,
    String? cefrLevel,
    DateTime? startedAt,
    DateTime? endedAt,
    List<VoiceTutorTurn>? turns,
    int? correctionsCount,
    int? newWordsCount,
    double? pronunciationScore,
    bool? usedOnlineAi,
  }) {
    return VoiceTutorSession(
      id: id ?? this.id,
      scenarioId: scenarioId ?? this.scenarioId,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      turns: turns ?? this.turns,
      correctionsCount: correctionsCount ?? this.correctionsCount,
      newWordsCount: newWordsCount ?? this.newWordsCount,
      pronunciationScore: pronunciationScore ?? this.pronunciationScore,
      usedOnlineAi: usedOnlineAi ?? this.usedOnlineAi,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'scenarioId': scenarioId,
      'cefrLevel': cefrLevel,
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
      'turns': turns.map((t) => t.toMap()).toList(),
      'correctionsCount': correctionsCount,
      'newWordsCount': newWordsCount,
      'pronunciationScore': pronunciationScore,
      'usedOnlineAi': usedOnlineAi,
    };
  }

  factory VoiceTutorSession.fromMap(Map<String, dynamic> map) {
    final rawTurns = map['turns'];
    final List<VoiceTutorTurn> parsedTurns = [];
    if (rawTurns is List) {
      for (final item in rawTurns) {
        if (item is Map<String, dynamic>) {
          parsedTurns.add(VoiceTutorTurn.fromMap(item));
        } else if (item is Map) {
          parsedTurns.add(
            VoiceTutorTurn.fromMap(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
    return VoiceTutorSession(
      id: map['id']?.toString() ?? '',
      scenarioId: map['scenarioId']?.toString() ?? 'airport',
      cefrLevel: map['cefrLevel']?.toString() ?? 'A1',
      startedAt: DateTime.tryParse(map['startedAt']?.toString() ?? '') ??
          DateTime.now(),
      endedAt: map['endedAt'] != null
          ? DateTime.tryParse(map['endedAt'].toString())
          : null,
      turns: parsedTurns,
      correctionsCount: (map['correctionsCount'] as num?)?.toInt() ?? 0,
      newWordsCount: (map['newWordsCount'] as num?)?.toInt() ?? 0,
      pronunciationScore: (map['pronunciationScore'] as num?)?.toDouble(),
      usedOnlineAi: map['usedOnlineAi'] == true,
    );
  }
}

/// نتيجة تقييم النطق التقريبي الصادق
class PronunciationFeedback {
  final String id;
  final String targetSentence;
  final String spokenTranscript;
  final List<String> missingWords;
  final List<String> extraWords;
  final int matchedWordsCount;
  final int totalTargetWords;
  final String honestRatingAr;
  final String phonemeTipAr;
  final String disclaimerAr;
  final double approximateRatio;
  final String focusPhoneme;
  final DateTime createdAt;

  /// تقييم تقريبي بلا إنترنت: لم يتوفر محرك تعرف صوتي، فالتقييم مبني على مدة النطق
  /// وليس على مقارنة الكلمات. الواجهة كتعرضو بلون ولافتة مختلفين.
  final bool isOfflineApproximation;

  const PronunciationFeedback({
    required this.id,
    required this.targetSentence,
    required this.spokenTranscript,
    required this.missingWords,
    required this.extraWords,
    required this.matchedWordsCount,
    required this.totalTargetWords,
    required this.honestRatingAr,
    required this.phonemeTipAr,
    required this.disclaimerAr,
    required this.approximateRatio,
    this.focusPhoneme = '',
    this.isOfflineApproximation = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'targetSentence': targetSentence,
      'spokenTranscript': spokenTranscript,
      'missingWords': missingWords,
      'extraWords': extraWords,
      'matchedWordsCount': matchedWordsCount,
      'totalTargetWords': totalTargetWords,
      'honestRatingAr': honestRatingAr,
      'phonemeTipAr': phonemeTipAr,
      'disclaimerAr': disclaimerAr,
      'approximateRatio': approximateRatio,
      'focusPhoneme': focusPhoneme,
      'isOfflineApproximation': isOfflineApproximation,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PronunciationFeedback.fromMap(Map<String, dynamic> map) {
    return PronunciationFeedback(
      id: map['id']?.toString() ?? '',
      targetSentence: map['targetSentence']?.toString() ?? '',
      spokenTranscript: map['spokenTranscript']?.toString() ?? '',
      missingWords: (map['missingWords'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      extraWords:
          (map['extraWords'] as List?)?.map((e) => e.toString()).toList() ??
              const [],
      matchedWordsCount: (map['matchedWordsCount'] as num?)?.toInt() ?? 0,
      totalTargetWords: (map['totalTargetWords'] as num?)?.toInt() ?? 0,
      honestRatingAr: map['honestRatingAr']?.toString() ?? '',
      phonemeTipAr: map['phonemeTipAr']?.toString() ?? '',
      disclaimerAr: map['disclaimerAr']?.toString() ?? '',
      approximateRatio:
          (map['approximateRatio'] as num?)?.toDouble() ?? 0.0,
      focusPhoneme: map['focusPhoneme']?.toString() ?? '',
      isOfflineApproximation: map['isOfflineApproximation'] == true,
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

/// إعدادات الميكروفون والصوت المحفوظة محلياً
class MicrophoneSettings {
  final String localeId; // 'en_US' أو 'en_GB'
  final bool autoSendAfterSilence;
  final bool autoSpeakAiReplies;
  final bool voiceConsentAccepted;
  final double ttsRate; // 0.75, 1.0, 1.25
  final String? preferredVoiceName;

  const MicrophoneSettings({
    this.localeId = 'en_US',
    this.autoSendAfterSilence = true,
    this.autoSpeakAiReplies = true,
    this.voiceConsentAccepted = false,
    this.ttsRate = 1.0,
    this.preferredVoiceName,
  });

  MicrophoneSettings copyWith({
    String? localeId,
    bool? autoSendAfterSilence,
    bool? autoSpeakAiReplies,
    bool? voiceConsentAccepted,
    double? ttsRate,
    String? preferredVoiceName,
  }) {
    return MicrophoneSettings(
      localeId: localeId ?? this.localeId,
      autoSendAfterSilence:
          autoSendAfterSilence ?? this.autoSendAfterSilence,
      autoSpeakAiReplies: autoSpeakAiReplies ?? this.autoSpeakAiReplies,
      voiceConsentAccepted:
          voiceConsentAccepted ?? this.voiceConsentAccepted,
      ttsRate: ttsRate ?? this.ttsRate,
      preferredVoiceName: preferredVoiceName ?? this.preferredVoiceName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'v': 2,
      'localeId': localeId,
      'autoSendAfterSilence': autoSendAfterSilence,
      'autoSpeakAiReplies': autoSpeakAiReplies,
      'voiceConsentAccepted': voiceConsentAccepted,
      'ttsRate': ttsRate,
      'preferredVoiceName': preferredVoiceName,
    };
  }

  factory MicrophoneSettings.fromMap(Map<String, dynamic> map) {
    // ترحيل v1 -> v2: النسخة الأولى كانت تحفظ autoSendAfterSilence=false
    // تلقائياً عند الموافقة على الميكروفون دون اختيار المستخدم، مما كان
    // يمنع إرسال الكلام المكتشف تلقائياً. من v2 الافتراضي الإرسال التلقائي
    // ويبقى التعطيل ممكناً من شاشة الإعدادات.
    final version = (map['v'] as num?)?.toInt() ?? 1;
    return MicrophoneSettings(
      localeId: map['localeId']?.toString() ?? 'en_US',
      autoSendAfterSilence:
          version < 2 ? true : map['autoSendAfterSilence'] != false,
      autoSpeakAiReplies: map['autoSpeakAiReplies'] != false,
      voiceConsentAccepted: map['voiceConsentAccepted'] == true,
      ttsRate: (map['ttsRate'] as num?)?.toDouble() ?? 1.0,
      preferredVoiceName: map['preferredVoiceName']?.toString(),
    );
  }
}
