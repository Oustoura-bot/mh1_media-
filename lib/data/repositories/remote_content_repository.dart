import 'dart:async';
import '../../core/services/privacy_settings.dart';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/config/app_config.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/services/connectivity_service.dart';
import '../datasources/local/content/comprehensive_curriculum_data.dart';

typedef HttpGetJsonFn = Future<({int statusCode, String body})> Function(
  Uri uri,
  Duration timeout,
);

/// نموذج الدرس الإضافي القادم من الإنترنت بعد التحقق الصارم منه
class RemoteLessonModel {
  final String id;
  final String topicKey;
  final String cefrLevel;
  final String titleAr;
  final String titleEn;
  final String summaryAr;
  final List<Map<String, String>> vocabulary;
  final List<Map<String, String>> phrases;
  final List<Map<String, String>> dialogue;
  final List<Map<String, dynamic>> exercises;
  final DateTime createdAt;

  const RemoteLessonModel({
    required this.id,
    required this.topicKey,
    required this.cefrLevel,
    required this.titleAr,
    required this.titleEn,
    required this.summaryAr,
    required this.vocabulary,
    required this.phrases,
    required this.dialogue,
    required this.exercises,
    required this.createdAt,
  });

  CurriculumLessonData toCurriculumLesson(int indexNumber) {
    final normalizedTopic =
        ComprehensiveCurriculumData.normalizeTopicKey(topicKey);
    final matchedTopic = ComprehensiveCurriculumData.topics.firstWhere(
      (t) => t['key'] == normalizedTopic,
      orElse: () => {'key': 'daily_life', 'nameAr': 'الحياة اليومية', 'nameEn': 'Daily Life'},
    );
    return CurriculumLessonData(
      id: id,
      topicKey: matchedTopic['key'] ?? normalizedTopic,
      topicNameAr: matchedTopic['nameAr'] ?? 'محتوى إضافي',
      topicNameEn: matchedTopic['nameEn'] ?? 'Supplementary Lesson',
      lessonNumber: indexNumber,
      cefrLevel: cefrLevel,
      titleAr: titleAr,
      titleEn: titleEn,
      summaryAr: summaryAr,
      vocabulary: vocabulary,
      phrases: phrases,
      dialogue: dialogue,
      exercises: exercises,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'topicKey': topicKey,
        'cefrLevel': cefrLevel,
        'titleAr': titleAr,
        'titleEn': titleEn,
        'summaryAr': summaryAr,
        'vocabulary': vocabulary,
        'phrases': phrases,
        'dialogue': dialogue,
        'exercises': exercises,
        'createdAt': createdAt.toIso8601String(),
      };

  static RemoteLessonModel? tryFromDynamic(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final id = (map['id'] ?? '').toString().trim();
    final topicKey = (map['topicKey'] ?? '').toString().trim();
    final cefrLevel = (map['cefrLevel'] ?? '').toString().trim();
    final titleAr = (map['titleAr'] ?? '').toString().trim();
    final titleEn = (map['titleEn'] ?? '').toString().trim();
    final summaryAr = (map['summaryAr'] ?? '').toString().trim();

    if (id.isEmpty ||
        topicKey.isEmpty ||
        cefrLevel.isEmpty ||
        titleAr.isEmpty ||
        titleEn.isEmpty) {
      return null;
    }

    final rawVocab = map['vocabulary'];
    if (rawVocab is! List) return null;
    final vocab = <Map<String, String>>[];
    for (final v in rawVocab) {
      if (v is Map) {
        final item = <String, String>{};
        v.forEach((k, val) {
          if (k != null && val != null) {
            item[k.toString()] = val.toString().trim();
          }
        });
        vocab.add(item);
      }
    }

    final phrases = <Map<String, String>>[];
    if (map['phrases'] is List) {
      for (final p in (map['phrases'] as List)) {
        if (p is Map) {
          phrases.add(p.map((k, v) => MapEntry(k.toString(), (v ?? '').toString().trim())));
        }
      }
    }

    final dialogue = <Map<String, String>>[];
    if (map['dialogue'] is List) {
      for (final d in (map['dialogue'] as List)) {
        if (d is Map) {
          dialogue.add(d.map((k, v) => MapEntry(k.toString(), (v ?? '').toString().trim())));
        }
      }
    }

    final exercises = <Map<String, dynamic>>[];
    if (map['exercises'] is List) {
      for (final e in (map['exercises'] as List)) {
        if (e is Map) {
          exercises.add(Map<String, dynamic>.from(e));
        }
      }
    }

    return RemoteLessonModel(
      id: id,
      topicKey: topicKey,
      cefrLevel: cefrLevel,
      titleAr: titleAr,
      titleEn: titleEn,
      summaryAr: summaryAr.isNotEmpty ? summaryAr : titleAr,
      vocabulary: vocab,
      phrases: phrases,
      dialogue: dialogue,
      exercises: exercises,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

/// نتيجة فحص صلاحية الدرس الإضافي قبل حفظه أو عرضه للمتعلم
class RemoteLessonValidationResult {
  final bool isValid;
  final String? rejectionReasonAr;

  const RemoteLessonValidationResult({
    required this.isValid,
    this.rejectionReasonAr,
  });
}

/// نتيجة تحديث المحتوى الاختياري عبر الإنترنت
class RemoteContentFetchResult {
  final bool success;
  final int newlyCachedCount;
  final int newlyCachedLessonsCount;
  final int rejectedLessonsCount;
  final int totalCachedCount;
  final String messageAr;

  const RemoteContentFetchResult({
    required this.success,
    required this.newlyCachedCount,
    this.newlyCachedLessonsCount = 0,
    this.rejectedLessonsCount = 0,
    required this.totalCachedCount,
    required this.messageAr,
  });
}

/// مستودع المحتوى السحابي الاختياري مع التحقق الصارم، منع التكرار، والتخزين المحلي للعمل Offline بعد التحميل
class RemoteContentRepository {
  static const String _keyCachedVocab = 'ej60_remote_cached_vocab';
  static const String _keyCachedLessons = 'ej60_remote_lessons';
  static const String _keyContentHistory = 'ej60_content_generation_history';
  static const String _keyLastFetchedAt = 'ej60_remote_last_fetched_at';

  final ConnectivityService _connectivityService;
  final String _contentUrl;
  final HttpGetJsonFn _httpGet;

  RemoteContentRepository({
    ConnectivityService? connectivityService,
    String? contentUrl,
    HttpGetJsonFn? httpGet,
  })  : _connectivityService = connectivityService ?? ConnectivityService(),
        _contentUrl = (contentUrl ?? AppConfig.remoteContentUrl).trim(),
        _httpGet = httpGet ?? _defaultHttpGet;

  static Future<({int statusCode, String body})> _defaultHttpGet(
    Uri uri,
    Duration timeout,
  ) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(timeout);
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      return (statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }

  // ===================== التحقق الصارم من دروس Online ومنع التكرار =====================

  static final Set<String> _validCefrCodes = {
    'pre-a1',
    'a1',
    'a2',
    'b1',
    'b2',
    'c1',
  };

  static final RegExp _unsafePattern = RegExp(
    r'(<script|javascript:|onclick=|onerror=|eval\(|casino|gambling|betting|crypto\s+airdrop)',
    caseSensitive: false,
  );

  /// قياس تشابه Jaccard بين نصوص الدروس لمنع الدروس شبه المكررة
  static double computeTokenJaccardSimilarity(String a, String b) {
    Set<String> tokenize(String s) => s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2)
        .toSet();

    final setA = tokenize(a);
    final setB = tokenize(b);
    if (setA.isEmpty || setB.isEmpty) return 0.0;
    final intersection = setA.intersection(setB).length;
    final union = setA.union(setB).length;
    return union == 0 ? 0.0 : intersection / union;
  }

  /// التحقق الصارم من الدرس الإضافي قبل قبوله
  static RemoteLessonValidationResult validateRemoteLesson({
    required RemoteLessonModel lesson,
    required CefrLevel userLevel,
    required Set<String> existingLessonIds,
    required Set<String> encounteredWordIds,
    required Set<String> existingWordsLower,
    List<String> previousLessonSignatures = const [],
  }) {
    // 1. فحص الأمان والمحتوى غير التعليمي
    final combinedSafetyText =
        '${lesson.titleEn} ${lesson.titleAr} ${lesson.summaryAr} '
        '${lesson.vocabulary.map((e) => '${e['en']} ${e['ar']} ${e['example']}').join(' ')}';
    if (_unsafePattern.hasMatch(combinedSafetyText)) {
      return const RemoteLessonValidationResult(
        isValid: false,
        rejectionReasonAr: 'تم رفض الدرس لاحتوائه على محتوى غير آمن أو غير تعليمي.',
      );
    }

    // 2. التحقق من عدم تكرار المعرف
    if (existingLessonIds.contains(lesson.id)) {
      return const RemoteLessonValidationResult(
        isValid: false,
        rejectionReasonAr: 'الدرس مكرر وموجود مسبقاً في السجل.',
      );
    }

    // 3. التحقق من المجال التعليمي
    final validTopics =
        ComprehensiveCurriculumData.topics.map((t) => t['key']!).toSet();
    final normalizedTopic =
        ComprehensiveCurriculumData.normalizeTopicKey(lesson.topicKey);
    if (!validTopics.contains(normalizedTopic)) {
      return const RemoteLessonValidationResult(
        isValid: false,
        rejectionReasonAr: 'الموضوع التعليمي للدرس غير معروف.',
      );
    }

    // 4. التحقق من مستوى CEFR وعدم تجاوزه مستوى المتعلم بأكثر من درجة واحدة
    final normalizedCefr = lesson.cefrLevel.trim().toLowerCase();
    if (!_validCefrCodes.contains(normalizedCefr)) {
      return const RemoteLessonValidationResult(
        isValid: false,
        rejectionReasonAr: 'مستوى CEFR غير صالح.',
      );
    }
    final lessonCefr = CefrLevel.fromString(lesson.cefrLevel);
    if (lessonCefr.orderIndex > userLevel.orderIndex + 1) {
      return const RemoteLessonValidationResult(
        isValid: false,
        rejectionReasonAr: 'مستوى الدرس أعلى بكثير من مستوى المتعلم الحالي.',
      );
    }

    // 5. التحقق من المفردات: حد أدنى 3 مفردات، كل منها يحتوي en و ar ومثال واضح دون تكرار
    if (lesson.vocabulary.length < 3) {
      return const RemoteLessonValidationResult(
        isValid: false,
        rejectionReasonAr: 'الدرس لا يحتوي على عدد كافٍ من المفردات التعليمية.',
      );
    }

    final seenLocalEn = <String>{};
    for (final v in lesson.vocabulary) {
      final wid = (v['id'] ?? '').trim();
      final en = (v['en'] ?? '').trim();
      final ar = (v['ar'] ?? '').trim();
      final example = (v['example'] ?? '').trim();
      if (wid.isEmpty || en.isEmpty || ar.isEmpty || example.isEmpty) {
        return const RemoteLessonValidationResult(
          isValid: false,
          rejectionReasonAr: 'إحدى المفردات تفتقد الترجمة العربية أو المثال التوضيحي.',
        );
      }
      final enLower = en.toLowerCase();
      if (encounteredWordIds.contains(wid) ||
          existingWordsLower.contains(enLower) ||
          seenLocalEn.contains(enLower)) {
        return const RemoteLessonValidationResult(
          isValid: false,
          rejectionReasonAr: 'الدرس يحتوي على كلمات مكررة سبق تعلمها.',
        );
      }
      seenLocalEn.add(enLower);
    }

    // 6. فحص التشابه العالي (>= 0.65) مع الدروس السابقة
    final candidateSignature =
        '${lesson.titleEn} ${lesson.vocabulary.map((w) => w['en'] ?? '').join(' ')} '
        '${lesson.phrases.map((p) => p['en'] ?? '').join(' ')}';
    for (final prevSig in previousLessonSignatures) {
      if (computeTokenJaccardSimilarity(candidateSignature, prevSig) >= 0.65) {
        return const RemoteLessonValidationResult(
          isValid: false,
          rejectionReasonAr: 'تم استبعاد الدرس لتشابهه الشديد مع درس سابق.',
        );
      }
    }

    return const RemoteLessonValidationResult(isValid: true);
  }

  // ===================== التخزين المحلي للدروس والمفردات والتاريخ =====================

  Future<List<RemoteLessonModel>> getCachedRemoteLessons() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyCachedLessons);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map(RemoteLessonModel.tryFromDynamic)
          .whereType<RemoteLessonModel>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Set<String>> getContentHistoryIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyContentHistory);
      if (raw == null || raw.isEmpty) return {};
      final decoded = jsonDecode(raw);
      if (decoded is! List) return {};
      return decoded
          .whereType<Map>()
          .map((e) => (e['lessonId'] ?? '').toString())
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> _recordContentHistory({
    required String lessonId,
    required String topicKey,
    required String cefrLevel,
    required String status,
    String? rejectionReasonAr,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyContentHistory);
      final list = raw != null && raw.isNotEmpty
          ? List<dynamic>.from(jsonDecode(raw) as List)
          : <dynamic>[];
      list.add({
        'id': 'hist_${DateTime.now().millisecondsSinceEpoch}_$lessonId',
        'lessonId': lessonId,
        'topicKey': topicKey,
        'cefrLevel': cefrLevel,
        'status': status,
        'rejectionReasonAr': rejectionReasonAr,
        'recordedAt': DateTime.now().toIso8601String(),
      });
      await prefs.setString(_keyContentHistory, jsonEncode(list));
    } catch (_) {}
  }

