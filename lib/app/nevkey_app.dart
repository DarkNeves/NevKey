import 'package:material_ui/material_ui.dart';

import '../core/design_system/nevkey_theme.dart';
import '../features/settings/appearance_preferences.dart';
import '../l10n/generated/app_localizations.dart';
import 'nevkey_shell.dart';

class NevKeyApp extends StatelessWidget {
  const NevKeyApp({super.key, required this.preferences});
  final AppearancePreferences preferences;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    builder: (context, _) {
      final appearance = preferences.value;
      return MaterialApp(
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
        home: NevKeyShell(preferences: preferences),
      );
    },
  );
}
