import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_choice.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../generator/password_generator.dart';
import 'account_selection.dart';
import 'card_color_picker.dart';
import 'custom_field_editor.dart';
import 'credential_presentation.dart';
import 'saved_service.dart';
import 'service_appearance.dart';
import 'service_brand_editor.dart';
import 'service_catalog.dart';
import 'service_host.dart';
import 'service_picker.dart';
import 'service_templates.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';
import 'vault_controller.dart';
import 'vault_snapshot.dart';
import 'category_editor.dart';

class AccountEditor extends StatefulWidget {
  const AccountEditor({
    super.key,
    this.initial,
    this.selection,
    required this.controller,
    required this.cachedLogo,
    required this.clipboardSeconds,
    required this.onFeedback,
  });

  final VaultAccount? initial;
  final VaultController controller;
  final int clipboardSeconds;
  final ServiceSelection? selection;
  final Future<void> Function() onFeedback;
  final AccountLogo? Function(String host) cachedLogo;

  @override
  State<AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<AccountEditor> {
  final _form = GlobalKey<FormState>();
  late final _initial = widget.initial?.fields;
  SavedService? get _saved => widget.selection?.saved;
  late final _id =
      _initial?.serviceId ?? _saved?.catalogId ?? widget.selection?.service?.id;
  bool get _newCustom =>
      widget.initial == null && _saved == null && _id == null;
  bool get _linked => _saved != null || widget.initial?.savedServiceId != null;
  bool _reuseCatalog = false;
  late final _template =
      widget.initial?.serviceTemplate ??
      _saved?.template ??
      ServiceTemplates.forService(
        _id,
        catalogCategory: ServiceCatalog.expansionCategory(_id),
      );
  late final _service = TextEditingController(
    text:
        _initial?.service ??
        _saved?.name ??
        widget.selection?.service?.name ??
        widget.selection?.customName ??
        '',
  );
  late final _website = TextEditingController(
    text: widget.initial?.appearance.website ?? _saved?.appearance.website,
  );
  late var _logo =
      widget.initial?.appearance.logo ??
      _saved?.appearance.logo ??
      const AccountLogo.automatic();
  late var _downloadSite =
      widget.initial?.appearance.website ?? _saved?.appearance.website;
  late final _label = TextEditingController(text: _initial?.name);
  late final bool _legacyLabel =
      widget.initial != null &&
      (widget.initial!.profile?.keepLegacyLabel ?? true);
  late final _fields = {
    for (final field in VaultField.values)
      field: CredentialTextController(
        _initialValue(field),
        credentialFormatOf(field),
      ),
  };
  late var _method = widget.initial?.profile?.method ?? _template.initialMethod;
  late var _category =
      _initial?.category ??
      _saved?.category.builtin ??
      widget.selection?.service?.category ??
      AccountCategory.other;
  late var _favorite = _initial?.favorite ?? false;
  late var _bbCpf =
      widget.initial?.profile?.bankCpf ?? _saved?.bankCpf ?? false;
  late final _customFields = [
    if (widget.initial case final prior?)
      ...prior.customFields.map(_CustomDraft.new)
    else if (_saved case final saved?)
      for (final field in saved.additionalFields)
        _CustomDraft((
          name: field.name,
          value: '',
          confidential: field.confidential,
        )),
  ];
  late AccountCardColor? _cardColor = widget.initial?.appearance.cardColor;
  late int? _iconColor = widget.initial?.appearance.iconColor;
  late int? _detailColor = widget.initial?.appearance.detailColor;
  late int? _textColor = widget.initial?.appearance.textColor;
  late int? _categoryId = widget.initial?.categoryId ?? _saved?.category.custom;
  CategoryChoice get _categoryChoice =>
      (builtin: _category, custom: _categoryId);
  bool _showPassword = false;
  bool _generated = false;
  bool _saving = false;
  Timer? _feedback;

  String _initialValue(VaultField field) => switch (field) {
    VaultField.username => _initial?.username ?? '',
    VaultField.email => _initial?.email ?? '',
    VaultField.password => _initial?.password ?? '',
    VaultField.login =>
      widget.initial?.profile?.extra[field] ??
          (_initial?.email.isNotEmpty == true
              ? _initial!.email
              : _initial?.username ?? ''),
    VaultField.networkName =>
      widget.initial?.profile?.extra[field] ??
          (_id == 'wifi' ? _initial?.username ?? '' : ''),
    _ => widget.initial?.profile?.extra[field] ?? '',
  };

  Iterable<VaultField> get _visible sync* {
    if (_id == 'bb' && _bbCpf) {
      yield VaultField.cpf;
      yield* _template
          .fieldsFor(_method)
          .where(
            (field) =>
                field != VaultField.cpf &&
                field != VaultField.agency &&
                field != VaultField.accountNumber,
          );
    } else {
      yield* _template.fieldsFor(_method);
    }
  }

  bool _required(VaultField field) {
    if (widget.initial != null &&
        widget.initial!.profile == null &&
        _initialValue(field).isEmpty) {
      return false;
    }
    return (_id == 'bb' &&
            _bbCpf &&
            field == VaultField.cpf &&
            _method == SignInMethod.password) ||
        _template.requires(field, _method);
  }

  @override
  void dispose() {
    _feedback?.cancel();
    for (final field in _customFields) {
      field.dispose();
    }
    for (final controller in [_service, _website, _label, ..._fields.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _entered(VaultField field, Set<VaultField> visible) {
    if (!visible.contains(field)) {
      return switch (field) {
        VaultField.username => _initial?.username ?? '',
        VaultField.email => _initial?.email ?? '',
        VaultField.password => _initial?.password ?? '',
        _ => widget.initial?.profile?.extra[field] ?? '',
      };
    }
    final raw = _fields[field]!.storedText;
    if (field.secret ||
        credentialFormatOf(field) != CredentialFormat.unchanged) {
      return raw;
    }
    return raw.trim();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final visible = _visible.toSet();
    final service = _service.text.trim();
    final extras = {
      for (final field in VaultField.values)
        if (![
              VaultField.username,
              VaultField.email,
              VaultField.password,
            ].contains(field) &&
            _entered(field, visible).isNotEmpty)
          field: _entered(field, visible),
    };
    final profile = AccountProfile(
      method: _method,
      extra: extras,
      keepLegacyLabel: _legacyLabel && _label.text.trim().isNotEmpty,
      bankCpf: _id == 'bb' && _bbCpf,
    );
    final AccountFields draft = (
      service: service,
      serviceId: _id,
      name: profile.keepLegacyLabel ? _label.text.trim() : service,
      username: _entered(VaultField.username, visible),
      email: _entered(VaultField.email, visible),
      password: _entered(VaultField.password, visible),
      notes: _initial?.notes ?? '',
      category: _category,
      favorite: _favorite,
    );
    final identity = accountIdentifier(draft, profile, maskCpf: false);
    final website = publicServiceHost(_website.text);
    final logo =
        _logo.source == AccountLogoSource.downloaded && _downloadSite != website
        ? const AccountLogo.automatic()
        : _logo;
    final customFields = _customFields.map((field) => field.snapshot).toList();
    final makeDefault = _newCustom || _reuseCatalog;
    final template = makeDefault
        ? ServiceTemplate(
            _template.required,
            _template.optional,
            initialMethod: _method,
            alternatives: [
              for (final method in _template.methods.toSet())
                if (method != _method && method != SignInMethod.other) method,
            ],
          )
        : _saved?.template;
    final newService = makeDefault
        ? SavedService(
            id: SavedService.newId(),
            name: service,
            catalogId: _id,
            bankCpf: profile.bankCpf,
            category: _categoryChoice,
            template: template!,
            appearance: ServiceAppearance(website: website, logo: logo),
            additionalFields: [
              for (final field in customFields)
                (name: field.name, confidential: field.confidential),
            ],
          )
        : null;
    setState(() => _saving = true);
    try {
      await widget.controller.save(
        (
          service: draft.service,
          serviceId: draft.serviceId,
          name: !profile.keepLegacyLabel && identity.isNotEmpty
              ? identity
              : draft.name,
          username: draft.username,
          email: draft.email,
          password: draft.password,
          notes: draft.notes,
          category: draft.category,
          favorite: draft.favorite,
        ),
        id: widget.initial?.id,
        profile: profile,
        customFields: customFields,
        appearance: ServiceAppearance(
          cardColor: _cardColor,
          iconColor: _iconColor,
          detailColor: _detailColor,
          textColor: _textColor,
          website: website,
          logo: logo,
        ),
        categoryChoice: _categoryChoice,
        savedServiceId: _saved?.id,
        newService: newService,
        serviceTemplate: template,
        replaceCatalogDefaults: _reuseCatalog,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showNevNotice(
        context,
        error is DuplicateSavedService
            ? AppLocalizations.of(context).savedServiceDuplicate
            : AppLocalizations.of(context).accountWriteFailed,
        kind: NevNoticeKind.error,
      );
    }
  }

  void _generate() {
    _fields[VaultField.password]!.text = PasswordGenerator().generate(
      20,
      uppercase: true,
      numbers: true,
      symbols: true,
    );
    unawaited(widget.onFeedback());
    _feedback?.cancel();
    setState(() => _generated = true);
    _feedback = Timer(const Duration(milliseconds: 750), () {
      if (mounted) setState(() => _generated = false);
    });
  }

  Future<void> _editField([_CustomDraft? field]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final title = await chooseCustomFieldName(context, initial: field?.name);
    if (!mounted || title == null) return;
    if (field != null) {
      setState(() {
        final raw = field.value.storedText;
        field.name = title;
        field.value.format = customCredentialFormat(title);
        field.value.text = field.value.format.editorText(raw);
      });
      return;
    }
    final added = _CustomDraft((name: title, value: '', confidential: true));
    setState(() => _customFields.add(added));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _customFields.contains(added)) added.focus.requestFocus();
    });
  }

  Future<void> _fieldOptions(_CustomDraft field) async {
    final strings = AppLocalizations.of(context);
    final choice = await pickNevOption<_CustomAction>(
      context,
      title: strings.fieldOptions,
      waitForExit: true,
      options: [
        (value: _CustomAction.rename, label: strings.fieldRename),
        (
          value: _CustomAction.confidential,
          label: field.confidential
              ? strings.fieldMakeVisible
              : strings.fieldMakeSecret,
        ),
        (value: _CustomAction.delete, label: strings.customFieldDelete),
      ],
    );
    if (!mounted || choice == null || !_customFields.contains(field)) return;
    switch (choice) {
      case _CustomAction.rename:
        await _editField(field);
      case _CustomAction.confidential:
        setState(() {
          field.confidential = !field.confidential;
          field.revealed = false;
        });
      case _CustomAction.delete:
        final confirmed = await showNevConfirmation(
          context,
          title: strings.customFieldDeleteTitle,
          message: strings.customFieldDeleteBody,
          confirmLabel: strings.customFieldDelete,
        );
        if (mounted && confirmed) {
          field.focus.unfocus();
          setState(() => _customFields.remove(field));
          WidgetsBinding.instance.addPostFrameCallback((_) => field.dispose());
        }
    }
  }

  Future<void> _chooseCardColor() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final selected = await showNevOverlay<CardColorSelection>(
      context,
      sheet: true,
      sheetFraction: .86,
      builder: (_) => CardColorPicker(
        service: _service.text,
        serviceId: _id,
        category: _category,
        appearance: ServiceAppearance(
          cardColor: _cardColor,
          iconColor: _iconColor,
          detailColor: _detailColor,
          textColor: _textColor,
          website: publicServiceHost(_website.text),
          logo: _logo,
        ),
      ),
    );
    if (mounted && selected != null) {
      setState(() {
        _cardColor = selected.color;
        _iconColor = selected.icon;
        _detailColor = selected.detail;
        _textColor = selected.text;
      });
    }
  }

  Widget _customInput(AppLocalizations strings, _CustomDraft draft) =>
      TextFormField(
        key: ObjectKey(draft),
        controller: draft.value,
        focusNode: draft.focus,
        keyboardType: draft.value.format.keyboard,
        inputFormatters: draft.value.format.inputFormatters,
        maxLength: CustomFieldLimits.value,
        textInputAction: TextInputAction.next,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        obscureText: draft.confidential && !draft.revealed,
        enableInteractiveSelection: !draft.confidential,
        contextMenuBuilder: nevSensitiveTextMenu,
        decoration: InputDecoration(
          labelText: draft.name,
          counterText: '',
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (draft.confidential)
                NevIconButton(
                  tooltip: draft.revealed
                      ? strings.customFieldHide
                      : strings.customFieldReveal,
                  icon: NevIcon(
                    draft.revealed ? NevIcons.eyeOff : NevIcons.eye,
                  ),
                  onPressed: () =>
                      setState(() => draft.revealed = !draft.revealed),
                ),
              NevIconButton(
                tooltip: strings.fieldOptions,
                icon: const NevIcon(NevIcons.ellipsis),
                onPressed: () => _fieldOptions(draft),
              ),
            ],
          ),
        ),
        validator: (value) => switch (value?.length ?? 0) {
          0 => strings.requiredField,
          > CustomFieldLimits.value => strings.customFieldTooLong,
          _ => null,
        },
      );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final listed = _visible.toList();
    return FeaturePage(
      title: widget.initial == null ? strings.newAccount : strings.editAccount,
      footer: NevAction(
        onTap: _saving ? null : _save,
        icon: NevIcons.check,
        tone: NevActionTone.accent,
        label: _saving ? strings.vaultBusy : strings.saveAccount,
      ),
      child: Actions(
        actions: {CopySelectionTextIntent: _selection.copyAction},
        child: Form(
          key: _form,
          child: ScreenBody(
            children: [
              NevFormSections(
                children: [
                  if (_id == null && !_linked)
                    TextFormField(
                      contextMenuBuilder: _selection.menu,
                      controller: _service,
                      key: const ValueKey('account-service'),
                      maxLength: _newCustom ? SavedService.maxNameLength : 512,
                      enableIMEPersonalizedLearning: false,
                      decoration: InputDecoration(
                        labelText: strings.service,
                        counterText: '',
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? strings.serviceRequired
                          : null,
                    )
                  else
                    Row(
                      children: [
                        ServiceBadge(
                          category: _category,
                          serviceId: _id,
                          serviceName: _service.text,
                          appearance: ServiceAppearance(
                            cardColor: _cardColor,
                            iconColor: _iconColor,
                            detailColor: _detailColor,
                            textColor: _textColor,
                            website: publicServiceHost(_website.text),
                            logo: _logo,
                          ),
                          size: NevSize.action,
                        ),
                        const SizedBox(width: NevSpace.md),
                        Expanded(
                          child: Text(
                            _service.text,
                            style: context.type.titleLarge,
                          ),
                        ),
                      ],
                    ),
                  ServiceBrandEditor(
                    category: _category,
                    serviceId: _id,
                    service: _service,
                    website: _website,
                    textMenu: _selection.menu,
                    logo: _logo,
                    cachedLogo: widget.cachedLogo,
                    enableLookup: !_newCustom && !_linked,
                    onLogo: (value) => setState(() {
                      _logo = value;
                      _downloadSite = publicServiceHost(_website.text);
                    }),
                  ),
                  if (_id != null &&
                      (_logo.source != AccountLogoSource.automatic ||
                          _reuseCatalog))
                    NevToggleRow(
                      title: Text(strings.savedServiceReuse),
                      value: _reuseCatalog,
                      onChanged: (value) =>
                          setState(() => _reuseCatalog = value),
                    ),
                  if (_legacyLabel)
                    TextFormField(
                      contextMenuBuilder: _selection.menu,
                      key: const ValueKey('account-name'),
                      controller: _label,
                      maxLength: 512,
                      enableIMEPersonalizedLearning: false,
                      decoration: InputDecoration(
                        labelText: strings.accountName,
                        counterText: '',
                      ),
                    ),
                  NevSelector(
                    label: strings.accessMethod,
                    value: strings.signInLabel(_method),
                    onTap: () async {
                      final result = await pickNevOption(
                        context,
                        title: strings.accessMethod,
                        selected: _method,
                        options: [
                          for (final method
                              in _template.methods.toSet()..add(_method))
                            (value: method, label: strings.signInLabel(method)),
                        ],
                      );
                      if (mounted && result != null) {
                        setState(() => _method = result);
                      }
                    },
                  ),
                  if (_id == 'bb')
                    NevSelector(
                      label: strings.bankIdKind,
                      value: _bbCpf
                          ? strings.cpfField
                          : strings.branchAndAccount,
                      onTap: () async {
                        final result = await pickNevOption(
                          context,
                          title: strings.bankIdKind,
                          selected: _bbCpf,
                          options: [
                            (value: false, label: strings.branchAndAccount),
                            (value: true, label: strings.cpfField),
                          ],
                        );
                        if (mounted && result != null) {
                          setState(() => _bbCpf = result);
                        }
                      },
                    ),
                  if (listed.isNotEmpty || _customFields.isNotEmpty)
                    Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: NevSpace.md,
                        children: [
                          for (final field in listed) _field(strings, field),
                          for (final field in _customFields)
                            _customInput(strings, field),
                        ],
                      ),
                    ),
                  NevActionStrip(
                    actions: [
                      NevAction(
                        key: const ValueKey('add-custom-field'),
                        label: _customFields.length >= CustomFieldLimits.count
                            ? strings.customFieldLimit
                            : strings.customFieldAdd,
                        icon: NevIcons.plus,
                        compact: true,
                        onTap:
                            _saving ||
                                _customFields.length >= CustomFieldLimits.count
                            ? null
                            : _editField,
                      ),
                      NevAction(
                        label: strings.cardColor,
                        icon: NevIcons.palette,
                        compact: true,
                        onTap: _saving ? null : _chooseCardColor,
                      ),
                    ],
                  ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: NevSpace.sm,
                      children: [
                        if (listed.contains(VaultField.password))
                          Expanded(
                            child: NevChoice(
                              key: const ValueKey('generate-password'),
                              label: _generated
                                  ? strings.generatedFeedback
                                  : strings.generateQuick,
                              icon: _generated
                                  ? NevIcons.check
                                  : NevIcons.shuffle,
                              selected: _generated,
                              onTap: _generate,
                            ),
                          ),
                        Expanded(
                          child: NevChoice(
                            label: _favorite
                                ? strings.accountFavoriteOn
                                : strings.favorite,
                            icon: NevIcons.star,
                            selected: _favorite,
                            onTap: () {
                              unawaited(widget.onFeedback());
                              setState(() => _favorite = !_favorite);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  NevSelector(
                    label: strings.category,
                    value: vaultCategoryLabel(
                      strings,
                      widget.controller,
                      _categoryChoice,
                    ),
                    onTap: () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      final value = await pickVaultCategory(
                        context,
                        widget.controller,
                        title: strings.selectCategory,
                        selected: _categoryChoice,
                        allowNew: true,
                      );
                      if (mounted && value != null) {
                        setState(() {
                          _category = value.builtin;
                          _categoryId = value.custom;
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  AccountSelection get _selection => AccountSelection(widget.clipboardSeconds);

  Widget _field(AppLocalizations strings, VaultField field) {
    final bankPassword =
        field == VaultField.password && (_id == 'bb' || _id == 'nubank');
    return TextFormField(
      contextMenuBuilder: field.secret ? nevSensitiveTextMenu : _selection.menu,
      key: ValueKey('account-${field.name}'),
      controller: _fields[field],
      inputFormatters: credentialFormatOf(field).inputFormatters,
      keyboardType: switch (field) {
        VaultField.email ||
        VaultField.recoveryEmail => TextInputType.emailAddress,
        VaultField.phone => TextInputType.phone,
        VaultField.cpf ||
        VaultField.agency ||
        VaultField.accountNumber => TextInputType.number,
        VaultField.password ||
        VaultField.twoStep => TextInputType.visiblePassword,
        _ => TextInputType.text,
      },
      maxLength: field.secret ? 2048 : 512,
      textInputAction: TextInputAction.next,
      obscureText:
          field.secret && (field != VaultField.password || !_showPassword),
      enableInteractiveSelection:
          !field.secret || (field == VaultField.password && !_showPassword),
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      decoration: InputDecoration(
        labelText: bankPassword
            ? strings.bankPassword
            : strings.fieldLabel(field, serviceId: _id),
        counterText: '',
        suffixIcon: field == VaultField.password
            ? NevIconButton(
                tooltip: _showPassword
                    ? strings.hidePassword
                    : strings.showPassword,
                onPressed: () => setState(() => _showPassword = !_showPassword),
                icon: NevIcon(
                  _showPassword ? NevIcons.eyeOff : NevIcons.eye,
                  size: 20,
                ),
              )
            : null,
      ),
      validator: _required(field)
          ? (value) {
              final empty = field.secret
                  ? (value ?? '').isEmpty
                  : (value ?? '').trim().isEmpty;
              return empty ? strings.requiredField : null;
            }
          : null,
    );
  }
}

enum _CustomAction { rename, confidential, delete }

class _CustomDraft {
  _CustomDraft(CustomField initial)
    : name = initial.name,
      value = CredentialTextController(
        initial.value,
        customCredentialFormat(initial.name),
      ),
      confidential = initial.confidential;

  String name;
  final CredentialTextController value;
  final focus = FocusNode();
  bool confidential;
  bool revealed = false;

  CustomField get snapshot =>
      (name: name, value: value.storedText, confidential: confidential);

  void dispose() {
    value.dispose();
    focus.dispose();
  }
}
