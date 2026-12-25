import 'dart:io';
import 'dart:typed_data';

import 'logo_discovery.dart';

/// All sockets connect to the checked IP while TLS still verifies uri.host.
class PinnedLogoTransport implements LogoTransport {
  PinnedLogoTransport(this._cancellation, {this.commons = false});

  static const maxResponseBytes = 256 * 1024;
  final LogoCancellation _cancellation;
  final bool commons;

  @override
  Future<List<InternetAddress>> resolve(String host) =>
      InternetAddress.lookup(host);

  @override
  Future<LogoReply> get(Uri uri, InternetAddress address) async {
    if (_cancellation.cancelled ||
        uri.scheme != 'https' ||
        uri.port != 443 ||
        uri.userInfo.isNotEmpty ||
        (uri.hasQuery &&
            !(commons &&
                uri.authority == 'commons.wikimedia.org' &&
                uri.path == '/w/api.php')) ||
        (commons &&
            !const {
              'commons.wikimedia.org',
              'upload.wikimedia.org',
            }.contains(uri.authority)) ||
        uri.hasFragment) {
      throw StateError('Logo request outside the approved origin');
    }
    final client = HttpClient()
      ..autoUncompress = false
      ..connectionTimeout = const Duration(seconds: 4);
    if (commons) {
      client.userAgent = 'NevKey/1.2 (https://github.com/DarkNeves/NevKey)';
    }
    client.findProxy = (_) => 'DIRECT';
    client.connectionFactory = (destination, proxyHost, proxyPort) async {
      if (_cancellation.cancelled ||
          proxyHost != null ||
          proxyPort != null ||
          destination.origin != uri.origin) {
        throw StateError('Logo socket outside the approved origin');
      }
      // A custom connection factory replaces the SDK's TLS setup as well.
      final tcp = await Socket.startConnect(address, 443);
      Socket? active;
      var aborted = false;
      final secured = tcp.socket.then<Socket>((socket) async {
        active = socket;
        if (aborted || _cancellation.cancelled) {
          socket.destroy();
          throw const SocketException('Logo connection cancelled');
        }
        try {
          final tls = await SecureSocket.secure(socket, host: destination.host);
          active = tls;
          if (aborted || _cancellation.cancelled) {
            tls.destroy();
            throw const SocketException('Logo connection cancelled');
          }
          return tls;
        } catch (_) {
          socket.destroy();
          rethrow;
        }
      });
      return ConnectionTask.fromSocket(secured, () {
        aborted = true;
        tcp.cancel();
        active?.destroy();
      });
    };
    final unlisten = _cancellation.onCancel(() => client.close(force: true));
    try {
      final request = await client.getUrl(uri);
      request.followRedirects = false;
      request.persistentConnection = false;
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
      request.headers.set(
        HttpHeaders.acceptHeader,
        'image/png,image/x-icon,image/vnd.microsoft.icon,image/webp,image/jpeg,text/html,application/json',
      );
      final response = await request.close();
      final type = response.headers.value(HttpHeaders.contentTypeHeader);
      final location = response.headers.value(HttpHeaders.locationHeader);
      final bytes = BytesBuilder(copy: false);
      if (response.statusCode == 200) {
        final encoding = response.headers.value(
          HttpHeaders.contentEncodingHeader,
        );
        if (encoding != null && encoding.toLowerCase() != 'identity') {
          throw const FormatException();
        }
        if (response.contentLength > maxResponseBytes) {
          throw const FormatException();
        }
        await for (final chunk in response) {
          if (_cancellation.cancelled ||
              bytes.length + chunk.length > maxResponseBytes) {
            throw const FormatException();
          }
          bytes.add(chunk);
        }
      }
      return (
        status: response.statusCode,
        bytes: bytes.takeBytes(),
        contentType: type,
        location: location,
      );
    } finally {
      unlisten();
      client.close(force: true);
    }
  }
}
