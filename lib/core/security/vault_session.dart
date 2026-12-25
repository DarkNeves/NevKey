import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/widgets.dart';

import '../../features/vault/vault_account.dart';
import '../../features/vault/vault_snapshot.dart';
import '../../features/vault/vault_codec.dart';
import '../../features/vault/vault_controller.dart';
import '../platform/vault_platform.dart';
import 'vault_crypto.dart';

enum VaultProblem {
  unavailable,
  incorrectPassword,
  timeout,
  weakPassword,
  biometric,
  backup,
  interrupted,
}

class VaultException implements Exception {
  const VaultException(this.problem);
  final VaultProblem problem;
}

class VaultSession extends ChangeNotifier {
  VaultSession(
    this._store,
    this.device, {
    this._crypto = const VaultCrypto(),
    this.autoLockSeconds = 60,
  });

  final VaultStore _store;
  final VaultDevice device;
  final VaultCrypto _crypto;
  final _clock = Stopwatch()..start();
  Uint8List? _key;
  Uint8List? _header;
  Uint8List? _biometrics;
  String? _vaultId;
  VaultController? controller;
  bool? configured;
  bool busy = false;
  bool _disposed = false;
  Uint8List? _pendingBackup;
  bool get hasPendingBackup => _pendingBackup != null;

  void discardPendingBackup() {
    _pendingBackup = null;
    _refresh();
  }

  int _generation = 0;
  int _failures = 0;
  int _retryUntil = 0;
  int? _backgroundSince;
  Timer? _lockTimer;
  Timer? _retryTimer;
  int autoLockSeconds;

  bool get biometricEnabled => _biometrics != null;
  int get retrySeconds =>
      ((_retryUntil - _clock.elapsedMilliseconds + 999) ~/ 1000).clamp(0, 60);

  void _refresh() {
    if (!_disposed) notifyListeners();
  }

  Future<T> _operation<T>(Future<T> Function(int generation) action) async {
    if (busy || _disposed) throw const VaultException(VaultProblem.unavailable);
    busy = true;
    _refresh();
    try {
      return await action(_generation);
    } finally {
      busy = false;
      _refresh();
    }
  }

  void _guard(int generation) {
    if (_disposed || generation != _generation) {
      throw const VaultException(VaultProblem.interrupted);
    }
  }

  Future<void> load() => _operation((generation) async {
    final stored = await _store.read();
    _guard(generation);
    configured = stored != null;
    _biometrics = stored?.biometrics;
  });

  Future<void> create(String password, {bool enrollBiometrics = false}) =>
      _operation((generation) async {
        if (configured != false) {
          throw const VaultException(VaultProblem.unavailable);
        }
        _requireNew(password);
        final key = _crypto.randomBytes(32);
        try {
          final id = base64Encode(_crypto.randomBytes(16));
          final header = await _crypto.protect(
            key,
            password,
            purpose: 'vault',
            vaultId: id,
          );
          final encrypted = await _encodeAndSeal(
            VaultSnapshot(const []),
            key,
            id,
          );
          _guard(generation);
          await _store.create(header, encrypted);
          configured = true;
          _guard(generation);
          if (enrollBiometrics) {
            try {
              final envelope = await device.wrapWithBiometrics(key);
              _guard(generation);
              await _store.writeBiometrics(envelope);
              _biometrics = envelope;
            } catch (_) {
              _guard(generation);
            }
          }
          _guard(generation);
          _openSession(key, header, id, VaultSnapshot(const []));
        } finally {
          wipeBytes(key);
        }
      });

  Future<void> unlock(String password) => _operation((generation) async {
    if (retrySeconds > 0) throw const VaultException(VaultProblem.timeout);
    final stored = await _requiredStore();
    final id = _crypto.inspect(stored.header, 'vault').id;
    Uint8List key;
    try {
      key = await _crypto.unprotect(stored.header, password, 'vault');
    } on SecretBoxAuthenticationError {
      _failedAttempt();
      throw const VaultException(VaultProblem.incorrectPassword);
    }
    try {
      await _unlockWithKey(stored, key, id, generation);
    } finally {
      wipeBytes(key);
    }
  });

