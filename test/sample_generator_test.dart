import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/generator/sample_generator.dart';

void main() {
  test('respeita comprimento e inclui os grupos escolhidos', () {
    final generator = SampleGenerator();
    final example = generator.generate(
      SampleGenerator.maxLength,
      uppercase: true,
      numbers: true,
      symbols: true,
    );
    expect(example, hasLength(SampleGenerator.maxLength));
    expect(example, matches(RegExp('[a-z]')));
    expect(example, matches(RegExp('[A-Z]')));
    expect(example, matches(RegExp('[2-9]')));
    expect(example, matches(RegExp(r'[!@#%+?*\-]')));
  });

  test('gera somente minúsculas quando os demais grupos estão desativados', () {
    final example = SampleGenerator().generate(
      SampleGenerator.minLength,
      uppercase: false,
      numbers: false,
      symbols: false,
    );
    expect(example, matches(RegExp(r'^[a-z]{8}$')));
  });

  test('rejeita comprimentos fora da faixa', () {
    expect(
      () => SampleGenerator().generate(
        3,
        uppercase: false,
        numbers: false,
        symbols: false,
      ),
      throwsRangeError,
    );
  });
}
