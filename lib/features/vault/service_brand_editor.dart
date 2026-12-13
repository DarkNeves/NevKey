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
    required this.logo,
    required this.onLogo,
    required this.cachedLogo,
  });

  final AccountCategory category;
  final String? serviceId;
  final TextEditingController service;
  final TextEditingController website;
  final AccountLogo logo;
  final ValueChanged<AccountLogo> onLogo;
  final AccountLogo? Function(String host) cachedLogo;

  @override
  State<ServiceBrandEditor> createState() => _ServiceBrandEditorState();
}

class _ServiceBrandEditorState extends State<ServiceBrandEditor> {
  bool _fetching = false;
  String? _attemptedHost;

  String? get _host => publicServiceHost(
    widget.website.text.trim().isEmpty
        ? widget.service.text
        : widget.website.text,
  );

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

  Future<void> _online({required bool manual}) async {
    final lookup = LogoLookupScope.of(context);
    final host = _host;
    final strings = AppLocalizations.of(context);
    if (lookup?.enabled != true || _fetching) return;
    if (host == null) {
      if (manual) {
        showNevNotice(
          context,
          strings.serviceLogoInvalidSite,
          kind: NevNoticeKind.warning,
        );
      }
      return;
    }
    final known = ServiceCatalog.identify(
      id: widget.serviceId,
      name: widget.service.text,
      website: host,
    );
    if (!manual &&
        (known != null ||
            _attemptedHost == host ||
            widget.logo.source != AccountLogoSource.automatic)) {
      return;
    }
    _attemptedHost = host;
    final cached = widget.cachedLogo(host);
    if (cached != null) {
      await _preview(cached, host: host);
      return;
    }
    setState(() => _fetching = true);
    final logo = await lookup!.discovery!.find(host);
    if (!mounted) return;
    setState(() => _fetching = false);
    if (_host != host || LogoLookupScope.of(context)?.enabled != true) return;
    if (logo == null) {
      if (manual) {
        showNevNotice(
          context,
          strings.serviceLogoUnavailable,
          kind: NevNoticeKind.info,
        );
      }
      return;
    }
    await _preview(AccountLogo.downloaded(logo), host: host);
  }

  Future<void> _pickLogo() async {
    final strings = AppLocalizations.of(context);
    final choice = await pickNevOption<_LogoAction>(
      context,
      title: strings.serviceLogo,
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
        if (LogoLookupScope.of(context)?.enabled == true)
          (value: _LogoAction.online, label: strings.serviceLogoOnline),
        (value: _LogoAction.generic, label: strings.serviceLogoGeneric),
      ],
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _LogoAction.automatic:
        widget.onLogo(const AccountLogo.automatic());
        unawaited(_online(manual: false));
      case _LogoAction.generic:
        widget.onLogo(const AccountLogo.generic());
      case _LogoAction.online:
        await _online(manual: true);
      case _LogoAction.catalog:
        final picked = await pickNevOption<CatalogService>(
          context,
          title: strings.serviceLogoCatalog,
          leading: (service) => ServiceBadge(
            category: service.category,
            serviceId: service.id,
            size: 34,
          ),
          options: [
            for (final service in ServiceCatalog.withLogos)
              (value: service, label: service.name),
          ],
        );
        if (mounted && picked != null) {
          widget.onLogo(AccountLogo.catalog(picked.id));
        }
      case _LogoAction.gallery:
        try {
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
              return NevListRow(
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
              );
            },
          ),
          const SizedBox(height: NevSpace.sm),
          TextFormField(
            key: const ValueKey('account-website'),
            controller: widget.website,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            contextMenuBuilder: nevTextMenu,
            decoration: InputDecoration(labelText: strings.serviceWebsite),
            validator: (text) =>
                (text?.trim().isNotEmpty ?? false) &&
                    publicServiceHost(text!) == null
                ? strings.serviceLogoInvalidSite
                : null,
            onFieldSubmitted: (_) => _online(manual: false),
          ),
        ],
      ),
    );
  }
}
