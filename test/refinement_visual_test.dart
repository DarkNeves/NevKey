import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nevkey/core/design_system/appearance.dart';
import 'package:nevkey/core/design_system/nev_credential.dart';
import 'package:nevkey/core/design_system/nevkey_theme.dart';
import 'package:nevkey/features/unlock/unlock_mascot.dart';
import 'package:nevkey/features/vault/logo_image.dart';
import 'package:nevkey/features/vault/vault_widgets.dart';

import 'support/sample_logo.dart';

void main() {
  test(
    'tinta automática e tinta escolhida mantêm elementos do cartão coesos',
    () {
      const dark = NevCredentialPalette.solid(Color(0xff0f1729));
      const light = NevCredentialPalette.solid(Color(0xfff8fafc));
      expect(dark.foreground, Colors.white);
      expect(dark.details, dark.foreground);
      expect(light.foreground, Colors.black);
      expect(light.details, light.foreground);
      final selected = dark.withInks(text: const Color(0xfff8dfa6));
      expect(selected.details, selected.foreground);
      expect(selected.rim.toARGB32() & 0xffffff, 0xf8dfa6);
      expect(selected.hasLowTextContrast(false), isFalse);
    },
  );

  testWidgets(
    'logo raster usa bordas arredondadas e cover sem alterar o original',
    (tester) async {
      final bytes = sampleLogo();
      final logo = LogoImage.fromPng(bytes);
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: ServiceLogoPreview(dimension: 44, image: logo)),
        ),
      );
      final clip = find.descendant(
        of: find.byType(ServiceLogoPreview),
        matching: find.byType(ClipRRect),
      );
      expect(tester.getSize(clip), const Size(44, 44));
      final image = tester.widget<Image>(
        find.descendant(of: clip, matching: find.byType(Image)),
      );
      expect(image.fit, BoxFit.cover);
      expect(image.alignment, Alignment.center);
      expect(logo.bytes, orderedEquals(bytes));
    },
  );

  testWidgets('mascote mantém o atalho disponível com movimento reduzido', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: NevKeyTheme.build(const (
          theme: AppearanceTheme.light,
          style: VisualStyle.classic,
          accent: AccentColor.blue,
          customAccent: null,
          haptics: false,
        ), brightness: Brightness.light),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: UnlockMascot(label: 'Atalho biométrico', onTap: () => calls++),
        ),
      ),
    );
    final mascot = find.byType(UnlockMascot);
    final translations = find.descendant(
      of: mascot,
      matching: find.byType(Transform),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester
          .widgetList<Transform>(translations)
          .every((widget) => widget.transform.getTranslation().y.abs() < .001),
      isTrue,
    );
    await tester.tap(mascot);
    expect(calls, 1);
  });
}
