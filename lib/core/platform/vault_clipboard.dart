import 'package:flutter/services.dart';

class VaultClipboard {
  const VaultClipboard({this.seconds = 30});

  final int seconds;
  static const _channel = MethodChannel('br.com.nevkey/clipboard');

  Future<void> copy(String value) =>
      _channel.invokeMethod<void>('copy', {'value': value, 'seconds': seconds});
}
