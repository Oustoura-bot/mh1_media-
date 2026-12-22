import 'package:flutter_test/flutter_test.dart';

import '_font_compare.dart';

/// مقارنة الفونت: IBM-Plex-Sans-Arabic — نفس الشاشات ونفس المقاس، غير الفونت كيتبدل.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadCandidateFont(const ['assets/fonts/candidates/IBMPlexSansArabic-Regular.ttf', 'assets/fonts/candidates/IBMPlexSansArabic-Bold.ttf']);
    await loadIcons();
  });

  testWidgets('IBM-Plex-Sans-Arabic renders home, lesson card and settings', (tester) async {
    await renderFontComparison(tester, 'plex');
  });
}
