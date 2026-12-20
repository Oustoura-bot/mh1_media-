import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/ai_tutor_service.dart';
import '../../domain/models/ai_tutor_models.dart';
import '../../domain/models/voice_tutor_models.dart';

/// مستودع جلسات المحادثة الصوتية، محاولات النطق، وإعدادات الميكروفون محلياً
/// يلتزم بحفظ النصوص فقط دون تخزين تسجيلات صوتية دائمة افتراضياً، مع إتاحة الحذف الكامل
class VoiceTutorRepository {
  static const String _keyVoiceSessionsPrefix = 'ej60_voice_sessions_';
  static const String _keyPronunciationAttemptsPrefix =
      'ej60_pronunciation_attempts_';
  static const String _keyMicSettingsPrefix = 'ej60_microphone_settings_';
  static const int _maxStoredSessions = 30;
  static const int _maxStoredAttempts = 60;

  final AiTutorRepository _aiTutorRepository;

  VoiceTutorRepository({AiTutorRepository? aiTutorRepository})
      : _aiTutorRepository = aiTutorRepository ?? AiTutorRepository();

  Future<AiTutorResponse> requestTutorResponse({
    required String userText,
    required String scenarioId,
    required String cefrLevel,
    required int turnCount,
    required bool onlineAiEnabled,
    List<String> recentTutorReplies = const [],
    List<TutorHistoryTurn> history = const [],
  }) {
    return _aiTutorRepository.getTutorReply(
      userText: userText,
      scenarioId: scenarioId,
      cefrLevel: cefrLevel,
      turnCount: turnCount,
      onlineAiEnabled: onlineAiEnabled,
      recentTutorReplies: recentTutorReplies,
      history: history,
    );
  }

  Future<void> saveVoiceSession({
    required String userId,
    required VoiceTutorSession session,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = await getVoiceSessions(userId);
      final idx = existing.indexWhere((s) => s.id == session.id);
      if (idx >= 0) {
        existing[idx] = session;
      } else {
        existing.insert(0, session);
      }
      final trimmed = existing.length > _maxStoredSessions
          ? existing.sublist(0, _maxStoredSessions)
          : existing;
      await prefs.setString(
        '$_keyVoiceSessionsPrefix$userId',
        jsonEncode(trimmed.map((s) => s.toMap()).toList()),
      );
    } catch (_) {}
  }

  Future<List<VoiceTutorSession>> getVoiceSessions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_keyVoiceSessionsPrefix$userId');
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((m) => VoiceTutorSession.fromMap(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// كيرجع عدد الجلسات اللي تحيدو، ولا -1 إلا وقع مشكل فالحذف.
  Future<int> deleteVoiceSessions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final removed = (await getVoiceSessions(userId)).length;
      await prefs.remove('$_keyVoiceSessionsPrefix$userId');
      return removed;
    } catch (_) {
      return -1;
    }
  }

  Future<void> savePronunciationAttempt({
    required String userId,
    required PronunciationFeedback feedback,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = await getPronunciationAttempts(userId);
      existing.insert(0, feedback);
      final trimmed = existing.length > _maxStoredAttempts
          ? existing.sublist(0, _maxStoredAttempts)
          : existing;
      await prefs.setString(
        '$_keyPronunciationAttemptsPrefix$userId',
        jsonEncode(trimmed.map((a) => a.toMap()).toList()),
      );
    } catch (_) {}
  }

  Future<List<PronunciationFeedback>> getPronunciationAttempts(
    String userId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_keyPronunciationAttemptsPrefix$userId');
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((m) => PronunciationFeedback.fromMap(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// كيرجع عدد المحاولات اللي تحيدو، ولا -1 إلا وقع مشكل فالحذف.
  Future<int> deletePronunciationAttempts(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final removed = (await getPronunciationAttempts(userId)).length;
      await prefs.remove('$_keyPronunciationAttemptsPrefix$userId');
      return removed;
    } catch (_) {
      return -1;
    }
  }

  Future<MicrophoneSettings> getMicrophoneSettings(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_keyMicSettingsPrefix$userId');
      if (raw == null || raw.isEmpty) return const MicrophoneSettings();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const MicrophoneSettings();
      return MicrophoneSettings.fromMap(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return const MicrophoneSettings();
    }
  }

  Future<void> saveMicrophoneSettings({
    required String userId,
    required MicrophoneSettings settings,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_keyMicSettingsPrefix$userId',
        jsonEncode(settings.toMap()),
      );
    } catch (_) {}
  }

  Future<void> clearAllVoiceData(String userId) async {
    await deleteVoiceSessions(userId);
    await deletePronunciationAttempts(userId);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_keyMicSettingsPrefix$userId');
    } catch (_) {}
  }
}
