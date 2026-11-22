import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/algorithms/offline_nlp_tutor_engine.dart';

void main() {
  group('Offline NLP Tutor Engine Grammar & Context Tests', () {
    test('Corrects "I have 25 years" to "I am 25 years old"', () {
      final res = OfflineNlpTutorEngine.processUserInput(
        text: 'Hello, I have 25 years and I want to learn English.',
        activeScenarioId: 'airport',
        currentTurn: 1,
      );

      expect(res.correctedSentenceEn, isNotNull);
      expect(res.correctedSentenceEn, contains('I am 25 years old'));
      expect(res.grammarCorrectionAr, contains('فعل الكينونة'));
    });

    test('Corrects "he go" to "he goes" without corrupting general "go to"', () {
      final res = OfflineNlpTutorEngine.processUserInput(
        text: 'He go to the airport every day.',
        activeScenarioId: 'airport',
        currentTurn: 1,
      );

      expect(res.correctedSentenceEn, isNotNull);
      expect(res.correctedSentenceEn, contains('He goes'));
    });

    test('Does not falsely flag "I want to go to London" as a grammar error', () {
      final res = OfflineNlpTutorEngine.processUserInput(
        text: 'I want to go to London for my holiday.',
        activeScenarioId: 'airport',
        currentTurn: 1,
      );

      expect(res.correctedSentenceEn, isNull);
      expect(res.grammarCorrectionAr, isNull);
    });

    test('Corrects "I am agree" to "I agree"', () {
      final res = OfflineNlpTutorEngine.processUserInput(
        text: 'I am agree with your tactical plan.',
        activeScenarioId: 'football_tactics',
        currentTurn: 2,
      );

      expect(res.correctedSentenceEn, isNotNull);
      expect(res.correctedSentenceEn, contains('I agree'));
    });

    test('Corrects "people is" to "people are"', () {
      final res = OfflineNlpTutorEngine.processUserInput(
        text: 'The people is very friendly here.',
        activeScenarioId: 'hotel',
        currentTurn: 1,
      );

      expect(res.correctedSentenceEn, isNotNull);
      expect(res.correctedSentenceEn, contains('people are'));
    });

    test('Dynamically adapts reply based on user keywords in active scenario', () {
      final airportRes = OfflineNlpTutorEngine.processUserInput(
        text: 'Can I please request a window seat?',
        activeScenarioId: 'airport',
        currentTurn: 2,
      );

      expect(airportRes.detectedIntent, equals('seat_request'));
      expect(airportRes.responseTextEn, contains('window'));

      final hotelRes = OfflineNlpTutorEngine.processUserInput(
        text: 'Is breakfast included in my reservation?',
        activeScenarioId: 'hotel',
        currentTurn: 2,
      );

      expect(hotelRes.detectedIntent, equals('amenities_inquiry'));
      expect(hotelRes.responseTextEn, contains('Breakfast'));
    });
  });
}
