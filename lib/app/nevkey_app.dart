import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:material_ui/material_ui.dart';

import '../core/design_system/nevkey_theme.dart';
import '../core/design_system/nev_scroll_behavior.dart';
import '../core/design_system/nev_overlays.dart';
import '../features/settings/appearance_preferences.dart';
import '../features/settings/institution_screen.dart';
import '../features/vault/logo_discovery.dart';
import '../l10n/generated/app_localizations.dart';
import '../core/security/vault_session.dart';
import '../features/unlock/unlock_screen.dart';
import 'nevkey_shell.dart';

class NevKeyApp extends StatefulWidget {
  const NevKeyApp({
    super.key,
    required this.preferences,
    required this.session,
    this.loadOnStart = false,
    this.logoDiscovery,
  });
  final AppearancePreferences preferences;
  final VaultSession session;
  final bool loadOnStart;
  final LogoDiscovery? logoDiscovery;

  @override
  State<NevKeyApp> createState() => _NevKeyAppState();
}

class _NevKeyAppState extends State<NevKeyApp> {
  late final AppLifecycleListener _lifecycle;
  late bool _booting = widget.loadOnStart;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: widget.session.lifecycle);
    if (_booting) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_load());
      });
    }
  }

  Future<void> _load() async {
    try {
      await widget.session.load();
    } catch (_) {
      // Unavailable storage leads to the retry screen.
    } finally {
      if (mounted) setState(() => _booting = false);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Widget _home(AppearancePreferences preferences, VaultSession session) {
    final needsSetup =
        !preferences.acceptedDocuments &&
        session.configured == false &&
        session.controller == null;
    final showNotice =
        session.controller != null && preferences.shouldShowDocumentNotice;
    if (!_booting && (needsSetup || showNotice)) {
      return InstitutionWelcome(
        preferences: preferences,
        firstAccess: needsSetup,
      );
    }
    if (session.controller == null || _booting) {
      return UnlockScreen(session: session, booting: _booting);
    }
    return NevKeyShell(preferences: preferences, session: session);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.preferences, widget.session]),
    builder: (context, _) {
      final preferences = widget.preferences;
      final session = widget.session;
      final appearance = preferences.value;
      return MaterialApp(
        key: ObjectKey(session.controller ?? session),
        debugShowCheckedModeBanner: false,
        scrollBehavior: const NevScrollBehavior(),
        builder: (context, child) => LogoLookupScope(
          discovery: widget.logoDiscovery,
          enabled: widget.logoDiscovery != null && preferences.onlineLogos,
          child: NevNoticeHost(child: child ?? const SizedBox.shrink()),
        ),
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          cupertino.GlobalCupertinoLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: NevKeyTheme.build(
          appearance,
          brightness: Brightness.light,
          visual: preferences.visualOptions,
        ),
        darkTheme: NevKeyTheme.build(
          appearance,
          brightness: Brightness.dark,
          visual: preferences.visualOptions,
          amoled: appearance.theme == AppearanceTheme.amoled,
        ),
        themeMode: switch (appearance.theme) {
          AppearanceTheme.system => ThemeMode.system,
          AppearanceTheme.light => ThemeMode.light,
          AppearanceTheme.dark || AppearanceTheme.amoled => ThemeMode.dark,
        },
        themeAnimationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : NevMotion.themeChange,
        themeAnimationCurve: Curves.easeOutCubic,
        home: _home(preferences, session),
      );
    },
  );
}
