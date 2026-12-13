import '../../core/design_system/nev_interaction.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/platform/vault_clipboard.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_editor.dart';
import 'service_templates.dart';
import 'vault_account.dart';
import 'vault_controller.dart';
import 'vault_widgets.dart';

enum AccountDetailResult { deleted }

class AccountDetail extends StatefulWidget {
  const AccountDetail({
    super.key,
    required this.controller,
    required this.accountId,
    required this.clipboardSeconds,
    required this.onFeedback,
  });

  final VaultController controller;
  final int accountId;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;

  @override
  State<AccountDetail> createState() => _AccountDetailState();
}

class _AccountDetailState extends State<AccountDetail> {
  final _revealed = <Object>{};
  bool _writing = false;

  Future<void> _copy(String value, String notice) async {
    final strings = AppLocalizations.of(context);
    try {
      await VaultClipboard(seconds: widget.clipboardSeconds).copy(value);
      if (!mounted) return;
      unawaited(widget.onFeedback());
      showNevNotice(context, notice);
    } on PlatformException {
      if (mounted) {
        showNevNotice(context, strings.copyFailed, kind: NevNoticeKind.error);
      }
    }
  }

  Future<void> _edit(VaultAccount account) async {
    unawaited(widget.onFeedback());
    setState(_revealed.clear);
    final updated = await pushNevKeyPage<bool>(
      context,
      AccountEditor(
        initial: account,
        cachedLogo: widget.controller.cachedWebsiteLogo,
        persist: (fields, profile, customFields, appearance) =>
            widget.controller.save(
              fields,
              profile: profile,
              id: account.id,
              customFields: customFields,
              appearance: appearance,
            ),
        onFeedback: widget.onFeedback,
      ),
    );
    if (mounted && updated == true) {
      showNevNotice(context, AppLocalizations.of(context).accountUpdated);
    }
  }

  Future<void> _favorite(VaultAccount account) async {
    unawaited(widget.onFeedback());
    final f = account.fields;
    setState(() => _writing = true);
    try {
      await widget.controller.save((
        service: f.service,
        serviceId: f.serviceId,
        name: f.name,
        username: f.username,
        email: f.email,
        password: f.password,
        notes: f.notes,
        category: f.category,
        favorite: !f.favorite,
      ), id: account.id);
    } catch (_) {
      if (mounted) {
        showNevNotice(
          context,
          AppLocalizations.of(context).accountWriteFailed,
          kind: NevNoticeKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _writing = false);
    }
  }

  Future<void> _delete(VaultAccount account) async {
    final strings = AppLocalizations.of(context);
    unawaited(widget.onFeedback());
    setState(_revealed.clear);
    final confirmed = await showNevConfirmation(
      context,
      title: strings.deleteTitle,
      message: strings.deleteBody,
      confirmLabel: strings.delete,
    );
    if (!mounted || !confirmed) return;
    setState(() => _writing = true);
    try {
      await widget.controller.delete(account.id);
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop(AccountDetailResult.deleted);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _writing = false);
      showNevNotice(
        context,
        strings.accountWriteFailed,
        kind: NevNoticeKind.error,
      );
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
      final details = {
        ...?account.profile?.extra,
        VaultField.username: fields.username,
        VaultField.email: fields.email,
        VaultField.password: fields.password,
      };
      return NevDialog(
        title: Row(
          children: [
            ServiceBadge(
              category: fields.category,
              serviceId: fields.serviceId,
              serviceName: fields.service,
              appearance: account.appearance,
              size: 47,
            ),
            const SizedBox(width: NevSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fields.service),
                  Text(
                    account.identifier.isNotEmpty
                        ? account.identifier
                        : fields.name,
                    style: context.type.bodySmall?.copyWith(
                      color: context.palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            NevIconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: strings.close,
              icon: const NevIcon(NevIcons.x, size: 20),
            ),
          ],
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (account.profile case final profile?)
              if (profile.method != SignInMethod.password)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    strings.signInLabel(profile.method),
                    style: context.type.labelLarge,
                  ),
                ),
            if (fields.name != fields.service &&
                fields.name !=
                    accountIdentifier(
                      fields,
                      account.profile,
                      maskCpf: false,
                    ) &&
                (account.profile?.keepLegacyLabel ?? true)) ...[
              Text(strings.accountName, style: context.type.labelLarge),
              Text(fields.name),
              const SizedBox(height: 6),
            ],
            for (final entry in details.entries)
              if (entry.value.isNotEmpty) ...[
                const Divider(height: NevSize.outline),
                _field(entry.key, entry.value),
              ],
            for (final (index, custom) in account.customFields.indexed) ...[
              const Divider(height: NevSize.outline),
              _detailRow(
                id: index,
                label: custom.name,
                value: custom.value,
                secret: custom.confidential,
                copyLabel: strings.copyField(custom.name),
                notice: strings.copied,
              ),
            ],
            if (fields.notes.isNotEmpty) ...[
              const Divider(),
              Text(strings.storedNotes, style: context.type.labelLarge),
              Text(fields.notes),
            ],
            const SizedBox(height: 10),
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
        actionBar: NevActionStrip(
          actions: [
            NevAction(
              key: const ValueKey('detail-delete'),
              onTap: _writing ? null : () => _delete(account),
              tone: NevActionTone.danger,
              icon: NevIcons.trash2,
              label: strings.delete,
              stacked: true,
            ),
            NevAction(
              key: const ValueKey('detail-edit'),
              onTap: _writing ? null : () => _edit(account),
              icon: NevIcons.pencil,
              label: strings.edit,
              stacked: true,
            ),
            NevAction(
              key: const ValueKey('detail-favorite'),
              onTap: _writing ? null : () => _favorite(account),
              icon: fields.favorite ? NevIcons.check : NevIcons.star,
              selected: fields.favorite,
              label: fields.favorite
                  ? strings.accountFavoriteOn
                  : strings.accountFavoriteAction,
              stacked: true,
            ),
          ],
        ),
      );
    },
  );

