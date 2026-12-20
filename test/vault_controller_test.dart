import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/vault/vault_controller.dart';
import 'package:nevkey/features/vault/service_catalog.dart';
import 'package:nevkey/features/vault/vault_account.dart';

import 'support/sample_vault.dart';

void main() {
  test(
    'permite contas repetidas e não perde a data de criação na edição',
    () async {
      final vault = VaultController(sampleVaultAccounts(), (_) async {});
      addTearDown(vault.dispose);
      final fields = vault.byId(0)!.fields;
      await vault.save(fields);
      final matches = vault
          .search('instagram', categoryLabel: (value) => value.name)
          .toList();
      expect(matches, hasLength(2));
      final draft = matches.first;
      expect(draft.id, isNot(0));
      await vault.save(fields, id: draft.id);
      expect(vault.byId(draft.id)!.createdAt, draft.createdAt);
      await vault.delete(draft.id);
      expect(vault.byId(draft.id), isNull);
      expect(VaultController(sampleVaultAccounts(), (_) async {}).count, 5);
    },
  );

  test('busca serviço, nome, e-mail e categoria, mas nunca senha', () {
    final vault = VaultController(sampleVaultAccounts(), (_) async {});
    addTearDown(vault.dispose);
    Iterable<VaultAccount> find(String value) => vault.search(
      value,
      categoryLabel: (category) =>
          category == AccountCategory.social ? 'Redes sociais' : category.name,
    );
    expect(find('instagram ilustraçao').single.id, 0);
    expect(find('aurora.example').single.fields.service, 'Gmail');
    expect(find('redes sociais').single.id, 0);
    expect(find('Exemplo!Azul#1'), isEmpty);
    expect(ServiceCatalog.search('gov.br').first.id, 'govbr');
    expect(
      ServiceCatalog.search('BÂNCO').map((item) => item.id),
      contains('bb'),
    );
  });
}
