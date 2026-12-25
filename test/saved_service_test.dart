import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/core/security/vault_crypto.dart';
import 'package:nevkey/core/security/vault_session.dart';
import 'package:nevkey/features/vault/logo_image.dart';
import 'package:nevkey/features/vault/saved_service.dart';
import 'package:nevkey/features/vault/service_appearance.dart';
import 'package:nevkey/features/vault/service_templates.dart';
import 'package:nevkey/features/vault/vault_account.dart';
import 'package:nevkey/features/vault/vault_codec.dart';
import 'package:nevkey/features/vault/vault_snapshot.dart';

import 'support/memory_vault.dart';
import 'support/sample_logo.dart';

const _master = 'Mestre-Ficticia-130';
const _backupPassword = 'Backup-Ficticio-130';
const _secret = 'Credencial-Ficticia-Primeira';
const _template = ServiceTemplate(
  [VaultField.cpf],
  [
    VaultField.username,
    VaultField.email,
    VaultField.phone,
    VaultField.password,
  ],
);
const _appearance = ServiceAppearance(
  website: 'servico.example',
  logo: AccountLogo.generic('credit-card'),
);

AccountFields _fields({String email = '', String password = ''}) => (
  service: 'Bônus teste',
  serviceId: null,
  name: 'Bônus teste',
  username: '',
  email: email,
  password: password,
  notes: '',
  category: AccountCategory.other,
  favorite: false,
);

SavedService _service({
  String name = 'Bônus teste',
  String host = 'servico.example',
  int? category,
  String? catalogId,
}) => SavedService(
  id: SavedService.newId(),
  name: name,
  catalogId: catalogId,
  template: _template,
  category: (builtin: AccountCategory.other, custom: category),
  appearance: ServiceAppearance(
    website: host,
    logo: AccountLogo.gallery(LogoImage.fromPng(sampleLogo())),
  ),
  additionalFields: const [(name: 'Código fictício', confidential: true)],
);

VaultSession _start(MemoryVault store) {
  final vault = VaultSession(
    store,
    store,
    crypto: const VaultCrypto(memoryKiB: 1024, iterations: 2),
    autoLockSeconds: 60,
  );
  addTearDown(vault.dispose);
  return vault;
}

