import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'vault_account.dart';

extension VaultCategoryLabels on AppLocalizations {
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
      'instagram' => LucideIcons.camera,
      'facebook' => LucideIcons.usersRound,
      'gmail' || 'outlook' => LucideIcons.mail,
      'nubank' || 'bb' => LucideIcons.creditCard,
      'netflix' => LucideIcons.clapperboard,
      'spotify' => LucideIcons.music2,
      'govbr' => LucideIcons.landmark,
      'wifi' => LucideIcons.wifi,
      'work' => LucideIcons.briefcase,
      'github' => LucideIcons.codeXml,
      _ => LucideIcons.keyRound,
    };
    final color = switch (category) {
      AccountCategory.social => const Color(0xFFC23B78),
      AccountCategory.email => const Color(0xFF2674CD),
      AccountCategory.finance => const Color(0xFF7445C6),
      AccountCategory.entertainment => const Color(0xFFC04549),
      AccountCategory.work => const Color(0xFF31649C),
      AccountCategory.network => const Color(0xFF007F79),
      AccountCategory.government => const Color(0xFF437720),
      AccountCategory.other => const Color(0xFF2C67C5),
    };
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.tokens.radius * .61),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, Color.lerp(color, const Color(0xFF162C70), .37)!],
          ),
          border: Border.all(color: Colors.white.withValues(alpha: .14)),
        ),
        child: Icon(icon, color: Colors.white, size: size * .49),
      ),
    );
  }
}
