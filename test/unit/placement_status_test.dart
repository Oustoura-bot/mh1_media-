import 'package:flutter_test/flutter_test.dart';
import '../../lib/core/enums/placement_status.dart';

void main() {
  group('PlacementStatus Enum Unit Tests', () {
    test('PlacementStatus has correct enum values and codes', () {
      expect(PlacementStatus.notStarted.code, equals('not_started'));
      expect(PlacementStatus.inProgress.code, equals('in_progress'));
      expect(PlacementStatus.completed.code, equals('completed'));
    });

    test('PlacementStatus.fromString parses valid strings and codes correctly', () {
      expect(PlacementStatus.fromString('not_started'), equals(PlacementStatus.notStarted));
      expect(PlacementStatus.fromString('in_progress'), equals(PlacementStatus.inProgress));
      expect(PlacementStatus.fromString('completed'), equals(PlacementStatus.completed));
      expect(PlacementStatus.fromString('notStarted'), equals(PlacementStatus.notStarted));
      expect(PlacementStatus.fromString('inProgress'), equals(PlacementStatus.inProgress));
    });

    test('PlacementStatus.fromString returns notStarted for null or unrecognized strings', () {
      expect(PlacementStatus.fromString(null), equals(PlacementStatus.notStarted));
      expect(PlacementStatus.fromString(''), equals(PlacementStatus.notStarted));
      expect(PlacementStatus.fromString('unknown_status'), equals(PlacementStatus.notStarted));
    });

    test('Arabic titles are informative and non-empty', () {
      expect(PlacementStatus.notStarted.titleAr.isNotEmpty, isTrue);
      expect(PlacementStatus.inProgress.titleAr.isNotEmpty, isTrue);
      expect(PlacementStatus.completed.titleAr.isNotEmpty, isTrue);
    });
  });
}