  /// حفظ درس محقق منه محلياً بعد فحص جميع شروط القبول
  Future<RemoteLessonValidationResult> cacheValidatedRemoteLesson({
    required RemoteLessonModel lesson,
    required CefrLevel userLevel,
    Set<String> encounteredWordIds = const {},
  }) async {
    final builtInIds = ComprehensiveCurriculumData.allLessons.map((l) => l.id).toSet();
    final storedLessons = await getCachedRemoteLessons();
    final historyIds = await getContentHistoryIds();
    final existingIds = <String>{
      ...builtInIds,
      ...storedLessons.map((l) => l.id),
      ...historyIds,
    };

    final existingWordsLower = <String>{
      ...ComprehensiveCurriculumData.getAllVocabularyItems()
          .map((w) => (w['en'] ?? '').toLowerCase()),
      for (final l in storedLessons)
        ...l.vocabulary.map((w) => (w['en'] ?? '').toLowerCase()),
    };

    final signatures = <String>[
      for (final l in ComprehensiveCurriculumData.allLessons)
        '${l.titleEn} ${l.vocabulary.map((w) => w['en'] ?? '').join(' ')}',
      for (final l in storedLessons)
        '${l.titleEn} ${l.vocabulary.map((w) => w['en'] ?? '').join(' ')}',
    ];

    final check = validateRemoteLesson(
      lesson: lesson,
      userLevel: userLevel,
      existingLessonIds: existingIds,
      encounteredWordIds: encounteredWordIds,
      existingWordsLower: existingWordsLower,
      previousLessonSignatures: signatures,
    );

    if (!check.isValid) {
      await _recordContentHistory(
        lessonId: lesson.id,
        topicKey: lesson.topicKey,
        cefrLevel: lesson.cefrLevel,
        status: 'rejected',
        rejectionReasonAr: check.rejectionReasonAr,
      );
      return check;
    }

    final prefs = await SharedPreferences.getInstance();
    final updated = [...storedLessons, lesson];
    await prefs.setString(
      _keyCachedLessons,
      jsonEncode(updated.map((l) => l.toMap()).toList()),
    );
    await cacheVocabularyPacket(lesson.vocabulary);
    await _recordContentHistory(
      lessonId: lesson.id,
      topicKey: lesson.topicKey,
      cefrLevel: lesson.cefrLevel,
      status: 'accepted',
    );
    return check;
  }

