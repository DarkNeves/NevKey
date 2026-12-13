import '../../core/design_system/nev_interaction.dart';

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
    final action = missing
        ? strings.vaultRetry
        : setup
        ? strings.createVault
        : strings.unlockVault;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const BlueprintBackdrop(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) {
                final inset = NevSize.pageInset(viewport.maxWidth);
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    keyboard ? NevSpace.sm : NevSpace.section,
                    inset,
                    NevSpace.section,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: NevSize.dialogMax,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _UnlockCover(
                            compact: keyboard || viewport.maxHeight < 430,
                          ),
                          SizedBox(
                            height: keyboard ? NevSpace.sm : NevSpace.lg,
                          ),
                          Panel(
                            padding: EdgeInsets.all(
                              viewport.maxWidth < 360
                                  ? NevSpace.lg
                                  : NevSpace.section,
                            ),
                            child: widget.booting
                                ? NevStatus(
                                    title: strings.startVault,
                                    busy: true,
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SectionTitle(
                                        setup
                                            ? strings.unlockSetupTitle
                                            : strings.unlockWelcome,
                                      ),
                                      const SizedBox(height: NevSpace.xs),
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
                                      const SizedBox(height: NevSpace.xl),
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
                                          const SizedBox(height: NevSpace.md),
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
                                                child: NevToggleRow(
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
                                        const SizedBox(height: NevSpace.md),
                                        NevStatus(title: error, error: true),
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
                                      const SizedBox(height: NevSpace.lg),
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
                                        const SizedBox(height: NevSpace.sm),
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
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UnlockCover extends StatelessWidget {
  const _UnlockCover({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = AppLocalizations.of(context);
    final brandInk = context.palette.brightness == Brightness.light
        ? context.palette.onPrimary
        : const Color(0xFFF1F6FF);
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radius),
      child: ColoredBox(
        color: tokens.hero,
        child: Stack(
          children: [
            if (!compact)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _VaultEngraving(accent: tokens.heroEnd),
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: NevSpace.xl,
                vertical: compact ? NevSpace.md : NevSpace.wide,
              ),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        tokens.heroEnd.withValues(alpha: .55),
                        tokens.hero,
                      ),
                      borderRadius: BorderRadius.circular(tokens.controlRadius),
                      border: Border.all(
                        color: brandInk.withValues(alpha: .22),
                      ),
                    ),
                    child: SizedBox.square(
                      dimension: compact ? NevSize.touch : 64,
                      child: NevIcon(
                        NevIcons.vault,
                        size: compact ? NevSize.iconLarge : 32,
                        color: brandInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: NevSpace.lg),
                  Expanded(
                    child: Text(
                      strings.appName,
                      style:
                          (compact
                                  ? context.type.titleLarge
                                  : context.type.headlineLarge)
                              ?.copyWith(color: brandInk),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VaultEngraving extends CustomPainter {
  const _VaultEngraving({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .88, size.height * .45);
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
    for (final step in [1.0, 1.55, 2.15]) {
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
