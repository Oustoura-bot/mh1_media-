import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:befahm/core/services/word_audio_assets.dart';
import 'package:befahm/data/datasources/local/content/comprehensive_curriculum_data.dart';

/// تسجيلات الكلمات الأساسية: أسماء الملفات مربوطة بمعرّفات المنهج،
/// وإلا كان الملف ناقص التطبيق كيرجع لمحرك النطق المدمج.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('asset paths follow the word id and speed naming', () {
    expect(WordAudioAssets.normalPath('w_tr_01'),
        'assets/audio/words/w_tr_01_normal.mp3');
    expect(WordAudioAssets.slowPath('w_tr_01'),
        'assets/audio/words/w_tr_01_slow.mp3');
    expect(WordAudioAssets.pathFor('w_tr_01', slow: true),
        WordAudioAssets.slowPath('w_tr_01'));
  });

  test('file names map back to word ids', () {
    expect(WordAudioAssets.wordIdFromFileName('w_tr_01_slow.mp3'), 'w_tr_01');
    expect(WordAudioAssets.wordIdFromFileName('assets/audio/words/w_a_2_normal.mp3'),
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

  test('the fallback uses the other speed when the requested one is missing',
      () async {
    final resolved = await WordAudioAssets.resolveWithFallback(
      'w_tr_01',
      slow: true,
      bundle: _OnlyNormalBundle(),
    );
    expect(resolved, WordAudioAssets.normalPath('w_tr_01'));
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
        .where((f) => f.path.endsWith('.mp3'))
        .toList();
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
  Future<ByteData> load(String key) async => throw FlutterError('missing $key');
}

class _OnlyNormalBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key.endsWith('_normal.mp3')) {
      return ByteData(0);
    }
    throw FlutterError('missing $key');
  }
}
