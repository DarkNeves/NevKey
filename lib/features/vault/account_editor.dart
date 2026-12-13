import '../../core/design_system/nev_interaction.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_choice.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import '../generator/password_generator.dart';
import 'custom_field_editor.dart';
import 'service_appearance.dart';
import 'service_brand_editor.dart';
import 'service_host.dart';
import 'service_picker.dart';
import 'service_templates.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

class AccountEditor extends StatefulWidget {
  const AccountEditor({
    super.key,
    this.initial,
    this.selection,
    required this.persist,
    required this.cachedLogo,
    required this.onFeedback,
  });

  final VaultAccount? initial;
  final ServiceSelection? selection;
  final Future<void> Function(
    AccountFields fields,
    AccountProfile profile,
    List<CustomField> customFields,
    ServiceAppearance appearance,
  )
  persist;
  final Future<void> Function() onFeedback;
  final AccountLogo? Function(String host) cachedLogo;

  @override
  State<AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<AccountEditor> {
  final _form = GlobalKey<FormState>();
  late final _initial = widget.initial?.fields;
  late final _id = _initial?.serviceId ?? widget.selection?.service?.id;
  late final _template = ServiceTemplates.forService(_id);
  late final _service = TextEditingController(
    text:
        _initial?.service ??
        widget.selection?.service?.name ??
        widget.selection?.customName ??
        '',
  );
  late final _website = TextEditingController(
    text: widget.initial?.appearance.website,
  );
  late var _logo =
      widget.initial?.appearance.logo ?? const AccountLogo.automatic();
  late var _downloadSite = widget.initial?.appearance.website;
  late final _label = TextEditingController(text: _initial?.name);
  late final bool _legacyLabel =
      widget.initial != null &&
      (widget.initial!.profile?.keepLegacyLabel ?? true);
  late final _fields = {
    for (final field in VaultField.values)
      field: TextEditingController(text: _initialValue(field)),
  };
  late var _method = widget.initial?.profile?.method ?? _template.initialMethod;
  late var _category =
      _initial?.category ??
      widget.selection?.service?.category ??
      AccountCategory.other;
  late var _favorite = _initial?.favorite ?? false;
  late var _bbCpf = widget.initial?.profile?.bankCpf ?? false;
  late final _customFields = [...?widget.initial?.customFields];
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
    final raw = _fields[field]!.text;
    if (field.secret) return raw;
    if (field == VaultField.cpf && RegExp(r'^\d{11}$').hasMatch(raw.trim())) {
      final digits = raw.trim();
      return '${digits.substring(0, 3)}.${digits.substring(3, 6)}.'
          '${digits.substring(6, 9)}-${digits.substring(9)}';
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
    setState(() => _saving = true);
    try {
      await widget.persist(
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
        profile,
        List.unmodifiable(_customFields),
        ServiceAppearance(
          website: publicServiceHost(_website.text),
          logo:
              _logo.source == AccountLogoSource.downloaded &&
                  _downloadSite != publicServiceHost(_website.text)
              ? const AccountLogo.automatic()
              : _logo,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showNevNotice(
        context,
        AppLocalizations.of(context).accountWriteFailed,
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

  Future<void> _editField([int? index]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await editCustomField(
      context,
      initial: index == null ? null : _customFields[index],
    );
    if (!mounted || result == null) return;
    setState(() {
      if (index == null) {
        _customFields.add(result);
      } else {
        _customFields[index] = result;
      }
    });
  }

  Future<void> _removeField(int index) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showNevConfirmation(
      context,
      title: strings.customFieldDeleteTitle,
      message: strings.customFieldDeleteBody,
      confirmLabel: strings.customFieldDelete,
    );
    if (mounted && confirmed) setState(() => _customFields.removeAt(index));
  }

  Widget _customSection(AppLocalizations strings) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_customFields.isNotEmpty) ...[
        SectionTitle(strings.customFieldsTitle),
        const SizedBox(height: NevSpace.sm),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (index, field) in _customFields.indexed) ...[
                if (index > 0) const Divider(height: NevSize.outline),
                NevListRow(
                  title: field.name,
                  subtitle: field.confidential
                      ? strings.customFieldConfidential
                      : null,
                  onTap: () => _editField(index),
                  trailing: NevIconButton(
                    tooltip: strings.customFieldDelete,
                    onPressed: () => _removeField(index),
                    icon: NevIcon(
                      NevIcons.trash2,
                      size: NevSize.icon,
                      color: context.palette.error,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: NevPressable(
          key: const ValueKey('add-custom-field'),
          onTap: _saving || _customFields.length >= CustomFieldLimits.count
              ? null
              : _editField,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: NevSpace.md,
              horizontal: NevSpace.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                NevIcon(
                  NevIcons.plus,
                  size: NevSize.iconSmall,
                  color: context.palette.primary,
                ),
                const SizedBox(width: NevSpace.xs),
                Flexible(
                  child: Text(
                    _customFields.length >= CustomFieldLimits.count
                        ? strings.customFieldLimit
                        : strings.customFieldAdd,
                    style: context.type.labelLarge?.copyWith(
                      color: context.palette.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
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
      child: Form(
        key: _form,
        child: ScreenBody(
          children: [
            NevFormSections(
              children: [
                if (_id == null)
                  TextFormField(
                    contextMenuBuilder: nevTextMenu,
                    controller: _service,
                    key: const ValueKey('account-service'),
                    maxLength: 512,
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
                  logo: _logo,
                  cachedLogo: widget.cachedLogo,
                  onLogo: (value) => setState(() {
                    _logo = value;
                    _downloadSite = publicServiceHost(_website.text);
                  }),
                ),
                if (_legacyLabel)
                  TextFormField(
                    contextMenuBuilder: nevTextMenu,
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
                    value: _bbCpf ? strings.cpfField : strings.branchAndAccount,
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
                if (listed.isNotEmpty)
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: NevSpace.md,
                      children: [
                        for (final field in listed) _field(strings, field),
                      ],
                    ),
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
                  value: strings.categoryLabel(_category),
                  onTap: () async {
                    final value = await pickNevOption(
                      context,
                      title: strings.selectCategory,
                      selected: _category,
                      leading: (value) =>
                          NevIcon(vaultCategoryIcon(value), size: NevSize.icon),
                      options: [
                        for (final category in AccountCategory.values)
                          (
                            value: category,
                            label: strings.categoryLabel(category),
                          ),
                      ],
                    );
                    if (mounted && value != null) {
                      setState(() => _category = value);
                    }
                  },
                ),
                _customSection(strings),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(AppLocalizations strings, VaultField field) {
    final bankPassword =
        field == VaultField.password && (_id == 'bb' || _id == 'nubank');
    return TextFormField(
      contextMenuBuilder: field.secret ? nevSensitiveTextMenu : nevTextMenu,
      key: ValueKey('account-${field.name}'),
      controller: _fields[field],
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
