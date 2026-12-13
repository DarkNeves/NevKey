import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nevkey/app/nevkey_app.dart';
import 'package:nevkey/core/platform/native_feedback.dart';
import 'package:nevkey/core/security/vault_session.dart';
import 'package:nevkey/features/settings/appearance_preferences.dart';
import 'package:nevkey/features/vault/vault_account.dart';
import 'package:nevkey/features/vault/vault_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/memory_vault.dart';
import 'support/sample_vault.dart';
import 'support/tooltips.dart';

void main() {
  final output = Platform.environment['NEVKEY_VISUAL_EVIDENCE'];
  if (output == null) return;
  final refinement = Platform.environment['NEVKEY_REFINEMENT_EVIDENCE'] == '1';

  testWidgets('registra a interface com um cofre fictício em memória', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/fonts/Manrope-Variable.ttf'))).load();
    final fontDirectory = Platform.environment['WINDIR'];
    final monoFont = fontDirectory == null
        ? null
        : File('$fontDirectory/Fonts/consola.ttf');
    final monoData = monoFont != null && monoFont.existsSync()
        ? Future.value(ByteData.sublistView(monoFont.readAsBytesSync()))
        : rootBundle.load('assets/fonts/Manrope-Variable.ttf');
    await (FontLoader('monospace')..addFont(monoData)).load();
    SharedPreferences.setMockInitialValues({'appearance.theme': 'light'});
    final preferences = AppearancePreferences(
      await SharedPreferences.getInstance(),
      feedback: const FlutterNativeFeedback(),
    );
    await preferences.setHaptics(false);
    final memory = MemoryVault();
    final session = VaultSession(memory, memory);
    addTearDown(preferences.dispose);
    addTearDown(session.dispose);
    final boundary = GlobalKey();

    Future<void> launch() async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: NevKeyApp(preferences: preferences, session: session),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> capture(String name) async {
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final renderer =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await renderer.toImage(pixelRatio: 1.5);
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final directory = await Directory(output).create(recursive: true);
          await File('${directory.path}/$name.png').writeAsBytes(
            data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
        } finally {
          image.dispose();
        }
      });
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await launch();
    await capture('primeiro-acesso');
    session.configured = true;
    await tester.pumpWidget(const SizedBox.shrink());
    await launch();
    await capture('desbloqueio');
    await tap(find.text('Inserir senha mestra'));
    await capture('desbloqueio-senha');
    session.controller = VaultController(sampleVaultAccounts(), (_) async {});
    await tester.pumpWidget(const SizedBox.shrink());
    await launch();
    await capture('cofre');
    if (refinement) {
      final vault = session.controller!;
      final accounts = sampleVaultAccounts();
      final sample = accounts[2];
      vault.replaceFromStorage([
        ...accounts,
        for (var id = 10; id < 27; id++)
          VaultAccount(
            id: id,
            fields: sample.fields,
            createdAt: sample.createdAt,
            updatedAt: sample.updatedAt,
          ),
      ]);
      await tester.pumpAndSettle();
      final scroll = tester
          .widget<CustomScrollView>(find.byType(CustomScrollView))
          .controller!;
      scroll.jumpTo(105);
      await capture('cofre-recolhido');
      scroll.jumpTo(0);
      vault.replaceFromStorage(accounts);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('ceu.de.papel'));
    await capture('detalhe');
    final carousel = find.byKey(const ValueKey('account-carousel'));
    await tester.drag(carousel, const Offset(-240, 0));
    await capture('carrossel-segunda-conta');
    await tester.drag(carousel, const Offset(240, 0));
    await tester.pumpAndSettle();
    await tap(find.byKey(const ValueKey('detail-delete')));
    await capture('confirmacao');
    await tap(find.text('Cancelar'));
    await tap(find.byKey(const ValueKey('detail-edit')));
    await capture('edicao');
    if (refinement) {
      await tap(find.byKey(const ValueKey('add-custom-field')));
      await tester.enterText(
        find.byKey(const ValueKey('custom-field-name')),
        'PIN fictício',
      );
      await tester.enterText(
        find.byKey(const ValueKey('custom-field-value')),
        'Teste-Visual-2026',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await capture('campo-personalizado');
      await tap(find.text('Cancelar'));
    }
    await tap(findNevTooltip('Voltar'));
    await tester.tap(findNevTooltip('Fechar'));
    await tester.pumpAndSettle();
    await tap(find.byKey(const ValueKey('filter-category')));
    await capture('filtro');
    await tap(find.text('Cancelar'));
    await tester.enterText(
      find.byKey(const ValueKey('vault-search')),
      'nao consta',
    );
    await capture('busca-vazia');
    await tap(findNevTooltip('Limpar busca'));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tap(findNevTooltip('Adicionar conta'));
    await capture('catalogo');
    await tap(find.text('Serviço personalizado'));
    await capture('cadastro');
    await tap(findNevTooltip('Voltar'));
    await tap(findNevTooltip('Voltar'));
    await tester.tap(find.byKey(const ValueKey('dock-destination-1')));
    await capture('gerador');
    await tester.tap(find.byKey(const ValueKey('dock-destination-2')));
    await capture('configuracoes');
    await tap(find.text('Personalização'));
    await capture('personalizacao');
    await tap(find.byKey(const ValueKey('accent-selector')));
    await capture('paleta');
    await tap(find.text('Cancelar'));
    await tap(findNevTooltip('Voltar'));
    await tap(find.text('Opções de segurança'));
    await capture('seguranca');
    await tap(findNevTooltip('Voltar'));
    await preferences.setTheme(AppearanceTheme.dark);
    await capture('configuracoes-escuro');
    await preferences.setTheme(AppearanceTheme.amoled);
    await capture('configuracoes-amoled');
  });
}
