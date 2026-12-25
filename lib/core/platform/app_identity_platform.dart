import 'package:flutter/services.dart';

import '../design_system/nev_brand.dart';

abstract final class AppIdentityPlatform {
  static const _channel = MethodChannel('br.com.nevkey/identity');

  static Future<NevAppIcon> icon() async {
    final value = await _channel.invokeMethod<String>('getIcon');
    return NevAppIcon.values.byName(value ?? '');
  }

  static Future<void> setIcon(NevAppIcon icon) =>
      _channel.invokeMethod<void>('setIcon', icon.name);

  static Future<String?> version() => _channel.invokeMethod<String>('version');

  static Future<void> openBrowser(Uri url) =>
      _channel.invokeMethod<void>('openBrowser', url.toString());
}
