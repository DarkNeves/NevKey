import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'logo_discovery.dart';
import 'service_appearance.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

enum LogoResultOrigin { current, catalog, cached, official, commons }

typedef LogoResult = ({AccountLogo logo, LogoResultOrigin origin});

class LogoResultsSheet extends StatelessWidget {
  const LogoResultsSheet({
    super.key,
    required this.local,
    required this.remote,
    required this.cancellation,
    required this.host,
    required this.category,
  });

  final List<LogoResult> local;
  final Future<List<LogoCandidate>> remote;
  final LogoCancellation cancellation;
  final String host;
  final AccountCategory category;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    void finish([LogoResult? result]) {
      cancellation.cancel();
      Navigator.of(context).pop(result);
    }

    return NevSheetPage(
      title: strings.serviceLogoResults,
      body: FutureBuilder<List<LogoCandidate>>(
        future: remote,
        builder: (context, snapshot) {
          final choices = <LogoResult>[
            ...local,
            for (final item in snapshot.data ?? const <LogoCandidate>[])
              (
                logo: AccountLogo.downloaded(item.image),
                origin: item.source == LogoSource.commons
                    ? LogoResultOrigin.commons
                    : LogoResultOrigin.official,
              ),
          ];
          return ListView.separated(
            itemCount: choices.length + 1,
            padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
            separatorBuilder: (_, _) => const SizedBox(height: NevSpace.xs),
            itemBuilder: (context, index) {
              if (index == choices.length) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return NevStatus(
                    title: strings.serviceLogoLoading,
                    busy: true,
                  );
                }
                if (choices.isEmpty) {
                  return DemoNotice(strings.serviceLogoUnavailable);
                }
                return const SizedBox.shrink();
              }
              final option = choices[index];
              final origin = switch (option.origin) {
                LogoResultOrigin.current => strings.logoOriginCurrent,
                LogoResultOrigin.catalog => strings.logoOriginCatalog,
                LogoResultOrigin.cached => strings.logoOriginCached,
                LogoResultOrigin.official => host,
                LogoResultOrigin.commons => strings.logoOriginCommons,
              };
              return Panel(
                padding: EdgeInsets.zero,
                child: NevListRow(
                  title: origin,
                  subtitle: option.origin == LogoResultOrigin.commons
                      ? strings.logoOriginCommonsLicense
                      : null,
                  leading: ServiceBadge(
                    category: category,
                    appearance: ServiceAppearance(logo: option.logo),
                    size: NevSize.touch,
                  ),
                  onTap: () => finish(option),
                ),
              );
            },
          );
        },
      ),
      actions: NevAction(
        label: strings.cancel,
        tone: NevActionTone.cancel,
        onTap: () => finish(),
      ),
    );
  }
}
