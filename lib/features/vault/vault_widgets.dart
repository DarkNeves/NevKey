import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'vault_account.dart';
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
  };
}

class ServiceBadge extends StatelessWidget {
  const ServiceBadge({
    super.key,
    required this.category,
    this.serviceId,
    this.size = 44,
  });

  final AccountCategory category;
  final String? serviceId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = switch (serviceId) {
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
      _ => NevIcons.keyRound,
    };
    final base = vaultCategoryColor(category);
    final dark = context.palette.brightness == Brightness.dark;
    final ink = dark
        ? Color.lerp(base, Colors.white, .45)!
        : Color.lerp(base, Colors.black, .19)!;
    final fill = Color.alphaBlend(
      base.withValues(alpha: dark ? .20 : .105),
      context.tokens.panel,
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * .32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.alphaBlend(ink.withValues(alpha: .09), fill), fill],
          ),
          border: Border.all(color: ink.withValues(alpha: .18)),
        ),
        child: NevIcon(icon, color: ink, size: size * .49),
      ),
    );
  }
}

Color vaultCategoryColor(AccountCategory category) => switch (category) {
  AccountCategory.social => const Color(0xFFC23B78),
  AccountCategory.email => const Color(0xFF2674CD),
  AccountCategory.finance => const Color(0xFF7445C6),
  AccountCategory.entertainment => const Color(0xFFC04549),
  AccountCategory.work => const Color(0xFF31649C),
  AccountCategory.network => const Color(0xFF007F79),
  AccountCategory.government => const Color(0xFF437720),
  AccountCategory.other => const Color(0xFF2C67C5),
};

NevIcons vaultCategoryIcon(AccountCategory? category) => switch (category) {
  AccountCategory.social => NevIcons.usersRound,
  AccountCategory.email => NevIcons.mail,
  AccountCategory.finance => NevIcons.landmark,
  AccountCategory.entertainment => NevIcons.clapperboard,
  AccountCategory.work => NevIcons.briefcase,
  AccountCategory.network => NevIcons.wifi,
  AccountCategory.government => NevIcons.shield,
  AccountCategory.other => NevIcons.layers,
  null => NevIcons.layoutGrid,
};