  Widget _field(VaultField field, String value) {
    final strings = AppLocalizations.of(context);
    final label = strings.fieldLabel(field);
    return _detailRow(
      id: field,
      label: label,
      value: value,
      secret: field.secret,
      copyLabel: switch (field) {
        VaultField.username => strings.copyUsername,
        VaultField.email => strings.copyEmail,
        VaultField.password => strings.copyPassword,
        _ => strings.copyField(label),
      },
      notice: switch (field) {
        VaultField.password ||
        VaultField.twoStep => strings.noticePasswordCopied,
        VaultField.email ||
        VaultField.recoveryEmail => strings.noticeEmailCopied,
        _ => strings.copied,
      },
    );
  }

  Widget _detailRow({
    required Object id,
    required String label,
    required String value,
    required bool secret,
    required String copyLabel,
    required String notice,
  }) {
    final strings = AppLocalizations.of(context);
    final revealed = _revealed.contains(id);
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: NevSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.type.labelMedium?.copyWith(
                    color: context.palette.onSurfaceVariant,
                  ),
                ),
                Text(
                  !secret || revealed ? value : '••••••••••',
                  style: context.type.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        if (secret)
          NevIconButton(
            tooltip: id is VaultField
                ? (revealed ? strings.hidePassword : strings.showPassword)
                : (revealed
                      ? strings.customFieldHide
                      : strings.customFieldReveal),
            onPressed: () => setState(() {
              if (revealed) {
                _revealed.remove(id);
              } else {
                _revealed.add(id);
              }
            }),
            icon: NevIcon(
              revealed ? NevIcons.eyeOff : NevIcons.eye,
              size: NevSize.icon,
            ),
          ),
        NevIconButton(
          tooltip: copyLabel,
          onPressed: () => _copy(value, notice),
          icon: const NevIcon(NevIcons.copy, size: NevSize.icon),
        ),
      ],
    );
  }
}
