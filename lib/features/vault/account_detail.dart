import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_credential.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nev_scroll_edges.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/platform/vault_clipboard.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_editor.dart';
import 'credential_brand.dart';
import 'credential_presentation.dart';
import 'service_appearance.dart';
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
    required this.paletteFor,
    this.masked = false,
    this.verticalSwipe = false,
  });

  final VaultController controller;
  final int accountId;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;
  final NevCredentialPalette? Function(ServiceAppearance) paletteFor;
  final bool masked;
  final bool verticalSwipe;

  @override
  State<AccountDetail> createState() => _AccountDetailState();
}

class _AccountDetailState extends State<AccountDetail> {
  final _revealed = <Object>{};
  bool _writing = false;

  @override
  void didUpdateWidget(AccountDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.masked || oldWidget.accountId != widget.accountId) {
      _revealed.clear();
    }
  }

  Future<void> _copy(String value, String notice) async {
    if (widget.masked) return;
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
        controller: widget.controller,
        clipboardSeconds: widget.clipboardSeconds,
        cachedLogo: widget.controller.cachedWebsiteLogo,
        persist: (fields, profile, customFields, appearance, category) =>
            widget.controller.save(
              fields,
              profile: profile,
              id: account.id,
              customFields: customFields,
              appearance: appearance,
              categoryChoice: category,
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
      final palette = applyCredentialInks(
        customCredentialPalette(account.appearance.cardColor) ??
            (context.visual.serviceColors
                ? widget.paletteFor(account.appearance)
                : null) ??
            NevCredentialPalette.fromSeed(context.visual.seed),
        account.appearance,
      );
      final strings = AppLocalizations.of(context);
      final dates = MaterialLocalizations.of(context);
      final details = {
        ...?account.profile?.extra,
        VaultField.username: fields.username,
        VaultField.email: fields.email,
        VaultField.password: fields.password,
      };
      final heading = Row(
        children: [
          ServiceBadge(
            category: fields.category,
            serviceId: fields.serviceId,
            serviceName: fields.service,
            appearance: account.appearance,
            iconSurface: palette.top,
            credentialInk: palette.text,
            size: 56,
          ),
          const SizedBox(width: NevSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    fields.service,
                    style: context.type.titleLarge?.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                ),
                Text(
                  account.identifier.isNotEmpty
                      ? CredentialFormat.emailIfPresent.display(
                          account.identifier,
                        )
                      : fields.name,
                  style: context.type.bodySmall?.copyWith(
                    color: palette.supporting,
                  ),
                ),
              ],
            ),
          ),
          NevCredentialAction(
            label: strings.close,
            icon: NevIcons.x,
            onPressed: () {
              if (ModalRoute.of(context)?.isCurrent == true) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      );
      final small = context.type.bodySmall?.copyWith(color: palette.supporting);
      final content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: context.visual.compactCards ? NevSpace.xs : NevSpace.sm,
        children: [
          if (account.profile case final profile?)
            if (profile.method != SignInMethod.password)
              Text(strings.signInLabel(profile.method), style: small),
          if (fields.name != fields.service &&
              fields.name !=
                  accountIdentifier(fields, account.profile, maskCpf: false) &&
              (account.profile?.keepLegacyLabel ?? true))
            _readingNote(palette, strings.accountName, fields.name),
          for (final entry in details.entries)
            if (entry.value.isNotEmpty) _field(palette, entry.key, entry.value),
          for (final (index, custom) in account.customFields.indexed)
            _detailRow(
              palette: palette,
              id: index,
              label: custom.name,
              value: custom.value,
              format: customCredentialFormat(custom.name),
              secret: custom.confidential,
              copyLabel: strings.copyField(custom.name),
              notice: strings.copied,
            ),
          if (fields.notes.isNotEmpty)
            _readingNote(palette, strings.storedNotes, fields.notes),
          Text(
            strings.createdDate(dates.formatMediumDate(account.createdAt)),
            style: small,
          ),
          if (account.createdAt != account.updatedAt)
            Text(
              strings.updatedDate(dates.formatMediumDate(account.updatedAt)),
              style: small,
            ),
        ],
      );
      final actions = Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          NevCredentialAction(
            key: const ValueKey('detail-delete'),
            onPressed: _writing ? null : () => _delete(account),
            icon: NevIcons.trash2,
            label: strings.delete,
            destructive: true,
          ),
          NevCredentialAction(
            key: const ValueKey('detail-edit'),
            onPressed: _writing ? null : () => _edit(account),
            icon: NevIcons.pencil,
            label: strings.edit,
          ),
          NevCredentialAction(
            key: const ValueKey('detail-favorite'),
            onPressed: _writing ? null : () => _favorite(account),
            icon: NevIcons.star,
            selected: fields.favorite,
            label: fields.favorite
                ? strings.accountFavoriteOn
                : strings.accountFavoriteAction,
          ),
        ],
      );
      return NevCredentialSurface(
        key: const ValueKey('nev-overlay-card'),
        palette: palette,
        child: Padding(
          padding: EdgeInsets.all(
            context.visual.compactCards ? NevSpace.md : NevSpace.lg,
          ),
          child: LayoutBuilder(
            builder: (context, size) {
              final together =
                  size.maxHeight < 310 ||
                  MediaQuery.textScalerOf(context).scale(14) > 20;
              if (together) {
                return _CredentialScroll(
                  directNavigation: widget.verticalSwipe,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: NevSpace.md,
                    children: [heading, content, actions],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: NevSpace.md,
                children: [
                  heading,
                  Expanded(
                    child: _CredentialScroll(
                      directNavigation: widget.verticalSwipe,
                      footer: true,
                      child: content,
                    ),
                  ),
                  actions,
                ],
              );
            },
          ),
        ),
      );
    },
  );

  Widget _field(NevCredentialPalette palette, VaultField field, String value) {
    final strings = AppLocalizations.of(context);
    final label = strings.fieldLabel(field);
    return _detailRow(
      palette: palette,
      id: field,
      label: label,
      value: value,
      format: credentialFormatOf(field),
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

  Widget _readingNote(
    NevCredentialPalette palette,
    String label,
    String value,
  ) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: NevSpace.sm,
      vertical: NevSpace.xs,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.type.labelMedium?.copyWith(color: palette.supporting),
        ),
        Text(
          value,
          style: context.type.bodyMedium?.copyWith(color: palette.foreground),
        ),
      ],
    ),
  );

  Widget _detailRow({
    required NevCredentialPalette palette,
    required Object id,
    required String label,
    required String value,
    required CredentialFormat format,
    required bool secret,
    required String copyLabel,
    required String notice,
  }) {
    final strings = AppLocalizations.of(context);
    final revealed = !widget.masked && _revealed.contains(id);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.field,
        borderRadius: BorderRadius.circular(context.tokens.controlRadius),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: NevSpace.md,
          end: NevSpace.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: context.visual.compactCards
                      ? NevSpace.xs
                      : NevSpace.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: context.type.labelMedium?.copyWith(
                        color: palette.supporting,
                      ),
                    ),
                    Text(
                      !secret || revealed
                          ? format.display(value)
                          : '••••••••••',
                      style: context.type.bodyMedium?.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (secret)
              NevCredentialAction(
                auxiliary: true,
                label: id is VaultField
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
                icon: revealed ? NevIcons.eyeOff : NevIcons.eye,
              ),
            NevCredentialAction(
              auxiliary: true,
              label: copyLabel,
              onPressed: () => _copy(value, notice),
              icon: NevIcons.copy,
            ),
          ],
        ),
      ),
    );
  }
}

