import 'package:flutter_test/flutter_test.dart';

import '../../lib/core/services/certificate_service.dart';

void main() {
  test('الشهادة كتفتح غير ملي يكمل المستخدم كل الأيام', () {
    expect(CertificateService.isEligible(completedDays: 59, totalDays: 60), isFalse);
    expect(CertificateService.isEligible(completedDays: 60, totalDays: 60), isTrue);
    expect(CertificateService.isEligible(completedDays: 61, totalDays: 60), isTrue);
    expect(CertificateService.isEligible(completedDays: 0, totalDays: 0), isFalse);
    // خطة أقصر من 60 يوم ما كتعطيش شهادة الدورة.
    expect(CertificateService.isEligible(completedDays: 30, totalDays: 30), isFalse);
    expect(CertificateService.isEligible(completedDays: 60, totalDays: 90), isFalse);
    expect(CertificateService.isEligible(completedDays: 90, totalDays: 90), isTrue);
  });

  test('البيانات كتتبنى بالسمية والمستوى والنتائج', () {
    final data = CertificateService.build(
      learnerName: 'موح ايت مبارك',
      levelCode: 'A2',
      completedDays: 60,
      totalDays: 60,
      streakDays: 21,
      wordsMastered: 340,
      finishedAt: DateTime(2026, 12, 22),
    );
    expect(data.learnerName, 'موح ايت مبارك');
    expect(data.levelCode, 'A2');
    expect(data.wordsMastered, 340);
    expect(data.dateLabel, '22/12/2026');
    expect(data.serial, startsWith('BE-2026-'));
  });

  test('سمية خاوية كتولي «متعلم BeFahm»', () {
    final data = CertificateService.build(
      learnerName: '   ',
      levelCode: 'A1',
      completedDays: 60,
      totalDays: 60,
      streakDays: 0,
      wordsMastered: 0,
    );
    expect(data.learnerName, 'متعلم BeFahm');
    expect(data.learnerNameLatin, 'BeFahm Learner');
  });

  test('الاسم اللاتيني من الإعدادات كيتستعمل فالشهادة الإنجليزية', () {
    final data = CertificateService.build(
      learnerName: 'موح ايت مبارك',
      latinName: 'mouh ait mbark',
      levelCode: 'A2',
      completedDays: 60,
      totalDays: 60,
      streakDays: 21,
      wordsMastered: 340,
    );
    expect(data.learnerName, 'موح ايت مبارك');
    expect(data.learnerNameLatin, 'mouh ait mbark');
  });

  test('إلا كان اسم الحساب أصلاً لاتيني كيتستعمل هو نفسه', () {
    expect(
      CertificateService.latinLearnerName(displayName: 'Mouh Ait Mbark'),
      'Mouh Ait Mbark',
    );
    expect(
      CertificateService.latinLearnerName(latinName: '', displayName: 'mouh ait mbark'),
      'mouh ait mbark',
    );
  });

  test('إلا كان الاسم عربي فقط كتترجم حرفياً (بلا عربي وسط جملة إنجليزية)', () {
    expect(
      CertificateService.latinLearnerName(displayName: 'موح ايت مبارك'),
      'mouh ait mbark',
    );
    expect(CertificateService.hasArabicScript('موح'), isTrue);
    expect(CertificateService.hasArabicScript('mouh'), isFalse);
  });

  test('الأسماء العامة ديال السيستم ما كيبانوش فالشهادة', () {
    final data = CertificateService.build(
      learnerName: 'المتعلم',
      levelCode: 'A1',
      completedDays: 60,
      totalDays: 60,
      streakDays: 0,
      wordsMastered: 0,
    );
    expect(data.learnerName, 'متعلم BeFahm');
    expect(data.learnerNameLatin, 'BeFahm Learner');
  });

  test('الرقم التسلسلي ثابت لنفس الاسم والنهار', () {
    final a = CertificateService.serialFor(name: 'موح', date: DateTime(2026, 12, 22));
    final b = CertificateService.serialFor(name: 'موح', date: DateTime(2026, 12, 22));
    final c = CertificateService.serialFor(name: 'موح', date: DateTime(2026, 12, 23));
    expect(a, b);
    expect(a == c, isFalse);
  });

  test('نسبة التقدم', () {
    expect(CertificateService.progress(completedDays: 30, totalDays: 60), 0.5);
    expect(CertificateService.progress(completedDays: 90, totalDays: 60), 1.0);
    expect(CertificateService.progress(completedDays: 0, totalDays: 0), 0);
  });
}
