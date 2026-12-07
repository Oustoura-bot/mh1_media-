import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/presentation/providers/onboarding_provider.dart';
import 'package:english_journey_60/presentation/providers/tutor_provider.dart';

void main() {
  test('first chosen hobby becomes the primary topic', () {
    final n = OnboardingNotifier();
    expect(n.state.primaryHobby, 'daily_life'); // general fallback when nothing chosen (no hobby selection anymore)
    n.toggleHobby('technology');
    expect(n.state.primaryHobby, 'technology');
    expect(n.state.activeHobbyContent.hobbyKey != 'travel', true);
  });

  test('old saved state with default travel first is migrated', () {
    final s = OnboardingState.fromMap({
      'hobbies': ['travel', 'technology']
    });
    expect(s.primaryHobby, 'technology');
  });

  test('offline chat scenario follows the chosen topic', () {
    expect(TutorNotifier.scenarioForHobby('technology'), 'tech_review');
    expect(TutorNotifier.scenarioForHobby('football'), 'football_tactics');
    expect(TutorNotifier.scenarioForHobby('travel'), 'airport');
  });
}
