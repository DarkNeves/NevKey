import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/nevkey_app.dart';
import 'core/platform/native_feedback.dart';
import 'features/settings/appearance_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = AppearancePreferences(
    await SharedPreferences.getInstance(),
    feedback: const FlutterNativeFeedback(),
  );
  runApp(NevKeyApp(preferences: preferences));
}
