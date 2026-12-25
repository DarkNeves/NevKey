import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart' show StandardMethodCodec;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/core/platform/vault_platform.dart';
import 'package:nevkey/core/security/vault_crypto.dart';
import 'package:nevkey/core/security/vault_session.dart';
import 'package:nevkey/features/vault/vault_account.dart';
import 'package:nevkey/features/vault/logo_image.dart';
import 'package:nevkey/features/vault/service_appearance.dart';
import 'package:nevkey/features/vault/vault_codec.dart';
import 'package:nevkey/features/vault/vault_snapshot.dart';
import 'package:nevkey/features/vault/service_templates.dart';

import 'support/memory_vault.dart';
import 'support/sample_logo.dart';
import 'support/sample_vault.dart';

const _master = 'Senha-Teste-Offline-03';
const _replacement = 'Outra-Senha-Ficticia-03';
const _backup = 'Backup-Teste-Offline-03';
const _crypto = VaultCrypto(memoryKiB: 1024, iterations: 2);

VaultSession start(MemoryVault store, {int autoLock = 60}) {
  final session = VaultSession(
    store,
    store,
    crypto: _crypto,
    autoLockSeconds: autoLock,
  );
  addTearDown(session.dispose);
  return session;
}

void main() {
  test('a chave biométrica recebida do Android pode ser apagada', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const codec = StandardMethodCodec();
    const channel = 'br.com.nevkey/vault';
    final sample = Uint8List.fromList(List.filled(32, 7));
    final readOnly = codec.encodeSuccessEnvelope(sample).asUnmodifiableView();
    messenger.setMockMessageHandler(channel, (message) async {
      expect(codec.decodeMethodCall(message!).method, 'biometricUnwrap');
      return readOnly;
    });
    addTearDown(() => messenger.setMockMessageHandler(channel, null));

    final key = await const AndroidVaultPlatform().unwrapWithBiometrics(
      Uint8List(60),
    );
    expect(key, orderedEquals(sample));
    wipeBytes(key);
    expect(key, everyElement(0));
  });

  test(
    'mantém categorias, vínculos e três tintas no instantâneo e backup v6',
    () async {
      final store = MemoryVault();
      final source = start(store);
      await source.load();
      await source.create(_master);
      final vault = source.controller!;
      final id = await vault.saveCategory(
        name: 'Projetos fictícios',
        icon: 'briefcase',
        ink: 0x555555,
        fill: 0xfdf3ed,
      );
      final empty = await vault.saveCategory(
        name: 'Outra categoria fictícia',
        icon: 'layers',
        ink: 0x777777,
        fill: 0xbbbbbb,
      );
      await vault.moveCategory(empty, -1);
      const inks = ServiceAppearance(
        iconColor: 0x456789,
        detailColor: 0xaabbcc,
        textColor: 0,
      );
      final fixture = sampleVaultAccounts().first.fields;
      await vault.save(
        (
          service: fixture.service,
          serviceId: fixture.serviceId,
          name: fixture.name,
          username: fixture.username,
          email: fixture.email,
          password: fixture.password,
          notes: fixture.notes,
          category: AccountCategory.other,
          favorite: fixture.favorite,
        ),
        categoryChoice: customCategory(id),
        appearance: inks,
      );
      await source.export(_backup);
      for (final encrypted in [store.row!.snapshot, store.backup!]) {
        expect(latin1.decode(encrypted), isNot(contains('categoria fict')));
      }
      source.lock();
      await source.unlock(_master);
      expect(source.controller!.categories.map((item) => item.id), [empty, id]);
      final copy = start(MemoryVault());
      await copy.load();
      await copy.create(_replacement);
      await copy.restore(await copy.validateBackup(store.backup!, _backup));
      final restored = copy.controller!;
      expect(restored.categories.map((item) => item.id), [empty, id]);
      expect(restored.accounts.single.categoryId, id);
      expect(restored.accounts.single.appearance.iconColor, inks.iconColor);
      expect(restored.accounts.single.appearance.detailColor, inks.detailColor);
      expect(restored.accounts.single.appearance.textColor, inks.textColor);
      await restored.deleteCategory(
        id,
        builtinCategory(AccountCategory.uncategorized),
      );
      expect(restored.accounts.single.categoryId, isNull);
      expect(
        restored.accounts.single.fields.category,
        AccountCategory.uncategorized,
      );
      expect(restored.accounts.single.fields.password, fixture.password);
      copy.lock();
      await copy.unlock(_replacement);
      expect(
        copy.controller!.accounts.single.fields.category,
        AccountCategory.uncategorized,
      );
      expect(copy.controller!.categories.single.id, empty);
    },
  );

  test('restaura cores e ícones individuais do payload v5 sem perder contas antigas', () async {
    final store = MemoryVault();
    final source = start(store);
    await source.load();
    await source.create(_master);
    final fixture = sampleVaultAccounts().first.fields;
    const solid = (primary: 0xc7d5ef, middle: null, end: null);
    const gradient = (primary: 0x18846d, middle: 0x284d62, end: 0x262440);
    await source.controller!.save(fixture);
    await source.controller!.save(
      fixture,
      appearance: const ServiceAppearance(
        logo: AccountLogo.generic('lock'),
        cardColor: solid,
      ),
      customFields: const [
        (name: 'PIN fictício', value: '816200', confidential: true),
      ],
    );
    await source.controller!.save(
      fixture,
      appearance: ServiceAppearance(
        logo: AccountLogo.gallery(LogoImage.fromPng(sampleLogo())),
        cardColor: gradient,
      ),
    );
    final payload = await encodeAccounts(source.controller!.accounts);
    addTearDown(() => wipeBytes(payload));
    expect((jsonDecode(utf8.decode(payload)) as Map)['v'], 5);
    await source.export(_backup);
    final target = start(MemoryVault());
    await target.load();
    await target.create(_replacement);
    await target.restore(await target.validateBackup(store.backup!, _backup));
    target.lock();
    await target.unlock(_replacement);
    final restored = target.controller!.accounts;
    expect(
      restored.map((account) => account.appearance.cardColor),
      containsAll([null, solid, gradient]),
    );
    final custom = restored.singleWhere(
      (account) => account.appearance.cardColor == solid,
    );
    expect(custom.appearance.logo.genericIcon, 'lock');
    expect(custom.customFields.single, (
      name: 'PIN fictício',
      value: '816200',
      confidential: true,
    ));
    expect(
      restored
          .singleWhere((account) => account.appearance.cardColor == gradient)
          .appearance
          .logo
          .image
          ?.bytes,
      sampleLogo(),
    );
  });

  test(
    'guarda e deduplica imagens cifradas v4 e restaura sem provedor',
    () async {
      final store = MemoryVault();
      final session = start(store);
      await session.load();
      await session.create(_master);
      final fixture = sampleVaultAccounts().first.fields;
      final image = LogoImage.fromPng(sampleLogo());
      const site = 'marca-ficticia.example';
      final appearance = ServiceAppearance(
        website: site,
        logo: AccountLogo.downloaded(image),
      );
      await session.controller!.save(fixture);
      final legacy = session.controller!.accounts.single.id;
      expect(
        session.controller!.accounts.single.appearance.customized,
        isFalse,
      );
      await session.controller!.save(
        fixture,
        id: legacy,
        appearance: appearance,
      );
      await session.controller!.save(
        fixture,
        appearance: const ServiceAppearance(logo: AccountLogo.generic()),
      );
      await session.controller!.save(fixture, appearance: appearance);
      await session.controller!.save(
        fixture,
        appearance: ServiceAppearance(logo: AccountLogo.gallery(image)),
      );
      final payload = await encodeAccounts(session.controller!.accounts);
      addTearDown(() => wipeBytes(payload));
      final data = jsonDecode(utf8.decode(payload)) as Map;
      expect(data['v'], 4);
      expect(data['logos'], [sampleLogoBase64]);
      expect(
        session.controller!.cachedWebsiteLogo(site)?.image?.bytes,
        sampleLogo(),
      );
      await session.export(_backup);
      for (final bytes in [store.row!.snapshot, store.backup!]) {
        final encrypted = latin1.decode(bytes);
        expect(encrypted, isNot(contains(site)));
        expect(encrypted, isNot(contains(sampleLogoBase64)));
      }
      session.lock();
      await session.unlock(_master);
      expect(
        session.controller!.cachedWebsiteLogo(site)?.image?.bytes,
        sampleLogo(),
      );
      final target = start(MemoryVault());
      await target.load();
      await target.create(_replacement);
      await target.restore(await target.validateBackup(store.backup!, _backup));
      target.lock();
      await target.unlock(_replacement);
      expect(
        target.controller!.cachedWebsiteLogo(site)?.image?.bytes,
        sampleLogo(),
      );
      final restored = target.controller!.accounts;
      final gallery = restored.singleWhere(
        (entry) => entry.appearance.logo.source == AccountLogoSource.gallery,
      );
      expect(gallery.appearance.logo.image?.bytes, sampleLogo());
      for (final account in restored.where(
        (entry) => entry.appearance.website == site,
      )) {
        await target.controller!.delete(account.id);
      }
      expect(target.controller!.cachedWebsiteLogo(site), isNull);
      final retained = await encodeAccounts(target.controller!.accounts);
      addTearDown(() => wipeBytes(retained));
      expect((jsonDecode(utf8.decode(retained)) as Map)['logos'], [
        sampleLogoBase64,
      ]);
      await target.controller!.delete(gallery.id);
      final collected = await encodeAccounts(target.controller!.accounts);
      addTearDown(() => wipeBytes(collected));
      expect((jsonDecode(utf8.decode(collected)) as Map)['logos'], isEmpty);
    },
  );

  test('lê cofre e backup v1 e só grava o payload v2 após salvar', () async {
    final store = MemoryVault();
    final session = start(store);
    await session.load();
    await session.create(_master);
    final old = sampleVaultAccounts().first;
    final fields = old.fields;
    final payload = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'v': 1,
          'accounts': [
            {
              'id': old.id,
              'service': fields.service,
              'serviceId': fields.serviceId,
              'name': fields.name,
              'username': fields.username,
              'email': fields.email,
              'password': fields.password,
              'notes': fields.notes,
              'category': fields.category.name,
              'favorite': fields.favorite,
              'created': old.createdAt.toIso8601String(),
              'updated': old.updatedAt.toIso8601String(),
            },
          ],
        }),
      ),
    );
    final header = store.row!.header;
    final vaultId = _crypto.inspect(header, 'vault').id;
    final key = await _crypto.unprotect(header, _master, 'vault');
    addTearDown(() => wipeBytes(key));
    final oldSnapshot = await _crypto.seal(
      payload,
      key,
      'NevKey/snapshot/v1/$vaultId',
    );
    final oldBackup = await _crypto.protect(
      payload,
      _backup,
      purpose: 'backup',
      vaultId: base64Encode(_crypto.randomBytes(16)),
    );
    session.lock();
    store.row = (header: header, snapshot: oldSnapshot, biometrics: null);
    await session.unlock(_master);
    expect(store.row!.snapshot, same(oldSnapshot));
    expect(session.controller!.accounts.single.fields, fields);
    expect(session.controller!.accounts.single.profile, isNull);
    expect(
      (await session.validateBackup(oldBackup, _backup)).single.fields,
      fields,
    );

    final profile = AccountProfile(
      method: SignInMethod.other,
      keepLegacyLabel: true,
      extra: {
        VaultField.twoStep: 'Ficticia-Validacao-04',
        VaultField.phone: '+5500000000000',
      },
    );
    await session.controller!.save(fields, id: old.id, profile: profile);
    expect(store.row!.header, same(header));
    expect(
      latin1.decode(store.row!.snapshot),
      isNot(contains(profile.extra[VaultField.twoStep]!)),
    );
    final plain = await _crypto.open(
      store.row!.snapshot,
      key,
      'NevKey/snapshot/v1/$vaultId',
    );
    expect((jsonDecode(utf8.decode(plain)) as Map)['v'], 2);
    expect((await decodeAccounts(plain)).single.profile!.extra, profile.extra);
    await session.export(_backup);
    final restored = (await session.validateBackup(
      store.backup!,
      _backup,
    )).single;
    expect(restored.fields, fields);
    expect(restored.profile!.extra, profile.extra);
    expect(restored.profile!.keepLegacyLabel, isTrue);
    session.lock();
    await session.unlock(_master);
    expect(session.controller!.accounts.single.fields, fields);
    expect(
      session.controller!.accounts.single.profile!.method,
      SignInMethod.other,
    );
    await expectLater(
      decodeAccounts(Uint8List.fromList(utf8.encode('{"v":4,"accounts":[]}'))),
      throwsFormatException,
    );
  });

  test('cifra nomes e valores personalizados e restaura a versão 3', () async {
    final store = MemoryVault();
    final first = start(store);
    await first.load();
    await first.create(_master);
    final sample = sampleVaultAccounts().first;
    await first.controller!.save(sample.fields);
    final old = first.controller!.accounts.single;
    expect(old.customFields, isEmpty);
    final legacy = await encodeAccounts([old]);
    addTearDown(() => wipeBytes(legacy));
    expect((await decodeAccounts(legacy)).single.customFields, isEmpty);

    const fields = <CustomField>[
      (
        name: 'Nome-Privado-Example',
        value: 'Valor-Privado-Example',
        confidential: true,
      ),
      (
        name: 'Observação fictícia',
        value: 'Registro complementar',
        confidential: false,
      ),
    ];
    await first.controller!.save(
      sample.fields,
      id: old.id,
      customFields: fields,
    );
    final stored = first.controller!.accounts.single;
    expect(stored.customFields, fields);
    final payload = await encodeAccounts([stored]);
    addTearDown(() => wipeBytes(payload));
    expect((jsonDecode(utf8.decode(payload)) as Map)['v'], 3);
    expect((await decodeAccounts(payload)).single.customFields, fields);
    expect(
      first.controller!.search(
        'Privado-Example',
        categoryLabel: (category) => category.name,
      ),
      isEmpty,
    );
    await first.controller!.save(sample.fields, id: old.id);
    expect(first.controller!.accounts.single.customFields, fields);
    await first.export(_backup);
    for (final data in [store.row!.snapshot, store.backup!]) {
      for (final field in fields) {
        expect(latin1.decode(data), isNot(contains(field.name)));
        expect(latin1.decode(data), isNot(contains(field.value)));
      }
    }

    first.lock();
    final reopened = start(store);
    await reopened.load();
    await reopened.unlock(_master);
    expect(reopened.controller!.accounts.single.customFields, fields);
    final target = start(MemoryVault());
    await target.load();
    await target.create(_replacement);
    await target.restore(await target.validateBackup(store.backup!, _backup));
    target.lock();
    await target.unlock(_replacement);
    expect(target.controller!.accounts.single.customFields, fields);
    await target.controller!.save(
      sample.fields,
      id: old.id,
      customFields: const [],
    );
    expect(target.controller!.accounts.single.customFields, isEmpty);
  });

  test(
    'cria vazio, cifra todos os campos e reencontra dados ao desbloquear',
    () async {
      final store = MemoryVault();
      final session = start(store);
      await session.load();
      expect(session.configured, false);
      await session.create(_master);
      expect(session.controller!.count, 0);
      final fields = sampleVaultAccounts().first.fields;
      await session.controller!.save(fields);
      final before = store.row!;
      final dump = latin1.decode([...before.header, ...before.snapshot]);
      for (final value in [
        _master,
        fields.service,
        fields.name,
        fields.username,
        fields.email,
        fields.password,
        fields.notes,
      ]) {
        expect(dump, isNot(contains(value)));
      }
      await session.controller!.save(fields, id: 0);
      expect(
        store.row!.snapshot.take(12),
        isNot(equals(before.snapshot.take(12))),
      );
      session.lock();
      expect(session.controller, isNull);
      final reopened = start(store);
      await reopened.load();
      await expectLater(
        reopened.unlock('Senha errada de teste'),
        throwsA(isA<VaultException>()),
      );
      await reopened.unlock(_master);
      expect(reopened.controller!.accounts.single.fields, fields);
      await reopened.controller!.delete(0);
      expect(reopened.controller!.count, 0);
    },
  );

  test(
    'rejeita adulteração e impede transplantar snapshot entre cofres',
    () async {
      final store = MemoryVault();
      final session = start(store);
      await session.load();
      await session.create(_master);
      final baseline = store.row!;
      session.lock();
      final edited = Uint8List.fromList(baseline.snapshot);
      edited[edited.length - 1] ^= 1;
      store.row = (header: baseline.header, snapshot: edited, biometrics: null);
      await expectLater(
        session.unlock(_master),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
      expect(store.row!.snapshot, same(edited));
      expect(session.controller, isNull);
      final other = MemoryVault();
      final foreign = start(other);
      await foreign.load();
      await foreign.create(_master);
      store.row = (
        header: baseline.header,
        snapshot: other.row!.snapshot,
        biometrics: null,
      );
      await expectLater(
        session.unlock(_master),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    },
  );

  test(
    'altera senha de forma atômica e aplica limitação progressiva',
    () async {
      final store = MemoryVault();
      final session = start(store);
      await session.load();
      await session.create(_master);
      await session.controller!.save(sampleVaultAccounts().first.fields);
      store.failWrite = true;
      await expectLater(
        session.changePassword(_master, _replacement),
        throwsStateError,
      );
      store.failWrite = false;
      session.lock();
      await session.unlock(_master);
      await session.changePassword(_master, _replacement);
      session.lock();
      for (var i = 0; i < 3; i++) {
        await expectLater(
          session.unlock(_master),
          throwsA(
            isA<VaultException>().having(
              (error) => error.problem,
              'problem',
              VaultProblem.incorrectPassword,
            ),
          ),
        );
      }
      expect(session.retrySeconds, greaterThan(0));
      await expectLater(
        session.unlock(_replacement),
        throwsA(
          isA<VaultException>().having(
            (error) => error.problem,
            'problem',
            VaultProblem.timeout,
          ),
        ),
      );
      final reopened = start(store);
      await reopened.load();
      await reopened.unlock(_replacement);
      expect(reopened.controller!.count, 1);
    },
  );

  test('restaura em outro cofre e preserva dados com senha, corrupção ou escrita inválida', () async {
    final source = MemoryVault();
    final session = start(source);
    await session.load();
    await session.create(_master);
    for (final sample in sampleVaultAccounts()) {
      await session.controller!.save(sample.fields);
    }
    expect(await session.export(_backup), true);
    final bytes = source.backup!;
    expect(latin1.decode(bytes), isNot(contains(_backup)));
    expect(
      latin1.decode(bytes),
      isNot(contains(sampleVaultAccounts().first.fields.email)),
    );

    final target = MemoryVault();
    final receiver = start(target);
    await receiver.load();
    await receiver.create(_replacement);
    await receiver.controller!.save(sampleVaultAccounts().last.fields);
    final before = target.row!.snapshot;
    final corrupt = Uint8List.fromList(bytes)..[0] = 0;
    for (final (body, password) in [
      (corrupt, _backup),
      (bytes, 'Senha errada'),
    ]) {
      await expectLater(
        receiver.validateBackup(body, password),
        throwsA(isA<VaultException>()),
      );
      expect(target.row!.snapshot, same(before));
    }
    final valid = await receiver.validateBackup(bytes, _backup);
    target.failWrite = true;
    await expectLater(receiver.restore(valid), throwsStateError);
    expect(target.row!.snapshot, same(before));
    expect(receiver.controller!.count, 1);
    target.failWrite = false;
    await receiver.restore(valid);
    receiver.lock();
    await receiver.unlock(_replacement);
    expect(
      receiver.controller!.accounts.map((account) => account.fields),
      session.controller!.accounts.map((account) => account.fields),
    );
  });

  test(
    'bloqueia no fundo e descarta o controller durante gravação pendente',
    () async {
      final store = MemoryVault();
      final session = start(store, autoLock: 0);
      await session.load();
      await session.create(_master);
      final old = session.controller!;
      store.holdWrite = Completer<void>();
      final saving = old.save(sampleVaultAccounts().first.fields);
      final result = expectLater(saving, throwsA(isA<VaultException>()));
      await store.writing.future;
      session.lifecycle(AppLifecycleState.hidden);
      expect(session.controller, isNull);
      expect(old.accounts, isEmpty);
      store.holdWrite!.complete();
      await result;
      session.lifecycle(AppLifecycleState.resumed);
      await session.unlock(_master);
      expect(session.controller!.count, 1);
    },
  );

  test(
    'biometria de teste só abre com a chave e tem retorno à senha',
    () async {
      final store = MemoryVault();
      final session = start(store);
      await session.load();
      await session.create(_master, enrollBiometrics: true);
      expect(session.biometricEnabled, true);
      session.lock();
      await session.unlockBiometrically();
      session.lock();
      store.key = null;
      await expectLater(session.unlockBiometrically(), throwsStateError);
      expect(session.controller, isNull);
      await session.unlock(_master);
      await session.disableBiometrics();
      expect(store.row!.biometrics, isNull);
    },
  );

  test('busca em memória com 100, 500 e 1000 registros', () async {
    final platform = MemoryVault();
    final session = start(platform);
    await session.load();
    await session.create(_master);
    final base = sampleVaultAccounts().first;
    for (final size in [100, 500, 1000]) {
      final accounts = List.generate(
        size,
        (id) => VaultAccount(
          id: id,
          fields: base.fields,
          createdAt: base.createdAt,
          updatedAt: base.updatedAt,
        ),
      );
      await session.restore(accounts);
      final watch = Stopwatch()..start();
      for (var i = 0; i < 20; i++) {
        expect(
          session.controller!.search(
            'insta ilustraçao',
            categoryLabel: (value) => value.name,
          ),
          hasLength(size),
        );
      }
      stdout.writeln(
        'Busca: $size registros, média do lote: ${watch.elapsedMicroseconds ~/ 20} us/consulta.',
      );
    }
  });
}
