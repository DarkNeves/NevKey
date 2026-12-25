import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nevkey/app/nevkey_app.dart';
import 'package:nevkey/core/design_system/nev_brand.dart';
import 'package:nevkey/core/design_system/nev_brand_mark.dart';
import 'package:nevkey/core/design_system/nevkey_theme.dart';
import 'package:nevkey/core/platform/native_feedback.dart';
import 'package:nevkey/core/security/vault_session.dart';
import 'package:nevkey/features/settings/appearance_preferences.dart';
import 'package:nevkey/features/vault/vault_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_vault.dart';
import 'support/sample_vault.dart';

const _identity = MethodChannel('br.com.nevkey/identity');

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<(AppearancePreferences, VaultSession)> _launch(
  WidgetTester tester, {
  bool configured = false,
  bool unlocked = false,
  Map<String, Object> settings = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    AppearancePreferences.backdropKey: false,
    ...settings,
  });
  final preferences = AppearancePreferences(
    await SharedPreferences.getInstance(),
    feedback: const FlutterNativeFeedback(),
  );
  final memory = MemoryVault();
  final session = VaultSession(memory, memory)..configured = configured;
  if (unlocked) {
    session.controller = VaultController(sampleVaultAccounts(), (_) async {});
  }
  addTearDown(preferences.dispose);
  addTearDown(session.dispose);
  await tester.pumpWidget(
    NevKeyApp(preferences: preferences, session: session),
  );
  await tester.pumpAndSettle();
  return (preferences, session);
}