  Future<void> unlockBiometrically() => _operation((generation) async {
    final stored = await _requiredStore();
    final envelope = stored.biometrics;
    if (envelope == null) throw const VaultException(VaultProblem.biometric);
    final id = _crypto.inspect(stored.header, 'vault').id;
    final key = await device.unwrapWithBiometrics(envelope);
    try {
      await _unlockWithKey(stored, key, id, generation);
    } finally {
      wipeBytes(key);
    }
  });

  Future<StoredVault> _requiredStore() async =>
      await _store.read() ??
      (throw const VaultException(VaultProblem.unavailable));

  Future<void> _unlockWithKey(
    StoredVault stored,
    Uint8List key,
    String id,
    int generation,
  ) async {
    _guard(generation);
    final plain = await _crypto.open(stored.snapshot, key, _snapshotAad(id));
    try {
      final accounts = await decodeVault(plain);
      _guard(generation);
      _biometrics = stored.biometrics;
      _openSession(key, stored.header, id, accounts);
    } finally {
      wipeBytes(plain);
    }
  }

  void _openSession(
    Uint8List key,
    Uint8List header,
    String id,
    VaultSnapshot accounts,
  ) {
    _key = Uint8List.fromList(key);
    _header = header;
    _vaultId = id;
    controller = VaultController.withSnapshot(accounts, _persist);
    _failures = 0;
    _retryUntil = 0;
    _retryTimer?.cancel();
  }

