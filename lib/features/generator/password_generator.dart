import 'dart:math';

class PasswordGenerator {
  PasswordGenerator() : _random = Random.secure();

  static const minLength = 8;
  static const maxLength = 64;
  static const _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _numberSet = '0123456789';
  static const _symbolSet = '!@#%+?*-_=.:;,';
  final Random _random;

  String generate(
    int length, {
    bool lowercase = true,
    required bool uppercase,
    required bool numbers,
    required bool symbols,
  }) {
    RangeError.checkValueInInterval(length, minLength, maxLength, 'length');
    final groups = [
      if (lowercase) _lowercase,
      if (uppercase) _uppercase,
      if (numbers) _numberSet,
      if (symbols) _symbolSet,
    ];
    if (groups.isEmpty) throw ArgumentError('At least one group is required');
    final pool = groups.join();
    // Reject candidates that lack an enabled group to keep a uniform distribution
    // over all passwords that satisfy the requested policy.
    while (true) {
      final candidate = List.generate(
        length,
        (_) => pool[_random.nextInt(pool.length)],
      ).join();
      if (groups.every((group) => candidate.split('').any(group.contains))) {
        return candidate;
      }
    }
  }
}
