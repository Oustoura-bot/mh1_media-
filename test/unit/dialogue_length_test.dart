import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// الحوارات خاصها تكون طويلة ومفيدة: 10 سطور على الأقل فالدروس اللي تكملو،
/// وكل سطر فيه المتكلم والجملة بالإنجليزية والترجمة.
void main() {
  const expanded = [
    'lsn_tr_01',
    'lsn_fb_01',
    'lsn_tc_01',
    'lsn_wk_01',
    'lsn_st_01',
    'lsn_res_01',
    'lsn_ht_01',
    'lsn_sh_01',
    'lsn_hl_01',
    'lsn_dl_01',
    'lsn_tr_02',
    'lsn_fb_02',
    'lsn_tc_02',
    'lsn_wk_02',
    'lsn_st_02',
    'lsn_res_02',
    'lsn_ht_02',
    'lsn_sh_02',
    'lsn_hl_02',
    'lsn_dl_02',
    'lsn_tr_03',
    'lsn_fb_03',
    'lsn_tc_03',
    'lsn_wk_03',
    'lsn_st_03',
    'lsn_res_03',
    'lsn_ht_03',
    'lsn_sh_03',
    'lsn_hl_03',
    'lsn_dl_03',
  ];

  test('every dialogue line has a speaker, English and Arabic', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final line in lesson.dialogue) {
        expect((line['speaker'] ?? '').trim().isNotEmpty, isTrue,
            reason: lesson.id);
        expect((line['en'] ?? '').trim().isNotEmpty, isTrue, reason: lesson.id);
        expect((line['ar'] ?? '').trim().isNotEmpty, isTrue, reason: lesson.id);
      }
    }
  });

  test('no lesson lost its dialogue', () {
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      expect(lesson.dialogue.length, greaterThanOrEqualTo(4),
          reason: lesson.id);
    }
  });

  test('the expanded lessons carry ten to twelve lines with real detail', () {
    for (final id in expanded) {
      final lesson = ComprehensiveCurriculumData.getLessonById(id);
      expect(lesson, isNotNull, reason: id);
      final lines = lesson!.dialogue;
      expect(lines.length, greaterThanOrEqualTo(10), reason: id);
      expect(lines.length, lessThanOrEqualTo(12), reason: id);
      // حوار فيه معلومة حقيقية: سطور كاملة طويلة، وفيها أسئلة وأجوبة.
      final fullSentences =
          lines.where((l) => (l['en'] ?? '').length >= 25).toList();
      expect(fullSentences.length, greaterThanOrEqualTo(8), reason: id);
      final questions = lines.where((l) => (l['en'] ?? '').contains('?'));
      expect(questions.length, greaterThanOrEqualTo(2), reason: id);
    }
  });
}
