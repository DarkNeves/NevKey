import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_credential.dart';
import 'logo_image.dart';
import 'service_appearance.dart';
import 'service_catalog.dart';

NevCredentialPalette? customCredentialPalette(AccountCardColor? color) {
  if (color == null) return null;
  Color rgb(int hex) => Color(0xff000000 | hex);
  return color.middle == null
      ? NevCredentialPalette.solid(rgb(color.primary))
      : NevCredentialPalette.customGradient(
          rgb(color.primary),
          rgb(color.middle!),
          rgb(color.end!),
        );
}

Color? accountInk(int? value) =>
    value == null ? null : Color(0xff000000 | value);

NevCredentialPalette applyCredentialInks(
  NevCredentialPalette palette,
  ServiceAppearance appearance,
) => palette.withInks(
  text: accountInk(appearance.textColor),
  detail: accountInk(appearance.detailColor),
);

NevCredentialPalette? catalogCredentialPalette(String? id) {
  if (ServiceCatalog.credentialColors(id) case (
    final top,
    final mid,
    final end,
  )) {
    return NevCredentialPalette(Color(top), Color(mid), Color(end));
  }
  final mark = ServiceCatalog.mark(id);
  return mark?.argb == null
      ? null
      : NevCredentialPalette.fromSeed(Color(mark!.argb!));
}

Future<NevCredentialPalette?> sampleCredentialPalette(LogoImage logo) async {
  try {
    final codec = await ui.instantiateImageCodec(
      logo.bytes,
      targetWidth: 24,
      targetHeight: 24,
      allowUpscaling: false,
    );
    try {
      final image = (await codec.getNextFrame()).image;
      try {
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        if (data == null) return null;

        final hues = List.filled(12, 0);
        final saturation = List.filled(12, 0.0);
        var opaque = 0;
        for (var i = 0; i < data.lengthInBytes; i += 4) {
          if (data.getUint8(i + 3) < 208) continue;
          opaque++;
          final color = HSLColor.fromColor(
            Color.fromARGB(
              255,
              data.getUint8(i),
              data.getUint8(i + 1),
              data.getUint8(i + 2),
            ),
          );
          if (color.saturation < .28 ||
              color.lightness < .15 ||
              color.lightness > .85) {
            continue;
          }
          final band = ((color.hue + 15) ~/ 30) % hues.length;
          hues[band]++;
          saturation[band] += color.saturation;
        }
        final ranked = List.generate(hues.length, (index) => index)
          ..sort((a, b) => hues[b].compareTo(hues[a]));
        final primary = ranked.first;
        if (hues[primary] < 8 || hues[primary] < opaque * .16) return null;
        final second = ranked
            .skip(1)
            .firstWhere(
              (index) =>
                  hues[index] >= hues[primary] * .45 &&
                  (index - primary).abs() > 1 &&
                  (index - primary).abs() < 11,
              orElse: () => primary,
            );
        Color tone(int band, double lightness) => HSLColor.fromAHSL(
          1,
          band * 30.0,
          (saturation[band] / hues[band]).clamp(.44, .76),
          lightness,
        ).toColor();
        return NevCredentialPalette(
          tone(primary, .38),
          tone(primary, .29),
          tone(second, second == primary ? .17 : .24),
        );
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  } on Exception {
    return null;
  }
}
