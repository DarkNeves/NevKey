import 'dart:async';

import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design_system/nevkey_theme.dart';
import '../core/design_system/surfaces.dart';
import '../features/generator/generator_screen.dart';
import '../features/settings/appearance_preferences.dart';
import '../features/settings/settings_screen.dart';
import '../core/security/vault_session.dart';
import '../features/vault/vault_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'floating_dock.dart';

class NevKeyShell extends StatefulWidget {
  const NevKeyShell({
    super.key,
    required this.preferences,
    required this.session,
  });
  final AppearancePreferences preferences;
  final VaultSession session;

  @override
  State<NevKeyShell> createState() => _NevKeyShellState();
}

class _NevKeyShellState extends State<NevKeyShell> {
  int _selected = 0;
  final _vaultKey = GlobalKey<VaultScreenState>();
  final _collapsed = ValueNotifier(false);

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (_selected == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selected = index);
    unawaited(widget.preferences.pulse());
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final tabs = [
      (label: strings.vault, icon: NevIcons.vault),
      (label: strings.generator, icon: NevIcons.shuffle),
      (label: strings.settings, icon: NevIcons.settings),
    ];
    return PopScope(
      canPop: _selected == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _select(0);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= NevSize.railAt;
          final expanded = constraints.maxWidth >= NevSize.railExpandedAt;
          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom != 0;
          return Scaffold(
            extendBody: true,
            body: Stack(
              fit: StackFit.expand,
              children: [
                BlueprintBackdrop(vault: _selected == 0),
                SafeArea(
                  bottom: wide,
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (wide)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  NevSpace.md,
                                  NevSpace.md,
                                  0,
                                  NevSpace.md,
                                ),
                                child: NevNavigationRail(
                                  destinations: tabs,
                                  selected: _selected,
                                  onSelected: _select,
                                  expanded: expanded,
                                ),
                              ),
                            Expanded(
                              key: const ValueKey('shell-content'),
                              child: IndexedStack(
                                index: _selected,
                                sizing: StackFit.expand,
                                children: [
                                  VaultScreen(
                                    key: _vaultKey,
                                    organization: widget.preferences.vaultOrder,
                                    carouselAxis:
                                        widget.preferences.carouselAxis,
                                    useDockAction: !wide,
                                    onDockCollapsed: (value) =>
                                        _collapsed.value = value,
                                    controller: widget.session.controller!,
                                    showAddButton: !keyboardOpen,
                                    onLock: widget.session.lock,
                                    clipboardSeconds:
                                        widget.preferences.clipboardSeconds,
                                    onFeedback: widget.preferences.pulse,
                                  ),
                                  GeneratorScreen(
                                    clipboardSeconds:
                                        widget.preferences.clipboardSeconds,
                                    onFeedback: widget.preferences.pulse,
                                  ),
                                  SettingsScreen(
                                    session: widget.session,
                                    preferences: widget.preferences,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: wide || keyboardOpen
                ? null
                : ValueListenableBuilder<bool>(
                    valueListenable: _collapsed,
                    builder: (context, collapsed, _) => FloatingDock(
                      destinations: tabs,
                      selected: _selected,
                      onSelected: _select,
                      availableWidth: constraints.maxWidth,
                      collapsed: collapsed,
                      onAdd: _selected == 0
                          ? () => _vaultKey.currentState?.addAccount()
                          : null,
                      addLabel: strings.addAccount,
                    ),
                  ),
          );
        },
      ),
    );
  }
}
