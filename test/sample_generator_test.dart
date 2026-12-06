import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/generator/password_generator.dart';

void main() {
  test('respeita comprimento e inclui os grupos escolhidos', () {
    final generator = PasswordGenerator();
    final example = generator.generate(
      PasswordGenerator.maxLength,
      uppercase: true,
      numbers: true,
      symbols: true,
    );
    expect(example, hasLength(PasswordGenerator.maxLength));
    expect(example, matches(RegExp('[a-z]')));
    expect(example, matches(RegExp('[A-Z]')));
    expect(example, matches(RegExp('[0-9]')));
    expect(example, matches(RegExp(r'[!@#%+?*_=.:;,\-]')));
  });

  test('gera somente minúsculas quando os demais grupos estão desativados', () {
    final example = PasswordGenerator().generate(
      PasswordGenerator.minLength,
      uppercase: false,
      numbers: false,
      symbols: false,
    );
    expect(example, matches(RegExp(r'^[a-z]{8}$')));
  });

  test('rejeita comprimentos fora da faixa', () {
    expect(
      () => PasswordGenerator().generate(
        3,
        uppercase: false,
        numbers: false,
        symbols: false,
      ),
      throwsRangeError,
    );
  });
  test('respeita minúsculas desativadas e rejeita seleção vazia', () {
    final generator = PasswordGenerator();
    final result = generator.generate(
      18,
      lowercase: false,
      uppercase: false,
      numbers: true,
      symbols: false,
    );
    expect(result, matches(RegExp(r'^[0-9]{18}$')));
    expect(
      () => generator.generate(
        18,
        lowercase: false,
        uppercase: false,
        numbers: false,
        symbols: false,
      ),
      throwsArgumentError,
    );
  });
}
