import '../../core/enums/cefr_level.dart';
import '../../core/enums/learning_goal_type.dart';
import '../../core/enums/skill_type.dart';
import '../../core/enums/exercise_type.dart';

/// الهواية والاهتمام
class Hobby {
  final String id;
  final String key; // travel, football, technology, custom
  final String nameAr;
  final String nameEn;
  final String icon;
  final bool isDefault;
  final bool isCustom;

  const Hobby({
    required this.id,
    required this.key,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
    this.isDefault = true,
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'key': key,
      'name_ar': nameAr,
      'name_en': nameEn,
      'icon': icon,
      'is_default': isDefault ? 1 : 0,
      'is_custom': isCustom ? 1 : 0,
    };
  }

  factory Hobby.fromMap(Map<String, dynamic> map) {
    return Hobby(
      id: map['id'] as String,
      key: map['key'] as String,
      nameAr: map['name_ar'] as String,
      nameEn: map['name_en'] as String,
      icon: map['icon'] as String? ?? 'compass',
      isDefault: (map['is_default'] as int? ?? 1) == 1,
      isCustom: (map['is_custom'] as int? ?? 0) == 1,
    );
  }
}

/// ملف الصوت المحلي
class AudioAsset {
  final String id;
  final String localFilePath;
  final int fileSizeBytes;
  final int durationMs;
  final bool isBundled;
  final String licenseType;

  const AudioAsset({
    required this.id,
    required this.localFilePath,
    required this.fileSizeBytes,
    required this.durationMs,
    this.isBundled = true,
    this.licenseType = 'Original / CC0 Audio',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'local_file_path': localFilePath,
      'file_size_bytes': fileSizeBytes,
      'duration_ms': durationMs,
      'is_bundled': isBundled ? 1 : 0,
      'license_type': licenseType,
    };
  }

  factory AudioAsset.fromMap(Map<String, dynamic> map) {
    return AudioAsset(
      id: map['id'] as String,
      localFilePath: map['local_file_path'] as String,
      fileSizeBytes: (map['file_size_bytes'] as int?) ?? 0,
      durationMs: (map['duration_ms'] as int?) ?? 0,
      isBundled: (map['is_bundled'] as int? ?? 1) == 1,
      licenseType: map['license_type'] as String? ?? 'Original / CC0 Audio',
    );
  }
}

/// الدرس التعليمي
class Lesson {
  final String id;
  final String hobbyId;
  final int unitNumber;
  final int lessonNumber;
  final String titleAr;
  final String titleEn;
  final CefrLevel cefrLevel;
  final SkillType targetSkill;
  final int estimatedMinutes;
  final String? audioAssetId;
  final bool isLocked;

  const Lesson({
    required this.id,
    required this.hobbyId,
    required this.unitNumber,
    required this.lessonNumber,
    required this.titleAr,
    required this.titleEn,
    required this.cefrLevel,
    required this.targetSkill,
    this.estimatedMinutes = 15,
    this.audioAssetId,
    this.isLocked = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hobby_id': hobbyId,
      'unit_number': unitNumber,
      'lesson_number': lessonNumber,
      'title_ar': titleAr,
      'title_en': titleEn,
      'cefr_level': cefrLevel.code,
      'target_skill': targetSkill.code,
      'estimated_minutes': estimatedMinutes,
      'audio_asset_id': audioAssetId,
      'is_locked': isLocked ? 1 : 0,
    };
  }

  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      id: map['id'] as String,
      hobbyId: map['hobby_id'] as String,
      unitNumber: (map['unit_number'] as int?) ?? 1,
      lessonNumber: (map['lesson_number'] as int?) ?? 1,
      titleAr: map['title_ar'] as String,
      titleEn: map['title_en'] as String,
      cefrLevel: CefrLevel.fromString(map['cefr_level'] as String? ?? 'a1'),
      targetSkill: SkillType.fromString(map['target_skill'] as String? ?? 'vocabulary'),
      estimatedMinutes: (map['estimated_minutes'] as int?) ?? 15,
      audioAssetId: map['audio_asset_id'] as String?,
      isLocked: (map['is_locked'] as int? ?? 0) == 1,
    );
  }
}

/// مفردة تعليمية (حد أقصى 8 في الدرس الواحد)
class VocabularyItem {
  final String id;
  final String lessonId;
  final String wordEn;
  final String phonetic;
  final String meaningAr;
  final String partOfSpeech; // noun, verb, adj, etc.
  final String exampleSentenceEn;
  final String exampleSentenceAr;
  final String? audioAssetId;
  final String? collocationEn;
  final String? collocationAr;

