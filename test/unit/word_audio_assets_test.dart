import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/word_audio_assets.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// تسجيلات الكلمات: ملف واحد لكل كلمة `<wordId>.ogg` بالصوت المرفق،
/// وإلا كان الملف ناقص التطبيق كيرجع لمحرك النطق المدمج.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('asset paths follow the word id', () {
    expect(WordAudioAssets.pathFor('w_tr_01', slow: false),
        'assets/audio/words/w_tr_01.ogg');
    expect(WordAudioAssets.pathFor('w_tr_01', slow: true),
        'assets/audio/words/w_tr_01.ogg');
    expect(WordAudioAssets.legacyPathFor('w_tr_01', slow: true),
        'assets/audio/words/w_tr_01_slow.mp3');
  });

  test('file names map back to word ids', () {
    expect(WordAudioAssets.wordIdFromFileName('w_tr_01.ogg'), 'w_tr_01');
    expect(WordAudioAssets.wordIdFromFileName('w_tr_01_slow.mp3'), 'w_tr_01');
    expect(WordAudioAssets.wordIdFromFileName('assets/audio/words/w_a_2.ogg'),
        'w_a_2');
    expect(WordAudioAssets.wordIdFromFileName('cover.png'), isNull);
  });

  test('a missing recording resolves to null so TTS takes over', () async {
    final resolved = await WordAudioAssets.resolve(
      'w_missing_99',
      slow: false,
      bundle: _EmptyBundle(),
    );
    expect(resolved, isNull);
    expect(
      await WordAudioAssets.resolveWithFallback('w_missing_99',
          slow: true, bundle: _EmptyBundle()),
      isNull,
    );
  });

  test('the old mp3 name is still accepted when only it exists', () async {
    final resolved = await WordAudioAssets.resolveWithFallback(
      'w_tr_01',
      slow: true,
      bundle: _LegacyOnlyBundle(),
    );
    expect(resolved, WordAudioAssets.legacyPathFor('w_tr_01', slow: true));
  });

  test('every shipped recording belongs to a real curriculum word', () {
    final dir = Directory('assets/audio/words');
    if (!dir.existsSync()) return;
    final ids = <String>{
      for (final lesson in ComprehensiveCurriculumData.allLessons)
        for (final word in lesson.vocabulary) (word['id'] ?? ''),
    };
    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.ogg'))
        .toList();
    expect(files.length, greaterThan(800));
    for (final file in files) {
      final id = WordAudioAssets.wordIdFromFileName(file.path);
      expect(id, isNotNull, reason: file.path);
      expect(ids.contains(id), isTrue,
          reason: 'recording ${file.path} has no curriculum word');
    }
  });
}

class _EmptyBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => throw Exception('missing $key');
}

class _LegacyOnlyBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key.endsWith('_slow.mp3')) {
      return ByteData(0);
    }
    throw Exception('missing $key');
  }
}
