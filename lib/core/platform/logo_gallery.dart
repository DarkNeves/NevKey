import 'package:flutter/services.dart';

class LogoGallery {
  const LogoGallery();

  static const _channel = MethodChannel('br.com.nevkey/logo-picker');

  Future<Uint8List?> pick() => _channel.invokeMethod<Uint8List>('pick');
}
