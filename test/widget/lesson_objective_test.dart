
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/core/theme/app_theme.dart';
import '../../lib/presentation/providers/selected_lesson_provider.dart';
import '../../lib/presentation/screens/lesson_screen.dart';

/// هدف الدرس وخانة «أساسي/توسّع» خاصهم يبانو فعلاً فشجرة الويدجت،
/// ماشي غير موجودين فالكود (هادي كانت طايحة فـ#66 حيت التخصيص كان كايضيّعهم).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // الخط الحقيقي ديال التطبيق: بلا هادشي القياسات كاتبدل والـlayout
    // كايتصرف بشكل ما كاينش فالتطبيق.
    await _loadFont('Tajawal', const [
      'assets/fonts/Tajawal-Regular.ttf',
      'assets/fonts/Tajawal-Bold.ttf',
    ]);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('lesson screen shows the objective and both vocabulary scopes',
      (tester) async {
    tester.view.physicalSize = const Size(411, 891) * 2.0;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedLessonIdProvider.overrideWith((ref) => 'lsn_tr_01'),
          ],
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: LessonScreen(),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump(const Duration(milliseconds: 200));

    // هدف الدرس ظاهر بالنص ديالو
    expect(find.textContaining('هدف الدرس'), findsOneWidget);

    // مفتاح «أساسي (8)» و«توسّع (6)» ظاهرين
    expect(find.textContaining('أساسي ('), findsOneWidget);
    expect(find.textContaining('توسّع ('), findsOneWidget);

    // الكلمات الأساسية ظاهرة
    expect(find.text('passport'), findsOneWidget);

    // من بعد ما نبدلو لخانة «توسّع» كاتبدل اللائحة
    await tester.tap(find.textContaining('توسّع ('));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('delay'), findsOneWidget);
    expect(find.text('passport'), findsNothing);
  });
}

Future<void> _loadFont(String family, List<String> assets) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final asset in assets) {
    try {
      loader.addFont(rootBundle.load(asset));
      loaded = true;
    } catch (_) {}
  }
  if (loaded) await loader.load();
}
