import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'vault_account.dart';
import 'logo_image.dart';
import 'service_appearance.dart';
import 'generic_icon_catalog.dart';
import 'service_catalog.dart';
import 'service_templates.dart';

extension VaultCategoryLabels on AppLocalizations {
  String signInLabel(SignInMethod method) => switch (method) {
    SignInMethod.password => accessPassword,
    SignInMethod.code => accessCode,
    SignInMethod.passkey => accessPasskey,
    SignInMethod.google => accessGoogle,
    SignInMethod.apple => accessApple,
    SignInMethod.sso => accessSso,
    SignInMethod.other => accessOther,
  };

  String fieldLabel(VaultField field, {String? serviceId}) => switch (field) {
    VaultField.username => username,
    VaultField.email => email,
    VaultField.password => password,
    VaultField.login => switch (serviceId) {
      'facebook' || 'discord' || 'netflix' || 'amazon' => loginEmailPhone,
      'github' => loginUserEmail,
      _ => loginField,
    },
    VaultField.phone => phoneField,
    VaultField.recoveryEmail => recoveryEmail,
    VaultField.cpf => cpfField,
    VaultField.agency => agencyField,
    VaultField.accountNumber => bankAccount,
    VaultField.networkName => networkName,
    VaultField.onlineId => onlineId,
    VaultField.twoStep => twoStep,
  };
  String categoryLabel(AccountCategory value) => switch (value) {
    AccountCategory.social => social,
    AccountCategory.email => emailCategory,
    AccountCategory.finance => finance,
    AccountCategory.entertainment => entertainment,
    AccountCategory.work => work,
    AccountCategory.network => network,
    AccountCategory.government => government,
    AccountCategory.other => other,
    AccountCategory.uncategorized => stageCategoryNone,
  };
}

class ServiceBadge extends StatelessWidget {
  const ServiceBadge({
    super.key,
    required this.category,
    this.serviceId,
    this.serviceName,
    this.appearance = const ServiceAppearance(),
    this.size = 44,
    this.listSurface = false,
  });

  final AccountCategory category;
  final String? serviceId;
  final String? serviceName;
  final ServiceAppearance appearance;
  final double size;
  final bool listSurface;

  static ImageProvider imageProvider(LogoImage image) =>
      ResizeImage(MemoryImage(image.bytes), width: LogoImage.maxEdge);

