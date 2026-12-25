import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoAdaptiveTextSelectionToolbar;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/platform/vault_clipboard.dart';
import '../../l10n/generated/app_localizations.dart';

class AccountSelection {
  const AccountSelection(this.seconds);

  final int seconds;

  Action<CopySelectionTextIntent> get copyAction =>
      CallbackAction<CopySelectionTextIntent>(
        onInvoke: (intent) {
          final field = FocusManager.instance.primaryFocus?.context
              ?.findAncestorStateOfType<EditableTextState>();
          if (field != null &&
              field.widget.contextMenuBuilder != nevSensitiveTextMenu) {
            unawaited(
              _copy(field, cut: intent.collapseSelection, cause: intent.cause),
            );
          }
          return null;
        },
      );

  Widget menu(BuildContext context, EditableTextState field) =>
      CupertinoAdaptiveTextSelectionToolbar.buttonItems(
        anchors: field.contextMenuAnchors,
        buttonItems: [
          for (final item in field.contextMenuButtonItems)
            switch (item.type) {
              ContextMenuButtonType.copy ||
              ContextMenuButtonType.cut => ContextMenuButtonItem(
                type: item.type,
                label: item.label,
                onPressed: () => unawaited(
                  _copy(
                    field,
                    cut: item.type == ContextMenuButtonType.cut,
                    cause: SelectionChangedCause.toolbar,
                  ),
                ),
              ),
              ContextMenuButtonType.paste ||
              ContextMenuButtonType.selectAll => item,
              _ => null,
            },
        ].nonNulls.toList(),
      );

  Future<void> _copy(
    EditableTextState field, {
    required bool cut,
    required SelectionChangedCause cause,
  }) async {
    final value = field.textEditingValue;
    final selection = value.selection;
    if (!field.widget.selectionEnabled ||
        field.widget.obscureText ||
        !selection.isValid ||
        selection.isCollapsed ||
        (cut && field.widget.readOnly)) {
      return;
    }

    try {
      await VaultClipboard(seconds: seconds)
          .copy(selection.textInside(value.text));
      if (!field.mounted || field.textEditingValue != value) return;
      if (cut || cause == SelectionChangedCause.toolbar) {
        final updated = cut
            ? value.replaced(selection, '')
            : value.copyWith(
                selection: TextSelection.collapsed(offset: selection.end),
              );
        field.userUpdateTextEditingValue(updated, cause);
        field.hideToolbar();
      }
    } on PlatformException {
      if (!field.mounted) return;
      showNevNotice(
        field.context,
        AppLocalizations.of(field.context).copyFailed,
        kind: NevNoticeKind.error,
      );
    }
  }
}
