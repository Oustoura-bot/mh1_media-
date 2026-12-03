import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/core/services/ai_tutor_service.dart';
import 'package:english_journey_60/core/services/gemini_tutor_service.dart';

void main() {
  String geminiBody(Map<String, dynamic> inner) => jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': jsonEncode(inner)}
              ]
            }
          }
        ]
      });

  test('not configured without key', () async {
    final svc = GeminiTutorService(apiKey: '');
    expect(svc.isConfigured, isFalse);
    expect(
      () => svc.analyzeAndReply(
          userText: 'hi', scenarioId: 'practice', cefrLevel: 'A1', turnCount: 1),
      throwsA(isA<AiTutorUnavailableException>()),
    );
  });

  test('parses a Gemini reply and sends key in header, not URL', () async {
    Uri? seenUri;
    Map<String, String>? seenHeaders;
    Map<String, dynamic>? seenPayload;
    final svc = GeminiTutorService(
      apiKey: 'test-key',
      model: 'test-model',
      httpPost: (uri, headers, payload, timeout) async {
        seenUri = uri;
        seenHeaders = headers;
        seenPayload = payload;
        return (
          statusCode: 200,
          body: geminiBody({
            'replyEn': 'Good! Next: what is the opposite of "lend"?',
            'replyAr': 'زوين!',
            'correctedSentence': 'To borrow means to take something.',
            'explanationAr': 'borrow = يستعير',
            'mistakeType': 'vocabulary',
            'suggestions': ['borrow'],
          }),
        );
      },
    );
    final r = await svc.analyzeAndReply(
      userText: 'borrow mean give',
      scenarioId: 'practice',
      cefrLevel: 'A2',
      turnCount: 2,
      history: const [TutorHistoryTurn(role: 'model', text: 'Question 1?')],
    );
    expect(r.isFromOnlineAi, isTrue);
    expect(r.correctedSentence, isNotNull);
    expect(seenUri.toString().contains('test-key'), isFalse);
    expect(seenHeaders!['x-goog-api-key'], 'test-key');
    // first content must be a user turn
    expect((seenPayload!['contents'] as List).first['role'], 'user');
  });

  test('HTTP error becomes AiTutorUnavailableException', () async {
    final svc = GeminiTutorService(
      apiKey: 'k',
      httpPost: (u, h, p, t) async => (statusCode: 429, body: '{}'),
    );
    expect(
      () => svc.analyzeAndReply(
          userText: 'hi', scenarioId: 'writing', cefrLevel: 'A1', turnCount: 1),
      throwsA(isA<AiTutorUnavailableException>()),
    );
  });

  test('role-play prompt always corrects mistakes and allows off-script topics', () {
    final prompt = GeminiTutorService.buildSystemPrompt('airport', 'A1', 2);
    expect(prompt.contains('ALWAYS correct'), isTrue);
    expect(prompt.contains('Darija'), isTrue);
    expect(prompt.contains('off-script'), isTrue);
  });

  test('prompts differ per mode and wrap up late in practice', () {
    final practice = GeminiTutorService.buildSystemPrompt('practice', 'A2', 3);
    final late = GeminiTutorService.buildSystemPrompt('practice', 'A2', 13);
    final writing = GeminiTutorService.buildSystemPrompt('writing', 'A2', 1);
    expect(practice.contains('15-minute practice'), isTrue);
    expect(late.contains('wrap up'), isTrue);
    expect(writing.contains('writing check'), isTrue);
  });
}
