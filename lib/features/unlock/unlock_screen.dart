import 'dart:async';
import 'dart:ui' as ui;

import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/security/vault_session.dart';
import '../../l10n/generated/app_localizations.dart';

String vaultError(AppLocalizations strings, Object error) => switch (error) {
  VaultException(problem: VaultProblem.incorrectPassword) =>
    strings.passwordIncorrect,
  VaultException(problem: VaultProblem.weakPassword) => strings.weakPassword,
  VaultException(problem: VaultProblem.biometric) =>
    strings.biometricUnavailable,
  VaultException(problem: VaultProblem.backup) => strings.backupInvalid,
  _ => strings.vaultUnavailable,
};

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key, required this.session, this.booting = false});
  final VaultSession session;
  final bool booting;

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _error;
  bool _useBiometrics = false;
  late final Future<bool> _available = _canUseBiometrics();
  late final AppLifecycleListener _lifecycle;
  bool _automaticAttempted = false;
  bool _leftForeground = false;
  bool _requestActive = false;
  int _foreground = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    _scheduleBiometrics();
  }

  @override
  void didUpdateWidget(covariant UnlockScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.booting && !widget.booting) _scheduleBiometrics();
  }

  void _onLifecycle(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (!_requestActive && !_leftForeground) {
        _leftForeground = true;
        _foreground++;
      }
    } else if (state == AppLifecycleState.resumed && !_requestActive) {
      if (_leftForeground) {
        _leftForeground = false;
        _automaticAttempted = false;
      }
      _scheduleBiometrics();
    }
  }

  void _scheduleBiometrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_maybePrompt());
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<bool> _canUseBiometrics() async {
    try {
      return await widget.session.device.biometricAvailable();
    } catch (_) {
      return false;
    }
  }

  Future<void> _maybePrompt() async {
    final session = widget.session;
    if (widget.booting ||
        _automaticAttempted ||
        _requestActive ||
        session.configured != true ||
        !session.biometricEnabled ||
        session.busy ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _automaticAttempted = true;
    final foreground = _foreground;
    final available = await _canUseBiometrics();
    if (!mounted ||
        !available ||
        foreground != _foreground ||
        _password.text.isNotEmpty ||
        _requestActive ||
        session.busy ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    await _submit(biometric: true);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit({bool biometric = false}) async {
    final session = widget.session;
    if (_requestActive || session.busy) return;
    final strings = AppLocalizations.of(context);
    final password = _password.text;
    final setup = session.configured == false;
    if (!biometric && session.configured != null && password.isEmpty) return;
    if (setup && password != _confirmation.text) {
      setState(() => _error = strings.passwordMismatch);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    _requestActive = true;
    if (biometric) _automaticAttempted = true;
    setState(() => _error = null);
    try {
      if (session.configured == null) {
        await session.load();
      } else if (setup) {
        await session.create(password, enrollBiometrics: _useBiometrics);
      } else if (biometric) {
        await session.unlockBiometrically();
      } else {
        await session.unlock(password);
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = biometric
              ? strings.unavailableBiometricManual
              : vaultError(strings, error),
        );
      }
    } finally {
      _requestActive = false;
      if (mounted && !biometric) {
        _password.clear();
        _confirmation.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final session = widget.session;
    final setup = session.configured == false;
    final missing = session.configured == null;
    final busy = session.busy;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final systemBar = MediaQuery.paddingOf(context).top;
    final action = missing
        ? strings.vaultRetry
        : setup
        ? strings.createVault
        : strings.unlockVault;
    return Scaffold(
      backgroundColor: context.tokens.panel,
      body: LayoutBuilder(
        builder: (context, viewport) {
          final coverHeight = (viewport.maxHeight * (keyboard ? .30 : .41))
              .clamp(keyboard ? 116.0 : 184.0, keyboard ? 164.0 : 436.0);
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: coverHeight,
                  child: _UnlockCover(topPadding: systemBar, compact: keyboard),
                ),
                Padding(
                  padding: EdgeInsets.only(top: coverHeight - 24),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.tokens.panel,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(33),
                      ),
                      border: Border(
                        top: BorderSide(color: context.tokens.line),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      minimum: const EdgeInsets.fromLTRB(24, 24, 24, 26),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 444),
                          child: widget.booting
                              ? Semantics(
                                  liveRegion: true,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SectionTitle(strings.startVault),
                                      const SizedBox(height: 14),
                                      if (context.motion != Duration.zero)
                                        const LinearProgressIndicator(
                                          minHeight: 2,
                                        ),
                                    ],
                                  ),
                                )
                              : NevEntrance(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SectionTitle(
                                        setup
                                            ? strings.unlockSetupTitle
                                            : strings.unlockWelcome,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        setup
                                            ? strings.welcomeVault
                                            : strings.unlockDescription,
                                        style: context.type.bodyMedium
                                            ?.copyWith(
                                              color: context
                                                  .palette
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 22),
                                      if (!missing) ...[
                                        NevField(
                                          fieldKey: const ValueKey(
                                            'master-password',
                                          ),
                                          controller: _password,
                                          label: strings.masterPassword,
                                          icon: NevIcons.lock,
                                          secret: true,
                                          canReveal: true,
                                          enabled: !busy,
                                        ),
                                        if (setup) ...[
                                          const SizedBox(height: 10),
                                          NevField(
                                            fieldKey: const ValueKey(
                                              'master-confirmation',
                                            ),
                                            controller: _confirmation,
                                            label: strings.confirmMaster,
                                            icon: NevIcons.lock,
                                            secret: true,
                                            canReveal: true,
                                            enabled: !busy,
                                          ),
                                          const SizedBox(height: 12),
                                          DemoNotice(strings.masterRecovery),
                                          FutureBuilder<bool>(
                                            future: _available,
                                            builder: (context, state) {
                                              if (state.data != true) {
                                                return const SizedBox.shrink();
                                              }
                                              return Material(
                                                type: MaterialType.transparency,
                                                child: SwitchListTile(
                                                  secondary: const NevIcon(
                                                    NevIcons.fingerprint,
                                                  ),
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  title: Text(
                                                    strings.biometricSetup,
                                                  ),
                                                  subtitle: Text(
                                                    strings
                                                        .biometricSetupDeferred,
                                                  ),
                                                  value: _useBiometrics,
                                                  onChanged: busy
                                                      ? null
                                                      : (value) => setState(
                                                          () => _useBiometrics =
                                                              value,
                                                        ),
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ] else if (!busy)
                                        DemoNotice(strings.vaultUnavailable),
                                      if (_error case final error?) ...[
                                        const SizedBox(height: 10),
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(
                                            error,
                                            style: TextStyle(
                                              color: context.palette.error,
                                            ),
                                          ),
                                        ),
                                      ],
                                      if (session.retrySeconds > 0)
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(
                                            strings.retrySeconds(
                                              session.retrySeconds,
                                            ),
                                          ),
                                        ),
                                      const SizedBox(height: 14),
                                      NevAction(
                                        key: const ValueKey('unlock-submit'),
                                        onTap: busy || session.retrySeconds > 0
                                            ? null
                                            : () => _submit(),
                                        tone: NevActionTone.accent,
                                        label: busy
                                            ? strings.vaultBusy
                                            : action,
                                      ),
                                      if (!setup &&
                                          session.biometricEnabled) ...[
                                        const SizedBox(height: 9),
                                        NevAction(
                                          onTap: busy
                                              ? null
                                              : () => _submit(biometric: true),
                                          icon: NevIcons.fingerprint,
                                          label: strings.biometricUnlock,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _UnlockCover extends StatelessWidget {
  const _UnlockCover({required this.topPadding, required this.compact});

  final double topPadding;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = AppLocalizations.of(context);
    return ColoredBox(
      color: const Color(0xFF071222),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _VaultEngraving(accent: tokens.heroEnd),
            ),
          ),
          Align(
            alignment: const Alignment(.62, .02),
            child: NevEntrance(
              scale: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(compact ? 17 : 27),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.alphaBlend(
                        tokens.heroEnd.withValues(alpha: .62),
                        const Color(0xFF182C49),
                      ),
                      const Color(0xFF12233B),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: tokens.heroEnd.withValues(alpha: .27),
                      blurRadius: 27,
                      offset: const Offset(0, 13),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: compact ? 45 : 72,
                  height: compact ? 45 : 72,
                  child: NevIcon(
                    NevIcons.vault,
                    size: compact ? 23 : 34,
                    color: const Color(0xFFF1F7FF),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              topPadding + 4,
              12,
              compact ? 34 : 45,
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                strings.appName,
                style: context.type.headlineLarge?.copyWith(
                  color: const Color(0xFFF3F8FF),
                  fontSize: compact ? 27 : 40,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultEngraving extends CustomPainter {
  const _VaultEngraving({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .81, size.height * .51);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          size.longestSide * .71,
          [accent.withValues(alpha: .47), accent.withValues(alpha: 0)],
          [0, 1],
        ),
    );
    final engraving = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final unit = size.shortestSide * .23;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.24);
    for (final step in [1.0, 1.37, 1.75, 2.17]) {
      final extent = unit * step;
      engraving.color = Colors.white.withValues(alpha: .19 / step);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: extent * 2,
            height: extent * 2,
          ),
          Radius.circular(extent * .38),
        ),
        engraving,
      );
    }
    canvas.restore();

    final dust = Paint()..color = const Color(0x3297B8E9);
    for (var column = 0; column < 4; column++) {
      for (var row = 0; row < 3; row++) {
        canvas.drawCircle(
          Offset(
            size.width * (.08 + column * .05),
            size.height * (.22 + row * .06),
          ),
          1.1,
          dust,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_VaultEngraving oldDelegate) =>
      oldDelegate.accent != accent;
}

Widget secretInput(
  TextEditingController controller,
  String label, {
  bool enabled = true,
}) => NevField(
  controller: controller,
  label: label,
  icon: NevIcons.lock,
  secret: true,
  enabled: enabled,
);
