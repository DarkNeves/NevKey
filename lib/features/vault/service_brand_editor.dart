import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/platform/logo_gallery.dart';
import '../../l10n/generated/app_localizations.dart';
import 'logo_discovery.dart';
import 'logo_pickers.dart';
import 'logo_results.dart';
import 'logo_image.dart';
import 'service_appearance.dart';
import 'service_catalog.dart';
import 'service_host.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

enum _LogoAction { automatic, catalog, gallery, online, generic }

class ServiceBrandEditor extends StatefulWidget {
  const ServiceBrandEditor({
    super.key,
    required this.category,
    required this.serviceId,
    required this.service,
    required this.website,
    required this.textMenu,
    required this.logo,
    required this.onLogo,
    required this.cachedLogo,
    this.enableLookup = true,
  });

  final AccountCategory category;
  final String? serviceId;
  final TextEditingController service;
  final TextEditingController website;
  final EditableTextContextMenuBuilder textMenu;
  final AccountLogo logo;
  final ValueChanged<AccountLogo> onLogo;
  final AccountLogo? Function(String host) cachedLogo;
  final bool enableLookup;

  @override
  State<ServiceBrandEditor> createState() => _ServiceBrandEditorState();
}

class _ServiceBrandEditorState extends State<ServiceBrandEditor> {
  bool _fetching = false;
  String? _attemptedHost;
  String? _confirmedHost;
  Timer? _settling;
  LogoCancellation? _request;
  final _siteFocus = FocusNode();
  bool _enabled = false;

  String? get _host => publicServiceHost(widget.website.text);

  bool get _siteConflicts {
    final host = _host;
    if (host == null) return false;
    final named = ServiceCatalog.identify(
      id: widget.serviceId,
      name: widget.service.text,
      approximate: false,
    );
    return named != null &&
        ServiceCatalog.identify(website: host)?.id != named.id;
  }

  @override
  void initState() {
    super.initState();
    widget.service.addListener(_changed);
    widget.website.addListener(_changed);
    _siteFocus.addListener(_websiteEditing);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled =
        widget.enableLookup && LogoLookupScope.of(context)?.enabled == true;
    if (enabled != _enabled) {
      _enabled = enabled;
      _changed();
    }
  }

  void _websiteEditing() {
    if (!_siteFocus.hasFocus && _host != null) {
      _confirmedHost = _host;
      _schedule();
    }
  }

  void _changed() {
    _cancelLookup();
    _attemptedHost = null;
    if (_host != _confirmedHost) _confirmedHost = null;
    _schedule();
  }

  void _cancelLookup() {
    _settling?.cancel();
    _request?.cancel();
    _request = null;
    if (_fetching) setState(() => _fetching = false);
  }

