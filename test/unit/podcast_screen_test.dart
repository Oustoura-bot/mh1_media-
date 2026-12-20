import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/data/datasources/local/content/podcast_data.dart';
import '../../lib/presentation/screens/podcast_screen.dart';

/// شاشة البودكاست: كتعرض 5 حلقات لكل مستوى وكتقلب بين المستويات.
void main() {
  testWidgets('shows five A1 episodes and switches to B2', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PodcastScreen()));
    await tester.pump();

    expect(find.text('البودكاست'), findsOneWidget);
    expect(find.text(PodcastData.byLevel('A1').first.titleAr), findsOneWidget);
    expect(find.text(PodcastData.byLevel('A2').first.titleAr), findsNothing);

    await tester.tap(find.text('B2'));
    await tester.pumpAndSettle();

    expect(find.text(PodcastData.byLevel('B2').first.titleAr), findsOneWidget);
    expect(find.text(PodcastData.byLevel('A1').first.titleAr), findsNothing);
  });

  testWidgets('every level chip shows the episode count', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PodcastScreen()));
    await tester.pump();

    expect(find.text('5 حلقات'), findsNWidgets(PodcastData.levels.length));
    expect(find.text('B1'), findsOneWidget);
    expect(find.text('B2'), findsOneWidget);
  });
}
