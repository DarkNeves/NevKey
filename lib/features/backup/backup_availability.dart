import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/design_system/components.dart';
import '../../l10n/generated/app_localizations.dart';

class BackupPreview extends StatelessWidget {
  const BackupPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return PlannedFeatureTile(
      icon: LucideIcons.files,
      title: strings.backupTitle,
      description: strings.backupDescription,
      status: strings.unavailable,
    );
  }
}
