import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../l10n/generated/app_localizations.dart';
import 'vault_account.dart';

Future<String?> chooseCustomFieldName(
  BuildContext context, {
  String? initial,
}) => showNevOverlay<String>(
  context,
  builder: (_) => _FieldNameDialog(initial: initial),
);

class _FieldNameDialog extends StatefulWidget {
  const _FieldNameDialog({this.initial});

  final String? initial;

  @override
  State<_FieldNameDialog> createState() => _FieldNameDialogState();
}

class _FieldNameDialogState extends State<_FieldNameDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial);

  void _apply() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, _name.text.trim());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: NevDialog(
        title: Text(
          widget.initial == null ? strings.customFieldAdd : strings.fieldRename,
        ),
        content: TextFormField(
          key: const ValueKey('custom-field-name'),
          controller: _name,
          autofocus: true,
          contextMenuBuilder: nevSensitiveTextMenu,
          maxLength: CustomFieldLimits.name,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _apply(),
          enableInteractiveSelection: false,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          decoration: InputDecoration(
            labelText: strings.customFieldName,
            counterText: '',
          ),
          validator: (value) => switch (value?.trim().length ?? 0) {
            0 => strings.requiredField,
            > CustomFieldLimits.name => strings.customFieldTooLong,
            _ => null,
          },
        ),
        actions: [
          NevAlertAction(
            label: strings.cancel,
            color: Theme.of(context).colorScheme.onSurface,
            onTap: () => Navigator.pop(context),
          ),
          NevAction(
            label: MaterialLocalizations.of(context).okButtonLabel,
            inline: true,
            compact: true,
            tone: NevActionTone.accent,
            onTap: _apply,
          ),
        ],
      ),
    );
  }
}
