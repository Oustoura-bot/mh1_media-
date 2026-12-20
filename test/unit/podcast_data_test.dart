import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/datasources/local/content/podcast_data.dart';

/// بودكاست بالمستويات: 20 حلقة، 5 لكل مستوى، صوت حقيقي مرفق مع التطبيق.
void main() {
  test('twenty episodes, five for each level', () {
    expect(PodcastData.episodes.length, 20);
    for (final level in PodcastData.levels) {
      expect(PodcastData.byLevel(level).length, 5, reason: level);
    }
  });

  test('ids are unique and levels are the four known ones', () {
    final ids = <String>{};
    for (final episode in PodcastData.episodes) {
      expect(ids.add(episode.id), isTrue, reason: 'duplicate id ${episode.id}');
      expect(PodcastData.levels.contains(episode.level), isTrue,
          reason: '${episode.id} has level ${episode.level}');
    }
  });

  test('every episode has a transcript, key words and Arabic titles', () {
    for (final episode in PodcastData.episodes) {
      expect(episode.titleEn.trim().isEmpty, isFalse, reason: episode.id);
      expect(episode.titleAr.trim().isEmpty, isFalse, reason: episode.id);
      expect(episode.summaryAr.trim().isEmpty, isFalse, reason: episode.id);
      expect(episode.transcript.length, greaterThanOrEqualTo(8),
          reason: '${episode.id} transcript is too short');
      expect(episode.keyWords.length, greaterThanOrEqualTo(3),
          reason: '${episode.id} needs at least three key words');
      for (final line in episode.transcript) {
        expect(line.text.trim().isEmpty, isFalse, reason: episode.id);
      }
      for (final word in episode.keyWords) {
        expect(word.en.trim().isEmpty, isFalse, reason: episode.id);
        expect(word.ar.trim().isEmpty, isFalse, reason: episode.id);
      }
    }
  });

  test('every audio file is bundled in assets', () {
    for (final episode in PodcastData.episodes) {
      final file = File('assets/${episode.assetPath}');
      expect(file.existsSync(), isTrue, reason: 'missing ${episode.assetPath}');
      expect(episode.assetPath.endsWith('.ogg'), isTrue, reason: episode.id);
      expect(file.lengthSync(), greaterThan(60000),
          reason: '${episode.assetPath} is suspiciously small');
    }
  });

  test('durations and source credits are sane', () {
    for (final episode in PodcastData.episodes) {
      expect(episode.durationSeconds, greaterThan(60), reason: episode.id);
      expect(episode.sourceUrl.startsWith('https://learningenglish.voanews.com/'),
          isTrue,
          reason: episode.id);
      expect(episode.durationLabel.contains(':'), isTrue, reason: episode.id);
    }
    // ساعة وربع تقريباً من الصوت الحقيقي.
    expect(PodcastData.totalSeconds, greaterThan(3600));
  });

  test('findById returns the episode or null', () {
    expect(PodcastData.findById('a1_07'), isNotNull);
    expect(PodcastData.findById('does_not_exist'), isNull);
  });
}
