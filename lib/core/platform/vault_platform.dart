import 'package:flutter/services.dart';

typedef StoredVault = ({
  Uint8List header,
  Uint8List snapshot,
  Uint8List? biometrics,
});

abstract interface class VaultStore {
  Future<StoredVault?> read();
  Future<void> create(Uint8List header, Uint8List snapshot);
  Future<void> writeSnapshot(Uint8List snapshot);
  Future<void> writeHeader(Uint8List header);
  Future<void> writeBiometrics(Uint8List? envelope);
}

abstract interface class VaultDevice {
  Future<bool> biometricAvailable();
  Future<Uint8List> wrapWithBiometrics(Uint8List key);
  Future<Uint8List> unwrapWithBiometrics(Uint8List envelope);
  Future<void> deleteBiometricKey();
  Future<void> cancelBiometrics();
  Future<bool> exportBackup(Uint8List bytes);
  Future<Uint8List?> importBackup();
}

class AndroidVaultPlatform implements VaultStore, VaultDevice {
  const AndroidVaultPlatform();
  static const _channel = MethodChannel('br.com.nevkey/vault');

  @override
  Future<StoredVault?> read() async {
    final row = await _channel.invokeMapMethod<String, Uint8List>('read');
    if (row == null) return null;
    return (
      header: row['header']!,
      snapshot: row['snapshot']!,
      biometrics: row['biometrics'],
    );
  }

  @override
  Future<void> create(Uint8List header, Uint8List snapshot) =>
      _channel.invokeMethod('create', {'header': header, 'snapshot': snapshot});
  @override
  Future<void> writeSnapshot(Uint8List snapshot) =>
      _channel.invokeMethod('snapshot', snapshot);
  @override
  Future<void> writeHeader(Uint8List header) =>
      _channel.invokeMethod('header', header);
  @override
  Future<void> writeBiometrics(Uint8List? envelope) =>
      _channel.invokeMethod('biometrics', envelope);
  @override
  Future<bool> biometricAvailable() async =>
      await _channel.invokeMethod<bool>('biometricAvailable') ?? false;
  @override
  Future<Uint8List> wrapWithBiometrics(Uint8List key) async =>
      (await _channel.invokeMethod<Uint8List>('biometricWrap', key))!;
  @override
  Future<Uint8List> unwrapWithBiometrics(Uint8List envelope) async {
    final key = await _channel.invokeMethod<Uint8List>(
      'biometricUnwrap',
      envelope,
    );
    return Uint8List.fromList(key!);
  }

  @override
  Future<void> deleteBiometricKey() => _channel.invokeMethod('biometricDelete');
  @override
  Future<void> cancelBiometrics() => _channel.invokeMethod('biometricCancel');
  @override
  Future<bool> exportBackup(Uint8List bytes) async =>
      await _channel.invokeMethod<bool>('export', bytes) ?? false;
  @override
  Future<Uint8List?> importBackup() =>
      _channel.invokeMethod<Uint8List>('import');
}
