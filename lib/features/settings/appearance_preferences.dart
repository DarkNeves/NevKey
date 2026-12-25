import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/platform/native_feedback.dart';

import '../../core/design_system/appearance.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../vault/vault_layout.dart';

export '../../core/design_system/appearance.dart';

class AppearancePreferences extends ChangeNotifier {
  AppearancePreferences(this._store, {required this._feedback});

  static const themeKey = 'appearance.theme';
  static const styleKey = 'appearance.style';
  static const accentKey = 'appearance.accent';
  static const hapticsKey = 'appearance.haptics';
  static const gradientKey = 'appearance.vividGradient';
  static const densityKey = 'appearance.compactCards';
  static const glassKey = 'appearance.reduceGlass';
  static const serviceColorsKey = 'appearance.serviceColors';
  static const backdropKey = 'appearance.animatedBackdrop';
  static const ambientColorKey = 'appearance.ambientColor';
  static const vaultOrderKey = 'preferences.vaultOrder';
  static const carouselAxisKey = 'preferences.carouselAxis';

  VaultOrder get vaultOrder => _read(vaultOrderKey, VaultOrder.values);
  Axis get carouselAxis => _read(carouselAxisKey, Axis.values);
  AccentColor? get ambientColor =>
      AccentColor.values.asNameMap()[_store.getString(ambientColorKey)];
  Color? get ambientCustomColor => _readCustomColor(ambientColorKey);

  Future<void> setVaultOrder(VaultOrder value) => _select(vaultOrderKey, value);
  Future<void> setCarouselAxis(Axis value) => _select(carouselAxisKey, value);

  Future<void> setAmbientColor(AccentColor? value) async {
    if (ambientColor == value && ambientCustomColor == null) return;
    if (value == null) {
      await _store.remove(ambientColorKey);
      notifyListeners();
    } else {
      await _select(ambientColorKey, value);
    }
  }

  Future<void> setCustomAmbientColor(Color color) =>
      _setCustomColor(ambientColorKey, color);

  NevVisualOptions get visualOptions => NevVisualOptions(
    vividGradient: _store.getBool(gradientKey) ?? true,
    compactCards: _store.getBool(densityKey) ?? false,
    reduceGlass: _store.getBool(glassKey) ?? false,
    serviceColors: _store.getBool(serviceColorsKey) ?? true,
    animatedBackdrop: _store.getBool(backdropKey) ?? true,
    ambientSeed: ambientCustomColor ?? ambientColor?.color,
  );

  Future<void> setGradient(bool value) => _setVisual(gradientKey, value);
  Future<void> setDensity(bool value) => _setVisual(densityKey, value);
  Future<void> setReducedGlass(bool value) => _setVisual(glassKey, value);
  Future<void> setServiceColors(bool value) =>
      _setVisual(serviceColorsKey, value);
  Future<void> setAnimatedBackdrop(bool value) =>
      _setVisual(backdropKey, value);

  Future<void> _setVisual(String key, bool value) async {
    await _store.setBool(key, value);
    notifyListeners();
  }

  Future<void> resetAppearance() async {
    for (final key in [
      themeKey,
      styleKey,
      accentKey,
      hapticsKey,
      gradientKey,
      densityKey,
      glassKey,
      serviceColorsKey,
      backdropKey,
      ambientColorKey,
    ]) {
      await _store.remove(key);
    }
    notifyListeners();
  }

  static const autoLockKey = 'security.autoLockSeconds';
  static const clipboardKey = 'security.clipboardSeconds';
  static const onlineLogosKey = 'privacy.onlineLogos';

  bool get onlineLogos => _store.getBool(onlineLogosKey) ?? false;

  Future<void> setOnlineLogos(bool enabled) async {
    await _store.setBool(onlineLogosKey, enabled);
    notifyListeners();
  }

  static const institutionVersion = '1.0';
  static const acceptanceKey = 'legal.acceptance';
  static const noticeKey = 'legal.noticeVersion';

  String? _deferredVersion;

  bool get acceptedDocuments {
    final value = _store.getString(acceptanceKey);
    if (value == null) return false;
    try {
      final data = jsonDecode(value);
      return data is Map<String, dynamic> &&
          data['version'] == institutionVersion &&
          data['acceptedAt'] is String &&
          DateTime.tryParse(data['acceptedAt'] as String) != null;
    } on FormatException {
      return false;
    }
  }

  bool get shouldShowDocumentNotice =>
      !acceptedDocuments &&
      _deferredVersion != institutionVersion &&
      _store.getString(noticeKey) != institutionVersion;

  Future<void> acceptDocuments() async {
    final written = await _store.setString(
      acceptanceKey,
      jsonEncode({
        'version': institutionVersion,
        'acceptedAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );
    if (!written) {
      await _store.reload();
      throw StateError('Document acceptance could not be saved.');
    }
    notifyListeners();
  }

  Future<void> deferDocumentNotice() async {
    _deferredVersion = institutionVersion;
    try {
      await _store.setString(noticeKey, institutionVersion);
    } finally {
      notifyListeners();
    }
  }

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

  Color? _customAccent() => _readCustomColor(accentKey);

  Color? _readCustomColor(String key) {
    final saved = _store.getString(key);
    if (saved == null || !saved.startsWith('custom:')) return null;
    final rgb = saved.substring(7);
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(rgb)) return null;
    return Color(0xFF000000 | int.parse(rgb, radix: 16));
  }

  Future<void> setCustomAccent(Color accent) =>
      _setCustomColor(accentKey, accent);

  Future<void> _setCustomColor(String key, Color accent) async {
    final rgb = (accent.toARGB32() & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0');
    if (_store.getString(key) == 'custom:$rgb') return;
    await _store.setString(key, 'custom:$rgb');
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
