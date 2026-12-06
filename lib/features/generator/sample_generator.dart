import 'dart:math';

/// Composes examples for previewing the controls.
class SampleGenerator {
  SampleGenerator() : _random = Random.secure();

  static const minLength = 8;
  static const maxLength = 32;
  static const _lowercase = 'abcdefghjkmnpqrstuvwxyz';
  static const _uppercase = 'ABCDEFGHJKMNPQRSTUVWXYZ';
  static const _numberSet = '23456789';
  static const _symbolSet = '!@#%+?*-';
  final Random _random;

  String generate(
    int length, {
    required bool uppercase,
    required bool numbers,
    required bool symbols,
  }) {
    RangeError.checkValueInInterval(length, minLength, maxLength, 'length');
    final groups = [
      _lowercase,
      if (uppercase) _uppercase,
      if (numbers) _numberSet,
      if (symbols) _symbolSet,
    ];
    final pool = groups.join();
    final characters = groups.map(_pick).toList();
    while (characters.length < length) {
      characters.add(_pick(pool));
    }
    characters.shuffle(_random);
    return characters.join();
  }

  String _pick(String options) => options[_random.nextInt(options.length)];
}
