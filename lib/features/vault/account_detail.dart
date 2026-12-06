import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/platform/vault_clipboard.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_editor.dart';
import 'vault_controller.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

enum AccountDetailResult { deleted }

class AccountDetail extends StatefulWidget {
  const AccountDetail({
    super.key,
    required this.controller,
    required this.accountId,
    required this.clipboardSeconds,
  });
  final VaultController controller;
  final int clipboardSeconds;
  final int accountId;

  @override
  State<AccountDetail> createState() => _AccountDetailState();
}

class _AccountDetailState extends State<AccountDetail> {
  bool _showPassword = false;

  Future<void> _copy(String value) async {
    final strings = AppLocalizations.of(context);
    try {
      await VaultClipboard(seconds: widget.clipboardSeconds).copy(value);
      if (mounted) _notice(strings.copied);
    } on PlatformException {
      if (mounted) _notice(strings.copyFailed);
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _edit(VaultAccount account) async {
    setState(() => _showPassword = false);
    final updated = await pushNevKeyPage<AccountFields>(
      context,
      AccountEditor(initial: account.fields),
    );
    if (!mounted || updated == null) return;
    try {
      await widget.controller.save(updated, id: account.id);
      if (mounted) _notice(AppLocalizations.of(context).accountUpdated);
    } catch (_) {
      if (mounted) _notice(AppLocalizations.of(context).accountWriteFailed);
    }
  }

  Future<void> _delete(VaultAccount account) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: context.motion == Duration.zero
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => AlertDialog(
        title: Text(strings.deleteTitle),
        content: Text(strings.deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: context.palette.error,
              foregroundColor: context.palette.onError,
            ),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await widget.controller.delete(account.id);
      if (mounted) Navigator.of(context).pop(AccountDetailResult.deleted);
    } catch (_) {
      if (mounted) _notice(AppLocalizations.of(context).accountWriteFailed);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final account = widget.controller.byId(widget.accountId);
      if (account == null) return const SizedBox.shrink();
      final fields = account.fields;
      final strings = AppLocalizations.of(context);
      final dates = MaterialLocalizations.of(context);
      return FeaturePage(
        title: fields.service,
        footer: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => _delete(account),
              style: TextButton.styleFrom(
                foregroundColor: context.palette.error,
              ),
              icon: const Icon(LucideIcons.trash2, size: 17),
              label: Text(strings.delete),
            ),
            FilledButton.icon(
              onPressed: () => _edit(account),
              icon: const Icon(LucideIcons.pencil, size: 17),
              label: Text(strings.edit),
            ),
          ],
        ),
        child: ScreenBody(
          children: [
            Panel(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ServiceBadge(
                    category: fields.category,
                    serviceId: fields.serviceId,
                    size: 53,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fields.name,
                          style: context.type.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          strings.categoryLabel(fields.category),
                          style: context.type.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  if (fields.favorite)
                    Tooltip(
                      message: strings.favoriteAccount,
                      child: Icon(
                        LucideIcons.star,
                        size: 19,
                        color: context.palette.primary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              child: Column(
                children: [
                  if (fields.username.isNotEmpty)
                    _field(
                      strings.username,
                      fields.username,
                      strings.copyUsername,
                      fields.username,
                    ),
                  if (fields.email.isNotEmpty)
                    _field(
                      strings.email,
                      fields.email,
                      strings.copyEmail,
                      fields.email,
                    ),
                  if (fields.password.isNotEmpty)
                    _field(
                      strings.password,
                      _showPassword ? fields.password : '••••••••••',
                      strings.copyPassword,
                      fields.password,
                      action: IconButton(
                        tooltip: _showPassword
                            ? strings.hidePassword
                            : strings.showPassword,
                        onPressed: () =>
                            setState(() => _showPassword = !_showPassword),
                        icon: Icon(
                          _showPassword ? LucideIcons.eyeOff : LucideIcons.eye,
                          size: 20,
                        ),
                      ),
                    ),
                  if (fields.notes.isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(strings.accountNotes),
                      subtitle: Text(fields.notes),
                    ),
                  if (fields.username.isEmpty &&
                      fields.email.isEmpty &&
                      fields.password.isEmpty &&
                      fields.notes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        strings.formNotice,
                        style: context.type.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            Text(
              strings.createdDate(dates.formatMediumDate(account.createdAt)),
              style: context.type.bodySmall?.copyWith(
                color: context.palette.onSurfaceVariant,
              ),
            ),
            if (account.createdAt != account.updatedAt)
              Text(
                strings.updatedDate(dates.formatMediumDate(account.updatedAt)),
                style: context.type.bodySmall?.copyWith(
                  color: context.palette.onSurfaceVariant,
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _field(
    String label,
    String display,
    String copyLabel,
    String value, {
    Widget? action,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.type.labelLarge),
                Text(
                  display,
                  style: context.type.bodyMedium?.copyWith(
                    color: context.palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        ?action,
        IconButton(
          tooltip: copyLabel,
          onPressed: () => _copy(value),
          icon: const Icon(LucideIcons.copy, size: 20),
        ),
      ],
    ),
  );
}
