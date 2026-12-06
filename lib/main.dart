import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/nevkey_app.dart';
import 'core/platform/native_feedback.dart';
import 'core/platform/vault_platform.dart';
import 'core/security/vault_session.dart';
import 'features/settings/appearance_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = AppearancePreferences(
    await SharedPreferences.getInstance(),
    feedback: const FlutterNativeFeedback(),
  );
  const platform = AndroidVaultPlatform();
  final session = VaultSession(
    platform,
    platform,
    autoLockSeconds: preferences.autoLockSeconds,
  );
  try {
    await session.load();
  } catch (_) {
    // A failed read leaves the retry screen available and never initializes a new vault.
  }
  runApp(NevKeyApp(preferences: preferences, session: session));
}
