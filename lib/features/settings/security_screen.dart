import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/nev_overlays.dart';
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

  void _notice(String value, {NevNoticeKind kind = NevNoticeKind.success}) {
    if (mounted) showNevNotice(context, value, kind: kind);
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
        kind: NevNoticeKind.error,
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
      final confirmed = await showNevOverlay<bool>(
        context,
        builder: (context) => NevDialog(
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
  }) => showNevOverlay<List<String>>(
    context,
    builder: (_) => _PasswordDialog(title, fields, confirm: confirm),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final session = widget.session;
    final prefs = widget.preferences;
    String lockLabel(int seconds) => seconds == 0
        ? strings.immediate
        : seconds < 60
        ? strings.secondsLabel(seconds)
        : strings.minutesLabel(seconds ~/ 60);
    String clipboardLabel(int seconds) =>
        seconds == 0 ? strings.never : strings.secondsLabel(seconds);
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
                  NevListRow(
                    leading: const IconTile(NevIcons.lock),
                    onTap: session.lock,
                    title: strings.lockVault,
                  ),
                  const Divider(height: NevSize.outline),
                  NevListRow(
                    leading: const IconTile(NevIcons.keyRound),
                    onTap: session.busy ? null : _changePassword,
                    title: strings.changeMaster,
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
                  const SizedBox(height: NevSpace.lg),
                  NevSelector(
                    label: strings.autoLock,
                    value: lockLabel(prefs.autoLockSeconds),
                    onTap: () async {
                      final seconds = await pickNevOption(
                        context,
                        title: strings.autoLock,
                        selected: prefs.autoLockSeconds,
                        options: [
                          for (final value in [0, 30, 60, 300, 900])
                            (value: value, label: lockLabel(value)),
                        ],
                      );
                      if (seconds == null || !mounted) return;
                      session.autoLockSeconds = seconds;
                      await prefs.setAutoLockSeconds(seconds);
                    },
                  ),
                  const SizedBox(height: 12),
                  NevSelector(
                    label: strings.clipboardTimeout,
                    value: clipboardLabel(prefs.clipboardSeconds),
                    onTap: () async {
                      final seconds = await pickNevOption(
                        context,
                        title: strings.clipboardTimeout,
                        selected: prefs.clipboardSeconds,
                        options: [
                          for (final value in [0, 15, 30, 60])
                            (value: value, label: clipboardLabel(value)),
                        ],
                      );
                      if (seconds != null && mounted) {
                        await prefs.setClipboardSeconds(seconds);
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: NevSpace.section),
            SectionTitle(strings.backupTitle),
            const SizedBox(height: 8),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(strings.backupDescription),
                  const SizedBox(height: NevSpace.md),
                  NevAction(
                    onTap: session.busy ? null : _export,
                    label: strings.backupExport,
                  ),
                  const SizedBox(height: NevSpace.sm),
                  NevAction(
                    onTap: session.busy ? null : _restore,
                    label: session.hasPendingBackup
                        ? strings.backupResume
                        : strings.backupImport,
                  ),
                  const SizedBox(height: NevSpace.md),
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
    return NevDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, label) in widget.fields.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: secretInput(_controllers[index], label),
            ),
          if (_mismatch)
            NevStatus(title: strings.passwordMismatch, error: true),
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
