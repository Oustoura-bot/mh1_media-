import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/phrase_audio_assets.dart';
import 'package:befahm/core/services/word_audio_assets.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// كل صوت فالتطبيق كيتكلم بالصوت المرفق: كل كلمة وكل جملة مثال عندها ملف.
///
/// هاد الاختبار هو الضمانة الوحيدة اللي عندنا بلا تيليفون: إلا نقص ملف،
/// التطبيق كيرجع بصمت لصوت الهاتف — وهادشي هو اللي شكا منو Mouh.
void main() {
  test('every curriculum word has its own bundled recording', () {
    final ids = <String>{};
    final missing = <String>[];
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final word in lesson.vocabulary) {
        final id = (word['id'] ?? '') as String;
        if (id.isEmpty || !ids.add(id)) continue;
        if (!File('assets/audio/words/$id.ogg').existsSync()) missing.add(id);
      }
    }
    expect(ids.length, greaterThan(800));
    expect(missing, isEmpty, reason: 'words without audio: ${missing.take(5)}');
  });

  test('every example sentence has its bundled recording', () {
    final sentences = <String>{};
    final missing = <String>[];
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final word in lesson.vocabulary) {
        final example = (word['example'] ?? '') as String;
        if (example.trim().isEmpty || !sentences.add(example)) continue;
        final path = PhraseAudioAssets.assetPathFor(example);
        if (!File(path).existsSync()) missing.add(example);
      }
    }
    expect(sentences.length, greaterThan(800));
    expect(missing, isEmpty,
        reason: 'sentences without audio: ${missing.take(3)}');
  });

  test('word recordings follow the id naming and are not empty', () {
    final dir = Directory('assets/audio/words');
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.ogg'))
        .toList();
    expect(files.length, greaterThan(800));
    for (final file in files) {
      expect(WordAudioAssets.wordIdFromFileName(file.path), isNotNull);
      expect(file.lengthSync(), greaterThan(800), reason: file.path);
    }
  });
}
