import 'package:flutter_test/flutter_test.dart';
import 'package:english_journey_60/core/services/password_hasher.dart';

void main() {
  test('hash then verify succeeds, wrong password fails', () {
    final stored = PasswordHasher.hash('secret123');
    expect(PasswordHasher.isModern(stored), isTrue);
    expect(PasswordHasher.verify('secret123', stored), isTrue);
    expect(PasswordHasher.verify('wrong', stored), isFalse);
  });

  test('salt is random per hash', () {
    expect(PasswordHasher.hash('same'), isNot(PasswordHasher.hash('same')));
  });

  test('legacy or malformed values do not verify', () {
    expect(PasswordHasher.isModern('abc_def_9'), isFalse);
    expect(PasswordHasher.verify('x', 'abc_def_9'), isFalse);
  });
}