Future<VaultSession> _new(MemoryVault store) async {
  final vault = _start(store);
  await vault.load();
  await vault.create(_master);
  return vault;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reinício e restauração cifrada conservam catálogo, logo, modelo e vínculos', () async {
    final store = MemoryVault();
    final session = await _new(store);
    final controller = session.controller!;
    final category = await controller.saveCategory(
      name: 'Equipe fictícia',
      icon: 'briefcase',
      ink: 0x456789,
      fill: 0xabcdef,
    );
    final model = _service(category: category);
    await controller.save(
      _fields(email: 'primeira@conta.example', password: _secret),
      categoryChoice: customCategory(category),
      newService: model,
      serviceTemplate: model.template,
      appearance: model.appearance,
      profile: AccountProfile(
        method: SignInMethod.password,
        extra: {VaultField.cpf: '00122233304'},
      ),
      customFields: const [
        (
          name: 'Código fictício',
          value: 'segredo-fictício',
          confidential: true,
        ),
      ],
    );
    await controller.save(
      _fields(),
      savedServiceId: model.id,
      categoryChoice: customCategory(category),
      serviceTemplate: model.template,
      appearance: model.appearance,
    );
    expect(controller.services, hasLength(1));
    expect(controller.accounts.map((account) => account.savedServiceId), [
      model.id,
      model.id,
    ]);
    final raw = await encodeAccounts(
      controller.accounts,
      categories: controller.categories,
      services: controller.services,
    );
    addTearDown(() => wipeBytes(raw));
    final json = jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
    expect(json['v'], 7);
    expect(json['logos'], hasLength(1));
    final serviceJson = jsonEncode(json['services']);
    expect(serviceJson, isNot(contains(_secret)));
    expect(serviceJson, isNot(contains('primeira@conta.example')));
    expect(serviceJson, isNot(contains('00122233304')));
    expect(serviceJson, isNot(contains('segredo-fictício')));
    session.lock();

    final restarted = _start(store);
    await restarted.load();
    await restarted.unlock(_master);
    expect(restarted.controller!.services.single.name, model.name);
    await restarted.export(_backupPassword);
    final backup = store.backup!;
    final ciphertext = latin1.decode(backup);
    expect(ciphertext, isNot(contains(_secret)));
    expect(ciphertext, isNot(contains('servico.example')));
    expect(ciphertext, isNot(contains('Código fictício')));

    final copy = await _new(MemoryVault());
    await copy.restore(await copy.validateBackup(backup, _backupPassword));
    final restored = copy.controller!;
    final service = restored.services.single;
    expect(service.id, model.id);
    expect(service.appearance.logo.image!.bytes, sampleLogo());
    expect(service.category.custom, category);
    expect(service.template.required, _template.required);
    expect(service.additionalFields, model.additionalFields);
    final first = restored.accounts.singleWhere(
      (account) => account.fields.password == _secret,
    );
    final second = restored.accounts.singleWhere(
      (account) => account.id != first.id,
    );
    expect(first.savedServiceId, model.id);
    expect(second.savedServiceId, model.id);
    expect(second.fields.email, isEmpty);
    expect(second.fields.password, isEmpty);
    expect(second.profile?.extra ?? const {}, isEmpty);
    expect(second.customFields, isEmpty);
    final damaged = Uint8List.fromList(backup)..[backup.length - 1] ^= 1;
    await expectLater(
      copy.validateBackup(damaged, _backupPassword),
      throwsA(isA<VaultException>()),
    );
    expect(copy.controller!.services.single.id, model.id);
    expect(copy.controller!.accounts, hasLength(2));
  });

  test('deduplica identidades exatas e preserva nomes iguais em domínios distintos', () async {
    final session = await _new(MemoryVault());
    final vault = session.controller!;
    final service = _service();
    await vault.saveService(service);
    final duplicate = _service(
      name: 'BÔNUS  TESte',
      host: 'www.servico.example',
    );
    await expectLater(
      vault.saveService(duplicate),
      throwsA(isA<DuplicateSavedService>()),
    );
    final differentDomain = _service(host: 'outro.example');
    await vault.saveService(differentDomain);
    final similarName = _service(name: 'Bônus testes');
    await vault.saveService(similarName);
    expect(vault.services, hasLength(3));
    expect(service.matches('BONUS teste'), isTrue);
    expect(service.matches('servico.example'), isTrue);
    expect(service.matches('outro.example'), isFalse);
  });

  test(
    'editar e excluir serviço preserva a imagem, modelo e credenciais da conta',
    () async {
      final session = await _new(MemoryVault());
      final vault = session.controller!;
      final service = _service();
      await vault.save(
        _fields(password: _secret),
        newService: service,
        serviceTemplate: service.template,
        appearance: service.appearance,
      );
      await vault.saveService(
        service.copyWith(
          name: 'Renomeado',
          appearance: _appearance,
          template: ServiceTemplates.generic,
        ),
      );
      expect(vault.accounts.single.fields.service, service.name);
      expect(vault.accounts.single.appearance.logo.image!.bytes, sampleLogo());
      expect(
        vault.accounts.single.serviceTemplate!.required,
        _template.required,
      );
      await vault.deleteService(service.id);
      final retained = vault.accounts.single;
      expect(vault.services, isEmpty);
      expect(retained.savedServiceId, isNull);
      expect(retained.fields.password, _secret);
      expect(retained.serviceTemplate!.required, _template.required);
      expect(retained.appearance.logo.image!.bytes, sampleLogo());
    },
  );

  test('falha de gravação não deixa conta nem modelo parcial e payload anterior segue legível', () async {
    final store = MemoryVault();
    final session = await _new(store);
    final vault = session.controller!;
    await vault.save(_fields(password: _secret));
    final raw = await encodeAccounts(vault.accounts);
    addTearDown(() => wipeBytes(raw));
    final previous = await decodeVault(raw);
    expect(previous.services, isEmpty);
    expect(previous.accounts.single.fields.password, _secret);
    store.failWrite = true;
    await expectLater(
      vault.save(_fields(), newService: _service()),
      throwsStateError,
    );
    expect(vault.services, isEmpty);
    expect(vault.accounts.single.fields.password, _secret);
    store.failWrite = false;
    await session.export(_backupPassword);
    final copy = await _new(MemoryVault());
    await copy.restore(
      await copy.validateBackup(store.backup!, _backupPassword),
    );
    expect(copy.controller!.services, isEmpty);
    expect(copy.controller!.accounts.single.fields.password, _secret);
  });

  test(
    'preferência explícita de catálogo mantém a identidade do modelo',
    () async {
      final session = await _new(MemoryVault());
      final vault = session.controller!;
      final first = _service(catalogId: 'alelo');
      await vault.save(_fields(), newService: first);
      final update = _service(catalogId: 'alelo', name: 'Alelo editado');
      await vault.save(
        _fields(),
        newService: update,
        replaceCatalogDefaults: true,
      );
      expect(vault.services.single.id, first.id);
      expect(vault.services.single.name, update.name);
      expect(vault.accounts.map((account) => account.savedServiceId), [
        first.id,
        first.id,
      ]);
    },
  );
}
