import 'package:flutter/services.dart';

class VaultClipboard {
  const VaultClipboard();

  static const _channel = MethodChannel('br.com.nevkey/clipboard');

  Future<void> copy(String value) => _channel.invokeMethod<void>('copy', value);
}
