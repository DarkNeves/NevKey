import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'logo_image.dart';
import 'service_host.dart';

typedef LogoReply = ({
  int status,
  Uint8List bytes,
  String? contentType,
  String? location,
});

/// An approved adapter must use the supplied address with TLS validated for
/// uri.host, bound its response before buffering, and disable auto-redirects.
abstract interface class LogoTransport {
  Future<List<InternetAddress>> resolve(String host);
  Future<LogoReply> get(Uri uri, InternetAddress address);
}

class LogoDiscovery {
  const LogoDiscovery(this._transport);

  final LogoTransport _transport;

  Future<LogoImage?> find(String input) async {
    final host = publicServiceHost(input);
    if (host == null) return null;
    final elapsed = Stopwatch()..start();
    const timeout = Duration(seconds: 6);
    try {
      final addresses = await _transport.resolve(host).timeout(timeout);
      if (addresses.isEmpty || !addresses.every(_isPublic)) return null;
      for (final endpoint in [
        '/favicon.png',
        '/apple-touch-icon.png',
        '/favicon.ico',
      ]) {
        var uri = Uri.https(host, endpoint);
        for (var hop = 0; hop <= 2; hop++) {
          final left = timeout - elapsed.elapsed;
          if (left <= Duration.zero) return null;
          final reply = await _transport
              .get(uri, addresses.first)
              .timeout(left);
          if (const [301, 302, 303, 307, 308].contains(reply.status)) {
            final next = reply.location == null
                ? null
                : uri.resolve(reply.location!);
            if (next == null ||
                next.scheme != 'https' ||
                next.host != host ||
                next.userInfo.isNotEmpty ||
                next.hasPort ||
                next.hasQuery ||
                next.hasFragment ||
                next.path.length > 256 ||
                next.path.contains('\\')) {
              return null;
            }
            uri = next;
            continue;
          }
          if (reply.status == 200 &&
              reply.contentType?.split(';').first.trim().toLowerCase() ==
                  'image/png') {
            return LogoImage.fromPng(reply.bytes);
          }
          break;
        }
      }
    } catch (_) {
      // Provider failures are deliberately generic and carry no account data.
      return null;
    }
    return null;
  }

  bool _isPublic(InternetAddress address) {
    final bytes = address.rawAddress;
    if (bytes.length == 16) {
      return bytes[0] & 0xe0 == 0x20 &&
          !(bytes[0] == 0x20 && bytes[1] == 0x02) &&
          !(bytes[0] == 0x20 &&
              bytes[1] == 0x01 &&
              (bytes[2] < 2 || (bytes[2] == 0x0d && bytes[3] == 0xb8)));
    }
    final a = bytes[0], b = bytes[1], c = bytes[2];
    return a > 0 &&
        a < 224 &&
        a != 10 &&
        a != 127 &&
        !(a == 100 && b >= 64 && b < 128) &&
        !(a == 169 && b == 254) &&
        !(a == 172 && b >= 16 && b <= 31) &&
        !(a == 192 && (b == 168 || b == 0 || (b == 88 && c == 99))) &&
        !(a == 198 && (b == 18 || b == 19 || (b == 51 && c == 100))) &&
        !(a == 203 && b == 0 && c == 113);
  }
}

/// Release has no transport. An isolated harness can supply simulated replies.
class LogoLookupScope extends InheritedWidget {
  const LogoLookupScope({
    super.key,
    required this.discovery,
    required this.enabled,
    required super.child,
  });

  final LogoDiscovery? discovery;
  final bool enabled;

  static LogoLookupScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LogoLookupScope>();

  @override
  bool updateShouldNotify(LogoLookupScope oldWidget) =>
      discovery != oldWidget.discovery || enabled != oldWidget.enabled;
}
