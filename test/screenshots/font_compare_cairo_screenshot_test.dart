import 'package:flutter_test/flutter_test.dart';

import '_font_compare.dart';

/// مقارنة الفونت: Cairo — نفس الشاشات ونفس المقاس، غير الفونت كيتبدل.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadCandidateFont(const ['assets/fonts/candidates/Cairo-Regular.ttf', 'assets/fonts/candidates/Cairo-Bold.ttf']);
    await loadIcons();
  });

  testWidgets('Cairo renders home, lesson card and settings', (tester) async {
    await renderFontComparison(tester, 'cairo');
  });
}
