import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/enums/learning_goal_type.dart';
import '../../core/algorithms/cefr_prediction_engine.dart';
import '../../core/services/curriculum_service.dart';

class OnboardingState {
  final int selectedDays; // 14, 30, 60, 90
  final int selectedDailyMinutes; // 5, 10, 15, 20, 30, 45, 60
  final LearningGoalType selectedGoal;
  final String customGoalText;
  final List<String> selectedHobbies; // يبدأ فارغاً: أول اختيار للمستخدم هو المجال الأساسي (كان 'travel' افتراضياً فيبقى الأول دائماً). travel, football, technology, cooking, cinema, gaming, business, fitness
  final String customHobbyText;
  final CefrLevel currentLevel;
  final CefrLevel targetLevel;

  const OnboardingState({
    this.selectedDays = 60,
    this.selectedDailyMinutes = 15,
    this.selectedGoal = LearningGoalType.conversation,
    this.customGoalText = '',
    this.selectedHobbies = const [],
    this.customHobbyText = '',
    this.currentLevel = CefrLevel.preA1,
    this.targetLevel = CefrLevel.b1,
  });

  String get primaryHobby =>
      selectedHobbies.isNotEmpty ? selectedHobbies.first : 'daily_life';

  HobbyLessonContent get activeHobbyContent => CurriculumService.getContentForHobby(
        primaryHobby,
        customHobbyText: customHobbyText,
      );

  OnboardingState copyWith({
    int? selectedDays,
    int? selectedDailyMinutes,
    LearningGoalType? selectedGoal,
    String? customGoalText,
    List<String>? selectedHobbies,
    String? customHobbyText,
    CefrLevel? currentLevel,
    CefrLevel? targetLevel,
  }) {
    return OnboardingState(
      selectedDays: selectedDays ?? this.selectedDays,
      selectedDailyMinutes: selectedDailyMinutes ?? this.selectedDailyMinutes,
      selectedGoal: selectedGoal ?? this.selectedGoal,
      customGoalText: customGoalText ?? this.customGoalText,
      selectedHobbies: selectedHobbies ?? this.selectedHobbies,
      customHobbyText: customHobbyText ?? this.customHobbyText,
      currentLevel: currentLevel ?? this.currentLevel,
      targetLevel: targetLevel ?? this.targetLevel,
    );
  }

  Map<String, dynamic> toMap() => {
        'days': selectedDays,
        'minutes': selectedDailyMinutes,
        'goal': selectedGoal.code,
        'customGoal': customGoalText,
        'hobbies': selectedHobbies,
        'customHobby': customHobbyText,
        'current': currentLevel.code,
        'target': targetLevel.code,
      };

  factory OnboardingState.fromMap(Map<String, dynamic> m) {
    const d = OnboardingState();
    var hobbies = (m['hobbies'] is List)
        ? List<String>.from((m['hobbies'] as List).map((e) => e.toString()))
        : <String>[];
    // ترحيل: القيمة الافتراضية القديمة 'travel' كانت تبقى أولى القائمة فتتجاهل اختيار المستخدم
    if (hobbies.length > 1 && hobbies.first == 'travel') {
      hobbies = hobbies.sublist(1);
    }
    return OnboardingState(
      selectedDays: (m['days'] as num?)?.toInt() ?? d.selectedDays,
      selectedDailyMinutes: (m['minutes'] as num?)?.toInt() ?? d.selectedDailyMinutes,
      selectedGoal: LearningGoalType.fromString((m['goal'] ?? '').toString()),
      customGoalText: (m['customGoal'] ?? '').toString(),
      selectedHobbies: hobbies.isEmpty ? d.selectedHobbies : hobbies,
      customHobbyText: (m['customHobby'] ?? '').toString(),
      currentLevel: CefrLevel.fromString(m['current']?.toString()),
      targetLevel: CefrLevel.fromString(m['target']?.toString()),
    );
  }

  CefrPredictionResult get prediction => CefrPredictionEngine.calculatePrediction(
        currentLevel: currentLevel,
        targetLevel: targetLevel,
        days: selectedDays,
        dailyMinutes: selectedDailyMinutes,
      );
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  static const String _activeUserKey = 'ej60_active_user_id';
  static const String _prefix = 'ej60_onboarding_';

  /// تحميل اختيارات المستخدم النشط المحفوظة (المدة، الهدف، الهوايات، المستوى)
  /// أو الرجوع للقيم الافتراضية إذا لم يكن له حفظ سابق.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString(_activeUserKey);
      final raw = (uid == null || uid.isEmpty) ? null : prefs.getString('$_prefix$uid');
      if (raw == null || raw.isEmpty) {
        state = const OnboardingState();
        return;
      }
      state = OnboardingState.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      state = const OnboardingState();
    }
  }

  /// بدء حساب جديد: قيم افتراضية نظيفة
  void reset() => state = const OnboardingState();

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString(_activeUserKey);
      if (uid == null || uid.isEmpty) return;
      await prefs.setString('$_prefix$uid', jsonEncode(state.toMap()));
    } catch (_) {}
  }

  void _set(OnboardingState s) {
    state = s;
    _save();
  }

  void setDays(int days) => _set(state.copyWith(selectedDays: days));
  void setDailyMinutes(int minutes) => _set(state.copyWith(selectedDailyMinutes: minutes));
  void setGoal(LearningGoalType goal, {String? customText}) =>
      _set(state.copyWith(selectedGoal: goal, customGoalText: customText));
  void toggleHobby(String hobbyKey) {
    final list = List<String>.from(state.selectedHobbies);
    if (list.contains(hobbyKey)) {
      list.remove(hobbyKey);
    } else {
      list.add(hobbyKey);
    }
    _set(state.copyWith(selectedHobbies: list));
  }
  void setCustomHobby(String text) => _set(state.copyWith(customHobbyText: text));
  void setTargetLevel(CefrLevel level) => _set(state.copyWith(targetLevel: level));
  void setCurrentLevel(CefrLevel level) => _set(state.copyWith(currentLevel: level));
}

final onboardingProvider = StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier();
});
