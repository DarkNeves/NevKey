import 'dart:ui' show ImageByteFormat, SemanticsAction;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nevkey/app/floating_dock.dart';
import 'package:nevkey/app/nevkey_app.dart';
import 'package:nevkey/core/design_system/nev_brand.dart';
import 'package:nevkey/core/design_system/components.dart';
import 'package:nevkey/core/design_system/nevkey_theme.dart';
import 'package:nevkey/core/design_system/nev_vault_backdrop.dart';
import 'package:nevkey/features/vault/vault_widgets.dart';
import 'package:nevkey/core/design_system/nev_credential.dart';
import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:nevkey/core/design_system/nev_overlays.dart';
import 'package:nevkey/features/vault/account_detail.dart';
import 'package:nevkey/features/vault/account_editor.dart';
import 'package:nevkey/features/vault/account_carousel.dart';
import 'package:nevkey/features/vault/service_picker.dart';
import 'package:nevkey/features/vault/saved_service.dart';
import 'package:nevkey/features/vault/service_templates.dart';
import 'package:nevkey/features/vault/service_appearance.dart';
import 'package:nevkey/core/platform/native_feedback.dart';
import 'package:nevkey/core/security/vault_session.dart';
import 'package:nevkey/features/vault/vault_controller.dart';
import 'package:nevkey/features/vault/vault_account.dart';
import 'package:nevkey/features/settings/appearance_preferences.dart';
import 'package:nevkey/features/vault/vault_screen.dart';
import 'package:nevkey/features/vault/vault_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_vault.dart';
import 'support/sample_vault.dart';
import 'support/sample_logo.dart';
import 'support/tooltips.dart';

class _FeedbackRecorder extends NativeFeedback {
  int count = 0;

  @override
  Future<void> selection() async => count++;
}

