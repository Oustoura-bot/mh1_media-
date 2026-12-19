import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/repositories/personal_dictionary_repository.dart';

/// القاموس الشخصي: الغلطة كتزيد، و3 صحيحين متتاليين كيحيّدو الكلمة.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('a wrong answer adds the word and a right answer clears it after three', () async {
    final repo = PersonalDictionaryRepository();
    await repo.recordWrong(en: 'delay', ar: 'تأخير');

    var words = await repo.weakWords();
    expect(words.length, 1);
    expect(words.first.en, 'delay');
    expect(words.first.ar, 'تأخير');
    expect(words.first.wrongCount, 1);
    expect(words.first.correctStreak, 0);

    await repo.recordCorrect('delay');
    await repo.recordCorrect('delay');
    words = await repo.weakWords();
    expect(words.length, 1, reason: 'still in the list after two correct answers');
    expect(words.first.correctStreak, 2);

    await repo.recordCorrect('delay');
    words = await repo.weakWords();
    expect(words, isEmpty, reason: 'three correct answers in a row clear the word');
  });

  test('a new mistake resets the correct streak', () async {
    final repo = PersonalDictionaryRepository();
    await repo.recordWrong(en: 'luggage');
    await repo.recordCorrect('luggage');
    await repo.recordCorrect('luggage');
    await repo.recordWrong(en: 'luggage');

    final words = await repo.weakWords();
    expect(words.single.wrongCount, 2);
    expect(words.single.correctStreak, 0);
  });

  test('the word matches regardless of case and the list is sorted by mistakes', () async {
    final repo = PersonalDictionaryRepository();
    await repo.recordWrong(en: 'Delay');
    await repo.recordWrong(en: 'delay');
    await repo.recordWrong(en: 'gate');
    await repo.recordWrong(en: 'gate');
    await repo.recordWrong(en: 'gate');

    final words = await repo.weakWords();
    expect(words.length, 2);
    expect(words.first.en.toLowerCase(), 'gate');
    expect(words.first.wrongCount, 3);

    await repo.recordCorrect('DELAY');
    final after = await repo.weakWords();
    expect(after.firstWhere((w) => w.en.toLowerCase() == 'delay').correctStreak, 1);
  });

  test('an unknown word is ignored and the list can be cleared', () async {
    final repo = PersonalDictionaryRepository();
    await repo.recordCorrect('nothing');
    expect(await repo.weakWords(), isEmpty);
    await repo.recordWrong(en: 'gate');
    await repo.clear();
    expect(await repo.weakWords(), isEmpty);
  });
}
