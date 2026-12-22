import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/services/before_after_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final reference = BeforeAfterTake(
    sentenceEn: 'Hello, how are you?',
    path: '/tmp/before.m4a',
    recordedAt: DateTime(2026, 1, 1, 20),
  );

  test('بلا معطيات = بلا مرجع وبلا بعد', () async {
    SharedPreferences.setMockInitialValues({});
    final state = await BeforeAfterService().load();
    expect(state.hasReference, isFalse);
    expect(state.hasAfter, isFalse);
    expect(BeforeAfterService.milestones(state, DateTime(2026, 2, 1)), isEmpty);
  });

  test('التسجيل المرجعي كيتحفظ وكيتقرا', () async {
    SharedPreferences.setMockInitialValues({});
    final service = BeforeAfterService();
    await service.saveReference(reference);
    final state = await service.load();
    expect(state.reference!.sentenceEn, 'Hello, how are you?');
    expect(state.reference!.recordedAt, reference.recordedAt);
  });

  test('«بعد» ما كيتسجلش بلا مرجع', () async {
    SharedPreferences.setMockInitialValues({});
    final service = BeforeAfterService();
    await service.saveAfter(reference);
    expect((await service.load()).hasAfter, isFalse);
  });

  test('محطات 30 و60 يوم كتبان من بعد التسجيل', () {
    const empty = BeforeAfterState();
    final withRef = BeforeAfterState(reference: reference);
    expect(BeforeAfterService.milestones(empty, DateTime(2026, 2, 1)), isEmpty);

    final day10 = BeforeAfterService.milestones(withRef, DateTime(2026, 1, 11));
    expect(day10.first.day, 30);
    expect(day10.first.isDue(DateTime(2026, 1, 11)), isFalse);
    expect(day10.last.day, 60);

    final day31 = BeforeAfterService.milestones(withRef, DateTime(2026, 2, 1));
    expect(day31.first.isDue(DateTime(2026, 2, 1)), isTrue);
    expect(day31.last.isDue(DateTime(2026, 2, 1)), isFalse);

    final day61 = BeforeAfterService.milestones(withRef, DateTime(2026, 3, 3));
    expect(day61.last.isDue(DateTime(2026, 3, 3)), isTrue);
  });

  test('dueMilestone كيرجع أول محطة وصلت', () {
    final state = BeforeAfterState(reference: reference);
    expect(BeforeAfterService.dueMilestone(state, DateTime(2026, 1, 20)), isNull);
    expect(BeforeAfterService.dueMilestone(state, DateTime(2026, 2, 5))!.day, 30);
    expect(BeforeAfterService.dueMilestone(state, DateTime(2026, 3, 10))!.day, 30);
  });

  test('من بعد ما يتسجل «بعد» المحطة كتولي مكملة', () {
    final state = BeforeAfterState(
      reference: reference,
      after: BeforeAfterTake(
        sentenceEn: reference.sentenceEn,
        path: '/tmp/after.m4a',
        recordedAt: DateTime(2026, 2, 2),
      ),
    );
    final milestones = BeforeAfterService.milestones(state, DateTime(2026, 2, 5));
    expect(milestones.first.done, isTrue);
    expect(milestones.first.isDue(DateTime(2026, 2, 5)), isFalse);
  });

  test('JSON خاسر ما كيطيحش', () async {
    SharedPreferences.setMockInitialValues({
      BeforeAfterService.storageKey: 'not json',
    });
    final state = await BeforeAfterService().load();
    expect(state.hasReference, isFalse);
  });

  test('clear كتحيد كلشي', () async {
    SharedPreferences.setMockInitialValues({
      BeforeAfterService.storageKey: jsonEncode({'reference': reference.toMap()}),
    });
    final service = BeforeAfterService();
    expect((await service.load()).hasReference, isTrue);
    await service.clear();
    expect((await service.load()).hasReference, isFalse);
  });
}
