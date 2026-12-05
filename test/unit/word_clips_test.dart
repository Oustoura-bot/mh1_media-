import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/data/datasources/local/content/comprehensive_curriculum_data.dart';

void main() {
  test('every animated clip belongs to a real curriculum word', () {
    final ids = <String>{
      for (final l in ComprehensiveCurriculumData.allLessons)
        for (final w in l.vocabulary) w['id'] ?? ''
    };
    final files = Directory('assets/videos')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.gif'));
    expect(files.isNotEmpty, true);
    for (final f in files) {
      final id = f.uri.pathSegments.last.replaceAll('.gif', '');
      expect(ids.contains(id), true, reason: 'clip $id has no word');
    }
  });
}
