import 'dart:async';
import 'dart:ui' as ui;

import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_brand.dart';
import '../../core/design_system/nev_brand_mark.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/security/vault_session.dart';
import '../../l10n/generated/app_localizations.dart';
import 'unlock_mascot.dart';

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
  bool _passwordRequested = false;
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
        _passwordRequested ||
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
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, viewport) {
          final compact = keyboard || viewport.maxHeight < 550;
          return SingleChildScrollView(
            primary: false,
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _UnlockCover(
                    compact: compact,
                    animateMark: widget.booting,
                    height: compact
                        ? 112
                        : (viewport.maxHeight * .47).clamp(265.0, 430.0),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -NevSize.entryCurve),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(NevSize.entryCurve),
                        ),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: NevSize.dialogMax,
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              NevSize.pageInset(viewport.maxWidth),
                              compact ? NevSpace.lg : NevSpace.wide,
                              NevSize.pageInset(viewport.maxWidth),
                              NevSpace.xl,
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
                                      Semantics(
                                        header: true,
                                        child: Text(
                                          setup
                                              ? strings.unlockSetupTitle
                                              : strings.unlockWelcome,
                                          style: context.type.headlineSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: NevSpace.sm),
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
                                      AnimatedSize(
                                        duration: context.motion,
                                        curve: context.tokens.curve,
                                        alignment: Alignment.topCenter,
                                        child: _authentication(
                                          strings,
                                          busy: busy,
                                          setup: setup,
                                          missing: missing,
                                          compact: compact,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _authentication(
    AppLocalizations strings, {
    required bool busy,
    required bool setup,
    required bool missing,
    required bool compact,
  }) {
    final session = widget.session;
    final showForm = setup || _passwordRequested;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!missing && showForm) ...[
          NevField(
            fieldKey: const ValueKey('master-password'),
            controller: _password,
            label: strings.masterPassword,
            icon: NevIcons.lock,
            secret: true,
            canReveal: true,
            autofocus: _passwordRequested && !setup,
            enabled: !busy,
            onSubmitted: setup ? null : (_) => _submit(),
          ),
          if (setup) ...[
            const SizedBox(height: NevSpace.md),
            NevField(
              fieldKey: const ValueKey('master-confirmation'),
              controller: _confirmation,
              label: strings.confirmMaster,
              icon: NevIcons.lock,
              secret: true,
              canReveal: true,
              enabled: !busy,
            ),
            const SizedBox(height: NevSpace.md),
            DemoNotice(strings.masterRecovery),
            FutureBuilder<bool>(
              future: _available,
              builder: (_, state) => state.data != true
                  ? const SizedBox.shrink()
                  : NevToggleRow(
                      secondary: const NevIcon(NevIcons.fingerprint),
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.biometricSetup),
                      subtitle: Text(strings.biometricSetupDeferred),
                      value: _useBiometrics,
                      onChanged: busy
                          ? null
                          : (value) => setState(() => _useBiometrics = value),
                    ),
            ),
          ],
          const SizedBox(height: NevSpace.md),
        ] else if (missing && !busy) ...[
          DemoNotice(strings.vaultUnavailable),
          const SizedBox(height: NevSpace.md),
        ],
        if (_error case final error?) ...[
          NevStatus(title: error, error: true),
          const SizedBox(height: NevSpace.md),
        ],
        if (session.retrySeconds > 0) ...[
          Semantics(
            liveRegion: true,
            child: Text(strings.retrySeconds(session.retrySeconds)),
          ),
          const SizedBox(height: NevSpace.md),
        ],
        NevAction(
          key: const ValueKey('unlock-submit'),
          onTap: busy || session.retrySeconds > 0
              ? null
              : !missing && !showForm
              ? () => setState(() => _passwordRequested = true)
              : () => _submit(),
          icon: !missing && !showForm ? NevIcons.lock : null,
          tone: NevActionTone.accent,
          label: busy
              ? strings.vaultBusy
              : missing
              ? strings.vaultRetry
              : setup
              ? strings.createVault
              : showForm
              ? strings.unlockVault
              : strings.unlockEnterPassword,
        ),
        if (!setup && !missing && session.biometricEnabled)
          FutureBuilder<bool>(
            future: _available,
            builder: (_, state) => state.data != true
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: NevSpace.sm),
                      NevAction(
                        onTap: busy ? null : () => _submit(biometric: true),
                        icon: NevIcons.fingerprint,
                        label: strings.biometricUnlock,
                      ),
                      if (!compact) ...[
                        const SizedBox(height: NevSpace.md),
                        UnlockMascot(
                          key: const ValueKey('unlock-mascot'),
                          label: strings.biometricMascot,
                          onTap: busy ? null : () => _submit(biometric: true),
                        ),
                      ],
                    ],
                  ),
          ),
      ],
    );
  }
}

class _UnlockCover extends StatelessWidget {
  const _UnlockCover({
    required this.compact,
    required this.height,
    required this.animateMark,
  });

  final bool compact;
  final bool animateMark;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final strings = AppLocalizations.of(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    const brandInk = NevBrand.polarWhite;
    final mark = NevBrandMark(
      dimension: compact ? NevSize.touch : NevSize.entryMark,
      animateOnMount: animateMark,
    );
    final wordmark = Text(
      strings.appName,
      textAlign: TextAlign.center,
      style: (compact ? context.type.titleLarge : context.type.headlineLarge)
          ?.copyWith(color: brandInk),
    );
    return ColoredBox(
      color: tokens.hero,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _VaultEngraving(accent: tokens.heroEnd),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              NevSpace.xl,
              safeTop + NevSpace.md,
              NevSpace.xl,
              NevSize.entryCurve + NevSpace.md,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: height - NevSize.entryCurve - NevSpace.md * 2,
              ),
              child: Center(
                child: compact
                    ? Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: NevSpace.md,
                        children: [mark, wordmark],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          mark,
                          const SizedBox(height: NevSpace.lg),
                          wordmark,
                        ],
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
    final center = Offset(size.width * .88, size.height * .45);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          size.longestSide * .71,
          [
            NevBrand.brightBlue.withValues(alpha: .24),
            NevBrand.blue.withValues(alpha: .19),
            accent.withValues(alpha: 0),
          ],
          const [0, .48, 1],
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
