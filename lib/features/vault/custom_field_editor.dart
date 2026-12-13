import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../l10n/generated/app_localizations.dart';
import 'vault_account.dart';

Future<CustomField?> editCustomField(
  BuildContext context, {
  CustomField? initial,
}) => showNevOverlay(
  context,
  builder: (_) => _CustomFieldEditor(initial: initial),
);

class _CustomFieldEditor extends StatefulWidget {
  const _CustomFieldEditor({required this.initial});
  final CustomField? initial;

  @override
  State<_CustomFieldEditor> createState() => _CustomFieldEditorState();
}

class _CustomFieldEditorState extends State<_CustomFieldEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _value = TextEditingController(text: widget.initial?.value);
  late bool _confidential = widget.initial?.confidential ?? true;

  @override
  void dispose() {
    _name.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: NevDialog(
        title: Text(
          widget.initial == null
              ? strings.customFieldAdd
              : strings.customFieldEdit,
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              contextMenuBuilder: nevSensitiveTextMenu,
              key: const ValueKey('custom-field-name'),
              controller: _name,
              maxLength: CustomFieldLimits.name,
              textInputAction: TextInputAction.next,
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
            const SizedBox(height: NevSpace.md),
            TextFormField(
              contextMenuBuilder: nevSensitiveTextMenu,
              key: const ValueKey('custom-field-value'),
              controller: _value,
              maxLength: CustomFieldLimits.value,
              obscureText: _confidential,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              decoration: InputDecoration(
                labelText: strings.customFieldValue,
                counterText: '',
              ),
              validator: (value) => switch (value?.length ?? 0) {
                0 => strings.requiredField,
                > CustomFieldLimits.value => strings.customFieldTooLong,
                _ => null,
              },
            ),
            const SizedBox(height: NevSpace.sm),
            NevToggleRow(
              title: Text(strings.customFieldConfidential),
              value: _confidential,
              onChanged: (value) => setState(() => _confidential = value),
            ),
          ],
        ),
        actions: [
          NevAlertAction(
            label: strings.cancel,
            color: context.palette.onSurface,
            onTap: () => Navigator.pop(context),
          ),
          NevAction(
            label: strings.customFieldSave,
            inline: true,
            tone: NevActionTone.accent,
            onTap: () {
              if (!_form.currentState!.validate()) return;
              Navigator.pop<CustomField>(context, (
                name: _name.text.trim(),
                value: _value.text,
                confidential: _confidential,
              ));
            },
          ),
        ],
      ),
    );
  }
}
