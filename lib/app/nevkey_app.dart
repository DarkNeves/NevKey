import 'package:material_ui/material_ui.dart';

import '../core/design_system/nevkey_theme.dart';
import '../features/settings/appearance_preferences.dart';
import '../l10n/generated/app_localizations.dart';
import '../core/security/vault_session.dart';
import '../features/unlock/unlock_screen.dart';
import 'nevkey_shell.dart';

class NevKeyApp extends StatefulWidget {
  const NevKeyApp({
    super.key,
    required this.preferences,
    required this.session,
  });
  final AppearancePreferences preferences;
  final VaultSession session;

  @override
  State<NevKeyApp> createState() => _NevKeyAppState();
}

class _NevKeyAppState extends State<NevKeyApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: widget.session.lifecycle);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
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
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: NevKeyTheme.build(appearance, brightness: Brightness.light),
        darkTheme: NevKeyTheme.build(
          appearance,
          brightness: Brightness.dark,
          amoled: appearance.theme == AppearanceTheme.amoled,
        ),
        themeMode: switch (appearance.theme) {
          AppearanceTheme.system => ThemeMode.system,
          AppearanceTheme.light => ThemeMode.light,
          AppearanceTheme.dark || AppearanceTheme.amoled => ThemeMode.dark,
        },
        themeAnimationDuration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        home: session.controller == null
            ? UnlockScreen(session: session)
            : NevKeyShell(preferences: preferences, session: session),
      );
    },
  );
}
