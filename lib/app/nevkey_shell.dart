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

class _NevKeyShellState extends State<NevKeyShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _transition = AnimationController(
    vsync: this,
    value: 0,
  );
  int _selected = 0;
  bool _entranceStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entranceStarted) return;
    _entranceStarted = true;
    _animate();
  }

  void _animate() {
    final duration = context.motion;
    if (duration == Duration.zero) {
      _transition.value = 1;
    } else {
      _transition.duration = duration;
      _transition.forward(from: 0);
    }
  }

  void _select(int index) {
    if (_selected == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selected = index);
    unawaited(widget.preferences.pulse());
    _animate();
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
          final wide = constraints.maxWidth >= 720;
          final expanded = constraints.maxWidth >= 1060;
          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom != 0;
          final motion = _transition.drive(
            CurveTween(curve: context.tokens.curve),
          );
          return Scaffold(
            extendBody: true,
            body: Stack(
              fit: StackFit.expand,
              children: [
                const BlueprintBackdrop(),
                SafeArea(
                  bottom: wide,
                  child: Column(
                    children: [
                      if (_selected == 1) const _BrandBar(),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (wide)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  12,
                                  0,
                                  14,
                                ),
                                child: GlassSurface(
                                  liveBlur: false,
                                  radius: context.tokens.radius,
                                  child: NavigationRail(
                                    extended: expanded,
                                    labelType: expanded
                                        ? NavigationRailLabelType.none
                                        : NavigationRailLabelType.all,
                                    groupAlignment: -.85,
                                    minWidth: 96,
                                    selectedIndex: _selected,
                                    onDestinationSelected: _select,
                                    destinations: [
                                      for (final tab in tabs)
                                        NavigationRailDestination(
                                          icon: NevIcon(tab.icon),
                                          label: Text(tab.label),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            Expanded(
                              key: const ValueKey('shell-content'),
                              child: FadeTransition(
                                opacity: motion.drive(
                                  Tween(begin: .86, end: 1.0),
                                ),
                                child: SlideTransition(
                                  position: motion.drive(
                                    Tween(
                                      begin: const Offset(0, .015),
                                      end: Offset.zero,
                                    ),
                                  ),
                                  child: IndexedStack(
                                    index: _selected,
                                    sizing: StackFit.expand,
                                    children: [
                                      VaultScreen(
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
                : FloatingDock(
                    destinations: tabs,
                    selected: _selected,
                    onSelected: _select,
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
    final tokens = context.tokens;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 824),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 9,
              runSpacing: 5,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        colors: [tokens.hero, tokens.heroEnd],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .18),
                      ),
                    ),
                    child: const NevIcon(
                      NevIcons.keyRound,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(strings.appName, style: context.type.titleLarge),
                Tooltip(
                  message: strings.sessionOnly,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.palette.primaryContainer,
                      border: Border.all(color: tokens.line),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      child: Text(
                        strings.development,
                        style: context.type.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: context.palette.onPrimaryContainer,
                        ),
                      ),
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
