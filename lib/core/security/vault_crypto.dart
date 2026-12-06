import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

void wipeBytes(Uint8List bytes) => bytes.fillRange(0, bytes.length, 0);

/// Version 1 always uses this profile. New profiles require an explicit reader.
class VaultCrypto {
  const VaultCrypto({this.memoryKiB = 65536, this.iterations = 3});
  final int memoryKiB;
  final int iterations;
  static const maxPayloadBytes = 12 * 1024 * 1024;
  static const maxFileBytes = 17 * 1024 * 1024;
  static const _overhead = 28;

  Uint8List randomBytes(int size) {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(size, (_) => random.nextInt(256)));
  }

  bool validNewPassword(String value) =>
      value.runes.length >= 12 && utf8.encode(value).length <= 1024;

  Future<Uint8List> protect(
    Uint8List payload,
    String password, {
    required String purpose,
    required String vaultId,
  }) async {
    _validatePassword(password);
    if (payload.length > maxPayloadBytes) throw const FormatException();
    final salt = randomBytes(16);
    final profile = (memoryKiB, iterations);
    final aad = _passwordAad(purpose, vaultId, salt, profile);
    final key = await _derive(password, salt, profile);
    try {
      final blob = await seal(payload, key, aad);
      return Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'v': 1,
            'type': purpose,
            'id': vaultId,
            'salt': base64Encode(salt),
            'm': memoryKiB,
            't': iterations,
            'p': 1,
            'sealed': base64Encode(blob),
          }),
        ),
      );
    } finally {
      wipeBytes(key);
    }
  }

  ({String id, Uint8List salt, Uint8List blob}) inspect(
    Uint8List source,
    String purpose,
  ) {
    final limit = purpose == 'vault' ? 4096 : maxFileBytes;
    if (source.isEmpty || source.length > limit) throw const FormatException();
    final data = jsonDecode(utf8.decode(source));
    if (data is! Map<String, dynamic> ||
        data['v'] != 1 ||
        data['type'] != purpose ||
        data['m'] != memoryKiB ||
        data['t'] != iterations ||
        data['p'] != 1 ||
        data['id'] is! String ||
        data['salt'] is! String ||
        data['sealed'] is! String) {
      throw const FormatException();
    }
    final id = data['id'] as String;
    final salt = base64Decode(data['salt'] as String);
    final blob = base64Decode(data['sealed'] as String);
    if (id.length != 24 ||
        base64Decode(id).length != 16 ||
        salt.length != 16 ||
        blob.length < _overhead ||
        blob.length > maxPayloadBytes + _overhead ||
        (purpose == 'vault' && blob.length != 32 + _overhead)) {
      throw const FormatException();
    }
    return (id: id, salt: salt, blob: blob);
  }

  Future<Uint8List> unprotect(
    Uint8List source,
    String password,
    String purpose,
  ) async {
    _validatePassword(password);
    final envelope = inspect(source, purpose);
    final profile = (memoryKiB, iterations);
    final key = await _derive(password, envelope.salt, profile);
    try {
      return await open(
        envelope.blob,
        key,
        _passwordAad(purpose, envelope.id, envelope.salt, profile),
      );
    } finally {
      wipeBytes(key);
    }
  }

  static void _validatePassword(String value) {
    if (value.isEmpty || utf8.encode(value).length > 1024) {
      throw const FormatException();
    }
  }

  static String _passwordAad(
    String purpose,
    String id,
    Uint8List salt,
    (int, int) profile,
  ) =>
      'NevKey/$purpose/v1/$id/${base64Encode(salt)}/${profile.$1}/${profile.$2}/1';

  static Future<Uint8List> _derive(
    String password,
    Uint8List salt,
    (int, int) profile,
  ) => Isolate.run(() async {
    final input = Uint8List.fromList(utf8.encode(password));
    final secret = SecretKeyData(input, overwriteWhenDestroyed: true);
    try {
      final derived = await Argon2id(
        parallelism: 1,
        memory: profile.$1,
        iterations: profile.$2,
        hashLength: 32,
      ).deriveKey(secretKey: secret, nonce: salt);
      try {
        return Uint8List.fromList(await derived.extractBytes());
      } finally {
        derived.destroy();
      }
    } finally {
      secret.destroy();
      wipeBytes(input);
    }
  });

  Future<Uint8List> seal(Uint8List data, Uint8List key, String aad) {
    final nonce = randomBytes(12);
    return Isolate.run(() async {
      final secret = SecretKeyData(key, overwriteWhenDestroyed: true);
      try {
        final box = await AesGcm.with256bits().encrypt(
          data,
          secretKey: secret,
          nonce: nonce,
          aad: utf8.encode(aad),
        );
        return Uint8List.fromList(box.concatenation());
      } finally {
        secret.destroy();
      }
    });
  }

  Future<Uint8List> open(Uint8List data, Uint8List key, String aad) =>
      Isolate.run(() async {
        if (data.length < _overhead ||
            data.length > maxPayloadBytes + _overhead) {
          throw const FormatException();
        }
        final secret = SecretKeyData(key, overwriteWhenDestroyed: true);
        try {
          final box = SecretBox.fromConcatenation(
            data,
            nonceLength: 12,
            macLength: 16,
          );
          return Uint8List.fromList(
            await AesGcm.with256bits().decrypt(
              box,
              secretKey: secret,
              aad: utf8.encode(aad),
            ),
          );
        } finally {
          secret.destroy();
        }
      });
}
