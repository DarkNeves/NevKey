import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'logo_image.dart';
import 'service_host.dart';
import 'pinned_logo_transport.dart';
import 'public_logo_image.dart';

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

class LogoCancellation {
  bool _cancelled = false;
  final _listeners = <void Function()>{};

  bool get cancelled => _cancelled;

  void Function() onCancel(void Function() listener) {
    if (_cancelled) {
      listener();
      return () {};
    }
    _listeners.add(listener);
    return () => _listeners.remove(listener);
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    for (final listener in _listeners.toList()) {
      listener();
    }
    _listeners.clear();
  }
}

class LogoDiscovery {
  const LogoDiscovery(this._transport);
  const LogoDiscovery.direct() : _transport = null;

  final LogoTransport? _transport;

  Future<LogoImage?> find(
    String input, {
    LogoCancellation? cancellation,
  }) async {
    final host = publicServiceHost(input);
    if (host == null) return null;
    final token = cancellation ?? LogoCancellation();
    final transport = _transport ?? PinnedLogoTransport(token);
    final live = _transport == null;
    final elapsed = Stopwatch()..start();
    const timeout = Duration(seconds: 7);
    try {
      if (token.cancelled) return null;
      final addresses = await transport.resolve(host).timeout(timeout);
      if (token.cancelled || addresses.isEmpty || !addresses.every(_isPublic)) {
        return null;
      }
      final address = addresses.firstWhere(
        (candidate) => candidate.type == InternetAddressType.IPv4,
        orElse: () => addresses.first,
      );
      Uri? checked(Uri base, String? location) {
        if (location == null ||
            location.length > 256 ||
            location.contains(RegExp(r'[\\\x00-\x1f\x7f]'))) {
          return null;
        }
        final next = base.resolve(location);
        if (next.scheme != 'https' ||
            next.host != host ||
            next.userInfo.isNotEmpty ||
            next.hasPort ||
            next.hasQuery ||
            next.hasFragment ||
            next.path.length > 256) {
          return null;
        }
        return next;
      }

      Future<LogoReply?> load(Uri uri) async {
        for (var hop = 0; hop <= 2; hop++) {
          final left = timeout - elapsed.elapsed;
          if (token.cancelled || left <= Duration.zero) return null;
          final reply = await transport.get(uri, address).timeout(left);
          if (token.cancelled) return null;
          if (const [301, 302, 303, 307, 308].contains(reply.status)) {
            final next = checked(uri, reply.location);
            if (next == null) {
              throw StateError('Logo redirect leaves the approved origin');
            }
            uri = next;
            continue;
          }
          return reply.status == 200 ? reply : null;
        }
        return null;
      }

      Future<LogoImage?> image(Uri uri) async {
        try {
          final result = await load(uri);
          final type = result?.contentType
              ?.split(';')
              .first
              .trim()
              .toLowerCase();
          if (result == null || token.cancelled) return null;
          if (!live) {
            return type == 'image/png' ? LogoImage.fromPng(result.bytes) : null;
          }
          if (!const {
            'image/png',
            'image/x-icon',
            'image/vnd.microsoft.icon',
            'image/jpeg',
            'image/webp',
            'application/octet-stream',
          }.contains(type)) {
            return null;
          }
          final normalized = await normalizePublicLogo(result.bytes);
          return token.cancelled ? null : normalized;
        } on FormatException {
          return null;
        }
      }

      final endpoints = live
          ? ['/favicon.ico', '/apple-touch-icon.png', '/favicon.png']
          : ['/favicon.png', '/apple-touch-icon.png', '/favicon.ico'];
      for (final endpoint in endpoints) {
        final icon = await image(Uri.https(host, endpoint));
        if (icon != null) return icon;
      }
      if (!live || token.cancelled) return null;
      final origin = Uri.https(host, '/');
      final home = await load(origin);
      if (home == null ||
          !(home.contentType?.startsWith('text/html') ?? false)) {
        return null;
      }
      final markup = utf8.decode(
        home.bytes.take(64 * 1024).toList(),
        allowMalformed: true,
      );
      final links = _logoLinks(markup).take(12).toList(growable: false);
      for (final link in links.where((link) => !link.manifest).take(4)) {
        final uri = checked(origin, link.href);
        if (uri == null) continue;
        final icon = await image(uri);
        if (icon != null) return icon;
      }
      final manifest = links.where((link) => link.manifest).firstOrNull;
      final manifestUri = checked(origin, manifest?.href);
      if (manifestUri != null) {
        final response = await load(manifestUri);
        if (response != null &&
            response.bytes.length <= 48 * 1024 &&
            (response.contentType?.contains('json') ?? false)) {
          final json = jsonDecode(utf8.decode(response.bytes));
          if (json is Map && json['icons'] is List) {
            for (final item in (json['icons'] as List).take(4)) {
              if (item is! Map || item['src'] is! String) continue;
              final uri = checked(manifestUri, item['src'] as String);
              if (uri == null) continue;
              final icon = await image(uri);
              if (icon != null) return icon;
            }
          }
        }
      }
    } catch (_) {
      // Provider failures are deliberately generic and carry no account data.
    } finally {
      if (live) token.cancel();
    }
    return null;
  }

  Iterable<({bool manifest, String href})> _logoLinks(String html) sync* {
    final elements = RegExp(r'<link\b[^>]{0,768}>', caseSensitive: false);
    final attributes = RegExp(
      r"""\b(rel|href)\s*=\s*(?:"([^"]{0,256})"|'([^']{0,256})'|([^\s>]{1,256}))""",
      caseSensitive: false,
    );
    for (final element in elements.allMatches(html).take(80)) {
      final values = {
        for (final attr in attributes.allMatches(element[0]!))
          attr[1]!.toLowerCase(): attr[2] ?? attr[3] ?? attr[4]!,
      };
      final rel =
          values['rel']?.toLowerCase().split(RegExp(r'\s+')) ?? const [];
      final href = values['href'];
      if (href != null &&
          (rel.contains('icon') ||
              rel.contains('apple-touch-icon') ||
              rel.contains('manifest'))) {
        yield (manifest: rel.contains('manifest'), href: href);
      }
    }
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

/// The active session gates the optional direct or simulated transport.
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
