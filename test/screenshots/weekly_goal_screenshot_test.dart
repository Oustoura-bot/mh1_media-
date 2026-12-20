import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/data/datasources/local/drift/app_database.dart';
import '../../lib/data/providers/database_provider.dart';
import '../../lib/data/repositories/study_progress_repository.dart';
import '../../lib/presentation/screens/weekly_goal_screen.dart';

/// render حقيقي ديال شاشة «الهدف الأسبوعي» بأرقام مسجلة فقاعدة البيانات.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('Tajawal', const [
      'assets/fonts/Tajawal-Regular.ttf',
      'assets/fonts/Tajawal-Bold.ttf',
    ]);
    await _loadFont('MaterialIcons', const ['fonts/MaterialIcons-Regular.otf'],
        fromSdk: true);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ej60_active_user_id': 'u_shot',
      'ej60_session_active_user_id': 'u_shot',
      'ej60_weekly_goal_days': 5,
    });
  });

  testWidgets('weekly goal screen renders to a PNG', (tester) async {
    DatabaseManager.resetForTesting();
    final db = AppDatabase(NativeDatabase.memory());
    await tester.runAsync(() async {
      await db.into(db.userProfilesTable).insert(
            UserProfilesTableCompanion.insert(
              id: 'u_shot',
              createdAt: DateTime(2026, 1, 1),
              lastActiveAt: DateTime.now(),
              displayName: const Value('mouh'),
            ),
          );
      final today = DateTime.now();
      final rows = <List<int>>[
        // (أيام للوراء، دقائق، نسبة الإتقان %)
        [4, 20, 70],
        [2, 45, 85],
        [1, 15, 60],
        [0, 30, 90],
      ];
      for (final row in rows) {
        final date = today.subtract(Duration(days: row[0]));
        await db.into(db.dailyProgressTable).insert(
              DailyProgressTableCompanion.insert(
                id: 'dp_u_shot_${StudyProgressRepository.dateYmdOf(date)}',
                userId: 'u_shot',
                dateYmd: StudyProgressRepository.dateYmdOf(date),
                minutesSpent: Value(row[1]),
                lessonsCompletedCount: const Value(1),
                masteryScoreAvg: Value(row[2] / 100),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      for (var i = 0; i < 12; i++) {
        await db.into(db.vocabularyExposureTable).insert(
              VocabularyExposureTableCompanion.insert(
                id: 've_u_shot_$i',
                userId: 'u_shot',
                vocabularyItemId: 'word_$i',
                firstSeenAt: today.subtract(Duration(days: i % 5)),
                lastSeenAt: today,
              ),
            );
      }
    });
    DatabaseManager.instance.setDatabaseForTesting(db);

    tester.view.physicalSize = const Size(1080, 2300);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();

    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          child: RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme,
              home: const Directionality(
                textDirection: TextDirection.rtl,
                child: WeeklyGoalScreen(),
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 900));
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await tester.pump();
    });

    late Uint8List bytes;
    await tester.runAsync(() async {
      final boundary =
          boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      bytes = Uint8List.view(data!.buffer);
    });

    final dir = Directory('build/screenshots')..createSync(recursive: true);
    File('${dir.path}/weekly_goal_screen.png').writeAsBytesSync(bytes);
    // ignore: avoid_print
    print('screenshot written: ${dir.path}/weekly_goal_screen.png (${bytes.length} bytes)');

    expect(bytes.length, greaterThan(10000));
  });
}

Future<void> _loadFont(String family, List<String> assets,
    {bool fromSdk = false}) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      if (fromSdk) {
        final root = Platform.environment['FLUTTER_ROOT'];
        if (root == null) continue;
        final file = File(
            '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (!file.existsSync()) continue;
        loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
      } else {
        loader.addFont(rootBundle.load(asset));
      }
      loaded = true;
    } catch (_) {
      // خط اختياري: إلا ما كانش كنكملو بلاستو.
    }
  }
  if (loaded) {
    await loader.load();
  }
}