  const VocabularyItem({
    required this.id,
    required this.lessonId,
    required this.wordEn,
    required this.phonetic,
    required this.meaningAr,
    required this.partOfSpeech,
    required this.exampleSentenceEn,
    required this.exampleSentenceAr,
    this.audioAssetId,
    this.collocationEn,
    this.collocationAr,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'word_en': wordEn,
      'phonetic': phonetic,
      'meaning_ar': meaningAr,
      'part_of_speech': partOfSpeech,
      'example_sentence_en': exampleSentenceEn,
      'example_sentence_ar': exampleSentenceAr,
      'audio_asset_id': audioAssetId,
      'collocation_en': collocationEn,
      'collocation_ar': collocationAr,
    };
  }

  factory VocabularyItem.fromMap(Map<String, dynamic> map) {
    return VocabularyItem(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      wordEn: map['word_en'] as String,
      phonetic: map['phonetic'] as String? ?? '',
      meaningAr: map['meaning_ar'] as String,
      partOfSpeech: map['part_of_speech'] as String? ?? 'noun',
      exampleSentenceEn: map['example_sentence_en'] as String,
      exampleSentenceAr: map['example_sentence_ar'] as String,
      audioAssetId: map['audio_asset_id'] as String?,
      collocationEn: map['collocation_en'] as String?,
      collocationAr: map['collocation_ar'] as String?,
    );
  }
}

/// عبارة عملية (5 عبارات في كل درس)
class PracticalPhrase {
  final String id;
  final String lessonId;
  final String phraseEn;
  final String phraseAr;
  final String? usageNoteAr;
  final String? audioAssetId;

  const PracticalPhrase({
    required this.id,
    required this.lessonId,
    required this.phraseEn,
    required this.phraseAr,
    this.usageNoteAr,
    this.audioAssetId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'phrase_en': phraseEn,
      'phrase_ar': phraseAr,
      'usage_note_ar': usageNoteAr,
      'audio_asset_id': audioAssetId,
    };
  }

  factory PracticalPhrase.fromMap(Map<String, dynamic> map) {
    return PracticalPhrase(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      phraseEn: map['phrase_en'] as String,
      phraseAr: map['phrase_ar'] as String,
      usageNoteAr: map['usage_note_ar'] as String?,
      audioAssetId: map['audio_asset_id'] as String?,
    );
  }
}

/// حوار الدرس (مكون من 6 أسطر)
class Dialogue {
  final String id;
  final String lessonId;
  final String titleAr;
  final String? audioAssetId;

  const Dialogue({
    required this.id,
    required this.lessonId,
    required this.titleAr,
    this.audioAssetId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'title_ar': titleAr,
      'audio_asset_id': audioAssetId,
    };
  }

  factory Dialogue.fromMap(Map<String, dynamic> map) {
    return Dialogue(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      titleAr: map['title_ar'] as String,
      audioAssetId: map['audio_asset_id'] as String?,
    );
  }
}

class DialogueLine {
  final String id;
  final String dialogueId;
  final String speakerName;
  final int lineOrder;
  final String textEn;
  final String textAr;
  final String? audioAssetId;

  const DialogueLine({
    required this.id,
    required this.dialogueId,
    required this.speakerName,
    required this.lineOrder,
    required this.textEn,
    required this.textAr,
    this.audioAssetId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dialogue_id': dialogueId,
      'speaker_name': speakerName,
      'line_order': lineOrder,
      'text_en': textEn,
      'text_ar': textAr,
      'audio_asset_id': audioAssetId,
    };
  }

  factory DialogueLine.fromMap(Map<String, dynamic> map) {
    return DialogueLine(
      id: map['id'] as String,
      dialogueId: map['dialogue_id'] as String,
      speakerName: map['speaker_name'] as String,
      lineOrder: (map['line_order'] as int?) ?? 1,
      textEn: map['text_en'] as String,
      textAr: map['text_ar'] as String,
      audioAssetId: map['audio_asset_id'] as String?,
    );
  }
}

/// تمرين الدرس
class LessonExercise {
  final String id;
  final String lessonId;
  final ExerciseType type;
  final String questionPromptAr;
  final String payloadJson; // الخيارات أو الجملة أو الكلمات للترتيب
  final String correctAnswerJson;
  final String explanationAr;
  final int orderIndex;

  const LessonExercise({
    required this.id,
    required this.lessonId,
    required this.type,
    required this.questionPromptAr,
    required this.payloadJson,
    required this.correctAnswerJson,
    required this.explanationAr,
    required this.orderIndex,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'lesson_id': lessonId,
      'type': type.code,
      'question_prompt_ar': questionPromptAr,
      'payload_json': payloadJson,
      'correct_answer_json': correctAnswerJson,
      'explanation_ar': explanationAr,
      'order_index': orderIndex,
    };
  }

  factory LessonExercise.fromMap(Map<String, dynamic> map) {
    return LessonExercise(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      type: ExerciseType.fromString(map['type'] as String? ?? 'mcq'),
      questionPromptAr: map['question_prompt_ar'] as String,
      payloadJson: map['payload_json'] as String,
      correctAnswerJson: map['correct_answer_json'] as String,
      explanationAr: map['explanation_ar'] as String? ?? '',
      orderIndex: (map['order_index'] as int?) ?? 1,
    );
  }
}
