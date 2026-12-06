import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nevkey/app/floating_dock.dart';
import 'package:nevkey/app/nevkey_app.dart';
import 'package:nevkey/core/design_system/nevkey_theme.dart';
import 'package:nevkey/core/design_system/surfaces.dart';
import 'package:nevkey/core/platform/native_feedback.dart';
import 'package:nevkey/core/security/vault_session.dart';
import 'package:nevkey/features/vault/vault_controller.dart';
import 'package:nevkey/features/settings/appearance_preferences.dart';
import 'package:nevkey/features/vault/vault_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_vault.dart';
import 'support/sample_vault.dart';

class _FeedbackRecorder extends NativeFeedback {
  int count = 0;

  @override
  Future<void> selection() async => count++;
}

Future<AppearancePreferences> _launch(
  WidgetTester tester, {
  NativeFeedback? feedback,
}) async {
  SharedPreferences.setMockInitialValues({});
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

Color _background(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor;

void main() {
  testWidgets(
    'prioriza o cofre, pesquisa sem acentos, filtra e preserva a aba',
    (tester) async {
      await _launch(tester);
      expect(find.text('Dev'), findsOneWidget);
      expect(find.text('Seu cofre'), findsOneWidget);

      final search = find.byKey(const ValueKey('vault-search'));
      await tester.enterText(search, 'ilustracao');
      await tester.pumpAndSettle();
      expect(find.text('Perfil de ilustração'), findsOneWidget);
      expect(find.text('Gmail'), findsNothing);
      await _tap(tester, find.byTooltip('Limpar busca'));
      await _tap(tester, find.widgetWithText(FilterChip, 'Favoritos'));
      expect(find.text('Gmail'), findsNothing);
      await _tap(tester, find.text('Gerador'));
      expect(find.text('Gerador de senhas'), findsOneWidget);
      await _tap(tester, find.text('Cofre'));
      expect(find.text('Gmail'), findsNothing);

      await _tap(tester, find.widgetWithText(ChoiceChip, 'Todos'));
      await _tap(tester, find.widgetWithText(FilterChip, 'Categoria'));
      await _tap(tester, find.text('Finanças'));
      expect(find.text('Instagram'), findsNothing);
      expect(find.text('Nubank'), findsOneWidget);
    },
  );

  testWidgets(
    'pesquisa o catálogo local e adiciona outra conta do mesmo serviço',
    (tester) async {
      await _launch(tester);
      await _tap(tester, find.text('Adicionar conta'));
      await tester.enterText(
        find.byKey(const ValueKey('service-search')),
        'insta',
      );
      await tester.pumpAndSettle();
      expect(find.text('Instagram'), findsOneWidget);
      expect(find.text('Netflix'), findsNothing);

      await _tap(tester, find.text('Instagram'));
      expect(find.text('Nova conta'), findsOneWidget);
      await _tap(tester, find.text('Salvar conta'));
      expect(find.text('Informe o nome da conta.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('account-name')),
        'Perfil piloto',
      );
      await tester.enterText(
        find.byKey(const ValueKey('account-username')),
        'piloto.example',
      );
      await _tap(tester, find.text('Salvar conta'));
      expect(find.text('Conta salva no cofre.'), findsOneWidget);
      expect(find.text('Perfil piloto'), findsOneWidget);
      expect(find.text('Perfil de ilustração'), findsOneWidget);
    },
  );

  testWidgets('cadastra serviço personalizado, edita e confirma exclusão', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.text('Adicionar conta'));
    await tester.enterText(
      find.byKey(const ValueKey('service-search')),
      'Acervo Boreal',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhum serviço encontrado'), findsOneWidget);
    await _tap(tester, find.text('Serviço personalizado'));
    expect(find.text('Acervo Boreal'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('account-name')),
      'Leituras fictícias',
    );
    await _tap(tester, find.text('Salvar conta'));
    await _tap(tester, find.text('Leituras fictícias'));
    await _tap(tester, find.text('Editar'));
    await tester.enterText(
      find.byKey(const ValueKey('account-name')),
      'Leituras de teste',
    );
    await _tap(tester, find.text('Salvar conta'));
    expect(find.text('Leituras de teste'), findsOneWidget);

    await _tap(tester, find.text('Excluir'));
    await _tap(tester, find.text('Cancelar'));
    expect(find.text('Leituras de teste'), findsOneWidget);
    await _tap(tester, find.text('Excluir'));
    await _tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Excluir'),
      ),
    );
    expect(find.byType(VaultScreen), findsOneWidget);
    expect(find.text('Leituras de teste'), findsNothing);
    expect(find.text('Conta excluída.'), findsOneWidget);
  });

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
    await _tap(tester, find.text('Perfil de ilustração'));
    expect(find.text('Exemplo!Azul#1'), findsNothing);
    await _tap(tester, find.byTooltip('Copiar nome de usuário'));
    await _tap(tester, find.byTooltip('Copiar e-mail'));
    await _tap(tester, find.byTooltip('Copiar senha'));
    expect(copied, ['ceu.de.papel', 'arte@nebula.example', 'Exemplo!Azul#1']);
    await _tap(tester, find.byTooltip('Mostrar senha'));
    expect(find.text('Exemplo!Azul#1'), findsOneWidget);
    await _tap(tester, find.byTooltip('Ocultar senha'));
    expect(find.text('Exemplo!Azul#1'), findsNothing);
  });

  testWidgets(
    'aplica os quatro modos de tema e persiste estilo, cor e háptica',
    (tester) async {
      final dispatcher = tester.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);
      final feedback = _FeedbackRecorder();
      final controller = await _launch(tester, feedback: feedback);
      expect(_background(tester), const Color(0xFF071123));

      await _tap(tester, find.text('Configurações'));
      for (final (label, background) in [
        ('Claro', const Color(0xFFF1F6FF)),
        ('Escuro', const Color(0xFF071123)),
        ('AMOLED', Colors.black),
        ('Sistema', const Color(0xFF071123)),
      ]) {
        await _tap(tester, find.widgetWithText(ChoiceChip, label));
        expect(_background(tester), background);
      }
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Minimal'));
      expect(controller.value.style, VisualStyle.minimal);
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Express'));
      expect(tester.element(find.byType(Scaffold)).tokens.radius, 32);
      await _tap(tester, find.widgetWithText(ChoiceChip, 'Violeta'));
      expect(controller.value.accent, AccentColor.violet);
      expect(feedback.count, greaterThan(0));
      await _tap(tester, find.widgetWithText(SwitchListTile, 'Feedback tátil'));
      expect(controller.value.haptics, isFalse);
      final previous = feedback.count;
      await controller.pulse();
      expect(feedback.count, previous);
      final store = await SharedPreferences.getInstance();
      expect(store.getKeys(), {
        AppearancePreferences.themeKey,
        AppearancePreferences.styleKey,
        AppearancePreferences.accentKey,
        AppearancePreferences.hapticsKey,
      });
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
      final glass = find.descendant(
        of: dock,
        matching: find.byType(GlassSurface),
      );
      expect(tester.getRect(glass).bottom, lessThan(690));
      expect(tester.getRect(glass).left, greaterThan(10));
      expect(
        tester
            .widget<AnimatedAlign>(
              find.descendant(of: dock, matching: find.byType(AnimatedAlign)),
            )
            .duration,
        Duration.zero,
      );
      expect(
        find.descendant(of: glass, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );

      await _tap(tester, find.text('Adicionar conta'));
      await _tap(tester, find.text('Serviço personalizado'));
      expect(find.text('Salvar conta'), findsOneWidget);
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.text('Gerador'));
      expect(find.text('Gerador de senhas'), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(1100, 820));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(FloatingDock), findsNothing);
      expect(find.text('Gerador de senhas'), findsOneWidget);
    },
  );
  testWidgets('o bloqueio por tempo remove a rota protegida do detalhe', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.text('Perfil de ilustração'));
    expect(find.byTooltip('Copiar nome de usuário'), findsOneWidget);
    final session = tester.widget<NevKeyApp>(find.byType(NevKeyApp)).session;
    session.autoLockSeconds = 30;
    session.lifecycle(AppLifecycleState.hidden);
    await tester.pump(const Duration(seconds: 29));
    expect(find.byTooltip('Copiar nome de usuário'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Copiar nome de usuário'), findsNothing);
    expect(find.text('Senha mestra'), findsOneWidget);
  });
}