  void _failedAttempt() {
    _failures++;
    if (_failures < 3) return;
    final delay = 2 << (_failures - 3).clamp(0, 5);
    _retryUntil = _clock.elapsedMilliseconds + delay.clamp(2, 60) * 1000;
    _retryTimer?.cancel();
    _retryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _refresh();
      if (retrySeconds == 0) timer.cancel();
    });
  }

  Future<Uint8List> _encodeAndSeal(
    VaultSnapshot accounts,
    Uint8List key,
    String id,
  ) async {
    final plain = await encodeAccounts(
      accounts.accounts,
      categories: accounts.categories,
      services: accounts.services,
    );
    try {
      return await _crypto.seal(plain, key, _snapshotAad(id));
    } finally {
      wipeBytes(plain);
    }
  }

  String _snapshotAad(String id) => 'NevKey/snapshot/v1/$id';

  Future<void> _persist(VaultSnapshot accounts) =>
      _operation((generation) async {
        final key = _copySessionKey();
        try {
          final blob = await _encodeAndSeal(accounts, key, _vaultId!);
          _guard(generation);
          await _store.writeSnapshot(blob);
          _guard(generation);
        } finally {
          wipeBytes(key);
        }
      });

  Uint8List _copySessionKey() {
    final key = _key;
    if (key == null) throw const VaultException(VaultProblem.unavailable);
    return Uint8List.fromList(key);
  }

  void _requireNew(String password) {
    if (!_crypto.validNewPassword(password)) {
      throw const VaultException(VaultProblem.weakPassword);
    }
  }

  Future<void> changePassword(String current, String replacement) => _operation(
    (generation) async {
      _requireNew(replacement);
      if (_header == null) throw const VaultException(VaultProblem.unavailable);
      if (retrySeconds > 0) throw const VaultException(VaultProblem.timeout);
      final header = _header!;
      final id = _vaultId!;
      Uint8List key;
      try {
        key = await _crypto.unprotect(header, current, 'vault');
      } on SecretBoxAuthenticationError {
        _failedAttempt();
        throw const VaultException(VaultProblem.incorrectPassword);
      }
      try {
        _guard(generation);
        final next = await _crypto.protect(
          key,
          replacement,
          purpose: 'vault',
          vaultId: id,
        );
        _guard(generation);
        await _store.writeHeader(next);
        _guard(generation);
        _header = next;
        _failures = 0;
        _retryUntil = 0;
      } finally {
        wipeBytes(key);
      }
    },
  );

  Future<void> enableBiometrics() => _operation((generation) async {
    if (biometricEnabled) return;
    final key = _copySessionKey();
    try {
      final envelope = await device.wrapWithBiometrics(key);
      _guard(generation);
      await _store.writeBiometrics(envelope);
      _biometrics = envelope;
    } finally {
      wipeBytes(key);
    }
  });

  Future<void> disableBiometrics() => _operation((generation) async {
    if (_key == null) throw const VaultException(VaultProblem.unavailable);
    _guard(generation);
    await _store.writeBiometrics(null);
    _biometrics = null;
    await device.deleteBiometricKey();
  });

  Future<bool> export(String password) async {
    final backup = await _operation((generation) async {
      _requireNew(password);
      final accounts =
          controller?.snapshot ??
          (throw const VaultException(VaultProblem.unavailable));
      final plain = await encodeAccounts(
        accounts.accounts,
        categories: accounts.categories,
        services: accounts.services,
      );
      try {
        final encoded = await _crypto.protect(
          plain,
          password,
          purpose: 'backup',
          vaultId: base64Encode(_crypto.randomBytes(16)),
        );
        _guard(generation);
        return encoded;
      } finally {
        wipeBytes(plain);
      }
    });
    // The document provider receives authenticated ciphertext even if the vault locks.
    return device.exportBackup(backup);
  }

  Future<Uint8List?> selectBackup() async {
    final selected = _pendingBackup ?? await device.importBackup();
    if (!_disposed) {
      _pendingBackup = selected;
      _refresh();
    }
    return selected;
  }

  Future<VaultSnapshot> validateBackup(Uint8List backup, String password) =>
      _operation((generation) async {
        if (_key == null) throw const VaultException(VaultProblem.unavailable);
        try {
          final bytes = await _crypto.unprotect(backup, password, 'backup');
          try {
            final accounts = await decodeVault(bytes);
            _guard(generation);
            return accounts;
          } finally {
            wipeBytes(bytes);
          }
        } catch (_) {
          _guard(generation);
          discardPendingBackup();
          throw const VaultException(VaultProblem.backup);
        }
      });

  Future<void> restore(Iterable<VaultAccount> validated) =>
      _operation((generation) async {
        final key = _copySessionKey();
        try {
          final snapshot = validated is VaultSnapshot
              ? validated
              : VaultSnapshot(validated);
          final encrypted = await _encodeAndSeal(snapshot, key, _vaultId!);
          _guard(generation);
          await _store.writeSnapshot(encrypted);
          _guard(generation);
          controller!.replaceFromStorage(
            snapshot.accounts,
            categories: snapshot.categories,
            services: snapshot.services,
          );
          _pendingBackup = null;
        } finally {
          wipeBytes(key);
        }
      });

  void lifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        if (_backgroundSince != null) return;
        _backgroundSince = _clock.elapsedMilliseconds;
        if (autoLockSeconds == 0) {
          lock();
        } else {
          _lockTimer = Timer(Duration(seconds: autoLockSeconds), lock);
        }
      case AppLifecycleState.resumed:
        final since = _backgroundSince;
        _backgroundSince = null;
        _lockTimer?.cancel();
        if (since != null &&
            _clock.elapsedMilliseconds - since >= autoLockSeconds * 1000) {
          lock();
        }
      case AppLifecycleState.detached:
        lock();
      case AppLifecycleState.inactive:
        break;
    }
  }

  void lock() {
    if (busy) unawaited(device.cancelBiometrics().catchError((Object _) {}));
    _generation++;
    final key = _key;
    if (key != null) wipeBytes(key);
    _key = null;
    _header = null;
    _vaultId = null;
    final closing = controller;
    if (closing != null) {
      // Flutter's decoded image cache is shared across routes.
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
    }
    closing?.dispose();
    controller = null;
    _refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    _lockTimer?.cancel();
    _retryTimer?.cancel();
    lock();
    super.dispose();
  }
}
