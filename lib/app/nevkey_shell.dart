import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/design_system/nevkey_theme.dart';
import '../features/generator/generator_screen.dart';
import '../features/settings/appearance_preferences.dart';
import '../features/settings/settings_screen.dart';
import '../features/vault/vault_screen.dart';
import '../l10n/generated/app_localizations.dart';

class NevKeyShell extends StatefulWidget {
  const NevKeyShell({super.key, required this.preferences});
  final AppearancePreferences preferences;

  @override
  State<NevKeyShell> createState() => _NevKeyShellState();
}

class _NevKeyShellState extends State<NevKeyShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _transition = AnimationController(
    vsync: this,
    value: 1,
  );
  int _selected = 0;

  void _select(int index) {
    if (_selected == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selected = index);
    unawaited(widget.preferences.pulse());
    final duration = context.motion;
    if (duration == Duration.zero) {
      _transition.value = 1;
    } else {
      _transition.duration = duration;
      _transition.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _transition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final tabs = [
      (strings.vault, LucideIcons.vault),
      (strings.generator, LucideIcons.shuffle),
      (strings.settings, LucideIcons.settings),
    ];
    return PopScope(
      canPop: _selected == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _select(0);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final expanded = constraints.maxWidth >= 1060;
          final pages = IndexedStack(
            index: _selected,
            sizing: StackFit.expand,
            children: [
              VaultScreen(onFeedback: widget.preferences.pulse),
              GeneratorScreen(onFeedback: widget.preferences.pulse),
              SettingsScreen(preferences: widget.preferences),
            ],
          );
          final motion = _transition.drive(
            CurveTween(curve: context.tokens.curve),
          );

          return Scaffold(
            body: SafeArea(
              bottom: wide,
              child: Column(
                children: [
                  const _BrandBar(),
                  Expanded(
                    child: Row(
                      children: [
                        if (wide) ...[
                          NavigationRail(
                            extended: expanded,
                            labelType: expanded
                                ? NavigationRailLabelType.none
                                : NavigationRailLabelType.all,
                            groupAlignment: -0.92,
                            minWidth: 102,
                            selectedIndex: _selected,
                            onDestinationSelected: _select,
                            destinations: [
                              for (final (label, icon) in tabs)
                                NavigationRailDestination(
                                  icon: Icon(icon),
                                  label: Text(label),
                                ),
                            ],
                          ),
                          const VerticalDivider(width: 1),
                        ],
                        Expanded(
                          child: FadeTransition(
                            opacity: motion,
                            child: SlideTransition(
                              position: motion.drive(
                                Tween(
                                  begin: const Offset(0, .018),
                                  end: Offset.zero,
                                ),
                              ),
                              child: pages,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: wide
                ? null
                : DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: context.tokens.line),
                      ),
                    ),
                    child: NavigationBar(
                      animationDuration: context.motion,
                      selectedIndex: _selected,
                      onDestinationSelected: _select,
                      destinations: [
                        for (final (label, icon) in tabs)
                          NavigationDestination(
                            icon: Icon(icon, size: 22),
                            label: label,
                          ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

class _BrandBar extends StatelessWidget {
  const _BrandBar();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 824),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 9, 20, 5),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 5,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: context.palette.primary,
                    ),
                    child: Icon(
                      LucideIcons.keyRound,
                      size: 19,
                      color: context.palette.onPrimary,
                    ),
                  ),
                ),
                Text(strings.appName, style: context.type.titleLarge),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: context.tokens.line),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    strings.development,
                    style: context.type.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.palette.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
