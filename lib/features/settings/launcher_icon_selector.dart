import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_brand.dart';
import '../../core/design_system/nev_brand_mark.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/platform/app_identity_platform.dart';
import '../../l10n/generated/app_localizations.dart';

class LauncherIconSelector extends StatefulWidget {
  const LauncherIconSelector({super.key});

  @override
  State<LauncherIconSelector> createState() => _LauncherIconSelectorState();
}

class _LauncherIconSelectorState extends State<LauncherIconSelector> {
  late Future<NevAppIcon> _selected = AppIdentityPlatform.icon();
  bool _busy = false;

  NevBrandMark _preview(NevAppIcon icon) =>
      NevBrandMark(icon: icon, dimension: NevSize.touch);

  Future<void> _select(NevAppIcon current) async {
    if (_busy) return;
    setState(() => _busy = true);
    final strings = AppLocalizations.of(context);
    try {
      final icon = await pickNevOption(
        context,
        title: strings.appIconTitle,
        options: [
          for (final icon in NevAppIcon.values)
            (value: icon, label: _label(strings, icon)),
        ],
        selected: current,
        leading: _preview,
        waitForExit: true,
      );
      if (!mounted || icon == null || icon == current) return;
      await AppIdentityPlatform.setIcon(icon);
      if (!mounted) return;
      setState(() {
        _selected = Future.value(icon);
      });
      showNevNotice(context, strings.appIconHint, kind: NevNoticeKind.info);
    } catch (_) {
      if (!mounted) return;
      _reload();
      showNevNotice(context, strings.appIconError, kind: NevNoticeKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reload() {
    setState(() {
      _selected = AppIdentityPlatform.icon();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FutureBuilder<NevAppIcon>(
      future: _selected,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Panel(
            padding: EdgeInsets.zero,
            child: NevListRow(
              title: strings.appIconTitle,
              subtitle: strings.appearanceTryAgain,
              onTap: _reload,
            ),
          );
        }
        if (snapshot.data case final icon?) {
          return NevSelector(
            label: strings.appIconTitle,
            value: _label(strings, icon),
            leading: _preview(icon),
            onTap: () => _select(icon),
          );
        }
        return Panel(child: Text(strings.appIconTitle));
      },
    );
  }
}

String _label(AppLocalizations strings, NevAppIcon icon) => switch (icon) {
  NevAppIcon.original => strings.appIconOriginal,
  NevAppIcon.black => strings.appIconBlack,
  NevAppIcon.white => strings.appIconWhite,
};
