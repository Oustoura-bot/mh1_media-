import 'package:flutter_test/flutter_test.dart';

import '../../lib/presentation/screens/spaced_repetition_screen.dart';

void main() {
  test('الكلمة كتتحيد من الجملة وكتولي فراغ', () {
    final sentence = _SpacedRepetitionClozeTestAccess.build(
      'I show my passport at the airport.',
      'passport',
    );
    expect(sentence, 'I show my _____ at the airport.');
  });

  test('كلمة بحروف كبيرة كتتحيد حتى هي', () {
    expect(
      _SpacedRepetitionClozeTestAccess.build('Passport please.', 'passport'),
      '_____ please.',
    );
  });

  test('جملة بلا الكلمة: الفراغ كيتزاد فآخر الجملة', () {
    expect(
      _SpacedRepetitionClozeTestAccess.build('I travel a lot.', 'passport'),
      'I travel a lot.  _____',
    );
  });

  test('بلا جملة: غير الفراغ', () {
    expect(_SpacedRepetitionClozeTestAccess.build('', 'passport'), '_____');
  });
}

/// وصول مباشر لدالة بناء جملة الفراغ (stateless، بلا واجهة).
class _SpacedRepetitionClozeTestAccess {
  static String build(String example, String word) =>
      SpacedRepetitionScreen.buildClozeSentence(example, word);
}
