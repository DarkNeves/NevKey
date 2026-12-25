import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'category_editor.dart';
import 'custom_field_editor.dart';
import 'saved_service.dart';
import 'service_appearance.dart';
import 'service_brand_editor.dart';
import 'service_host.dart';
import 'service_templates.dart';
import 'vault_account.dart';
import 'vault_controller.dart';
import 'vault_widgets.dart';

class SavedServicesPage extends StatelessWidget {
  const SavedServicesPage({super.key, required this.controller});

  final VaultController controller;

  Future<void> _fromLegacy(BuildContext context) async {
    final strings = AppLocalizations.of(context);
    final legacy = controller.accounts
        .where(
          (account) =>
              account.savedServiceId == null &&
              account.fields.serviceId == null,
        )
        .toList();
    final account = await showNevOverlay<VaultAccount>(
      context,
      sheet: true,
      sheetFraction: .66,
      builder: (dialog) => NevSheetPage(
        title: strings.savedServiceFromAccount,
        body: ListView.builder(
          itemCount: legacy.length,
          itemBuilder: (context, index) {
            final item = legacy[index];
            return NevListRow(
              leading: ServiceBadge(
                category: item.fields.category,
                appearance: item.appearance,
              ),
              title: item.fields.service,
              subtitle:
                  item.appearance.website ??
                  strings.categoryLabel(item.fields.category),
              onTap: () => Navigator.of(dialog).pop(item),
            );
          },
        ),
      ),
    );
    if (!context.mounted || account == null) return;
    final model = account.serviceTemplate ?? ServiceTemplates.generic;
    final fields = model.optional.toSet()
      ..addAll(account.profile?.extra.keys ?? const <VaultField>[])
      ..removeAll(model.required);
    final method = account.profile?.method ?? model.initialMethod;
    _edit(
      context,
      SavedService(
        id: SavedService.newId(),
        name: account.fields.service,
        category: (
          builtin: account.fields.category,
          custom: account.categoryId,
        ),
        appearance: ServiceAppearance(
          website: account.appearance.website,
          logo: account.appearance.logo,
        ),
        template: ServiceTemplate(
          model.required,
          fields.toList(),
          initialMethod: method,
          alternatives: [
            for (final alternative in model.methods.toSet())
              if (alternative != method && alternative != SignInMethod.other)
                alternative,
          ],
        ),
        additionalFields: [
          for (final field in account.customFields)
            (name: field.name, confidential: field.confidential),
        ],
      ),
    );
  }

