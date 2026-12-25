import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/vault/credential_presentation.dart';

TextEditingValue editing(String text, [int? cursor]) => TextEditingValue(
  text: text,
  selection: TextSelection.collapsed(offset: cursor ?? text.length),
);

void main() {
  const cpf = CredentialNumberFormatter(CredentialFormat.cpf);
  const phone = CredentialNumberFormatter(CredentialFormat.phone);

  test('aplica máscara de CPF em colagem e mantém zeros iniciais e cursor', () {
    expect(
      cpf.formatEditUpdate(editing(''), editing('00122233304')),
      editing('001.222.333-04'),
    );
    expect(
      cpf.formatEditUpdate(editing(''), editing('001.222.333-04')),
      editing('001.222.333-04'),
    );
    expect(
      cpf.formatEditUpdate(
        editing('001.222.333-04', 4),
        editing('001222.333-04', 3),
      ),
      editing('002.223.330-4', 2),
    );
  });

  test(
    'aceita telefone fixo ou celular nacionais e conserva outros números',
    () {
      expect(
        phone.formatEditUpdate(editing(''), editing('1134567890')),
        editing('(11) 3456-7890'),
      );
      expect(
        phone.formatEditUpdate(editing(''), editing('(11) 98765-4321')),
        editing('(11) 98765-4321'),
      );
      expect(
        phone.formatEditUpdate(editing(''), editing('+55 11 98765-4321')),
        editing('+55 11 98765-4321'),
      );
      expect(
        phone.formatEditUpdate(editing(''), editing('5511987654321')),
        editing('5511987654321'),
      );
      expect(
        customCredentialFormat('Telefone com DDD'),
        CredentialFormat.phone,
      );
      expect(
        customCredentialFormat('Código do telefone'),
        CredentialFormat.unchanged,
      );
      expect(customCredentialFormat('CPF do titular'), CredentialFormat.cpf);
      expect(customCredentialFormat('CPF / CNPJ'), CredentialFormat.unchanged);
    },
  );

  testWidgets('formata a pintura do e-mail sem mudar o valor editado', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (value) {
          context = value;
          return const SizedBox.shrink();
        },
      ),
    );
    final controller = CredentialTextController(
      'aBc@dominio.example',
      CredentialFormat.email,
    );
    addTearDown(controller.dispose);
    expect(
      controller
          .buildTextSpan(context: context, withComposing: false)
          .toPlainText(),
      'ABc@dominio.example',
    );
    expect(controller.text, 'aBc@dominio.example');
    expect(controller.storedText, 'aBc@dominio.example');
    controller.text = 'z.Original@dominio.example';
    expect(controller.storedText, 'z.Original@dominio.example');
    expect(CredentialFormat.emailIfPresent.display('usuario123'), 'usuario123');
  });

  test('apresentação inicial conserva CPF e telefone legados', () {
    final a = CredentialTextController('00122233304', CredentialFormat.cpf);
    final b = CredentialTextController('11987654321', CredentialFormat.phone);
    final c = CredentialTextController('ramal 03', CredentialFormat.phone);
    addTearDown(a.dispose);
    addTearDown(b.dispose);
    addTearDown(c.dispose);
    expect(a.text, '001.222.333-04');
    expect(a.storedText, '00122233304');
    expect(b.text, '(11) 98765-4321');
    expect(b.storedText, '11987654321');
    expect(c.text, 'ramal 03');
    expect(c.storedText, 'ramal 03');
  });
}