  @override
  Widget build(BuildContext context) {
    final markId = switch (appearance.logo.source) {
      AccountLogoSource.automatic
          when serviceName == null && appearance.website == null =>
        serviceId,
      AccountLogoSource.automatic => ServiceCatalog.identify(
        id: serviceId,
        name: serviceName,
        website: appearance.website,
      )?.id,
      AccountLogoSource.catalog => appearance.logo.catalogId,
      _ => null,
    };
    final mark = ServiceCatalog.mark(markId);
    final asset = ServiceCatalog.assetFor(markId);
    final image = appearance.logo.image;
    final customInk = appearance.iconColor == null
        ? null
        : Color(0xff000000 | appearance.iconColor!);
    if (image != null || asset != null) {
      final color = mark?.argb == null ? null : Color(mark!.argb!);
      const light = Color(0xfffbfcff);
      const dark = Color(0xff203044);
      final brandSurface =
          markId == 'govbr' ||
              color == null ||
              _contrast(color, light) >= _contrast(color, dark)
          ? light
          : dark;
      Widget fallback() => _fallback(context, customInk, markId);
      return ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: customInk ?? brandSurface,
              borderRadius: BorderRadius.circular(size * .27),
              border: Border.all(color: context.tokens.line),
            ),
            child: Padding(
              padding: EdgeInsets.all(size * (markId == 'govbr' ? .09 : .22)),
              child: image != null
                  ? Image(
                      image: imageProvider(image),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => fallback(),
                    )
                  : mark?.assetExtension == 'png'
                  ? Image.asset(
                      asset!,
                      fit: BoxFit.contain,
                      cacheWidth: 128,
                      frameBuilder: (_, child, frame, synchronous) =>
                          frame != null || synchronous ? child : fallback(),
                      errorBuilder: (_, _, _) => fallback(),
                    )
                  : SvgPicture.asset(
                      asset!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => fallback(),
                      placeholderBuilder: (_) => fallback(),
                      colorFilter: color == null
                          ? null
                          : ColorFilter.mode(color, BlendMode.srcIn),
                    ),
            ),
          ),
        ),
      );
    }
    return _fallback(context, customInk, markId);
  }

  Widget _fallback(BuildContext context, Color? customInk, String? markId) {
    final fallbackCategory = ServiceCatalog.categoryForId(markId) ?? category;
    final icon = switch (appearance.logo.source == AccountLogoSource.generic
        ? null
        : markId ?? serviceId) {
      'instagram' => NevIcons.camera,
      'facebook' => NevIcons.usersRound,
      'gmail' || 'outlook' => NevIcons.mail,
      'nubank' || 'bb' => NevIcons.creditCard,
      'netflix' => NevIcons.clapperboard,
      'spotify' => NevIcons.music2,
      'govbr' => NevIcons.landmark,
      'wifi' => NevIcons.wifi,
      'work' => NevIcons.briefcase,
      'github' => NevIcons.codeXml,
      'tiktok' => NevIcons.music2,
      'telegram' || 'whatsapp' || 'discord' => NevIcons.messageCircle,
      'steam' || 'playstation' || 'roblox' => NevIcons.gamepad2,
      'amazon' => NevIcons.shoppingBag,
      _ =>
        fallbackCategory == AccountCategory.other ||
                fallbackCategory == AccountCategory.uncategorized
            ? NevIcons.keyRound
            : vaultCategoryIcon(fallbackCategory),
    };
    final base = vaultCategoryColor(fallbackCategory);
    final dark = context.palette.brightness == Brightness.dark;
    final ink =
        customInk ??
        (dark
            ? Color.lerp(base, Colors.white, .45)!
            : Color.lerp(base, Colors.black, .19)!);
    final fill = listSurface && customInk != null
        ? contrastIconPlate(ink, context.tokens.panel)
        : null;
    final generic = appearance.logo.genericIcon;
    if (generic != null && genericAccountIconIds.contains(generic)) {
      return IconTile.fromAsset(generic, tint: ink, fill: fill, size: size);
    }
    return IconTile(icon, tint: ink, fill: fill, size: size);
  }
}

double _contrast(Color a, Color b) {
  final foreground = a.computeLuminance();
  final background = b.computeLuminance();
  return foreground > background
      ? (foreground + .05) / (background + .05)
      : (background + .05) / (foreground + .05);
}

Color? contrastIconPlate(Color ink, Color surface) {
  final existing = Color.alphaBlend(ink.withValues(alpha: .11), surface);
  if (_contrast(ink, existing) >= 3) return null;
  final neutral = _contrast(ink, Colors.black) > _contrast(ink, Colors.white)
      ? Colors.black
      : Colors.white;
  var low = 0.0;
  var high = 1.0;
  for (var step = 0; step < 7; step++) {
    final amount = (low + high) / 2;
    if (_contrast(ink, Color.lerp(existing, neutral, amount)!) >= 3.15) {
      high = amount;
    } else {
      low = amount;
    }
  }
  return Color.lerp(existing, neutral, high);
}

Color vaultCategoryColor(AccountCategory category) => switch (category) {
  AccountCategory.social => const Color(0xFFC23B78),
  AccountCategory.email => const Color(0xFF2674CD),
  AccountCategory.finance => const Color(0xFF7445C6),
  AccountCategory.entertainment => const Color(0xFFC04549),
  AccountCategory.work => const Color(0xFF31649C),
  AccountCategory.network => const Color(0xFF007F79),
  AccountCategory.government => const Color(0xFF437720),
  AccountCategory.other ||
  AccountCategory.uncategorized => const Color(0xFF2C67C5),
};

NevIcons vaultCategoryIcon(AccountCategory? category) => switch (category) {
  AccountCategory.social => NevIcons.usersRound,
  AccountCategory.email => NevIcons.mail,
  AccountCategory.finance => NevIcons.creditCard,
  AccountCategory.entertainment => NevIcons.clapperboard,
  AccountCategory.work => NevIcons.briefcase,
  AccountCategory.network => NevIcons.wifi,
  AccountCategory.government => NevIcons.landmark,
  AccountCategory.other => NevIcons.layers,
  AccountCategory.uncategorized => NevIcons.layers,
  null => NevIcons.layoutGrid,
};
