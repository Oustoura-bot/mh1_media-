import 'dart:convert';

/// الاستجابة المهيكلة لمحرك المساعد اللغوي (المحلي أو السحابي عبر الإنترنت)
class AiTutorResponse {
  final String replyEn;
  final String replyAr;
  final String originalSentence;
  final String? correctedSentence;
  final String? explanationAr;
  final String mistakeType;
  final String level;
  final List<String> suggestions;
  final String encouragementAr;
  final String? bestPhraseEn;
  final String? bestPhraseAr;
  final bool isFromOnlineAi;
  final String? fallbackNoticeAr;

  const AiTutorResponse({
    required this.replyEn,
    required this.replyAr,
    required this.originalSentence,
    this.correctedSentence,
    this.explanationAr,
    this.mistakeType = 'none',
    required this.level,
    this.suggestions = const [],
    this.encouragementAr = '',
    this.bestPhraseEn,
    this.bestPhraseAr,
    this.isFromOnlineAi = false,
    this.fallbackNoticeAr,
  });

  AiTutorResponse copyWith({
    String? replyEn,
    String? replyAr,
    String? originalSentence,
    String? correctedSentence,
    String? explanationAr,
    String? mistakeType,
    String? level,
    List<String>? suggestions,
    String? encouragementAr,
    String? bestPhraseEn,
    String? bestPhraseAr,
    bool? isFromOnlineAi,
    String? fallbackNoticeAr,
  }) {
    return AiTutorResponse(
      replyEn: replyEn ?? this.replyEn,
      replyAr: replyAr ?? this.replyAr,
      originalSentence: originalSentence ?? this.originalSentence,
      correctedSentence: correctedSentence ?? this.correctedSentence,
      explanationAr: explanationAr ?? this.explanationAr,
      mistakeType: mistakeType ?? this.mistakeType,
      level: level ?? this.level,
      suggestions: suggestions ?? this.suggestions,
      encouragementAr: encouragementAr ?? this.encouragementAr,
      bestPhraseEn: bestPhraseEn ?? this.bestPhraseEn,
      bestPhraseAr: bestPhraseAr ?? this.bestPhraseAr,
      isFromOnlineAi: isFromOnlineAi ?? this.isFromOnlineAi,
      fallbackNoticeAr: fallbackNoticeAr ?? this.fallbackNoticeAr,
    );
  }

  /// تحليل آمن لاستجابة JSON من الوكيل السحابي مع حماية ضد الصيغ التالفة
  static AiTutorResponse? tryParseJson(
    String rawBody, {
    required String originalSentence,
    required String defaultLevel,
  }) {
    if (rawBody.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is! Map<String, dynamic>) return null;

      final replyEn = (decoded['replyEn'] ??
              decoded['responseEn'] ??
              decoded['correctedSentence'] ??
              '')
          .toString()
          .trim();
      final correctedRaw = decoded['correctedSentence']?.toString().trim();
      final correctedSentence =
          (correctedRaw != null && correctedRaw.isNotEmpty) ? correctedRaw : null;

      if (replyEn.isEmpty && correctedSentence == null) {
        return null;
      }

      final replyAr = (decoded['replyAr'] ??
              decoded['explanationAr'] ??
              'رد من المساعد الذكي عبر الإنترنت.')
          .toString()
          .trim();

      final explanationRaw = decoded['explanationAr']?.toString().trim();
      final explanationAr = (explanationRaw != null && explanationRaw.isNotEmpty)
          ? explanationRaw
          : null;

      final mistakeType =
          (decoded['mistakeType'] ?? (correctedSentence != null ? 'grammar' : 'none'))
              .toString()
              .trim();

      final level = (decoded['level'] ?? defaultLevel).toString().trim();

      final rawSuggestions = decoded['suggestions'];
      final List<String> suggestions = [];
      if (rawSuggestions is List) {
        for (final item in rawSuggestions) {
          final str = item.toString().trim();
          if (str.isNotEmpty) suggestions.add(str);
        }
      }

      final encouragementAr = (decoded['encouragementAr'] ??
              'أحسنت! استمر في الممارسة اليومية.')
          .toString()
          .trim();

      final bestPhraseEn = decoded['bestPhraseEn']?.toString().trim();
      final bestPhraseAr = decoded['bestPhraseAr']?.toString().trim();

      return AiTutorResponse(
        replyEn: replyEn.isNotEmpty ? replyEn : (correctedSentence ?? originalSentence),
        replyAr: replyAr,
        originalSentence:
            (decoded['originalSentence']?.toString().trim().isNotEmpty ?? false)
                ? decoded['originalSentence'].toString().trim()
                : originalSentence,
        correctedSentence: correctedSentence,
        explanationAr: explanationAr,
        mistakeType: mistakeType.isEmpty ? 'none' : mistakeType,
        level: level.isEmpty ? defaultLevel : level,
        suggestions: suggestions,
        encouragementAr: encouragementAr,
        bestPhraseEn: (bestPhraseEn?.isNotEmpty ?? false) ? bestPhraseEn : null,
        bestPhraseAr: (bestPhraseAr?.isNotEmpty ?? false) ? bestPhraseAr : null,
        isFromOnlineAi: true,
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'replyEn': replyEn,
      'replyAr': replyAr,
      'originalSentence': originalSentence,
      'correctedSentence': correctedSentence,
      'explanationAr': explanationAr,
      'mistakeType': mistakeType,
      'level': level,
      'suggestions': suggestions,
      'encouragementAr': encouragementAr,
      'bestPhraseEn': bestPhraseEn,
      'bestPhraseAr': bestPhraseAr,
      'isFromOnlineAi': isFromOnlineAi,
      'fallbackNoticeAr': fallbackNoticeAr,
    };
  }
}

