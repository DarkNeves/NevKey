import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/vault/logo_discovery.dart';

import 'support/sample_logo.dart';

class _Provider implements LogoTransport {
  _Provider({this.license = 'CC0', this.unavailable = false});

  static const assetHost = 'upload.wikimedia.org';
  final String license;
  final bool unavailable;
  final requests = <Uri>[];

  @override
  Future<List<InternetAddress>> resolve(String host) async => [
    InternetAddress('93.184.216.34'),
  ];

  @override
  Future<LogoReply> get(Uri uri, InternetAddress address) async {
    requests.add(uri);
    if (uri.host == 'commons.wikimedia.org') {
      if (unavailable) throw const SocketException('Indisponível');
      final data = {
        'query': {
          'pages': [
            {
              'title': 'File:Alelo logo.png',
              'imageinfo': [
                {
                  'thumburl': 'https://$assetHost/wikipedia/commons/logo.png',
                  'extmetadata': {
                    'LicenseShortName': {'value': license},
                  },
                },
              ],
            },
          ],
        },
      };
      return (
        status: 200,
        bytes: Uint8List.fromList(utf8.encode(jsonEncode(data))),
        contentType: 'application/json',
        location: null,
      );
    }
    if (uri.host == assetHost) {
      return (
        status: 200,
        bytes: sampleLogo(),
        contentType: 'image/png',
        location: null,
      );
    }
    return (
      status: 404,
      bytes: Uint8List(0),
      contentType: null,
      location: null,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'busca manual consulta o domínio e oferece origem alternativa elegível',
    () async {
      final provider = _Provider();
      final results = await LogoDiscovery(provider).findCandidates(
        'https://alelo.example/privado?conta=oculta#fragmento',
        catalogName: 'Alelo',
      );
      expect(results.single.source, LogoSource.commons);
      expect(results.single.image.bytes, sampleLogo());
      expect(provider.requests.first.host, 'alelo.example');
      final api = provider.requests.singleWhere(
        (url) => url.host == 'commons.wikimedia.org',
      );
      expect(api.path, '/w/api.php');
      expect(api.queryParameters['gsrsearch'], 'intitle:"Alelo" logo');
      expect(
        provider.requests.any((url) => url.toString().contains('oculta')),
        isFalse,
      );
    },
  );

  test('consulta automática não acessa fonte alternativa', () async {
    final provider = _Provider();
    expect(await LogoDiscovery(provider).find('alelo.example'), isNull);
    expect(provider.requests.map((url) => url.host).toSet(), {'alelo.example'});
  });

  test(
    'trata cancelamento, falha externa e metadados de licença incompatíveis',
    () async {
      final cancelled = LogoCancellation()..cancel();
      final provider = _Provider();
      expect(
        await LogoDiscovery(provider).findCandidates(
          'alelo.example',
          catalogName: 'Alelo',
          cancellation: cancelled,
        ),
        isEmpty,
      );
      expect(provider.requests, isEmpty);

      final restricted = _Provider(license: 'CC BY-SA 4.0');
      expect(
        await LogoDiscovery(restricted)
            .findCandidates('alelo.example', catalogName: 'Alelo'),
        isEmpty,
      );
      expect(
        restricted.requests.any((url) => url.host == _Provider.assetHost),
        isFalse,
      );

      final failed = _Provider(unavailable: true);
      expect(
        await LogoDiscovery(failed)
            .findCandidates('alelo.example', catalogName: 'Alelo'),
        isEmpty,
      );
    },
  );
}
