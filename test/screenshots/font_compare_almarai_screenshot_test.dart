import 'package:flutter_test/flutter_test.dart';

import '_font_compare.dart';

/// مقارنة الفونت: Almarai — نفس الشاشات ونفس المقاس، غير الفونت كيتبدل.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadCandidateFont(const ['assets/fonts/candidates/Almarai-Regular.ttf', 'assets/fonts/candidates/Almarai-Bold.ttf']);
    await loadIcons();
  });

  testWidgets('Almarai renders home, lesson card and settings', (tester) async {
    await renderFontComparison(tester, 'almarai');
  });
}
