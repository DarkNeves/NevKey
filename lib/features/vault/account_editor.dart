import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../generator/generator_screen.dart';
import 'service_picker.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

class AccountEditor extends StatefulWidget {
  const AccountEditor({super.key, this.initial, this.selection});

  final AccountFields? initial;
  final ServiceSelection? selection;

  @override
  State<AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<AccountEditor> {
  final _form = GlobalKey<FormState>();
  late final _originalService =
      widget.initial?.service ??
      widget.selection?.service?.name ??
      widget.selection?.customName ??
      '';
  late final _originalId =
      widget.initial?.serviceId ?? widget.selection?.service?.id;
  late final _service = TextEditingController(text: _originalService);
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _username = TextEditingController(text: widget.initial?.username);
  late final _email = TextEditingController(text: widget.initial?.email);
  late final _password = TextEditingController(text: widget.initial?.password);
  late final _notes = TextEditingController(text: widget.initial?.notes);
  late var _category =
      widget.initial?.category ??
      widget.selection?.service?.category ??
      AccountCategory.other;
  late var _favorite = widget.initial?.favorite ?? false;
  bool _showPassword = false;

  @override
  void dispose() {
    for (final controller in [
      _service,
      _name,
      _username,
      _email,
      _password,
      _notes,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final service = _service.text.trim();
    Navigator.of(context).pop<AccountFields>((
      service: service,
      serviceId: service == _originalService ? _originalId : null,
      name: _name.text.trim(),
      username: _username.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      notes: _notes.text.trim(),
      category: _category,
      favorite: _favorite,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FeaturePage(
      title: widget.initial == null ? strings.newAccount : strings.editAccount,
      footer: FilledButton.icon(
        onPressed: _save,
        icon: const Icon(LucideIcons.check, size: 19),
        label: Text(strings.saveAccount),
      ),
      child: Form(
        key: _form,
        child: ScreenBody(
          children: [
            Panel(child: DemoNotice(strings.formNotice)),
            const SizedBox(height: 14),
            _field(
              _service,
              strings.service,
              id: 'account-service',
              requiredMessage: strings.serviceRequired,
            ),
            _field(
              _name,
              strings.accountName,
              id: 'account-name',
              requiredMessage: strings.nameRequired,
            ),
            _field(_username, strings.username, id: 'account-username'),
            _field(
              _email,
              strings.email,
              id: 'account-email',
              keyboardType: TextInputType.emailAddress,
            ),
            _field(
              _password,
              strings.password,
              id: 'account-password',
              obscure: !_showPassword,
              suffix: IconButton(
                tooltip: _showPassword
                    ? strings.hidePassword
                    : strings.showPassword,
                onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: Icon(
                  _showPassword ? LucideIcons.eyeOff : LucideIcons.eye,
                  size: 20,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(LucideIcons.shuffle, size: 18),
                label: Text(strings.generatorFromEditor),
                onPressed: () async {
                  final password = await pushNevKeyPage<String>(
                    context,
                    FeaturePage(
                      title: strings.generator,
                      child: GeneratorScreen(
                        select: true,
                        onFeedback: () async {},
                      ),
                    ),
                  );
                  if (mounted && password != null) _password.text = password;
                },
              ),
            ),
            _field(_notes, strings.accountNotes, id: 'account-notes', lines: 3),
            DropdownButtonFormField<AccountCategory>(
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings.category),
              items: [
                for (final category in AccountCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(strings.categoryLabel(category)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 10),
            Panel(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                title: Text(strings.favorite),
                subtitle: Text(strings.favoriteSubtitle),
                value: _favorite,
                onChanged: (value) => setState(() => _favorite = value),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    required String id,
    String? requiredMessage,
    bool obscure = false,
    Widget? suffix,
    TextInputType? keyboardType,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      key: ValueKey(id),
      controller: controller,
      keyboardType: keyboardType,
      maxLines: lines,
      maxLength: id == 'account-notes'
          ? 8192
          : id == 'account-password'
          ? 2048
          : 512,
      textInputAction: lines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: suffix,
        counterText: '',
      ),
      validator: requiredMessage == null
          ? null
          : (value) => (value ?? '').trim().isEmpty ? requiredMessage : null,
    ),
  );
}
