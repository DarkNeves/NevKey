import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/platform/native_feedback.dart';

enum AppearanceTheme { system, light, dark, amoled }

enum VisualStyle { classic, minimal, express }

enum AccentColor {
  blue(Color(0xFF2C67C5)),
  teal(Color(0xFF087B74)),
  violet(Color(0xFF6F4BC6)),
  ocean(Color(0xFF3987D4)),
  indigo(Color(0xFF5965D8)),
  purple(Color(0xFF9565D6)),
  lavender(Color(0xFFA187D9)),
  emerald(Color(0xFF319B75)),
  petroleum(Color(0xFF279C9B)),
  turquoise(Color(0xFF36A9BC)),
  pink(Color(0xFFCF709D)),
  coral(Color(0xFFD77D70)),
  red(Color(0xFFC95059)),
  amber(Color(0xFFCF9A43));

  const AccentColor(this.color);
  final Color color;
}

typedef Appearance = ({
  AppearanceTheme theme,
  VisualStyle style,
  AccentColor accent,
  Color? customAccent,
  bool haptics,
});

class AppearancePreferences extends ChangeNotifier {
  AppearancePreferences(this._store, {required this._feedback});

  static const themeKey = 'appearance.theme';
  static const styleKey = 'appearance.style';
  static const accentKey = 'appearance.accent';
  static const hapticsKey = 'appearance.haptics';

  static const autoLockKey = 'security.autoLockSeconds';
  static const clipboardKey = 'security.clipboardSeconds';
  final SharedPreferences _store;

  int get autoLockSeconds {
    final value = _store.getInt(autoLockKey);
    return const [0, 30, 60, 300, 900].contains(value) ? value! : 60;
  }

  int get clipboardSeconds {
    final value = _store.getInt(clipboardKey);
    return const [0, 15, 30, 60].contains(value) ? value! : 30;
  }

  Future<void> setAutoLockSeconds(int value) =>
      _setDuration(autoLockKey, value);
  Future<void> setClipboardSeconds(int value) =>
      _setDuration(clipboardKey, value);

  Future<void> _setDuration(String key, int value) async {
    await _store.setInt(key, value);
    notifyListeners();
  }

  final NativeFeedback _feedback;

  Appearance get value => (
    theme: _read(themeKey, AppearanceTheme.values),
    style: _read(styleKey, VisualStyle.values),
    accent: _read(accentKey, AccentColor.values),
    customAccent: _customAccent(),
    haptics: _store.getBool(hapticsKey) ?? true,
  );

  T _read<T extends Enum>(String key, List<T> values) {
    final name = _store.getString(key);
    return values.firstWhere(
      (item) => item.name == name,
      orElse: () => values.first,
    );
  }

  Future<void> setTheme(AppearanceTheme theme) => _select(themeKey, theme);
  Future<void> setStyle(VisualStyle style) => _select(styleKey, style);
  Future<void> setAccent(AccentColor accent) => _select(accentKey, accent);

  Color? _customAccent() {
    final saved = _store.getString(accentKey);
    if (saved == null || !saved.startsWith('custom:')) return null;
    final rgb = saved.substring(7);
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(rgb)) return null;
    return Color(0xFF000000 | int.parse(rgb, radix: 16));
  }

  Future<void> setCustomAccent(Color accent) async {
    final rgb = (accent.toARGB32() & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0');
    if (_store.getString(accentKey) == 'custom:$rgb') return;
    await _store.setString(accentKey, 'custom:$rgb');
    notifyListeners();
    await pulse();
  }

  Future<void> setHaptics(bool enabled) async {
    if (value.haptics == enabled) return;
    await _store.setBool(hapticsKey, enabled);
    notifyListeners();
    if (enabled) await pulse();
  }

  Future<void> _select(String key, Enum value) async {
    if (_store.getString(key) == value.name) return;
    await _store.setString(key, value.name);
    notifyListeners();
    await pulse();
  }

  Future<void> pulse() async {
    if (value.haptics) await _feedback.selection();
  }
}