/// نموذج رسالة محادثة قابلة للحفظ والاسترجاع محلياً
class PersistedTutorMessage {
  final String id;
  final String sender; // 'user' | 'tutor'
  final String textEn;
  final String? textAr;
  final String? originalSentence;
  final String? correctedSentence;
  final String? explanationAr;
  final String mistakeType;
  final String level;
  final List<String> suggestions;
  final String? encouragementAr;
  final String? bestPhraseEn;
  final String? bestPhraseAr;
  final bool isFromOnlineAi;
  final String? fallbackNoticeAr;
  final DateTime timestamp;

  const PersistedTutorMessage({
    required this.id,
    required this.sender,
    required this.textEn,
    this.textAr,
    this.originalSentence,
    this.correctedSentence,
    this.explanationAr,
    this.mistakeType = 'none',
    this.level = 'A1',
    this.suggestions = const [],
    this.encouragementAr,
    this.bestPhraseEn,
    this.bestPhraseAr,
    this.isFromOnlineAi = false,
    this.fallbackNoticeAr,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'textEn': textEn,
      'textAr': textAr,
      'originalSentence': originalSentence,
      'correctedSentence': correctedSentence,
      'explanationAr': explanationAr,
      'mistakeType': mistakeType,
      'level': level,
      'suggestions': suggestions,
      'encouragementAr': encouragementAr,
      'bestPhraseEn': bestPhraseEn,
      'bestPhraseAr': bestPhraseAr,
      'isFromOnlineAi': isFromOnlineAi,
      'fallbackNoticeAr': fallbackNoticeAr,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PersistedTutorMessage.fromMap(Map<String, dynamic> map) {
    final rawSuggestions = map['suggestions'];
    final List<String> suggestionsList = [];
    if (rawSuggestions is List) {
      for (final item in rawSuggestions) {
        final text = item.toString().trim();
        if (text.isNotEmpty) suggestionsList.add(text);
      }
    }
    return PersistedTutorMessage(
      id: map['id']?.toString() ?? 'msg_${DateTime.now().millisecondsSinceEpoch}',
      sender: map['sender']?.toString() ?? 'tutor',
      textEn: map['textEn']?.toString() ?? '',
      textAr: map['textAr']?.toString(),
      originalSentence: map['originalSentence']?.toString(),
      correctedSentence: map['correctedSentence']?.toString(),
      explanationAr: map['explanationAr']?.toString(),
      mistakeType: map['mistakeType']?.toString() ?? 'none',
      level: map['level']?.toString() ?? 'A1',
      suggestions: suggestionsList,
      encouragementAr: map['encouragementAr']?.toString(),
      bestPhraseEn: map['bestPhraseEn']?.toString(),
      bestPhraseAr: map['bestPhraseAr']?.toString(),
      isFromOnlineAi: map['isFromOnlineAi'] == true,
      fallbackNoticeAr: map['fallbackNoticeAr']?.toString(),
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