  /// استرجاع المفردات المخزنة محلياً من حزم التحديث للعمل بدون إنترنت
  Future<List<Map<String, String>>> getCachedRemoteVocabulary() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyCachedVocab);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];

      final List<Map<String, String>> result = [];
      for (final item in decoded) {
        if (item is Map) {
          final map = <String, String>{};
          item.forEach((k, v) {
            if (k != null && v != null) {
              map[k.toString()] = v.toString();
            }
          });
          if ((map['id']?.isNotEmpty ?? false) &&
              (map['en']?.isNotEmpty ?? false) &&
              (map['ar']?.isNotEmpty ?? false)) {
            result.add(map);
          }
        }
      }
      return result;
    } catch (_) {
      return const [];
    }
  }

  /// استخراج كلمات إضافية جديدة غير مكررة مع الكلمات التي درسها المستخدم سابقاً
  Future<List<Map<String, String>>> getAvailableNewRemoteWords(
    Set<String> encounteredWordIds,
  ) async {
    final allCached = await getCachedRemoteVocabulary();
    final seenLower = <String>{};
    final filtered = <Map<String, String>>[];

    for (final word in allCached) {
      final id = word['id'] ?? '';
      final enLower = (word['en'] ?? '').toLowerCase();
      if (id.isEmpty ||
          encounteredWordIds.contains(id) ||
          seenLower.contains(enLower)) {
        continue;
      }
      seenLower.add(enLower);
      filtered.add(word);
    }
    return filtered;
  }

  /// تخزين حزمة مفردات محلياً مع منع التكرار والتحقق من وجود المعنى العربي
  Future<int> cacheVocabularyPacket(List<Map<String, String>> incoming) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getCachedRemoteVocabulary();
    final existingIds = existing.map((e) => e['id'] ?? '').toSet();
    final existingEn =
        existing.map((e) => (e['en'] ?? '').toLowerCase()).toSet();

    int added = 0;
    final merged = List<Map<String, String>>.from(existing);
    for (final item in incoming) {
      final id = item['id']?.trim() ?? '';
      final en = item['en']?.trim() ?? '';
      final ar = item['ar']?.trim() ?? '';
      if (id.isEmpty || en.isEmpty || ar.isEmpty) continue;
      if (_unsafePattern.hasMatch('$en $ar')) continue;
      if (existingIds.contains(id) || existingEn.contains(en.toLowerCase())) {
        continue;
      }
      existingIds.add(id);
      existingEn.add(en.toLowerCase());
      merged.add(item);
      added++;
    }

    await prefs.setString(_keyCachedVocab, jsonEncode(merged));
    await prefs.setString(_keyLastFetchedAt, DateTime.now().toIso8601String());
    return added;
  }

  /// محاولة تحميل محتوى تعليمي إضافي عند توفر الإنترنت مع التحقق الصارم وتخزينه محلياً
  Future<RemoteContentFetchResult> fetchAndCacheLessons({
    CefrLevel userLevel = CefrLevel.b1,
    Set<String> encounteredWordIds = const {},
  }) async {
    final current = await getCachedRemoteVocabulary();
    final hasInternet = await _connectivityService.hasInternetConnection();

    if (!hasInternet) {
      return RemoteContentFetchResult(
        success: false,
        newlyCachedCount: 0,
        totalCachedCount: current.length,
        messageAr:
            'لا يتوفر اتصال بالإنترنت حالياً. تستمر الدروس المخزنة محلياً بالعمل بشكل طبيعي.',
      );
    }

    // وضع بلا اتصالات خارجية: ما كنطلبوش حتى حزمة من الشبكة.
    if (!await PrivacySettings.allowsOutboundCalls()) {
      return RemoteContentFetchResult(
        success: true,
        newlyCachedCount: 0,
        totalCachedCount: current.length,
        messageAr:
            'وضع بلا اتصالات خارجية نشط، والدروس المخزنة محلياً هي المستعملة.',
      );
    }

    if (!AppConfig.isValidSecureEndpoint(_contentUrl)) {
      return RemoteContentFetchResult(
        success: true,
        newlyCachedCount: 0,
        totalCachedCount: current.length,
        messageAr:
            'المحتوى التعليمي الأساسي متاح بالكامل دون إنترنت، ولا توجد حزم سحابية مضافة حالياً.',
      );
    }

    try {
      final seenHistory = await getContentHistoryIds();
      final baseUri = Uri.parse(_contentUrl);
      final reqUri = seenHistory.isEmpty
          ? baseUri
          : baseUri.replace(
              queryParameters: {
                ...baseUri.queryParameters,
                'level': userLevel.code,
                'exclude': seenHistory.take(40).join(','),
              },
            );

      final res = await _httpGet(
        reqUri,
        AppConfig.networkTimeout,
      ).timeout(AppConfig.networkTimeout);

      if (res.statusCode < 200 || res.statusCode >= 300) {
        return RemoteContentFetchResult(
          success: false,
          newlyCachedCount: 0,
          totalCachedCount: current.length,
          messageAr:
              'تعذر جلب الدروس الإضافية مؤقتاً (رمز ${res.statusCode}).',
        );
      }

      final decoded = jsonDecode(res.body);
      final rawVocabList = decoded is Map<String, dynamic>
          ? decoded['vocabulary']
          : (decoded is List ? decoded : null);
      final rawLessonsList = decoded is Map<String, dynamic>
          ? decoded['lessons']
          : null;

      if (rawVocabList is! List && rawLessonsList is! List) {
        return RemoteContentFetchResult(
          success: false,
          newlyCachedCount: 0,
          totalCachedCount: current.length,
          messageAr: 'صيغة بيانات الدروس الإضافية غير صالحة.',
        );
      }

      int addedWords = 0;
      if (rawVocabList is List) {
        final parsed = <Map<String, String>>[];
        for (final entry in rawVocabList) {
          if (entry is Map) {
            final map = <String, String>{};
            entry.forEach((k, v) {
              if (k != null && v != null) {
                map[k.toString()] = v.toString();
              }
            });
            if ((map['id']?.isNotEmpty ?? false) &&
                (map['en']?.isNotEmpty ?? false) &&
                (map['ar']?.isNotEmpty ?? false)) {
              parsed.add(map);
            }
          }
        }
        addedWords += await cacheVocabularyPacket(parsed);
      }

      int addedLessons = 0;
      int rejectedLessons = 0;
      if (rawLessonsList is List) {
        for (final entry in rawLessonsList) {
          final model = RemoteLessonModel.tryFromDynamic(entry);
          if (model == null) {
            rejectedLessons++;
            continue;
          }
          final validation = await cacheValidatedRemoteLesson(
            lesson: model,
            userLevel: userLevel,
            encounteredWordIds: encounteredWordIds,
          );
          if (validation.isValid) {
            addedLessons++;
            addedWords += model.vocabulary.length;
          } else {
            rejectedLessons++;
          }
        }
      }

      final updated = await getCachedRemoteVocabulary();
      return RemoteContentFetchResult(
        success: true,
        newlyCachedCount: addedWords,
        newlyCachedLessonsCount: addedLessons,
        rejectedLessonsCount: rejectedLessons,
        totalCachedCount: updated.length,
        messageAr: (addedLessons > 0 || addedWords > 0)
            ? 'تم التحقق وحفظ $addedLessons درساً و$addedWords كلمة للعمل أوفلاين.'
            : 'جميع الدروس الإضافية محدّثة ومحفوظة محلياً.',
      );
    } catch (_) {
      return RemoteContentFetchResult(
        success: false,
        newlyCachedCount: 0,
        totalCachedCount: current.length,
        messageAr: 'تعذر تحديث المحتوى الإضافي الآن، تبقى دروسك المحلية جاهزة.',
      );
    }
  }

  Future<DateTime?> getLastFetchedAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastFetchedAt);
    return raw != null ? DateTime.tryParse(raw) : null;
  }
}
