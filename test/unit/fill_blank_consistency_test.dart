import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// قواعد الفراغات فالتطبيق: نمط واحد `____` (4 شرطات)، وعدد الفراغات =
/// عدد كلمات الجواب. هاد التيست كيمنع الفراغ الزايد ولا الناقص.
const String _blank = '____';
final RegExp _runs = RegExp(r'_{2,}');

List<String> _blanksOf(String text) =>
    _runs.allMatches(text).map((m) => m.group(0)!).toList();

void _checkBlankLine(String where, String text, String answer) {
  final blanks = _blanksOf(text);
  if (blanks.isEmpty) return;
  for (final b in blanks) {
    expect(b, _blank, reason: '$where: الفراغ خاصو يكون $_blank (ولقينا «$b»)');
  }
  final words = answer.trim().split(RegExp(r'\s+')).length;
  expect(blanks.length, words,
      reason: '$where: ${blanks.length} فراغ ولكن الجواب "$answer" فيه $words كلمة');
  expect(text.contains('  '), isFalse, reason: '$where: كاين جوج مسافات');
  expect(text.trim(), isNot(startsWith('_')), reason: '$where: فراغ فالبداية');
}

void main() {
  group('بنك أسئلة تحديد المستوى', () {
    test('كل فراغ مطابق لعدد كلمات الجواب', () {
      final raw = File('assets/data/placement_quiz_30.json').readAsStringSync();
      final data = json.decode(raw) as Map<String, dynamic>;
      final questions = (data['questions'] as List).cast<Map<String, dynamic>>();
      expect(questions.length, 30);
      var withBlanks = 0;
      for (final q in questions) {
        final text = q['question'] as String;
        final options = (q['options'] as List).cast<String>();
        final answer = options[q['correct_index'] as int];
        if (_blanksOf(text).isNotEmpty) withBlanks++;
        _checkBlankLine('${q['id']}', text, answer);
      }
      expect(withBlanks, greaterThanOrEqualTo(15));
    });
  });

  group('الأسئلة الاحتياطية فالمزود', () {
    test('كل فراغ مطابق لعدد كلمات الجواب', () {
      final source =
          File('lib/presentation/providers/adaptive_quiz_provider.dart').readAsStringSync();
      final blocks =
          RegExp(r'QuizQuestion\((.*?)\n      \),', dotAll: true).allMatches(source);
      var checked = 0;
      for (final block in blocks) {
        final body = block.group(1)!;
        final question = RegExp(r'questionTextEn:\s*"([^"]*)"').firstMatch(body);
        if (question == null) continue;
        final text = question.group(1)!;
        if (_blanksOf(text).isEmpty) continue;
        final options = RegExp(r"'?optionsEn'?:\s*\[([^\]]*)\]").firstMatch(body)!;
        final correct = RegExp(r"'?correctOptionIndex'?:\s*(\d+)").firstMatch(body)!;
        final answers = options
            .group(1)!
            .split(',')
            .map((o) => o.trim().replaceAll('"', '').replaceAll("'", ''))
            .toList();
        _checkBlankLine('fallback', text, answers[int.parse(correct.group(1)!)]);
        checked++;
      }
      expect(checked, greaterThanOrEqualTo(12));
    });
  });

  group('تمارين الفراغات فالمحتوى', () {
    test('نمط واحد فكل الملفات: ____ فقط', () {
      const files = [
        'lib/data/datasources/local/content/grammar_data.dart',
        'lib/data/datasources/local/content/basics_curriculum_data.dart',
        'lib/data/datasources/local/content/extra_practice_data.dart',
        'lib/core/services/lesson_exercise_builder.dart',
      ];
      for (final path in files) {
        final lines = File(path).readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          for (final run in _blanksOf(lines[i])) {
            expect(run, _blank, reason: '$path:${i + 1}: فراغ غير موحّد («$run»)');
          }
        }
      }
    });

    test('تمارين fill: عدد الفراغات = عدد كلمات الجواب', () {
      final source = File(
        'lib/data/datasources/local/content/extra_practice_data.dart',
      ).readAsStringSync();
      final items =
          RegExp(r"\{'type': 'fill',(.*?)\},", dotAll: true).allMatches(source);
      var checked = 0;
      for (final item in items) {
        final body = item.group(1)!;
        final text = RegExp(r"'?questionEn'?:\s*'([^']*)'").firstMatch(body)!.group(1)!;
        final options = RegExp(r"'?options'?:\s*\[([^\]]*)\]")
            .firstMatch(body)!
            .group(1)!
            .split(',')
            .map((o) => o.trim().replaceAll("'", ''))
            .toList();
        final correct =
            int.parse(RegExp(r"'?correctIndex'?:\s*(\d+)").firstMatch(body)!.group(1)!);
        _checkBlankLine('extra_practice', text, options[correct]);
        checked++;
      }
      expect(checked, greaterThanOrEqualTo(10));
    });

    test('تمارين القواعد والأساسيات: فراغ واحد لجواب من كلمة وحدة', () {
      for (final path in const [
        'lib/data/datasources/local/content/grammar_data.dart',
        'lib/data/datasources/local/content/basics_curriculum_data.dart',
      ]) {
        final source = File(path).readAsStringSync();
        final items = RegExp(r'(GrammarExercise\(|\{)(.*?)(\n\s*\),|\},)', dotAll: true)
            .allMatches(source);
        var checked = 0;
        for (final item in items) {
          final body = item.group(2)!;
          final textMatch = RegExp(r"'?(promptAr|question)'?:\s*'([^']*)'").firstMatch(body);
          if (textMatch == null) continue;
          final text = textMatch.group(2)!;
          if (_blanksOf(text).isEmpty) continue;
          final options = RegExp(r"'?options'?:\s*\[([^\]]*)\]").firstMatch(body);
          final correct = RegExp(r"'?correctIndex'?:\s*(\d+)").firstMatch(body);
          if (options == null || correct == null) continue;
          final answers = options
              .group(1)!
              .split(',')
              .map((o) => o.trim().replaceAll('"', '').replaceAll("'", ''))
              .toList();
          _checkBlankLine(path, text, answers[int.parse(correct.group(1)!)]);
          checked++;
        }
        expect(checked, greaterThan(0), reason: '$path: ما لقيناش تمارين فراغات');
      }
    });
  });
}