Future<AppearancePreferences> _launch(
  WidgetTester tester, {
  NativeFeedback? feedback,
}) async {
  SharedPreferences.setMockInitialValues({
    AppearancePreferences.backdropKey: false,
    AppearancePreferences.acceptanceKey:
        '{"version":"${AppearancePreferences.institutionVersion}","acceptedAt":"2026-12-24T00:00:00Z"}',
  });
  final prefs = AppearancePreferences(
    await SharedPreferences.getInstance(),
    feedback: feedback ?? _FeedbackRecorder(),
  );
  final adapter = MemoryVault();
  final session = VaultSession(adapter, adapter)
    ..configured = true
    ..controller = VaultController(sampleVaultAccounts(), (_) async {});
  addTearDown(session.dispose);
  await tester.pumpWidget(NevKeyApp(preferences: prefs, session: session));
  await tester.pumpAndSettle();
  addTearDown(prefs.dispose);
  return prefs;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _activeDetail() => find.byWidgetPredicate(
  (widget) => widget is AccountDetail && !widget.masked,
);

Finder _inActive(Finder finder) =>
    find.descendant(of: _activeDetail(), matching: finder);

Color _background(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor;

class _UnlockProbeSession extends VaultSession {
  _UnlockProbeSession(MemoryVault vault) : super(vault, vault) {
    configured = true;
  }

  int prompts = 0;

  @override
  bool get biometricEnabled => true;

  @override
  Future<void> unlockBiometrically() async {
    prompts++;
    throw PlatformException(code: 'cancelled');
  }
}

void main() {
  testWidgets('malha ambiental preenche o Cofre em temas claro e escuro', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final prefs = await _launch(tester);
    final mesh = find.byKey(const ValueKey('nev-vault-mesh'));
    final shell = find.byType(Scaffold);
    for (final theme in [AppearanceTheme.light, AppearanceTheme.dark]) {
      await prefs.setTheme(theme);
      await tester.pumpAndSettle();
      expect(tester.getRect(mesh), tester.getRect(shell));
      final base = tester.element(mesh).palette.surface.toARGB32();
      final layer = tester.renderObject<RenderRepaintBoundary>(mesh);
      final samples = await tester.runAsync(() async {
        final image = await layer.toImage(pixelRatio: .2);
        try {
          final data = (await image.toByteData(
            format: ImageByteFormat.rawRgba,
          ))!;
          int pixel(double x, double y) {
            final offset =
                ((image.height * y).floor() * image.width +
                    (image.width * x).floor()) *
                4;
            return Color.fromARGB(
              data.getUint8(offset + 3),
              data.getUint8(offset),
              data.getUint8(offset + 1),
              data.getUint8(offset + 2),
            ).toARGB32();
          }

          return [
            pixel(.20, .10),
            pixel(.50, .50),
            pixel(.80, .92),
            pixel(.12, .90),
          ];
        } finally {
          image.dispose();
        }
      });
      expect(samples, isNot(contains(base)));
      expect(samples!.toSet().length, greaterThan(1));
    }
  });

  test('fundo ambiental preserva matiz e neutros nos dois temas', () {
    for (final dark in [false, true]) {
      for (final source in [const Color(0xff38a350), const Color(0xff276abd)]) {
        final hue = HSLColor.fromColor(source).hue;
        final palette = nevBackdropTints(source, dark: dark);
        expect(palette.toSet(), hasLength(3));
        for (final color in palette) {
          final tone = HSLColor.fromColor(color);
          expect(tone.hue, closeTo(hue, 2));
          expect(
            tone.saturation,
            lessThan(HSLColor.fromColor(source).saturation),
          );
        }
      }
      for (final color in nevBackdropTints(
        const Color(0xff909090),
        dark: dark,
      )) {
        expect(color.r, color.g);
        expect(color.g, color.b);
      }
    }
  });

  test(
    'placa da lista garante contraste preservando a cor extrema escolhida',
    () {
      for (final surface in [
        Colors.white,
        Colors.black,
        const Color(0xfff1f6ff),
      ]) {
        for (final ink in [
          Colors.white,
          Colors.black,
          const Color(0xff777777),
        ]) {
          final backing =
              contrastIconPlate(ink, surface) ??
              Color.alphaBlend(ink.withValues(alpha: .11), surface);
          final two = [ink.computeLuminance(), backing.computeLuminance()]
            ..sort();
          expect((two.last + .05) / (two.first + .05), greaterThanOrEqualTo(3));
        }
      }
    },
  );

  testWidgets('ícone do catálogo mantém contraste no cartão colorido', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.text('sala.estelar'));
    final badge = tester.widget<ServiceBadge>(
      _inActive(find.byType(ServiceBadge)),
    );
    final icon = tester.widget<IconTile>(
      _inActive(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconTile && widget.icon == NevIcons.clapperboard,
        ),
      ),
    );
    final surface =
        icon.fill ??
        Color.alphaBlend(icon.tint!.withValues(alpha: .11), badge.iconSurface!);
    final luminances = [
      icon.tint!.computeLuminance(),
      surface.computeLuminance(),
    ]..sort();
    expect(
      (luminances.last + .05) / (luminances.first + .05),
      greaterThanOrEqualTo(3),
    );
  });

  testWidgets('mantém o campo e a conexão de pesquisa ao digitar e limpar', (
    tester,
  ) async {
    await _launch(tester);
    final field = find.byKey(const ValueKey('vault-search'));
    await _tap(tester, field);
    final original = tester.widget<TextField>(field).focusNode!;
    for (final term in ['g', 'gm', 'gmail']) {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: term,
          selection: TextSelection.collapsed(offset: term.length),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).focusNode, same(original));
      expect(original.hasFocus, isTrue);
      expect(tester.widget<TextField>(field).controller!.text, term);
    }
    expect(find.text('Gmail'), findsOneWidget);
    await _tap(tester, findNevTooltip('Limpar busca'));
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    await _tap(tester, find.byKey(const ValueKey('filter-favorite')));
    await _tap(tester, field);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: 'nubank'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nubank'), findsOneWidget);
    expect(find.text('Gmail'), findsNothing);
  });

  testWidgets(
    'carrossel mantém credenciais montadas e oculta segredos durante a troca',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _launch(tester);
      await _tap(tester, find.text('ceu.de.papel'));
      final tray = find.byType(AccountCarousel);
      final initial = tester.widget<AccountCarousel>(tray).initialIndex;
      final outgoing = find.byKey(ValueKey('carousel-card-$initial'));
      final incoming = find.byKey(ValueKey('carousel-card-${initial + 1}'));
      Finder detailOf(Finder slot) =>
          find.descendant(of: slot, matching: find.byType(AccountDetail));
      Finder textOn(Finder slot, String value) =>
          find.descendant(of: slot, matching: find.text(value));
      final initialSize = tester.getSize(outgoing);
      final stride = initialSize.width * .85;
      final incomingState = tester.state(detailOf(incoming));
      final outgoingState = tester.state(detailOf(outgoing));
      expect(textOn(incoming, 'sala.estelar'), findsWidgets);
      expect(tester.widget<AccountDetail>(detailOf(incoming)).masked, isTrue);
      expect(_inActive(findNevTooltip('Mostrar senha')), findsOneWidget);
      await _tap(tester, _inActive(findNevTooltip('Mostrar senha')));
      expect(textOn(outgoing, 'Exemplo!Azul#1'), findsOneWidget);

      final gesture = await tester.startGesture(tester.getCenter(outgoing));
      await gesture.moveBy(Offset(-stride * .47, 0));
      await tester.pump();
      final start = tester.getCenter(incoming);
      expect(textOn(outgoing, 'ceu.de.papel'), findsWidgets);
      expect(textOn(incoming, 'sala.estelar'), findsWidgets);
      expect(textOn(outgoing, 'Exemplo!Azul#1'), findsNothing);
      expect(
        tester
            .widget<IgnorePointer>(
              find
                  .descendant(
                    of: incoming,
                    matching: find.byType(IgnorePointer),
                  )
                  .first,
            )
            .ignoring,
        isTrue,
      );
      expect(
        find.descendant(of: tray, matching: find.byType(ClipPath)),
        findsNothing,
      );

      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.getCenter(incoming), start);
      await gesture.moveBy(Offset(-stride * .06, 0));
      await tester.pump();
      expect(tester.state(detailOf(incoming)), same(incomingState));
      expect(tester.state(detailOf(outgoing)), same(outgoingState));
      expect(tester.getCenter(incoming).dx, lessThan(start.dx));
      expect(tester.getSize(incoming), initialSize);
      expect(tester.getSize(outgoing), initialSize);
      await gesture.moveBy(Offset(stride * .10, 0));
      await tester.pump();
      expect(tester.getCenter(incoming).dx, greaterThan(start.dx));
      expect(textOn(incoming, 'sala.estelar'), findsWidgets);

      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(_inActive(find.text('ceu.de.papel')), findsWidgets);
      expect(tester.state(_activeDetail()), same(outgoingState));
      expect(find.text('Exemplo!Azul#1'), findsNothing);

      await tester.drag(tray, const Offset(-280, 0));
      await tester.pumpAndSettle();
      expect(_inActive(find.text('sala.estelar')), findsWidgets);
      expect(tester.state(_activeDetail()), same(incomingState));
      expect(tester.getSize(_activeDetail()), initialSize);
      for (final account in [
        'ceu.de.papel',
        'caixa.aurora',
        'estudio-visitantes',
      ]) {
        await tester.drag(tray, const Offset(280, 0));
        await tester.pumpAndSettle();
        expect(_inActive(find.text(account)), findsWidgets);
      }
    },
  );

  testWidgets(
    'seleciona marca local e pré-visualiza imagem fictícia da galeria',
    (tester) async {
      const gallery = MethodChannel('br.com.nevkey/logo-picker');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(gallery, (call) async {
        expect(call.method, 'pick');
        return sampleLogo();
      });
      addTearDown(() => messenger.setMockMethodCallHandler(gallery, null));
      await tester.binding.setSurfaceSize(const Size(430, 860));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _launch(tester);
      await _tap(tester, find.text('ceu.de.papel'));
      await _tap(tester, _inActive(find.byKey(const ValueKey('detail-edit'))));
      final logo = find.byKey(const ValueKey('account-logo'));
      await _tap(tester, logo);
      await _tap(tester, find.text('Escolher ícone do catálogo'));
      await _tap(tester, find.text('Gmail').last);
      expect(
        find.descendant(of: logo, matching: find.text('Gmail')),
        findsOneWidget,
      );
      await _tap(tester, logo);
      await _tap(tester, find.text('Escolher da galeria'));
      expect(find.text('Usar esta imagem?'), findsOneWidget);
      await _tap(tester, find.text('Usar imagem'));
      await _tap(tester, find.text('Salvar conta'));
      final session = tester.widget<NevKeyApp>(find.byType(NevKeyApp)).session;
      final account = session.controller!.accounts.firstWhere(
        (account) => account.identifier == 'ceu.de.papel',
      );
      expect(account.appearance.logo.source, AccountLogoSource.gallery);
      expect(account.appearance.logo.image!.bytes, sampleLogo());
    },
  );

  testWidgets('o indicador retoma da posição corrente em toques rápidos', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 810));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _launch(tester);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Gerador'))
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    final indicator = find.byKey(const ValueKey('dock-indicator'));
    final tabFade = find.descendant(
      of: find.byKey(const ValueKey('shell-content')),
      matching: find.byType(FadeTransition),
    );
    double position() =>
        tester.widget<Transform>(indicator).transform.getTranslation().x;
    final start = position();
    final width = tester.getSize(indicator).width;
    await tester.tap(find.byKey(const ValueKey('dock-destination-2')));
    await tester.pump();
    expect(find.text('Personalização'), findsOneWidget);
    expect(tabFade, findsNothing);
    await tester.pump(const Duration(milliseconds: 25));
    final moving = position();
    expect(moving, greaterThan(start));
    expect(tester.getSize(indicator).width, closeTo(width, .01));
    await tester.tap(find.byKey(const ValueKey('dock-destination-0')));
    await tester.pump();
    expect(position(), closeTo(moving, .01));
    await tester.pump(const Duration(milliseconds: 16));
    expect(position(), lessThan(moving));
    await tester.pumpAndSettle();
    expect(position(), closeTo(start, .01));
    expect(find.text('Seu cofre'), findsOneWidget);
  });

  testWidgets('sincroniza a largura da cápsula com o botão ao rolar o cofre', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _launch(tester);
    final session = tester.widget<NevKeyApp>(find.byType(NevKeyApp)).session;
    final sample = sampleVaultAccounts().first;
    final scroll = tester
        .widget<CustomScrollView>(find.byType(CustomScrollView))
        .controller!;
    final dock = find.byKey(const ValueKey('dock-surface'));
    session.controller!.replaceFromStorage(const []);
    await tester.pumpAndSettle();
    final expandedWidth = tester.getSize(dock).width;
    final elastic = await tester.startGesture(const Offset(170, 320));
    await elastic.moveBy(const Offset(0, 135));
    await tester.pump();
    expect(scroll.offset, lessThan(0));
    expect(tester.getSize(dock).width, expandedWidth);
    await elastic.up();
    await tester.pumpAndSettle();
    expect(scroll.offset, closeTo(0, .1));
    session.controller!.replaceFromStorage([
      for (var i = 0; i < 24; i++)
        VaultAccount(
          id: i,
          fields: sample.fields,
          createdAt: sample.createdAt,
          updatedAt: sample.updatedAt,
        ),
    ]);
    await tester.pumpAndSettle();
    final add = find.byKey(const ValueKey('vault-add'));
    final original = tester.getRect(dock);
    expect(tester.getRect(add).bottom, lessThan(original.top));
    scroll.jumpTo(12);
    await tester.pumpAndSettle();
    expect(tester.getSize(dock).width, original.width);
    scroll.jumpTo(120);
    await tester.pumpAndSettle();
    expect(tester.getSize(dock).width, lessThan(original.width));
    expect(tester.getCenter(add).dy, closeTo(tester.getCenter(dock).dy, 1));
    scroll.jumpTo(14);
    await tester.pumpAndSettle();
    expect(tester.getSize(dock).width, lessThan(original.width));
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    expect(tester.getSize(dock).width, original.width);
    await _tap(tester, find.text('Gerador'));
    expect(add, findsNothing);
  });

  testWidgets(
    'painel de categorias recua após arraste curto e desliza para fechar',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 810));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _launch(tester);
      await _tap(tester, find.byKey(const ValueKey('filter-category')));
      final sheet = find.byKey(const ValueKey('nev-sheet'));
      final handle = find.byKey(const ValueKey('nev-sheet-handle'));
      final original = tester.getRect(sheet);
      expect(original.width, 390);
      expect(original.bottom, closeTo(810, 1));
      expect(find.byKey(const ValueKey('nev-overlay-blur')), findsOneWidget);
      final drag = await tester.startGesture(tester.getCenter(handle));
      await drag.moveBy(const Offset(0, 40));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.getRect(sheet).top, greaterThan(original.top));
      await drag.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(sheet).top, closeTo(original.top, 1));
      final dismiss = await tester.startGesture(tester.getCenter(handle));
      await dismiss.moveBy(const Offset(0, 260));
      await tester.pump(const Duration(milliseconds: 80));
      final released = tester.getRect(sheet).top;
      await dismiss.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      expect(tester.getRect(sheet).top, greaterThan(released));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
    },
  );

  testWidgets(
    'inclui, edita e remove campos personalizados e revela apenas sob demanda',
    (tester) async {
      const clipboard = MethodChannel('br.com.nevkey/clipboard');
      final messenger = tester.binding.defaultBinaryMessenger;
      final copied = <Object?>[];
      messenger.setMockMethodCallHandler(clipboard, (call) async {
        expect(call.method, 'copy');
        copied.add((call.arguments as Map)['value']);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(clipboard, null));
      await tester.binding.setSurfaceSize(const Size(430, 960));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _launch(tester);
      await _tap(tester, find.text('ceu.de.papel'));
      await _tap(tester, _inActive(find.byKey(const ValueKey('detail-edit'))));
      final add = find.byKey(const ValueKey('add-custom-field'));
      final name = find.byKey(const ValueKey('custom-field-name'));
      Finder field(String title) => find.widgetWithText(TextFormField, title);
      await _tap(tester, add);
      expect(
        find.descendant(
          of: find.byType(NevDialog),
          matching: find.byType(TextFormField),
        ),
        findsOneWidget,
      );
      await tester.enterText(name, 'Código fictício');
      await _tap(tester, find.text('OK'));
      final custom = field('Código fictício');
      expect(
        tester
            .widget<TextField>(
              find.descendant(of: custom, matching: find.byType(TextField)),
            )
            .obscureText,
        isTrue,
      );
      await tester.enterText(custom, 'Segredo-local-example');
      await _tap(tester, add);
      await tester.enterText(name, 'Campo removível');
      await _tap(tester, find.text('OK'));
      await tester.enterText(
        field('Campo removível'),
        'Valor fictício descartável',
      );
      await _tap(
        tester,
        find.descendant(
          of: field('Campo removível'),
          matching: findNevTooltip('Opções do campo'),
        ),
      );
      await _tap(tester, find.text('Excluir campo'));
      final alert = find.byType(NevConfirmation);
      expect(alert, findsOneWidget);
      expect(find.byKey(const ValueKey('nev-overlay-blur')), findsOneWidget);
      await _tap(
        tester,
        find.descendant(of: alert, matching: find.text('Excluir campo')),
      );
      expect(find.text('Campo removível'), findsNothing);
      await _tap(
        tester,
        find.descendant(
          of: custom,
          matching: findNevTooltip('Opções do campo'),
        ),
      );
      await _tap(tester, find.text('Renomear campo'));
      await tester.enterText(name, 'Código editado');
      await _tap(tester, find.text('OK'));
      final saveAccount = find.text('Salvar conta');
      await _tap(tester, saveAccount);
      expect(find.text('Código editado'), findsOneWidget);
      expect(find.text('Segredo-local-example'), findsNothing);
      await _tap(tester, _inActive(findNevTooltip('Copiar Código editado')));
      expect(copied, ['Segredo-local-example']);
      expect(find.text('Segredo-local-example'), findsNothing);
      await _tap(
        tester,
        _inActive(findNevTooltip('Mostrar conteúdo confidencial')),
      );
      expect(find.text('Segredo-local-example'), findsOneWidget);
      await _tap(
        tester,
        _inActive(findNevTooltip('Ocultar conteúdo confidencial')),
      );
      expect(find.text('Segredo-local-example'), findsNothing);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Fechar').first)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
      await _tap(tester, _inActive(findNevTooltip('Fechar')));
      expect(find.text('Código editado'), findsNothing);
    },
  );

  testWidgets('organiza o cofre e retoma um gesto vertical durante a mola', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final prefs = await _launch(tester);
    await _tap(tester, find.text('Configurações'));
    await _tap(tester, find.text('Preferências'));
    await _tap(tester, find.text('Organização do Cofre'));
    await _tap(tester, find.text('Por categoria'));
    await _tap(tester, find.text('Vertical'));
    await _tap(tester, findNevTooltip('Voltar'));
    await _tap(tester, find.text('Cofre'));
    expect(find.text('Finanças'), findsWidgets);
    expect(prefs.vaultOrder, VaultOrder.category);
    expect(prefs.carouselAxis, Axis.vertical);
    await _tap(tester, find.text('ceu.de.papel'));
    final tray = find.byKey(const ValueKey('account-carousel'));
    await _tap(tester, _inActive(findNevTooltip('Mostrar senha')));
    final detail = _inActive(find.byKey(const ValueKey('nev-overlay-card')));
    final first = await tester.startGesture(tester.getCenter(detail));
    await first.moveBy(const Offset(0, -290));
    await tester.pump();
    expect(find.text('Exemplo!Azul#1'), findsNothing);
    expect(
      find.descendant(of: tray, matching: find.text('caixa.aurora')),
      findsWidgets,
    );
    expect(
      find.descendant(of: tray, matching: find.byType(ClipPath)),
      findsNothing,
    );
    final top = tester.getRect(tray).topCenter.translate(0, 25);
    await first.up();
    await tester.pump(const Duration(milliseconds: 24));
    final reverse = await tester.startGesture(top);
    await reverse.moveBy(const Offset(0, 266));
    await tester.pump();
    await reverse.up();
    await tester.pumpAndSettle();
    expect(_activeDetail(), findsOneWidget);
    expect(
      find.descendant(of: tray, matching: find.text('ceu.de.papel')),
      findsWidgets,
    );
    expect(find.text('Exemplo!Azul#1'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('salva o ícone Lucide e a cor sólida escolhidos no editor', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 930));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _launch(tester);
    await _tap(tester, find.text('ceu.de.papel'));
    await _tap(tester, _inActive(find.byKey(const ValueKey('detail-edit'))));
    await _tap(tester, find.byKey(const ValueKey('account-logo')));
    await _tap(tester, find.text('Ícone genérico'));
    await _tap(tester, findNevTooltip('Cadeado'));
    await _tap(tester, find.text('Confirmar'));
    final glyph = find.byWidgetPredicate(
      (widget) => widget is NevIcon && widget.assetName == 'lock',
    );
    expect(
      find.descendant(of: find.byType(AccountEditor), matching: glyph),
      findsWidgets,
    );
    await _tap(tester, find.text('Cor do cartão'));
    await _tap(tester, find.text('Cor sólida'));
    await _tap(tester, findNevTooltip('Céu'));
    await _tap(tester, find.text('Confirmar'));
    await _tap(tester, find.text('Salvar conta'));
    final surface = find.descendant(
      of: _activeDetail(),
      matching: find.byType(NevCredentialSurface),
    );
    expect(tester.widget<NevCredentialSurface>(surface).palette?.solid, isTrue);
    expect(
      tester.widget<NevCredentialSurface>(surface).palette?.top,
      AccentColor.sky.color,
    );
    expect(
      find.descendant(of: _activeDetail(), matching: glyph),
      findsOneWidget,
    );
  });

  testWidgets('cria categoria pelo editor e filtra a conta pelo nome criado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 930));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _launch(tester);
    await _tap(tester, find.text('ceu.de.papel'));
    await _tap(tester, _inActive(find.byKey(const ValueKey('detail-edit'))));
    await _tap(tester, find.text('Categoria'));
    await _tap(tester, find.text('Nova categoria'));
    final name = find.widgetWithText(TextField, 'Nome da categoria');
    await tester.enterText(name, 'Projetos fictícios');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Confirmar'));
    expect(find.text('Projetos fictícios'), findsOneWidget);
    await _tap(tester, find.text('Salvar conta'));
    await _tap(tester, _inActive(findNevTooltip('Fechar')));
    await _tap(tester, find.byKey(const ValueKey('filter-category')));
    await _tap(tester, find.text('Projetos fictícios'));
    expect(find.text('ceu.de.papel'), findsOneWidget);
    expect(find.text('caixa.aurora'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('mantém contraste dos papéis de leitura com acentos personalizados', () {
    double contrast(Color first, Color second) {
      final a = first.computeLuminance();
      final b = second.computeLuminance();
      return a >= b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
    }

    for (final (brightness, amoled) in [
      (Brightness.light, false),
      (Brightness.dark, false),
      (Brightness.dark, true),
    ]) {
      for (final accent in [
        ...AccentColor.values.map((value) => value.color),
        Colors.black,
        Colors.white,
        const Color(0xFFFFFF00),
      ]) {
        final palette = NevKeyTheme.build(
          (
            theme: AppearanceTheme.system,
            style: VisualStyle.classic,
            accent: AccentColor.blue,
            customAccent: accent,
            haptics: true,
          ),
          brightness: brightness,
          amoled: amoled,
        ).colorScheme;
        expect(
          contrast(palette.onPrimary, palette.primary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(palette.onSurfaceVariant, palette.surfaceContainerLow),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          contrast(palette.onPrimaryContainer, palette.primaryContainer),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });

  testWidgets(
    'centraliza o detalhe e sincroniza o desfoque, inclusive com teclado',
    (tester) async {
      tester.view.physicalSize = const Size(390, 810);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await _launch(tester);
      final card = _inActive(find.byKey(const ValueKey('nev-overlay-card')));
      final blur = find.byKey(const ValueKey('nev-overlay-blur'));
      await tester.tap(find.text('ceu.de.papel'));
      await tester.pump();
      expect(tester.getRect(card).top, greaterThan(810));
      await tester.pump(const Duration(milliseconds: 16));
      expect(card, findsOneWidget);
      expect(blur, findsOneWidget);
      final firstCenter = tester.getCenter(card).dy;
      final route = ModalRoute.of(tester.element(card))!;
      expect(route.transitionDuration, NevMotion.credentialEntrance);
      expect(route.reverseTransitionDuration, NevMotion.credentialEntrance);
      final fade = find.ancestor(
        of: card,
        matching: find.byType(FadeTransition),
      );
      expect(fade, findsNothing);
      await tester.pump(const Duration(milliseconds: 110));
      expect(tester.getCenter(card).dy, lessThan(firstCenter));
      expect(tester.getCenter(card).dy, greaterThan(405));
      final carousel = tester.widget<AccountCarousel>(
        find.byType(AccountCarousel),
      );
      Finder slot(int offset) => find.byKey(
        ValueKey('carousel-card-${carousel.initialIndex + offset}'),
      );
      expect(
        tester.getCenter(slot(1)).dy,
        greaterThan(tester.getCenter(card).dy),
      );
      final opening = [
        for (final offset in [-2, -1, 0, 1, 2]) tester.getRect(slot(offset)),
      ];
      await tester.pumpAndSettle();
      final center = tester.getRect(card);
      expect(center.center.dx, closeTo(195, 1));
      expect(center.center.dy, closeTo(405, 1));
      for (final side in [-1, 1]) {
        expect(
          tester.getRect(slot(side)).width / center.width,
          closeTo(NevSize.credentialFirstDepth, .003),
        );
        expect(
          tester.getRect(slot(side * 2)).width / center.width,
          closeTo(NevSize.credentialSecondDepth, .003),
        );
        expect(tester.getRect(slot(side)).bottom, greaterThan(center.bottom));
        expect(
          tester.getRect(slot(side * 2)).bottom,
          greaterThan(tester.getRect(slot(side)).bottom),
        );
      }

      tester.view.viewInsets = const FakeViewPadding(bottom: 250);
      await tester.pumpAndSettle();
      expect(tester.getRect(card).bottom, lessThanOrEqualTo(560));
      expect(tester.getCenter(card).dy, closeTo(280, 1));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();

      final actions = [
        for (final action in ['delete', 'edit', 'favorite'])
          tester.getRect(_inActive(find.byKey(ValueKey('detail-$action')))),
      ];
      expect(actions.map((bounds) => bounds.top).toSet(), hasLength(1));
      expect(actions.last.width, closeTo(actions.first.width, .01));
      expect(actions.last.height, actions.first.height);
      await _tap(
        tester,
        _inActive(find.byKey(const ValueKey('detail-favorite'))),
      );
      expect(_inActive(findNevTooltip('Favoritar')), findsOneWidget);
      await _tap(
        tester,
        _inActive(find.byKey(const ValueKey('detail-favorite'))),
      );
      expect(_inActive(findNevTooltip('Favoritado')), findsOneWidget);
      await _tap(
        tester,
        _inActive(find.byKey(const ValueKey('detail-delete'))),
      );
      expect(find.text('Excluir esta conta?'), findsOneWidget);
      expect(blur, findsOneWidget);
      await _tap(tester, find.text('Cancelar'));

      final scrim = find.byKey(const ValueKey('nev-overlay-scrim'));
      final fullShade = tester.widget<ColoredBox>(scrim).color.a;
      final close = _inActive(findNevTooltip('Fechar'));
      final closePosition = tester.getCenter(close);
      await tester.tap(close);
      await tester.tapAt(closePosition);
      await tester.pump();
      expect(_activeDetail(), findsNothing);
      expect(slot(0), findsOneWidget);
      await tester.pump(
        NevMotion.credentialEntrance - const Duration(milliseconds: 126),
      );
      expect(blur, findsOneWidget);
      expect(tester.widget<ColoredBox>(scrim).color.a, lessThan(fullShade));
      for (var offset = -2; offset <= 2; offset++) {
        final bounds = tester.getRect(slot(offset));
        final previous = opening[offset + 2];
        expect(bounds.left, closeTo(previous.left, .1));
        expect(bounds.top, closeTo(previous.top, .1));
        expect(bounds.width, closeTo(previous.width, .1));
        expect(bounds.height, closeTo(previous.height, .1));
      }
      await tester.pump(const Duration(milliseconds: 125));
      for (var offset = -2; offset <= 2; offset++) {
        expect(tester.getRect(slot(offset)).top, greaterThan(810));
      }
      await tester.pumpAndSettle();
      expect(slot(0), findsNothing);
      expect(blur, findsNothing);
      expect(find.text('ceu.de.papel'), findsOneWidget);
    },
  );

  testWidgets('voltar durante a subida encerra a pilha da posição atual', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 810));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _launch(tester);
    await tester.tap(find.text('ceu.de.papel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 105));
    final carousel = tester.widget<AccountCarousel>(
      find.byType(AccountCarousel),
    );
    final card = find.byKey(ValueKey('carousel-card-${carousel.initialIndex}'));
    final before = tester.getCenter(card).dy;
    expect(before, greaterThan(455));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(tester.getCenter(card).dy, closeTo(before, 2));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
  });

  testWidgets('movimento reduzido apresenta a credencial na posição final', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 810));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _launch(tester);
    await tester.tap(find.text('ceu.de.papel'));
    await tester.pump();
    final card = _inActive(find.byKey(const ValueKey('nev-overlay-card')));
    expect(tester.getCenter(card).dy, closeTo(405, 1));
    expect(
      ModalRoute.of(tester.element(card))!.transitionDuration,
      Duration.zero,
    );
  });

  testWidgets('bloqueia durante a abertura sem manter conteúdo protegido', (
    tester,
  ) async {
    await _launch(tester);
    final session = tester.widget<NevKeyApp>(find.byType(NevKeyApp)).session;
    await tester.tap(find.text('ceu.de.papel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_activeDetail(), findsOneWidget);
    session.lock();
    await tester.pump();
    expect(find.byType(AccountDetail), findsNothing);
    expect(find.text('ceu.de.papel'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Inserir senha mestra'), findsOneWidget);
  });

  testWidgets(
    'permite rolar as ações do detalhe com fonte ampliada e teclado',
    (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _launch(tester);
      await tester.scrollUntilVisible(
        find.text('ceu.de.papel'),
        120,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await _tap(tester, find.text('ceu.de.papel'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final action = _inActive(find.byKey(const ValueKey('detail-delete')));
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      expect(action.hitTestable(), findsOneWidget);
    },
  );

  testWidgets('mostra o primeiro acesso e permite ocultar a senha mestra', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AppearancePreferences.backdropKey: false,
      AppearancePreferences.acceptanceKey:
          '{"version":"${AppearancePreferences.institutionVersion}","acceptedAt":"2026-12-24T00:00:00Z"}',
    });
    final prefs = AppearancePreferences(
      await SharedPreferences.getInstance(),
      feedback: _FeedbackRecorder(),
    );
    final adapter = MemoryVault();
    final session = VaultSession(adapter, adapter)..configured = false;
    addTearDown(session.dispose);
    addTearDown(prefs.dispose);
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 270);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(NevKeyApp(preferences: prefs, session: session));
    await tester.pumpAndSettle();
    expect(find.text('Configure seu cofre'), findsOneWidget);
    final master = find.byKey(const ValueKey('master-password'));
    final visibility = find.descendant(
      of: master,
      matching: findNevTooltip('Mostrar senha'),
    );
    await tester.enterText(master, 'Ficticia-app-05');
    expect(tester.widget<TextField>(master).obscureText, isTrue);
    await _tap(tester, visibility);
    expect(tester.widget<TextField>(master).obscureText, isFalse);
    await tester.tap(find.byKey(const ValueKey('master-confirmation')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(master).obscureText, isTrue);
    expect(find.text('Seu cofre'), findsNothing);
  });

  testWidgets(
    'biometria automática uma vez por entrada e alternativa após cancelar',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        AppearancePreferences.backdropKey: false,
        AppearancePreferences.acceptanceKey:
            '{"version":"${AppearancePreferences.institutionVersion}","acceptedAt":"2026-12-24T00:00:00Z"}',
      });
      final prefs = AppearancePreferences(
        await SharedPreferences.getInstance(),
        feedback: _FeedbackRecorder(),
      );
      final session = _UnlockProbeSession(MemoryVault());
      addTearDown(session.dispose);
      addTearDown(prefs.dispose);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(NevKeyApp(preferences: prefs, session: session));
      await tester.pumpAndSettle();
      expect(session.prompts, 1);
      expect(find.text('Inserir senha mestra'), findsOneWidget);
      expect(
        find.text('Use sua senha mestra ou tente a biometria novamente.'),
        findsOneWidget,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(session.prompts, 1);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(session.prompts, 2);
      await _tap(tester, find.text('Desbloquear com biometria'));
      expect(session.prompts, 3);
      await tester.tap(find.byKey(const ValueKey('unlock-mascot')));
      await tester.pumpAndSettle();
      expect(session.prompts, 4);
    },
  );

  testWidgets('mantém erro no topo até dispensar e não sobrepõe avisos', (
    tester,
  ) async {
    await _launch(tester);
    final context = tester.element(find.byType(VaultScreen));
    showNevNotice(context, 'Operação concluída.');
    await tester.pumpAndSettle();
    showNevNotice(context, 'Falha fictícia.', kind: NevNoticeKind.error);
    await tester.pumpAndSettle();
    expect(find.text('Operação concluída.'), findsNothing);
    expect(tester.getTopLeft(find.text('Falha fictícia.')).dy, lessThan(70));
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Falha fictícia.'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('notice-close')));
    expect(find.text('Falha fictícia.'), findsNothing);
  });

  testWidgets(
    'prioriza o cofre, pesquisa sem acentos, filtra e preserva a aba',
    (tester) async {
      await _launch(tester);
      expect(find.text('Seu cofre'), findsOneWidget);
      expect(find.text('NevKey'), findsNothing);
      expect(find.text('Exemplo!Azul#1'), findsNothing);
      expect(find.text('Contas salvas'), findsNothing);
      expect(
        tester.getTopLeft(find.text('G')).dy,
        lessThan(tester.getTopLeft(find.text('I')).dy),
      );
      expect(find.text('ceu.de.papel'), findsOneWidget);
      final left = tester.getRect(find.byKey(const ValueKey('filter-all')));
      final middle = tester.getRect(
        find.byKey(const ValueKey('filter-favorite')),
      );
      final right = tester.getRect(
        find.byKey(const ValueKey('filter-category')),
      );
      final searchBox = tester.getRect(
        find.byKey(const ValueKey('vault-search')),
      );
      expect(left.size, middle.size);
      expect(middle.size, right.size);
      expect(left.left, searchBox.left);
      expect(right.right, closeTo(searchBox.right, .001));

      final search = find.byKey(const ValueKey('vault-search'));
      await tester.enterText(search, 'ilustracao');
      await tester.pumpAndSettle();
      expect(find.text('ceu.de.papel'), findsOneWidget);
      expect(find.text('Gmail'), findsNothing);
      expect(find.text('G'), findsNothing);
      await _tap(tester, findNevTooltip('Limpar busca'));
      await _tap(tester, find.byKey(const ValueKey('filter-favorite')));
      expect(find.text('Gmail'), findsNothing);
      await _tap(tester, find.text('Gerador'));
      expect(find.text('Gerador de senhas'), findsOneWidget);
      await _tap(tester, find.text('Cofre'));
      expect(find.text('Gmail'), findsNothing);

      await _tap(tester, find.byKey(const ValueKey('filter-all')));
      await _tap(tester, find.byKey(const ValueKey('filter-category')));
      await _tap(tester, find.text('Finanças'));
      expect(find.text('Instagram'), findsNothing);
      expect(find.text('Nubank'), findsOneWidget);
    },
  );

  testWidgets(
    'pesquisa o catálogo local e adiciona outra conta do mesmo serviço',
    (tester) async {
      await _launch(tester);
      await _tap(tester, findNevTooltip('Adicionar conta'));
      final sheet = find.byKey(const ValueKey('nev-sheet'));
      expect(sheet, findsOneWidget);
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getSize(sheet).height / screenHeight, closeTo(.88, .03));
      await tester.enterText(
        find.byKey(const ValueKey('service-search')),
        'insta',
      );
      await tester.pumpAndSettle();
      Finder inPicker(String name) => find.descendant(
        of: find.byType(ServicePicker),
        matching: find.text(name),
      );
      expect(inPicker('Netflix'), findsNothing);
      await _tap(tester, inPicker('Instagram'));
      await _tap(tester, findNevTooltip('Voltar'));
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('service-search')))
            .controller
            ?.text,
        'insta',
      );
      await _tap(tester, inPicker('Instagram'));
      expect(find.text('Nova conta'), findsOneWidget);
      await _tap(tester, find.text('Salvar conta'));
      expect(find.text('Preencha este campo.'), findsNWidgets(2));
      expect(find.byKey(const ValueKey('account-name')), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('account-username')),
        'piloto.example',
      );
      final generate = find.byKey(const ValueKey('generate-password'));
      await tester.ensureVisible(generate);
      await tester.pumpAndSettle();
      await tester.tap(generate);
      await tester.pump(const Duration(milliseconds: 16));
      final generated = tester
          .widget<TextFormField>(find.byKey(const ValueKey('account-password')))
          .controller!
          .text;
      expect(generated.length, 20);
      expect(find.text('Senha gerada.'), findsOneWidget);
      await _tap(tester, find.text('Salvar conta'));
      expect(find.text('Conta salva no cofre.'), findsOneWidget);
      expect(find.text('piloto.example'), findsOneWidget);
      expect(find.text(generated), findsNothing);
      expect(find.text('ceu.de.papel'), findsOneWidget);
    },
  );

  testWidgets(
    'cadastra mensageria e conta de trabalho via SSO sem senha própria',
    (tester) async {
      await _launch(tester);

      await _tap(tester, findNevTooltip('Adicionar conta'));
      final search = find.byKey(const ValueKey('service-search'));
      await tester.enterText(search, 'WhatsA');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('WhatsApp'));
      expect(find.byKey(const ValueKey('account-password')), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('account-phone')),
        '+5500000000100',
      );
      await tester.enterText(
        find.byKey(const ValueKey('account-twoStep')),
        '040400',
      );
      await _tap(tester, find.text('Salvar conta'));
      expect(find.text('040400'), findsNothing);
      await _tap(tester, find.text('+5500000000100'));
      expect(find.text('040400'), findsNothing);
      await _tap(tester, _inActive(findNevTooltip('Mostrar senha')));
      expect(find.text('040400'), findsOneWidget);
      await _tap(
        tester,
        find.descendant(
          of: _activeDetail(),
          matching: findNevTooltip('Fechar'),
        ),
      );

      await _tap(tester, findNevTooltip('Adicionar conta'));
      await tester.enterText(search, 'trabalho');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Conta de trabalho'));
      await _tap(tester, find.text('Senha própria'));
      await _tap(tester, find.text('Acesso corporativo (SSO)'));
      expect(find.byKey(const ValueKey('account-password')), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('account-login')),
        'trabalho@nevkey.example',
      );
      await _tap(tester, find.text('Salvar conta'));
      expect(find.text('trabalho@nevkey.example'), findsOneWidget);
    },
  );

  testWidgets('cadastra serviço personalizado, edita e confirma exclusão', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, findNevTooltip('Adicionar conta'));
    await tester.enterText(
      find.byKey(const ValueKey('service-search')),
      'Acervo Boreal',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhum serviço encontrado'), findsOneWidget);
    await _tap(tester, find.text('Serviço personalizado'));
    expect(find.text('Acervo Boreal'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('account-username')),
      'Leituras fictícias',
    );
    await _tap(tester, find.text('Salvar conta'));
    await _tap(tester, find.byKey(const ValueKey('notice-close')));
    await _tap(tester, find.text('Leituras fictícias'));
    await _tap(tester, _inActive(findNevTooltip('Editar')));
    await tester.enterText(
      find.byKey(const ValueKey('account-username')),
      'Leituras de teste',
    );
    await _tap(tester, find.text('Salvar conta'));
    expect(find.text('Leituras de teste'), findsWidgets);

    await _tap(
      tester,
      find.descendant(of: _activeDetail(), matching: findNevTooltip('Excluir')),
    );
    await _tap(tester, find.text('Cancelar'));
    expect(find.text('Leituras de teste'), findsWidgets);
    await _tap(
      tester,
      find.descendant(of: _activeDetail(), matching: findNevTooltip('Excluir')),
    );
    await _tap(
      tester,
      find.descendant(
        of: find.byType(NevConfirmation),
        matching: find.text('Excluir'),
      ),
    );
    expect(find.byType(VaultScreen), findsOneWidget);
    expect(find.text('Leituras de teste'), findsNothing);
    expect(find.text('Conta excluída.'), findsOneWidget);
  });

  testWidgets('reutiliza serviço personalizado sem copiar credenciais', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, findNevTooltip('Adicionar conta'));
    final search = find.byKey(const ValueKey('service-search'));
    await tester.enterText(search, 'Acérvo Fictício');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Serviço personalizado'));
    await tester.enterText(
      find.byKey(const ValueKey('account-username')),
      'usuário fictício',
    );
    await tester.enterText(
      find.byKey(const ValueKey('account-email')),
      'conta@acervo.example',
    );
    await tester.enterText(
      find.byKey(const ValueKey('account-password')),
      'Senha-exclusiva-fictícia',
    );
    await _tap(tester, find.text('Salvar conta'));
    await _tap(tester, find.byKey(const ValueKey('notice-close')));
    await _tap(tester, findNevTooltip('Adicionar conta'));
    await tester.enterText(search, 'ACERVO FICTICIO');
    await tester.pumpAndSettle();
    expect(find.text('Personalizado'), findsOneWidget);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(ServicePicker),
        matching: find.text('Acérvo Fictício'),
      ),
    );
    for (final name in ['username', 'email', 'password', 'phone']) {
      final field = find.byKey(ValueKey('account-$name'));
      expect(tester.widget<TextFormField>(field).controller!.text, isEmpty);
    }
  });

  testWidgets(
    'gerencia um serviço em Configurações sem alterar logotipos das contas',
    (tester) async {
      await _launch(tester);
      final controller = tester
          .widget<VaultScreen>(find.byType(VaultScreen))
          .controller;
      final count = controller.count;
      await controller.saveService(
        SavedService(
          id: SavedService.newId(),
          name: 'Modelo Aurora',
          category: (builtin: AccountCategory.other, custom: null),
          appearance: const ServiceAppearance(
            logo: AccountLogo.generic('key-round'),
          ),
          template: ServiceTemplates.generic,
        ),
      );
      await _tap(tester, find.text('Configurações'));
      await _tap(tester, find.text('Cofre e serviços'));
      await _tap(tester, find.text('Serviços personalizados'));
      await _tap(tester, find.text('Modelo Aurora'));
      await tester.enterText(
        find.byKey(const ValueKey('saved-service-name')),
        'Modelo Aurora revisado',
      );
      await _tap(tester, find.text('Salvar serviço'));
      expect(controller.services.single.name, 'Modelo Aurora revisado');
      await _tap(tester, find.text('Modelo Aurora revisado'));
      await _tap(tester, find.text('Excluir serviço'));
      await _tap(
        tester,
        find
            .descendant(
              of: find.byType(NevConfirmation),
              matching: find.text('Excluir serviço'),
            )
            .last,
      );
      expect(controller.services, isEmpty);
      expect(controller.count, count);
    },
  );

  testWidgets('oculta senhas e envia cada campo fictício ao clipboard nativo', (
    tester,
  ) async {
    const channel = MethodChannel('br.com.nevkey/clipboard');
    final messenger = tester.binding.defaultBinaryMessenger;
    final copied = <Object?>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'copy');
      copied.add((call.arguments as Map)['value']);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await _launch(tester);
    await _tap(tester, find.text('ceu.de.papel'));
    expect(find.text('Exemplo!Azul#1'), findsNothing);
    await _tap(tester, _inActive(findNevTooltip('Copiar nome de usuário')));
    await _tap(tester, _inActive(findNevTooltip('Copiar e-mail')));
    await _tap(tester, _inActive(findNevTooltip('Copiar senha')));
    expect(copied, ['ceu.de.papel', 'arte@nebula.example', 'Exemplo!Azul#1']);
    await _tap(tester, _inActive(findNevTooltip('Mostrar senha')));
    expect(find.text('Exemplo!Azul#1'), findsOneWidget);
    await _tap(tester, _inActive(findNevTooltip('Ocultar senha')));
    expect(find.text('Exemplo!Azul#1'), findsNothing);
    await _tap(tester, _inActive(findNevTooltip('Mostrar senha')));
    await _tap(
      tester,
      find.descendant(of: _activeDetail(), matching: findNevTooltip('Fechar')),
    );
    await _tap(tester, find.text('ceu.de.papel'));
    expect(find.text('Exemplo!Azul#1'), findsNothing);
  });

  testWidgets('protege copiar e recortar pelo teclado no editor de contas', (
    tester,
  ) async {
    const channel = MethodChannel('br.com.nevkey/clipboard');
    final messenger = tester.binding.defaultBinaryMessenger;
    final copies = <Object?>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'copy');
      copies.add(call.arguments);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await _launch(tester);
    await _tap(tester, find.text('ceu.de.papel'));
    await _tap(tester, _inActive(findNevTooltip('Editar')));

    final field = find.descendant(
      of: find.byKey(const ValueKey('account-username')),
      matching: find.byType(EditableText),
    );
    await tester.ensureVisible(field);
    await tester.showKeyboard(field);
    final editable = tester.state<EditableTextState>(field);
    final controller = editable.widget.controller;
    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 3);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(copies, [
      {'value': 'ceu', 'seconds': 30},
    ]);
    expect(controller.text, 'ceu.de.papel');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyX);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(copies, hasLength(2));
    expect(controller.text, '.de.papel');
  });

  testWidgets(
    'aplica os quatro modos de tema e persiste estilo, cor e háptica',
    (tester) async {
      final dispatcher = tester.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      final feedback = _FeedbackRecorder();
      final controller = await _launch(tester, feedback: feedback);
      expect(_background(tester), NevBrand.premiumBlack);

      await _tap(tester, find.text('Configurações'));
      await _tap(tester, find.text('Personalização'));
      for (final (label, background) in [
        ('Claro', NevBrand.polarWhite),
        ('Escuro', NevBrand.premiumBlack),
        ('AMOLED', Colors.black),
        ('Sistema', NevBrand.premiumBlack),
      ]) {
        await _tap(tester, find.text(label).last);
        expect(_background(tester), background);
      }
      await _tap(tester, find.text('Minimal').last);
      expect(controller.value.style, VisualStyle.minimal);
      await _tap(tester, find.text('Express').last);
      expect(tester.element(find.byType(Scaffold)).tokens.radius, 32);
      await _tap(tester, find.byKey(const ValueKey('accent-selector')));
      await _tap(tester, findNevTooltip('Violeta'));
      await _tap(tester, find.text('Aplicar cor'));
      expect(controller.value.accent, AccentColor.violet);
      await _tap(tester, find.byKey(const ValueKey('accent-selector')));
      await _tap(tester, find.text('Cor personalizada'));
      final hex = find.byKey(const ValueKey('accent-hex'));
      await tester.enterText(hex, 'XYZ');
      await tester.pumpAndSettle();
      expect(find.text('Use seis dígitos hexadecimais'), findsOneWidget);
      expect(controller.value.customAccent, isNull);
      await tester.enterText(hex, '96550C');
      await _tap(tester, find.text('Aplicar cor'));
      expect(controller.value.customAccent, const Color(0xFF96550C));
      await _tap(tester, find.byKey(const ValueKey('accent-selector')));
      await _tap(tester, find.text('Restaurar azul clássico'));
      await _tap(tester, find.text('Aplicar cor'));
      expect(controller.value.accent, AccentColor.blue);
      expect(controller.value.customAccent, isNull);
      expect(feedback.count, greaterThan(0));
      await _tap(tester, find.text('Feedback tátil'));
      expect(controller.value.haptics, isFalse);
      final previous = feedback.count;
      await controller.pulse();
      expect(feedback.count, previous);
      final store = await SharedPreferences.getInstance();
      expect(store.getKeys(), {
        AppearancePreferences.backdropKey,
        AppearancePreferences.acceptanceKey,
        AppearancePreferences.themeKey,
        AppearancePreferences.styleKey,
        AppearancePreferences.accentKey,
        AppearancePreferences.hapticsKey,
      });
    },
  );

  testWidgets(
    'persiste as opções de apresentação e restaura somente a aparência',
    (tester) async {
      final preferences = await _launch(tester);
      await preferences.setAutoLockSeconds(300);
      await preferences.setClipboardSeconds(15);
      await preferences.setOnlineLogos(true);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Configurações'));
      await _tap(tester, find.text('Personalização'));
      await _tap(tester, find.text('Degradê mais intenso'));
      await _tap(tester, find.text('Cartões mais compactos'));
      await _tap(tester, find.text('Reduzir transparência'));
      await _tap(tester, find.text('Cores dos cartões'));
      await _tap(tester, find.text('Cor do aplicativo'));
      await _tap(tester, find.text('Cor do fundo ambiental'));
      await _tap(tester, findNevTooltip('Menta'));
      await _tap(tester, find.text('Aplicar cor'));
      expect(preferences.visualOptions.ambientSeed, AccentColor.mint.color);
      expect(preferences.value.accent, AccentColor.blue);

      final reopened = AppearancePreferences(
        await SharedPreferences.getInstance(),
        feedback: _FeedbackRecorder(),
      );
      addTearDown(reopened.dispose);
      expect(reopened.visualOptions.vividGradient, isFalse);
      expect(reopened.visualOptions.compactCards, isTrue);
      expect(reopened.visualOptions.reduceGlass, isTrue);
      expect(reopened.visualOptions.serviceColors, isFalse);
      expect(reopened.ambientColor, AccentColor.mint);

      final reset = find.text('Restaurar aparência padrão');
      await _tap(tester, reset);
      await _tap(tester, reset.last);
      expect(reopened.visualOptions.vividGradient, isTrue);
      expect(reopened.visualOptions.compactCards, isFalse);
      expect(reopened.visualOptions.reduceGlass, isFalse);
      expect(reopened.visualOptions.serviceColors, isTrue);
      expect(reopened.visualOptions.animatedBackdrop, isTrue);
      expect(reopened.ambientColor, isNull);
      expect(reopened.autoLockSeconds, 300);
      expect(reopened.clipboardSeconds, 15);
      expect(reopened.onlineLogos, isTrue);
    },
  );

  testWidgets(
    'flutua em tela estreita e adapta navegação e formulário com fonte ampliada',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 700));
      final dispatcher = tester.platformDispatcher;
      dispatcher.textScaleFactorTestValue = 2;
      dispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(() async {
        dispatcher.clearTextScaleFactorTestValue();
        dispatcher.clearAccessibilityFeaturesTestValue();
        await tester.binding.setSurfaceSize(null);
      });
      await _launch(tester);
      final dock = find.byType(FloatingDock);
      final glass = find.byKey(const ValueKey('dock-surface'));
      expect(tester.getRect(glass).bottom, lessThan(690));
      expect(tester.getRect(glass).left, greaterThan(10));
      expect(
        find.descendant(
          of: dock,
          matching: find.byType(TweenAnimationBuilder<double>),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: glass, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );

      await _tap(tester, findNevTooltip('Adicionar conta'));
      await _tap(tester, find.text('Serviço personalizado'));
      expect(find.text('Salvar conta'), findsOneWidget);
      await _tap(tester, findNevTooltip('Voltar'));
      await _tap(tester, findNevTooltip('Fechar'));
      await _tap(tester, find.text('Gerador'));
      expect(find.text('Gerador de senhas'), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(1100, 820));
      await tester.pumpAndSettle();
      expect(find.byType(NevNavigationRail), findsOneWidget);
      expect(find.byType(FloatingDock), findsNothing);
      expect(find.text('Gerador de senhas'), findsOneWidget);
    },
  );
  testWidgets('o bloqueio por tempo remove a rota protegida do detalhe', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.text('ceu.de.papel'));
    expect(_inActive(findNevTooltip('Copiar nome de usuário')), findsOneWidget);
    final session = tester.widget<NevKeyApp>(find.byType(NevKeyApp)).session;
    session.autoLockSeconds = 30;
    session.lifecycle(AppLifecycleState.hidden);
    await tester.pump(const Duration(seconds: 29));
    expect(_inActive(findNevTooltip('Copiar nome de usuário')), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(findNevTooltip('Copiar nome de usuário'), findsNothing);
    expect(find.text('Inserir senha mestra'), findsOneWidget);
  });
}