  void _schedule() {
    _settling?.cancel();
    if (!_enabled) return;
    _settling = Timer(const Duration(milliseconds: 520), () {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        unawaited(_online(manual: false));
      }
    });
  }

  @override
  void dispose() {
    _settling?.cancel();
    _request?.cancel();
    widget.service.removeListener(_changed);
    widget.website.removeListener(_changed);
    _siteFocus.dispose();
    super.dispose();
  }

  Future<String?> _askForDomain(String? suggested) async {
    final strings = AppLocalizations.of(context);
    var domain = suggested ?? "";
    final form = GlobalKey<FormState>();
    final result = await showNevOverlay<String>(
      context,
      builder: (context) => NevDialog(
        title: Text(strings.logoConfirmDomainTitle),
        content: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(strings.logoConfirmDomainBody),
              const SizedBox(height: NevSpace.md),
              TextFormField(
                key: const ValueKey('logo-public-domain'),
                initialValue: domain,
                onChanged: (value) => domain = value,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: strings.logoPublicDomain,
                ),
                validator: (value) => publicServiceHost(value ?? '') == null
                    ? strings.serviceLogoInvalidSite
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          NevAlertAction(
            label: strings.cancel,
            color: context.palette.onSurface,
            onTap: () => Navigator.pop(context),
          ),
          NevAction(
            label: strings.logoConfirmDomainAction,
            inline: true,
            tone: NevActionTone.accent,
            onTap: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, publicServiceHost(domain));
              }
            },
          ),
        ],
      ),
    );
    return result;
  }

  Future<void> _preview(AccountLogo logo, {String? host}) async {
    final strings = AppLocalizations.of(context);
    final use = await showNevOverlay<bool>(
      context,
      builder: (context) => NevDialog(
        title: Text(strings.serviceLogoPreview),
        content: Center(
          child: ServiceBadge(
            size: 96,
            category: widget.category,
            appearance: ServiceAppearance(logo: logo),
          ),
        ),
        actions: [
          NevAlertAction(
            label: strings.cancel,
            color: context.palette.onSurface,
            onTap: () => Navigator.pop(context, false),
          ),
          NevAction(
            label: strings.serviceLogoApply,
            inline: true,
            tone: NevActionTone.accent,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (!mounted || use != true) return;
    if (host != null && widget.website.text.trim().isEmpty) {
      widget.website.text = host;
    }
    widget.onLogo(logo);
  }

  Future<void> _manualOnline() async {
    if (!_enabled) return;
    final lookup = LogoLookupScope.of(context);
    if (lookup?.enabled != true) return;
    final official = ServiceCatalog.publicSite(
      id: widget.serviceId,
      name: widget.service.text,
    );
    final host = await _askForDomain(_host ?? official);
    if (!mounted ||
        host == null ||
        LogoLookupScope.of(context)?.enabled != true) {
      return;
    }
    final known = ServiceCatalog.identify(website: host, approximate: false);
    final cached = widget.cachedLogo(host);
    final existing = widget.logo.image != null ? widget.logo : null;
    final local = <LogoResult>[
      if (existing != null) (logo: existing, origin: LogoResultOrigin.current),
      if (known != null)
        (logo: AccountLogo.catalog(known.id), origin: LogoResultOrigin.catalog),
      if (cached != null && !identical(cached.image, existing?.image))
        (logo: cached, origin: LogoResultOrigin.cached),
    ];
    final request = LogoCancellation();
    _request?.cancel();
    _request = request;
    final remote = lookup!.discovery!.findCandidates(
      host,
      catalogName: known?.name,
      cancellation: request,
    );
    try {
      final choice = await showNevOverlay<LogoResult>(
        context,
        sheet: true,
        sheetFraction: .62,
        waitForExit: true,
        builder: (_) => LogoResultsSheet(
          local: local,
          remote: remote,
          cancellation: request,
          category: widget.category,
          host: host,
        ),
      );
      if (!mounted ||
          choice == null ||
          _request != request ||
          LogoLookupScope.of(context)?.enabled != true) {
        return;
      }
      switch (choice.origin) {
        case LogoResultOrigin.current:
          return;
        case LogoResultOrigin.catalog:
          widget.onLogo(choice.logo);
        case LogoResultOrigin.cached ||
            LogoResultOrigin.official ||
            LogoResultOrigin.commons:
          _applyOnline(choice.logo, host);
      }
    } finally {
      request.cancel();
      if (_request == request) _request = null;
    }
  }

  Future<void> _online({required bool manual}) async {
    if (manual) return _manualOnline();
    final lookup = LogoLookupScope.of(context);
    if (lookup?.enabled != true ||
        widget.logo.source != AccountLogoSource.automatic) {
      return;
    }
    final known = ServiceCatalog.identify(
      id: widget.serviceId,
      name: widget.service.text,
      website: _host,
    );
    if (ServiceCatalog.mark(known?.id)?.requiresExplicitLogoLookup == true ||
        _siteConflicts) {
      return;
    }
    final official = ServiceCatalog.publicSite(
      id: widget.serviceId,
      name: widget.service.text,
    );
    final host = _host == null ? official : _confirmedHost;
    if (host == null || _attemptedHost == host) return;
    _request?.cancel();
    _attemptedHost = host;
    final cached = widget.cachedLogo(host);
    if (cached != null) {
      _applyOnline(cached, host);
      return;
    }
    final request = LogoCancellation();
    _request = request;
    setState(() => _fetching = true);
    final logo = await lookup!.discovery!.find(host, cancellation: request);
    if (!mounted || _request != request) return;
    _request = null;
    setState(() => _fetching = false);
    if (LogoLookupScope.of(context)?.enabled != true) return;
    if (logo == null || widget.logo.source != AccountLogoSource.automatic) {
      return;
    }
    _applyOnline(AccountLogo.downloaded(logo), host);
  }

  void _applyOnline(AccountLogo logo, String host) {
    if (_host != host) widget.website.text = host;
    widget.onLogo(logo);
  }

  Future<void> _pickLogo() async {
    _cancelLookup();
    final strings = AppLocalizations.of(context);
    final choice = await pickNevOption<_LogoAction>(
      context,
      title: strings.serviceLogo,
      waitForExit: true,
      selected: switch (widget.logo.source) {
        AccountLogoSource.automatic => _LogoAction.automatic,
        AccountLogoSource.catalog => _LogoAction.catalog,
        AccountLogoSource.gallery => _LogoAction.gallery,
        AccountLogoSource.downloaded => _LogoAction.online,
        AccountLogoSource.generic => _LogoAction.generic,
      },
      options: [
        (value: _LogoAction.automatic, label: strings.serviceLogoAuto),
        (value: _LogoAction.catalog, label: strings.serviceLogoCatalog),
        (value: _LogoAction.gallery, label: strings.serviceLogoGallery),
        if (_enabled)
          (value: _LogoAction.online, label: strings.serviceLogoOnline),
        (value: _LogoAction.generic, label: strings.serviceLogoGeneric),
      ],
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _LogoAction.automatic:
        widget.onLogo(const AccountLogo.automatic());
        _attemptedHost = null;
        _schedule();
      case _LogoAction.generic:
        final icon = await showNevOverlay<String>(
          context,
          sheet: true,
          sheetFraction: .88,
          builder: (_) => GenericIconPicker(initial: widget.logo.genericIcon),
        );
        if (mounted && icon != null) {
          _changed();
          widget.onLogo(AccountLogo.generic(icon));
        }
      case _LogoAction.online:
        await _online(manual: true);
      case _LogoAction.catalog:
        final picked = await showNevOverlay<CatalogService>(
          context,
          sheet: true,
          sheetFraction: .88,
          builder: (_) => const LogoCatalogPicker(),
        );
        if (mounted && picked != null) {
          _changed();
          widget.onLogo(AccountLogo.catalog(picked.id));
        }
      case _LogoAction.gallery:
        try {
          _changed();
          final raw = await const LogoGallery().pick();
          if (mounted && raw != null) {
            await _preview(AccountLogo.gallery(LogoImage.fromPng(raw)));
          }
        } on PlatformException {
          if (mounted) {
            showNevNotice(
              context,
              strings.serviceLogoInvalid,
              kind: NevNoticeKind.error,
            );
          }
        } on FormatException {
          if (mounted) {
            showNevNotice(
              context,
              strings.serviceLogoInvalid,
              kind: NevNoticeKind.error,
            );
          }
        } on MissingPluginException {
          if (mounted) {
            showNevNotice(
              context,
              strings.serviceLogoInvalid,
              kind: NevNoticeKind.error,
            );
          }
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([widget.service, widget.website]),
            builder: (context, _) {
              final known = ServiceCatalog.identify(
                id: widget.serviceId,
                name: widget.service.text,
                website: publicServiceHost(widget.website.text),
              );
              final label = switch (widget.logo.source) {
                AccountLogoSource.automatic =>
                  known?.name ?? strings.serviceLogoAuto,
                AccountLogoSource.catalog =>
                  ServiceCatalog.identify(id: widget.logo.catalogId)?.name ??
                      strings.serviceLogoCatalog,
                AccountLogoSource.generic => strings.serviceLogoGeneric,
                AccountLogoSource.gallery => strings.serviceLogoGallery,
                AccountLogoSource.downloaded => strings.serviceLogoOnline,
              };
              final suggestions =
                  known == null &&
                      widget.logo.source == AccountLogoSource.automatic
                  ? ServiceCatalog.brandingSuggestions(
                      name: widget.service.text,
                      website: _host,
                    )
                  : const <CatalogService>[];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NevListRow(
                    key: const ValueKey('account-logo'),
                    leading: ServiceBadge(
                      category: widget.category,
                      serviceId: widget.serviceId,
                      serviceName: widget.service.text,
                      appearance: ServiceAppearance(
                        website: publicServiceHost(widget.website.text),
                        logo: widget.logo,
                      ),
                    ),
                    title: strings.serviceLogo,
                    subtitle: label,
                    trailing: _fetching
                        ? const NevActivityIndicator()
                        : const NevIcon(NevIcons.chevronRight),
                    onTap: _pickLogo,
                  ),
                  if (suggestions.length > 1)
                    NevAction(
                      label: strings.stageServiceSuggestions,
                      inline: true,
                      compact: true,
                      onTap: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        _cancelLookup();
                        final service = await pickNevOption<CatalogService>(
                          context,
                          title: strings.stageServiceSuggestions,
                          waitForExit: true,
                          options: [
                            for (final candidate in suggestions)
                              (value: candidate, label: candidate.name),
                          ],
                        );
                        if (mounted &&
                            service != null &&
                            widget.logo.source == AccountLogoSource.automatic) {
                          widget.onLogo(AccountLogo.catalog(service.id));
                        }
                      },
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: NevSpace.sm),
          TextFormField(
            key: const ValueKey('account-website'),
            controller: widget.website,
            focusNode: _siteFocus,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            contextMenuBuilder: widget.textMenu,
            decoration: InputDecoration(labelText: strings.serviceWebsite),
            validator: (text) =>
                (text?.trim().isNotEmpty ?? false) &&
                    publicServiceHost(text!) == null
                ? strings.serviceLogoInvalidSite
                : null,
            onFieldSubmitted: (_) {
              _confirmedHost = _host;
              _schedule();
            },
          ),
          ListenableBuilder(
            listenable: Listenable.merge([widget.service, widget.website]),
            builder: (context, _) {
              final needsHost =
                  _host == null &&
                  widget.service.text.trim().isNotEmpty &&
                  ServiceCatalog.identify(
                        id: widget.serviceId,
                        name: widget.service.text,
                      ) ==
                      null;
              if (!_enabled || (!needsHost && !_siteConflicts)) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: NevSpace.sm),
                child: NevAction(
                  label: strings.logoConfirmDomainTitle,
                  inline: true,
                  onTap: () => _online(manual: true),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
