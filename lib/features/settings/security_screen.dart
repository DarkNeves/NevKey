import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/security/vault_session.dart';
import '../../l10n/generated/app_localizations.dart';
import '../unlock/unlock_screen.dart';
import 'appearance_preferences.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({
    super.key,
    required this.session,
    required this.preferences,
  });
  final VaultSession session;
  final AppearancePreferences preferences;

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  late final Future<bool> _available = widget.session.device
      .biometricAvailable();

  void _notice(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  Future<void> _run(
    Future<void> Function() task, {
    bool backup = false,
    bool biometric = false,
  }) async {
    final strings = AppLocalizations.of(context);
    try {
      await task();
    } catch (error) {
      _notice(
        backup
            ? strings.backupInvalid
            : biometric
            ? strings.biometricUnavailable
            : vaultError(strings, error),
      );
    }
  }

  Future<void> _changePassword() async {
    final strings = AppLocalizations.of(context);
    final session = widget.session;
    final values = await _ask(strings.changeMaster, [
      strings.currentMaster,
      strings.newMaster,
      strings.confirmPassword,
    ], confirm: true);
    if (values == null || !mounted) return;
    await _run(() async {
      await session.changePassword(values[0], values[1]);
      _notice(strings.passwordChanged);
    });
  }

  Future<void> _export() async {
    final strings = AppLocalizations.of(context);
    final session = widget.session;
    final values = await _ask(strings.backupExport, [
      strings.backupPassword,
      strings.confirmPassword,
    ], confirm: true);
    if (values == null || !mounted) return;
    await _run(() async {
      if (await session.export(values[0])) _notice(strings.backupSaved);
    });
  }

  Future<void> _restore() async {
    final strings = AppLocalizations.of(context);
    final session = widget.session;
    await _run(() async {
      final backup = await session.selectBackup();
      if (backup == null || !mounted) return;
      final values = await _ask(strings.backupImport, [strings.backupPassword]);
      if (!mounted) return;
      if (values == null) {
        session.discardPendingBackup();
        return;
      }
      final accounts = await session.validateBackup(backup, values[0]);
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        animationStyle: context.motion == Duration.zero
            ? AnimationStyle.noAnimation
            : null,
        builder: (context) => AlertDialog(
          title: Text(strings.backupConfirm),
          content: Text(strings.backupCount(accounts.length)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(strings.backupReplace),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (confirmed != true) {
        session.discardPendingBackup();
        return;
      }
      await session.restore(accounts);
      _notice(strings.backupRestored);
    }, backup: true);
  }

  Future<List<String>?> _ask(
    String title,
    List<String> fields, {
    bool confirm = false,
  }) => showDialog<List<String>>(
    context: context,
    animationStyle: context.motion == Duration.zero
        ? AnimationStyle.noAnimation
        : null,
    builder: (_) => _PasswordDialog(title, fields, confirm: confirm),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final session = widget.session;
    final prefs = widget.preferences;
    return FeaturePage(
      title: strings.securityTitle,
      child: ListenableBuilder(
        listenable: Listenable.merge([session, prefs]),
        builder: (context, _) => ScreenBody(
          children: [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton(
                    onPressed: session.lock,
                    child: Text(strings.lockVault),
                  ),
                  OutlinedButton(
                    onPressed: session.busy ? null : _changePassword,
                    child: Text(strings.changeMaster),
                  ),
                  if (session.retrySeconds > 0)
                    Text(strings.retrySeconds(session.retrySeconds)),
                  FutureBuilder<bool>(
                    future: _available,
                    builder: (context, state) {
                      if (!session.biometricEnabled && state.data != true) {
                        return DemoNotice(strings.biometricUnavailable);
                      }
                      return SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: session.biometricEnabled,
                        title: Text(strings.biometricSetup),
                        subtitle: Text(
                          session.biometricEnabled
                              ? strings.biometricActive
                              : strings.biometricEnable,
                        ),
                        onChanged: session.busy
                            ? null
                            : (on) => _run(
                                on
                                    ? session.enableBiometrics
                                    : session.disableBiometrics,
                                biometric: true,
                              ),
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<int>(
                    initialValue: prefs.autoLockSeconds,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: strings.autoLock),
                    items: [
                      for (final seconds in [0, 30, 60, 300, 900])
                        DropdownMenuItem(
                          value: seconds,
                          child: Text(
                            seconds == 0
                                ? strings.immediate
                                : seconds < 60
                                ? strings.secondsLabel(seconds)
                                : strings.minutesLabel(seconds ~/ 60),
                          ),
                        ),
                    ],
                    onChanged: (seconds) async {
                      if (seconds == null) return;
                      session.autoLockSeconds = seconds;
                      await prefs.setAutoLockSeconds(seconds);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: prefs.clipboardSeconds,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: strings.clipboardTimeout,
                    ),
                    items: [
                      for (final seconds in [0, 15, 30, 60])
                        DropdownMenuItem(
                          value: seconds,
                          child: Text(
                            seconds == 0
                                ? strings.never
                                : strings.secondsLabel(seconds),
                          ),
                        ),
                    ],
                    onChanged: (seconds) async {
                      if (seconds != null) {
                        await prefs.setClipboardSeconds(seconds);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            SectionTitle(strings.backupTitle),
            const SizedBox(height: 8),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(strings.backupDescription),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: session.busy ? null : _export,
                    child: Text(strings.backupExport),
                  ),
                  OutlinedButton(
                    onPressed: session.busy ? null : _restore,
                    child: Text(
                      session.hasPendingBackup
                          ? strings.backupResume
                          : strings.backupImport,
                    ),
                  ),
                  const SizedBox(height: 10),
                  DemoNotice(strings.backupPrivacy),
                ],
              ),
            ),
            const SizedBox(height: 16),
            DemoNotice(strings.securityPrivacy),
          ],
        ),
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog(this.title, this.fields, {required this.confirm});
  final String title;
  final List<String> fields;
  final bool confirm;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  late final _controllers = [
    for (final _ in widget.fields) TextEditingController(),
  ];
  bool _mismatch = false;

  @override
  void dispose() {
    for (final input in _controllers) {
      input.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, label) in widget.fields.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: secretInput(_controllers[index], label),
            ),
          if (_mismatch)
            Text(
              strings.passwordMismatch,
              style: TextStyle(color: context.palette.error),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          onPressed: () {
            final values = [for (final field in _controllers) field.text];
            if (values.any((value) => value.isEmpty)) return;
            if (widget.confirm && values.last != values[values.length - 2]) {
              setState(() => _mismatch = true);
              return;
            }
            Navigator.pop(context, values);
          },
          child: Text(strings.securityApply),
        ),
      ],
    );
  }
}
