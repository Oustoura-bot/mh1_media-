import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:befahm/core/enums/cefr_level.dart';
import 'package:befahm/core/enums/skill_type.dart';
import 'package:befahm/domain/models/assessment_models.dart';
import 'package:befahm/presentation/providers/adaptive_quiz_provider.dart';
import 'package:befahm/presentation/screens/placement_test_screen.dart';
import 'package:befahm/presentation/screens/quiz_result_screen.dart';

/// نسخة ثابتة من الـnotifier باش نختبرو حالة «الاختبار كمّل» بلا ما نجاوبو
/// 12 سؤال فكل تشغيل.
class _CompletedQuizNotifier extends AdaptiveQuizNotifier {
  _CompletedQuizNotifier() {
    state = state.copyWith(
      isCompleted: true,
      finalOverallLevel: CefrLevel.a2,
      finalSkillScores: const [
        SkillScore(
          id: 'sk_test',
          attemptId: 'att_test',
          skillType: SkillType.vocabulary,
          scorePercentage: 80,
          isMeasured: true,
        ),
      ],
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('نتيجة اختبار تحديد المستوى كتبان للمتعلم ملي يكمل الاختبار',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adaptiveQuizProvider.overrideWith((ref) => _CompletedQuizNotifier()),
        ],
        child: const MaterialApp(home: PlacementTestScreen()),
      ),
    );
    await tester.pump();

    expect(find.byType(QuizResultScreen), findsOneWidget);
    expect(find.text('نتيجة اختبار تحديد المستوى'), findsOneWidget);
    expect(find.text('بدء الخطة اليومية'), findsOneWidget);
  });
}
