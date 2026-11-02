import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/enums/cefr_level.dart';
import '../../core/enums/learning_goal_type.dart';
import '../../core/algorithms/cefr_prediction_engine.dart';
import '../../core/services/curriculum_service.dart';

class OnboardingState {
  final int selectedDays; // 14, 30, 60, 90
  final int selectedDailyMinutes; // 5, 10, 15, 20, 30, 45, 60
  final LearningGoalType selectedGoal;
  final String customGoalText;
  final List<String> selectedHobbies; // travel, football, technology, cooking, cinema, gaming, business, fitness
  final String customHobbyText;
  final CefrLevel currentLevel;
  final CefrLevel targetLevel;

  const OnboardingState({
    this.selectedDays = 60,
    this.selectedDailyMinutes = 15,
    this.selectedGoal = LearningGoalType.conversation,
    this.customGoalText = '',
    this.selectedHobbies = const ['travel'],
    this.customHobbyText = '',
    this.currentLevel = CefrLevel.preA1,
    this.targetLevel = CefrLevel.b1,
  });

  String get primaryHobby => selectedHobbies.isNotEmpty ? selectedHobbies.first : 'travel';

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

  CefrPredictionResult get prediction => CefrPredictionEngine.calculatePrediction(
        currentLevel: currentLevel,
        targetLevel: targetLevel,
        days: selectedDays,
        dailyMinutes: selectedDailyMinutes,
      );
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  void setDays(int days) => state = state.copyWith(selectedDays: days);
  void setDailyMinutes(int minutes) => state = state.copyWith(selectedDailyMinutes: minutes);
  void setGoal(LearningGoalType goal, {String? customText}) =>
      state = state.copyWith(selectedGoal: goal, customGoalText: customText);
  void toggleHobby(String hobbyKey) {
    final list = List<String>.from(state.selectedHobbies);
    if (list.contains(hobbyKey)) {
      if (list.length > 1) list.remove(hobbyKey);
    } else {
      list.add(hobbyKey);
    }
    state = state.copyWith(selectedHobbies: list);
  }
  void setCustomHobby(String text) => state = state.copyWith(customHobbyText: text);
  void setTargetLevel(CefrLevel level) => state = state.copyWith(targetLevel: level);
  void setCurrentLevel(CefrLevel level) => state = state.copyWith(currentLevel: level);
}

final onboardingProvider = StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier();
});
