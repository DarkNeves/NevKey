import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/features/vault/logo_discovery.dart';
import 'package:nevkey/features/vault/logo_image.dart';
import 'package:nevkey/features/vault/service_catalog.dart';
import 'package:nevkey/features/vault/service_host.dart';

import 'support/sample_logo.dart';

class _LiveHttpOverrides extends HttpOverrides {}

class _Transport implements LogoTransport {
  _Transport({
    this.ip = '93.184.216.34',
    this.redirect,
    this.contentType = 'image/png',
    this.resolveGate,
  });

  final String ip;
  final String? redirect;
  final String contentType;
  final Future<void>? resolveGate;
  final hosts = <String>[];
  final requests = <(Uri, String)>[];

  @override
  Future<List<InternetAddress>> resolve(String host) async {
    hosts.add(host);
    await resolveGate;
    return [InternetAddress(ip)];
  }

  @override
  Future<LogoReply> get(Uri uri, InternetAddress address) async {
    requests.add((uri, address.address));
    if (requests.length == 1 && redirect != null) {
      return (
        status: 302,
        bytes: Uint8List(0),
        contentType: null,
        location: redirect,
      );
    }
    return (
      status: 200,
      bytes: sampleLogo(),
      contentType: contentType,
      location: null,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'todos os logotipos associados decodificam a partir do pacote',
    () async {
      final assetManifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final bundled = assetManifest
          .listAssets()
          .where(
            (path) =>
                RegExp(r'^assets/brands/[^/]+\.(svg|png)$').hasMatch(path),
          )
          .toSet();
      final associated = ServiceCatalog.withLogos
          .map((service) => ServiceCatalog.assetFor(service.id)!)
          .toSet();
      expect(bundled, associated);
      expect(associated, hasLength(ServiceCatalog.withLogos.length));
      for (final asset in associated) {
        if (asset.endsWith('.svg')) {
          final decoded = await vg.loadPicture(SvgAssetLoader(asset), null);
          expect(decoded.size.isEmpty, isFalse, reason: asset);
          decoded.picture.dispose();
        } else {
          final data = await rootBundle.load(asset);
          final codec = await ui.instantiateImageCodec(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
          try {
            final frame = await codec.getNextFrame();
            expect(frame.image.width, greaterThan(0), reason: asset);
            frame.image.dispose();
          } finally {
            codec.dispose();
          }
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  test('cancelar uma resolução pendente impede a requisição HTTP', () async {
    final gate = Completer<void>();
    final transport = _Transport(resolveGate: gate.future);
    final cancellation = LogoCancellation();
    final lookup = LogoDiscovery(transport)
        .find('servico.example', cancellation: cancellation);
    expect(transport.hosts, ['servico.example']);
    cancellation.cancel();
    gate.complete();
    expect(await lookup, isNull);
    expect(transport.requests, isEmpty);
  });

  test('Amazon é reconhecida offline por nome e domínio brasileiro', () {
    expect(ServiceCatalog.identify(name: 'AMAZON BRASIL')?.id, 'amazon');
    expect(
      ServiceCatalog.identify(website: 'https://www.amazon.com.br/loja')?.id,
      'amazon',
    );
    expect(
      ServiceCatalog.identify(name: 'Amazon', website: 'instagram.com'),
      isNull,
    );
    expect(ServiceCatalog.mark('amazon'), isNotNull);
    expect(ServiceCatalog.withLogos.length, greaterThanOrEqualTo(120));
  });

  test(
    'catálogo ampliado preserva identidade offline e evita IDs repetidos',
    () {
      expect(ServiceCatalog.all.length, greaterThanOrEqualTo(1000));
      expect(
        ServiceCatalog.all.map((service) => service.id).toSet(),
        hasLength(ServiceCatalog.all.length),
      );
      expect(ServiceCatalog.withLogos.length, greaterThan(809));
      expect(ServiceCatalog.mark('govbr')?.assetExtension, 'png');
      expect(
        ServiceCatalog.identify(website: 'https://sso.acesso.gov.br')?.id,
        'govbr',
      );
      expect(ServiceCatalog.identify(name: 'Microsoft Outlook')?.id, 'outlook');
      expect(ServiceCatalog.identify(website: 'hotmail.com')?.id, 'outlook');
      expect(
        ServiceCatalog.identify(name: 'Centro de Integração Empresa Escola')
            ?.id,
        'ciee',
      );
      expect(ServiceCatalog.identify(website: 'web.ciee.org.br')?.id, 'ciee');
      expect(
        ServiceCatalog.search('mercado livre').map((service) => service.id),
        contains('mercadolivre'),
      );
    },
  );

  test(
    'correspondências aproximadas ficam locais e conflitos têm sugestões',
    () {
      const examples = {
        'Alelo': 'alelo',
        'Meu Alelo': 'alelo',
        'Alalo': 'alelo',
        'alelo.com.br': 'alelo',
        'SENAC': 'senac',
        'Senac RR': 'senac',
        'C-I-E-E': 'ciee',
        'Outlook': 'outlook',
        'Outlok': 'outlook',
        'insta': 'instagram',
        'Serviço Nacional de Aprendizagem Industrial': 'senai',
      };
      for (final example in examples.entries) {
        expect(
          ServiceCatalog.identify(name: example.key)?.id,
          example.value,
          reason: example.key,
        );
      }
      expect(ServiceCatalog.publicSite(name: 'Alalo'), isNull);
      expect(ServiceCatalog.suggestions('free').length, greaterThan(1));
      expect(
        ServiceCatalog.brandingSuggestions(
          name: 'Instagram',
          website: 'facebook.com',
        ).map((entry) => entry.id),
        containsAll(['instagram', 'facebook']),
      );
      expect(
        ServiceCatalog.identify(name: 'instagram', website: 'servico.example'),
        isNull,
      );
    },
  );

  test('consulta real ao favicon público da Amazon Brasil', () async {
    final logo = await HttpOverrides.runWithHttpOverrides(
      () => const LogoDiscovery.direct().find('www.amazon.com.br'),
      _LiveHttpOverrides(),
    );
    expect(logo, isNotNull);
    expect(LogoImage.fromPng(logo!.bytes).bytes.length, greaterThan(64));
  }, skip: Platform.environment['NEVKEY_LIVE_LOGO_TEST'] != '1');

  test(
    'localiza marcas por alias, URL e nome e preserva entradas ambíguas',
    () {
      expect(ServiceCatalog.identify(name: '  Git Hub  ')?.id, 'github');
      expect(
        ServiceCatalog.identify(name: 'https://help.instagram.com/pagina')?.id,
        'instagram',
      );
      expect(ServiceCatalog.identify(name: 'Nu Pagamentos')?.id, 'nubank');
      expect(ServiceCatalog.identify(name: 'Banco do Brasil')?.id, 'bb');
      expect(ServiceCatalog.identify(name: 'Google Mail')?.id, 'gmail');
      expect(
        ServiceCatalog.identify(name: 'Instagram', website: 'facebook.com'),
        isNull,
      );
      expect(
        ServiceCatalog.identify(name: 'instagram.com.servico.example'),
        isNull,
      );
      expect(ServiceCatalog.identify(name: 'Google'), isNull);
      expect(ServiceCatalog.identify(name: 'BB'), isNull);
      expect(ServiceCatalog.withLogos.length, greaterThanOrEqualTo(25));
    },
  );

  test('limita descoberta ao domínio confirmado, porta padrão e DNS público fixado', () async {
    final transport = _Transport(redirect: '/marca.png');
    final discovery = LogoDiscovery(transport);
    expect(
      await discovery.find('https://servico.example/a?conta=descarte#parte'),
      isNotNull,
    );
    expect(transport.hosts, ['servico.example']);
    expect(transport.requests.map((entry) => entry.$1.path), [
      '/favicon.png',
      '/marca.png',
    ]);
    expect(
      transport.requests.every(
        (entry) => !entry.$1.hasQuery && entry.$2 == transport.ip,
      ),
      isTrue,
    );
    expect(publicServiceHost('https://nome@servico.example'), isNull);
    expect(publicServiceHost('https://servico.example:444'), isNull);
    for (final ip in [
      '127.0.0.1',
      '10.0.0.2',
      '100.64.1.2',
      '169.254.1.1',
      '::1',
      'fc00::1',
      '::ffff:192.168.1.1',
    ]) {
      final private = _Transport(ip: ip);
      expect(await LogoDiscovery(private).find('servico.example'), isNull);
      expect(private.requests, isEmpty);
    }
    for (final url in [
      'http://servico.example/icon.png',
      '//outro.example/icon.png',
      '/icon.png?x=1',
    ]) {
      final redirected = _Transport(redirect: url);
      expect(await LogoDiscovery(redirected).find('servico.example'), isNull);
      expect(redirected.requests, hasLength(1));
    }
  });

  test(
    'valida PNG real e rejeita SVG ativo, truncamento e dados extras',
    () async {
      expect(LogoImage.fromPng(sampleLogo()).bytes, sampleLogo());
      expect(
        () => LogoImage.fromPng(
          Uint8List.fromList('<svg><script/></svg>'.codeUnits),
        ),
        throwsFormatException,
      );
      expect(
        () => LogoImage.fromPng(sampleLogo()..[24] = 17),
        throwsFormatException,
      );
      expect(
        () => LogoImage.fromPng(Uint8List.fromList([...sampleLogo(), 0])),
        throwsFormatException,
      );
      final svgMime = _Transport(contentType: 'image/svg+xml');
      expect(await LogoDiscovery(svgMime).find('servico.example'), isNull);
    },
  );
}
