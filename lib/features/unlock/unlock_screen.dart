import 'dart:async';

import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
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
    final primary = missing
        ? strings.vaultRetry
        : setup
        ? strings.createVault
        : strings.unlockVault;
    final waiting = session.busy;
    final booting = widget.booting;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const BlueprintBackdrop(),
          SafeArea(
            child: ScreenBody(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: NevEntrance(
                    scale: true,
                    child: GlassSurface(
                      radius: 22,
                      child: const SizedBox(
                        width: 66,
                        height: 66,
                        child: NevIcon(NevIcons.vault, size: 31),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ScreenHeading(
                  title: strings.appName,
                  subtitle: booting
                      ? strings.startVault
                      : setup
                      ? strings.welcomeVault
                      : strings.unlockDescription,
                ),
                const SizedBox(height: 22),
                if (booting)
                  Semantics(
                    liveRegion: true,
                    label: strings.startVault,
                    child: ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: context.motion == Duration.zero ? 0 : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  )
                else
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionTitle(primary),
                        const SizedBox(height: 12),
                        if (!missing) ...[
                          secretInput(
                            _password,
                            strings.masterPassword,
                            enabled: !waiting,
                          ),
                          if (setup) ...[
                            const SizedBox(height: 10),
                            secretInput(
                              _confirmation,
                              strings.confirmMaster,
                              enabled: !waiting,
                            ),
                            const SizedBox(height: 12),
                            DemoNotice(strings.masterRecovery),
                            FutureBuilder<bool>(
                              future: _available,
                              builder: (context, state) {
                                if (state.data != true) {
                                  return const SizedBox.shrink();
                                }
                                return SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(strings.biometricSetup),
                                  subtitle: Text(
                                    strings.biometricSetupDeferred,
                                  ),
                                  value: _useBiometrics,
                                  onChanged: waiting
                                      ? null
                                      : (value) => setState(
                                          () => _useBiometrics = value,
                                        ),
                                );
                              },
                            ),
                          ],
                        ] else if (!waiting)
                          DemoNotice(strings.vaultUnavailable),
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              style: TextStyle(color: context.palette.error),
                            ),
                          ),
                        ],
                        if (session.retrySeconds > 0)
                          Text(strings.retrySeconds(session.retrySeconds)),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: waiting || session.retrySeconds > 0
                              ? null
                              : () => _submit(),
                          child: Text(waiting ? strings.vaultBusy : primary),
                        ),
                        if (!setup && session.biometricEnabled)
                          OutlinedButton.icon(
                            onPressed: waiting
                                ? null
                                : () => _submit(biometric: true),
                            icon: const NevIcon(NevIcons.fingerprint),
                            label: Text(strings.biometricUnlock),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget secretInput(
  TextEditingController controller,
  String label, {
  bool enabled = true,
}) => TextField(
  controller: controller,
  obscureText: true,
  enabled: enabled,
  autocorrect: false,
  enableSuggestions: false,
  enableIMEPersonalizedLearning: false,
  decoration: InputDecoration(labelText: label),
);
