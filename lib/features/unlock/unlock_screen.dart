import 'package:lucide_icons_flutter/lucide_icons.dart';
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
  const UnlockScreen({super.key, required this.session});
  final VaultSession session;

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _error;
  bool _useBiometrics = false;
  late final Future<bool> _available = widget.session.device
      .biometricAvailable();

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit({bool biometric = false}) async {
    final session = widget.session;
    final strings = AppLocalizations.of(context);
    final password = _password.text;
    final setup = session.configured == false;
    if (!biometric && session.configured != null && password.isEmpty) return;
    if (setup && password != _confirmation.text) {
      setState(() => _error = strings.passwordMismatch);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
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
              ? strings.biometricUnavailable
              : vaultError(strings, error),
        );
      }
    } finally {
      if (mounted) {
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
                  child: IconTile(LucideIcons.vault, size: 58),
                ),
                const SizedBox(height: 20),
                ScreenHeading(
                  title: strings.appName,
                  subtitle: setup
                      ? strings.welcomeVault
                      : strings.unlockDescription,
                ),
                const SizedBox(height: 22),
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
                                subtitle: Text(strings.biometricSetupDeferred),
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
                          icon: const Icon(LucideIcons.fingerprint),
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
