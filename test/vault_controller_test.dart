import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/vault/vault_controller.dart';
import 'package:nevkey/features/vault/service_catalog.dart';
import 'package:nevkey/features/vault/vault_account.dart';
import 'package:nevkey/features/vault/vault_snapshot.dart';
import 'package:nevkey/features/vault/vault_layout.dart';

import 'support/sample_vault.dart';

void main() {
  test('categorias pesquisáveis são agrupadas na ordem definida e transferidas atomicamente', () async {
    final fixture = sampleVaultAccounts().first;
    final fields = fixture.fields;
    const first = (
      id: 43,
      name: 'Álbum azul',
      icon: 'layers',
      ink: 0,
      fill: 0xffffff,
    );
    const next = (
      id: 58,
      name: 'Segunda estante',
      icon: 'briefcase',
      ink: 0,
      fill: 0xffffff,
    );
    var rejectWrite = true;
    final vault = VaultController.withSnapshot(
      VaultSnapshot([], categories: [next, first]),
      (_) async {
        if (rejectWrite) throw StateError('falha fictícia');
      },
    );
    addTearDown(vault.dispose);
    rejectWrite = false;
    final categorized = (
      service: fields.service,
      serviceId: fields.serviceId,
      name: fields.name,
      username: fields.username,
      email: fields.email,
      password: fields.password,
      notes: fields.notes,
      category: AccountCategory.other,
      favorite: fields.favorite,
    );
    await vault.save(categorized, categoryChoice: customCategory(first.id));
    await vault.save(categorized, categoryChoice: customCategory(next.id));
    expect(
      vault
          .search('album', categoryLabel: (value) => value.name)
          .single
          .categoryId,
      first.id,
    );
    expect(
      vault.search(
        '',
        categoryLabel: (value) => value.name,
        category: AccountCategory.other,
      ),
      isEmpty,
    );
    expect(
      vault
          .search(
            '',
            categoryLabel: (value) => value.name,
            customCategoryId: next.id,
          )
          .single
          .categoryId,
      next.id,
    );
    final groups = groupVaultAccounts(
      vault.accounts,
      VaultOrder.category,
      categories: vault.categories,
    );
    expect(groups.map((group) => group.heading), [next.id, first.id]);
    rejectWrite = true;
    await expectLater(
      vault.deleteCategory(first.id, customCategory(next.id)),
      throwsStateError,
    );
    expect(vault.categories, [next, first]);
    expect(
      vault.accounts.map((account) => account.categoryId),
      contains(first.id),
    );
    rejectWrite = false;
    await vault.deleteCategory(first.id, customCategory(next.id));
    expect(vault.accounts.map((account) => account.categoryId), [
      next.id,
      next.id,
    ]);
  });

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