void main() {
  testWidgets('mostra os documentos e só conclui o aceite por ação explícita', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final (preferences, _) = await _launch(tester);
    final accepted = find.text('Li e aceito os Termos de Uso');
    expect(accepted, findsOneWidget);
    expect(preferences.acceptedDocuments, isFalse);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byKey(const ValueKey('master-password')), findsNothing);
    await _tap(tester, 'Termos de Uso');
    await tester.runAsync(() async => rootBundle.loadString('docs/TERMS.md'));
    await tester.pumpAndSettle();
    expect(find.text('Termos de Uso'), findsOneWidget);
    expect(find.text('Licença e direitos de terceiros'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(preferences.acceptedDocuments, isFalse);
    await _tap(tester, 'Li e aceito os Termos de Uso');
    expect(preferences.acceptedDocuments, isTrue);
    expect(find.byKey(const ValueKey('master-password')), findsOneWidget);
    final store = await SharedPreferences.getInstance();
    final record = jsonDecode(
      store.getString(AppearancePreferences.acceptanceKey)!,
    ) as Map<String, dynamic>;
    expect(record['version'], AppearancePreferences.institutionVersion);
    expect(DateTime.parse(record['acceptedAt'] as String).isUtc, isTrue);
    expect(preferences.onlineLogos, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('após autenticar, termos anteriores admitem acesso ao backup', (
    tester,
  ) async {
    final (preferences, _) = await _launch(
      tester,
      configured: true,
      unlocked: true,
      settings: {
        AppearancePreferences.acceptanceKey:
            '{"version":"1.1","acceptedAt":"2026-01-01T00:00:00Z"}',
        AppearancePreferences.noticeKey: '1.1',
        AppearancePreferences.themeKey: 'amoled',
        AppearancePreferences.accentKey: 'emerald',
      },
    );
    expect(preferences.shouldShowDocumentNotice, isTrue);
    expect(find.text('Documentos do NevKey'), findsOneWidget);
    await _tap(tester, 'Aviso de Privacidade');
    await tester.runAsync(() async => rootBundle.loadString('docs/PRIVACY.md'));
    await tester.pumpAndSettle();
    expect(find.text('Direitos e contato'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await _tap(tester, 'Agora não');
    expect(find.text('Seu cofre'), findsOneWidget);
    expect(preferences.shouldShowDocumentNotice, isFalse);
    expect(preferences.acceptedDocuments, isFalse);
    expect(preferences.value.theme.name, 'amoled');
    expect(preferences.value.accent.name, 'emerald');
    final store = await SharedPreferences.getInstance();
    final reopened = AppearancePreferences(
      store,
      feedback: const FlutterNativeFeedback(),
    );
    addTearDown(reopened.dispose);
    expect(reopened.shouldShowDocumentNotice, isFalse);
    expect(reopened.acceptedDocuments, isFalse);
    await _tap(tester, 'Configurações');
    await _tap(tester, 'Opções de segurança');
    expect(find.text('Exportar backup'), findsOneWidget);
  });

  testWidgets('apresenta as três artes e faz a solicitação ao Android', (
    tester,
  ) async {
    var selected = 'original';
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_identity, (call) async {
      calls.add(call.method);
      if (call.method == 'getIcon') return selected;
      if (call.method == 'setIcon') selected = call.arguments as String;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_identity, null));
    await _launch(
      tester,
      configured: true,
      unlocked: true,
      settings: {
        AppearancePreferences.noticeKey:
            AppearancePreferences.institutionVersion,
      },
    );
    await _tap(tester, 'Configurações');
    await _tap(tester, 'Personalização');
    await _tap(tester, 'Ícone do aplicativo');
    for (final icon in NevAppIcon.values) {
      expect(
        find.byWidgetPredicate(
          (widget) => widget is NevBrandMark && widget.icon == icon,
        ),
        findsWidgets,
      );
    }
    await _tap(tester, 'Branco');
    expect(selected, 'white');
    expect(calls, ['getIcon', 'setIcon']);
    expect(find.text('Branco'), findsOneWidget);
  });

  testWidgets('Sobre abre o GitHub oficial apenas após tocar no link', (
    tester,
  ) async {
    final opened = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_identity, (call) async {
      if (call.method == 'version') return '9.8.7+65';
      if (call.method == 'openBrowser') opened.add(call.arguments as String);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_identity, null));
    final (preferences, _) = await _launch(
      tester,
      configured: true,
      unlocked: true,
      settings: {
        AppearancePreferences.hapticsKey: false,
        AppearancePreferences.noticeKey:
            AppearancePreferences.institutionVersion,
      },
    );
    await _tap(tester, 'Configurações');
    await _tap(tester, 'Sobre o NevKey');
    expect(find.byType(NevBrandMark), findsOneWidget);
    expect(find.text('NevKey'), findsOneWidget);
    expect(find.text('Versão 9.8.7+65'), findsOneWidget);
    expect(find.text('Desenvolvido por Dark Neves'), findsOneWidget);
    expect(find.textContaining('Desenvolvido por InlitX.'), findsOneWidget);
    expect(find.text('Termos de Uso'), findsOneWidget);
    expect(find.text('Aviso de Privacidade'), findsOneWidget);
    expect(find.text('Créditos e licenças de terceiros'), findsOneWidget);
    for (final (theme, variant) in [
      (AppearanceTheme.light, 'black'),
      (AppearanceTheme.dark, 'white'),
      (AppearanceTheme.amoled, 'white'),
    ]) {
      await preferences.setTheme(theme);
      await tester.pumpAndSettle();
      final artwork = find.byWidgetPredicate(
        (widget) =>
            widget is SvgPicture &&
            widget.bytesLoader is SvgAssetLoader &&
            (widget.bytesLoader as SvgAssetLoader).assetName ==
                'assets/identity/github-invertocat-$variant.svg' &&
            widget.colorFilter == null,
      );
      expect(artwork, findsOneWidget);
      final size = tester.getSize(artwork);
      expect(size.height, NevSize.iconLarge);
      expect(size.aspectRatio, closeTo(98 / 96, .01));
    }
    expect(find.text('Streak no GitHub'), findsOneWidget);
    expect(find.text('Licença MIT'), findsOneWidget);
    expect(opened, isEmpty);
    await _tap(tester, 'Desenvolvido por Dark Neves');
    await _tap(tester, 'NevKey no GitHub');
    expect(opened, [
      'https://github.com/DarkNeves',
      'https://github.com/DarkNeves/NevKey',
    ]);
  });

  testWidgets('movimento reduzido apresenta a arte final no primeiro quadro', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: NevBrandMark(animateOnMount: true),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(NevBrandMark),
        matching: find.byType(FractionalTranslation),
      ),
      findsNothing,
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, NevAppIcon.original.asset);
  });

  testWidgets('a abertura altera a geometria antes de fixar a arte aprovada', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: NevBrandMark(animateOnMount: true)),
    );
    await tester.pump(const Duration(milliseconds: 110));
    expect(
      find.descendant(
        of: find.byType(NevBrandMark),
        matching: find.byType(FractionalTranslation),
      ),
      findsWidgets,
    );
    await tester.pump(NevMotion.brandEntrance);
    expect(
      find.descendant(
        of: find.byType(NevBrandMark),
        matching: find.byType(FractionalTranslation),
      ),
      findsNothing,
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, NevAppIcon.original.asset);
  });
}