/// The vertical carousel owns touch navigation. Long details remain readable
/// through explicit scroll controls and focus-based scrolling.
class _CredentialScroll extends StatefulWidget {
  const _CredentialScroll({
    required this.directNavigation,
    required this.child,
    this.footer = false,
  });

  final bool directNavigation;
  final bool footer;
  final Widget child;

  @override
  State<_CredentialScroll> createState() => _CredentialScrollState();
}

class _CredentialScrollState extends State<_CredentialScroll> {
  final _scroll = ScrollController();
  var _edges = (up: false, down: false);

  bool _measure(ScrollMetrics metrics) {
    final next = (up: metrics.extentBefore > 1, down: metrics.extentAfter > 1);
    if (next != _edges) setState(() => _edges = next);
    return false;
  }

  void _page(double direction) {
    final position = _scroll.position;
    final target =
        (position.pixels + direction * position.viewportDimension * .72).clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        );
    final duration = context.motion;
    if (duration == Duration.zero) {
      _scroll.jumpTo(target);
    } else {
      unawaited(
        _scroll.animateTo(
          target,
          duration: duration,
          curve: context.tokens.curve,
        ),
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scrolling = NevScrollEdges(
      footer: widget.footer,
      child: SingleChildScrollView(
        controller: widget.directNavigation ? _scroll : null,
        physics: widget.directNavigation
            ? const _CredentialScrollPhysics()
            : null,
        child: widget.child,
      ),
    );
    if (!widget.directNavigation) return scrolling;
    final strings = AppLocalizations.of(context);
    final ink = NevCredentialSurface.currentOf(context)?.details;
    return Column(
      children: [
        Expanded(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (notice) => _measure(notice.metrics),
            child: NotificationListener<ScrollNotification>(
              onNotification: (notice) => _measure(notice.metrics),
              child: scrolling,
            ),
          ),
        ),
        if (_edges.up || _edges.down)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              NevIconButton(
                tooltip: strings.refinementScrollPrevious,
                onPressed: _edges.up ? () => _page(-1) : null,
                icon: RotatedBox(
                  quarterTurns: -1,
                  child: NevIcon(NevIcons.chevronRight, color: ink),
                ),
              ),
              NevIconButton(
                tooltip: strings.refinementScrollNext,
                onPressed: _edges.down ? () => _page(1) : null,
                icon: RotatedBox(
                  quarterTurns: 1,
                  child: NevIcon(NevIcons.chevronRight, color: ink),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _CredentialScrollPhysics extends ClampingScrollPhysics {
  const _CredentialScrollPhysics({super.parent});

  @override
  _CredentialScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      _CredentialScrollPhysics(parent: buildParent(ancestor));

  @override
  bool get allowUserScrolling => false;
}
