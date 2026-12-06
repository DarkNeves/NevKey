import 'dart:async';
import 'dart:typed_data';

import 'package:nevkey/core/platform/vault_platform.dart';

class MemoryVault implements VaultStore, VaultDevice {
  StoredVault? row;
  Uint8List? backup;
  Uint8List? key;
  bool failWrite = false;
  Completer<void>? holdWrite;
  final writing = Completer<void>();

  @override
  Future<StoredVault?> read() async => row;

  @override
  Future<void> create(Uint8List header, Uint8List snapshot) async {
    if (row != null) throw StateError('already created');
    row = (header: header, snapshot: snapshot, biometrics: null);
  }

  @override
  Future<void> writeSnapshot(Uint8List snapshot) async {
    if (!writing.isCompleted) writing.complete();
    await holdWrite?.future;
    if (failWrite) throw StateError('write interrupted');
    final before = row!;
    row = (
      header: before.header,
      snapshot: snapshot,
      biometrics: before.biometrics,
    );
  }

  @override
  Future<void> writeHeader(Uint8List header) async {
    if (failWrite) throw StateError('write interrupted');
    final before = row!;
    row = (
      header: header,
      snapshot: before.snapshot,
      biometrics: before.biometrics,
    );
  }

  @override
  Future<void> writeBiometrics(Uint8List? envelope) async {
    final before = row!;
    row = (
      header: before.header,
      snapshot: before.snapshot,
      biometrics: envelope,
    );
  }

  @override
  Future<bool> biometricAvailable() async => true;

  @override
  Future<Uint8List> wrapWithBiometrics(Uint8List bytes) async {
    key = Uint8List.fromList(bytes);
    return Uint8List.fromList([1]);
  }

  @override
  Future<Uint8List> unwrapWithBiometrics(Uint8List envelope) async =>
      Uint8List.fromList(key ?? (throw StateError('invalidated')));

  @override
  Future<void> deleteBiometricKey() async => key = null;

  @override
  Future<void> cancelBiometrics() async {}

  @override
  Future<bool> exportBackup(Uint8List bytes) async {
    backup = bytes;
    return true;
  }

  @override
  Future<Uint8List?> importBackup() async => backup;
}
