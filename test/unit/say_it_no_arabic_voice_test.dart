import 'dart:io';

import 'package:befahm/core/services/phrase_audio_assets.dart';
import 'package:befahm/data/datasources/local/content/say_it_bank.dart';
import 'package:befahm/data/datasources/local/content/say_it_extra_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// «قولها بالإنجليزية» بعد التعديل:
/// - الشاشة ما كتستعملش صوت عربي (لا CoachVoiceService لا TTS عربي).
/// - 50 جملة جديدة، كل واحدة عندها ملف صوت إنجليزي مرفق + مجال.
void main() {
  test('الشاشة ما كتستعملش صوت المدرب العربي', () {
    final source =
        File('lib/presentation/screens/say_it_screen.dart').readAsStringSync();
    expect(source.contains('CoachVoiceService'), isFalse,
        reason: 'الشاشة ما خاصهاش تستعمل صوت المدرب العربي');
    expect(source.contains('coach_voice_service.dart'), isFalse);
    expect(source.contains('coach/'), isFalse,
        reason: 'ما خاصهاش تشغل ملفات صوت المدرب العربي');
  });

  test('50 جملة جديدة، كل واحدة عندها عربي + إنجليزي + مجال', () {
    final sentences = SayItExtraBank.sentences;
    expect(sentences.length, 50);
    for (final s in sentences) {
      expect(s.ar.trim(), isNotEmpty, reason: 'جملة ${s.n} بلا عربي');
      expect(s.en.trim(), isNotEmpty, reason: 'جملة ${s.n} بلا إنجليزي');
      expect(SayItExtraBank.fieldNamesAr.containsKey(s.fieldKey), isTrue,
          reason: 'مجال غير معروف فجملة ${s.n}: ${s.fieldKey}');
    }
    final fields = sentences.map((s) => s.fieldKey).toSet();
    expect(fields.length, greaterThanOrEqualTo(8), reason: 'خاص 8 مجالات على الأقل');
  });

  test('كل جملة جديدة عندها ملف صوت إنجليزي مرفق', () {
    final missing = <String>[];
    for (final s in SayItExtraBank.sentences) {
      final file = File(PhraseAudioAssets.assetPathFor(s.en));
      if (!file.existsSync()) missing.add(s.en);
    }
    expect(missing, isEmpty, reason: 'جمل بلا ملف صوت: $missing');
  });

  test('البنك كيبدا بالجمل الجديدة (50) وبعدها القديمة', () {
    final everyday = SayItBank.everyday;
    expect(everyday.length, greaterThanOrEqualTo(110));
    expect(everyday.first.id.startsWith('sayit_new_'), isTrue);
    expect(everyday[49].id.startsWith('sayit_new_'), isTrue);
    expect(everyday[50].id.startsWith('sayit_ev_'), isTrue);
  });

  test('المجالات كتظهر فقائمة المواضيع', () {
    final topics = SayItBank.everydayTopics;
    for (final key in SayItExtraBank.fieldNamesAr.keys) {
      expect(topics, contains(key));
      expect(SayItBank.topicNameAr(key), SayItExtraBank.fieldNamesAr[key]);
    }
  });
}
