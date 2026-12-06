import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/vault/service_catalog.dart';
import 'package:nevkey/features/vault/service_templates.dart';

void main() {
  test('cada serviço do catálogo tem modelo declarativo', () {
    expect(
      ServiceTemplates.byService.keys.toSet(),
      ServiceCatalog.services.map((item) => item.id).toSet(),
    );
  });

  test('separa identificadores, credenciais e acessos alternativos', () {
    ServiceTemplate model(String id) => ServiceTemplates.forService(id);
    expect(model('instagram').required, [
      VaultField.username,
      VaultField.password,
    ]);
    expect(model('instagram').optional, [VaultField.email]);
    expect(model('gmail').fieldsFor(SignInMethod.password), [
      VaultField.email,
      VaultField.password,
      VaultField.recoveryEmail,
    ]);
    expect(
      model('work').fieldsFor(SignInMethod.sso),
      isNot(contains(VaultField.password)),
    );
    expect(
      model('work').methods,
      containsAll([SignInMethod.google, SignInMethod.apple, SignInMethod.sso]),
    );
    expect(model('netflix').methods, contains(SignInMethod.code));
    expect(model('github').methods, contains(SignInMethod.passkey));
    expect(
      model('bb').required,
      containsAll([VaultField.agency, VaultField.accountNumber]),
    );
    expect(model('nubank').required, [VaultField.cpf, VaultField.password]);
    expect(model('telegram').initialMethod, SignInMethod.code);
    expect(model('whatsapp').fieldsFor(SignInMethod.code), [
      VaultField.phone,
      VaultField.twoStep,
    ]);
    expect(VaultField.twoStep.secret, isTrue);
  });
}
