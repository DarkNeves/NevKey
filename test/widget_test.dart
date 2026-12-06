import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevkey/app/nevkey_app.dart';
import 'package:nevkey/core/design_system/nevkey_theme.dart';
import 'package:nevkey/core/platform/native_feedback.dart';
import 'package:nevkey/core/security/development_policy.dart';
import 'package:nevkey/features/settings/appearance_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FeedbackRecorder extends NativeFeedback {
  int count = 0;

  @override
  Future<void> selection() async => count++;
}

Future<AppearancePreferences> _launch(
  WidgetTester tester, {
  Map<String, Object> stored = const {},
  NativeFeedback? feedback,
}) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = AppearancePreferences(
    await SharedPreferences.getInstance(),
    feedback: feedback ?? _FeedbackRecorder(),
  );
  await tester.pumpWidget(NevKeyApp(preferences: prefs));
  await tester.pumpAndSettle();
  addTearDown(prefs.dispose);
  return prefs;
}

Color _background(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor;

void main() {
  testWidgets('navega, filtra, exibe detalhes fictícios e preserva a página', (
    tester,
  ) async {
    await _launch(tester);
    expect(find.text('Desenvolvimento'), findsOneWidget);
    expect(find.text('Seu cofre'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('Correio Aurora'), findsNothing);

    await tester.tap(find.text('Estúdio Horizonte'));
    await tester.pumpAndSettle();
    expect(
      find.text('Este item é fictício e serve para demonstrar o layout.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Gerador'));
    await tester.pumpAndSettle();
    expect(find.text('Gerador de senhas'), findsOneWidget);
    expect(find.text('SENHA DE EXEMPLO'), findsOneWidget);
    expect(find.text('16 caracteres'), findsOneWidget);

    await tester.tap(find.text('Cofre'));
    await tester.pumpAndSettle();
    expect(find.text('Correio Aurora'), findsNothing);

    await tester.enterText(find.byType(TextField), 'inexistente');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum item encontrado'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pumpAndSettle();
    expect(find.text('Estúdio Horizonte'), findsOneWidget);
  });

  testWidgets(
    'aplica os quatro modos de tema e persiste estilo, cor e háptica',
    (tester) async {
      final dispatcher = tester.platformDispatcher;
      dispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(dispatcher.clearPlatformBrightnessTestValue);

      final feedback = _FeedbackRecorder();
      final controller = await _launch(tester, feedback: feedback);
      expect(_background(tester), const Color(0xFF101722));

      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();
      for (final (label, background) in [
        ('Claro', const Color(0xFFF5F7FB)),
        ('Escuro', const Color(0xFF101722)),
        ('AMOLED', Colors.black),
        ('Sistema', const Color(0xFF101722)),
      ]) {
        final choice = find.widgetWithText(ChoiceChip, label);
        await tester.ensureVisible(choice);
        await tester.tap(choice);
        await tester.pumpAndSettle();
        expect(_background(tester), background);
      }

      final minimal = find.widgetWithText(ChoiceChip, 'Minimal');
      await tester.ensureVisible(minimal);
      await tester.tap(minimal);
      await tester.pumpAndSettle();
      expect(controller.value.style, VisualStyle.minimal);

      final express = find.widgetWithText(ChoiceChip, 'Express');
      await tester.ensureVisible(express);
      await tester.tap(express);
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(Scaffold)).tokens.radius, 32);

      final violet = find.widgetWithText(ChoiceChip, 'Violeta');
      await tester.ensureVisible(violet);
      await tester.tap(violet);
      await tester.pumpAndSettle();
      expect(controller.value.accent, AccentColor.violet);
      expect(feedback.count, greaterThan(0));

      final haptics = find.widgetWithText(SwitchListTile, 'Feedback tátil');
      await tester.ensureVisible(haptics);
      await tester.tap(haptics);
      await tester.pumpAndSettle();
      expect(controller.value.haptics, isFalse);
      final previous = feedback.count;
      await controller.pulse();
      expect(feedback.count, previous);

      final store = await SharedPreferences.getInstance();
      expect(store.getString(AppearancePreferences.themeKey), 'system');
      expect(store.getString(AppearancePreferences.styleKey), 'express');
      expect(store.getString(AppearancePreferences.accentKey), 'violet');
      expect(store.getBool(AppearancePreferences.hapticsKey), isFalse);
      expect(DevelopmentPolicy.allowsCredentialStorage, isFalse);
    },
  );

  testWidgets(
    'preserva opções com fontes ampliadas e navegação lateral em telas largas',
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
      expect(
        tester
            .widget<NavigationBar>(find.byType(NavigationBar))
            .animationDuration,
        Duration.zero,
      );
      expect(find.text('Seu cofre'), findsOneWidget);
      await tester.tap(find.text('Gerador'));
      await tester.pumpAndSettle();
      expect(find.text('Gerador de senhas'), findsOneWidget);

      await tester.binding.setSurfaceSize(const Size(1100, 820));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Gerador de senhas'), findsOneWidget);
    },
  );
}