  void _edit(BuildContext context, SavedService service) =>
      pushNevKeyPage<void>(context, _SavedServiceEditor(controller, service));

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FeaturePage(
      title: strings.savedServicesTitle,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final services = controller.services;
          final hasLegacy = controller.accounts.any(
            (account) =>
                account.savedServiceId == null &&
                account.fields.serviceId == null,
          );
          return ListView.builder(
            padding: const EdgeInsets.all(NevSpace.lg),
            itemCount: services.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hasLegacy) ...[
                      NevAction(
                        label: strings.savedServiceFromAccount,
                        icon: NevIcons.plus,
                        onTap: () => _fromLegacy(context),
                      ),
                      const SizedBox(height: NevSpace.md),
                    ],
                    if (services.isEmpty)
                      DemoNotice(strings.savedServicesEmpty),
                  ],
                );
              }
              final service = services[index - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: NevSpace.sm),
                child: Panel(
                  padding: EdgeInsets.zero,
                  child: NevListRow(
                    title: service.name,
                    subtitle:
                        service.appearance.website ??
                        vaultCategoryLabel(
                          strings,
                          controller,
                          service.category,
                        ),
                    leading: ServiceBadge(
                      category: service.category.builtin,
                      serviceId: service.catalogId,
                      appearance: service.appearance,
                    ),
                    trailing: const NevIcon(
                      NevIcons.chevronRight,
                      size: NevSize.iconSmall,
                    ),
                    onTap: () => _edit(context, service),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SavedServiceEditor extends StatefulWidget {
  const _SavedServiceEditor(this.controller, this.service);
  final VaultController controller;
  final SavedService service;

  @override
  State<_SavedServiceEditor> createState() => _SavedServiceEditorState();
}

class _SavedServiceEditorState extends State<_SavedServiceEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.service.name);
  late final _website = TextEditingController(
    text: widget.service.appearance.website,
  );
  late var _logo = widget.service.appearance.logo;
  late var _category = widget.service.category;
  late var _method = widget.service.template.initialMethod;
  late final _required = widget.service.template.required.toSet();
  late final _fields = {..._required, ...widget.service.template.optional};
  late final _additional = [...widget.service.additionalFields];
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _website.dispose();
    super.dispose();
  }

  Future<void> _apply({bool delete = false}) async {
    if (_saving) return;
    final strings = AppLocalizations.of(context);
    if (delete) {
      final accepted = await showNevConfirmation(
        context,
        title: strings.savedServiceDelete,
        message: strings.savedServiceDeleteBody,
        confirmLabel: strings.savedServiceDelete,
      );
      if (!mounted || !accepted || _saving) return;
    } else if (!_form.currentState!.validate()) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      if (delete) {
        await widget.controller.deleteService(widget.service.id);
      } else {
        final host = publicServiceHost(_website.text);
        final logo =
            _logo.source == AccountLogoSource.downloaded &&
                host != widget.service.appearance.website
            ? AccountLogo.gallery(_logo.image!)
            : _logo;
        await widget.controller.saveService(
          widget.service.copyWith(
            name: _name.text.trim(),
            category: _category,
            appearance: ServiceAppearance(website: host, logo: logo),
            template: ServiceTemplate(
              _required.toList(),
              _fields.where((field) => !_required.contains(field)).toList(),
              initialMethod: _method,
              alternatives: [
                for (final method in widget.service.template.methods.toSet())
                  if (method != _method && method != SignInMethod.other) method,
              ],
            ),
            additionalFields: _additional,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showNevNotice(
        context,
        error is DuplicateSavedService
            ? strings.savedServiceDuplicate
            : strings.accountWriteFailed,
        kind: NevNoticeKind.error,
      );
    }
  }

  Future<void> _categoryPick() async {
    final category = await pickVaultCategory(
      context,
      widget.controller,
      title: AppLocalizations.of(context).selectCategory,
      selected: _category,
    );
    if (category != null && mounted) setState(() => _category = category);
  }

  Future<void> _methodPick() async {
    final strings = AppLocalizations.of(context);
    final choice = await pickNevOption(
      context,
      title: strings.accessMethod,
      selected: _method,
      options: [
        for (final method in SignInMethod.values)
          (value: method, label: strings.signInLabel(method)),
      ],
    );
    if (choice != null && mounted) setState(() => _method = choice);
  }

  Future<void> _fieldPick(VaultField field) async {
    final strings = AppLocalizations.of(context);
    final chosen = await pickNevOption(
      context,
      title: strings.fieldLabel(field),
      selected: _required.contains(field)
          ? _FieldRole.required
          : _fields.contains(field)
          ? _FieldRole.optional
          : _FieldRole.absent,
      options: [
        (value: _FieldRole.absent, label: strings.savedFieldHidden),
        (value: _FieldRole.optional, label: strings.savedFieldOptional),
        (value: _FieldRole.required, label: strings.savedFieldRequired),
      ],
    );
    if (chosen == null || !mounted) return;
    setState(() {
      if (chosen == _FieldRole.absent) {
        _fields.remove(field);
      } else {
        _fields.add(field);
      }
      if (chosen == _FieldRole.required) {
        _required.add(field);
      } else {
        _required.remove(field);
      }
    });
  }

  Future<void> _extraName([int? index]) async {
    final label = await chooseCustomFieldName(
      context,
      initial: index == null ? null : _additional[index].name,
    );
    if (label == null || !mounted) return;
    setState(() {
      if (index == null) {
        _additional.add((name: label, confidential: true));
      } else {
        _additional[index] = (
          name: label,
          confidential: _additional[index].confidential,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FeaturePage(
      title: strings.savedServiceEdit,
      footer: NevAction(
        label: strings.savedServiceSave,
        tone: NevActionTone.accent,
        icon: NevIcons.check,
        onTap: _saving ? null : _apply,
      ),
      child: Form(
        key: _form,
        child: ScreenBody(
          children: [
            NevFormSections(
              children: [
                TextFormField(
                  key: const ValueKey('saved-service-name'),
                  controller: _name,
                  maxLength: SavedService.maxNameLength,
                  enableIMEPersonalizedLearning: false,
                  decoration: InputDecoration(
                    labelText: strings.service,
                    counterText: '',
                  ),
                  validator: (value) =>
                      value == null ||
                          value.trim().isEmpty ||
                          value.trim().length > SavedService.maxNameLength
                      ? strings.serviceRequired
                      : null,
                ),
                ServiceBrandEditor(
                  category: _category.builtin,
                  serviceId: widget.service.catalogId,
                  service: _name,
                  website: _website,
                  textMenu: nevSensitiveTextMenu,
                  logo: _logo,
                  enableLookup: false,
                  onLogo: (logo) => setState(() => _logo = logo),
                  cachedLogo: (_) => null,
                ),
                NevSelector(
                  label: strings.category,
                  value: vaultCategoryLabel(
                    strings,
                    widget.controller,
                    _category,
                  ),
                  onTap: _categoryPick,
                ),
                NevSelector(
                  label: strings.accessMethod,
                  value: strings.signInLabel(_method),
                  onTap: _methodPick,
                ),
                SectionTitle(strings.savedServiceTemplate),
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final field in VaultField.values)
                        NevListRow(
                          title: strings.fieldLabel(
                            field,
                            serviceId: widget.service.catalogId,
                          ),
                          subtitle: _required.contains(field)
                              ? strings.savedFieldRequired
                              : _fields.contains(field)
                              ? strings.savedFieldOptional
                              : strings.savedFieldHidden,
                          onTap: () => _fieldPick(field),
                        ),
                    ],
                  ),
                ),
                for (final (index, shape) in _additional.indexed)
                  Panel(
                    padding: EdgeInsets.zero,
                    child: NevListRow(
                      title: shape.name,
                      subtitle: strings.customFieldName,
                      onTap: () => _extraName(index),
                      trailing: NevIconButton(
                        tooltip: strings.savedFieldRemove,
                        onPressed: () =>
                            setState(() => _additional.removeAt(index)),
                        icon: const NevIcon(NevIcons.trash2),
                      ),
                    ),
                  ),
                NevAction(
                  label: strings.customFieldAdd,
                  icon: NevIcons.plus,
                  onTap: _additional.length >= CustomFieldLimits.count
                      ? null
                      : _extraName,
                ),
                if (widget.controller.savedService(widget.service.id) != null)
                  NevAction(
                    label: strings.savedServiceDelete,
                    icon: NevIcons.trash2,
                    tone: NevActionTone.danger,
                    onTap: _saving ? null : () => _apply(delete: true),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _FieldRole { absent, optional, required }
