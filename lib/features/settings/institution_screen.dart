import 'dart:convert';

import 'package:flutter/foundation.dart' show LicenseEntry, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_brand.dart';
import '../../core/design_system/nev_brand_mark.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/platform/app_identity_platform.dart';
import '../../l10n/generated/app_localizations.dart';
import 'appearance_preferences.dart';

enum _Document {
  terms('docs/TERMS.md'),
  privacy('docs/PRIVACY.md'),
  mit('LICENSE'),
  thirdParty('docs/THIRD-PARTY.md'),
  manrope('assets/fonts/Manrope-OFL.txt'),
  lucide('assets/icons/LICENSE');

  const _Document(this.path);
  final String path;

  String title(AppLocalizations strings) => switch (this) {
    terms => strings.institutionTerms,
    privacy => strings.institutionPrivacy,
    mit => strings.institutionLicense,
    thirdParty => strings.institutionThirdParty,
    manrope => strings.institutionFont,
    lucide => strings.institutionIcons,
  };
}

class InstitutionWelcome extends StatefulWidget {
  const InstitutionWelcome({
    super.key,
    required this.preferences,
    required this.firstAccess,
    this.onComplete,
  });

  final AppearancePreferences preferences;
  final bool firstAccess;
  final VoidCallback? onComplete;

  @override
  State<InstitutionWelcome> createState() => _InstitutionWelcomeState();
}

class _InstitutionWelcomeState extends State<InstitutionWelcome> {
  bool _saving = false;

  Future<void> _accept() async {
    setState(() => _saving = true);
    try {
      await widget.preferences.acceptDocuments();
      if (mounted) widget.onComplete?.call();
    } catch (_) {
      if (mounted) {
        showNevNotice(
          context,
          AppLocalizations.of(context).institutionLegalError,
          kind: NevNoticeKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _defer() async {
    setState(() => _saving = true);
    try {
      await widget.preferences.deferDocumentNotice();
    } catch (_) {
      // A failed preferences write still lets the user reach their vault.
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final title = widget.firstAccess
        ? strings.institutionFirstTitle
        : strings.institutionUpdateTitle;
    return FeaturePage(
      title: title,
      child: ScreenBody(
        children: [
          NevFormSections(
            children: [
              Center(
                child: Semantics(
                  label: strings.appName,
                  child: const NevBrandMark(),
                ),
              ),
              Text(
                widget.firstAccess
                    ? strings.institutionFirstText
                    : strings.institutionUpdateText,
                style: context.type.bodyLarge,
              ),
              const _DocumentLinks(),
              Text(
                strings.institutionDocumentVersion(
                  AppearancePreferences.institutionVersion,
                ),
                style: context.type.bodySmall,
              ),
              Column(
                spacing: NevSpace.sm,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NevAction(
                    label: strings.institutionAccept,
                    tone: NevActionTone.accent,
                    icon: NevIcons.check,
                    onTap: _saving ? null : _accept,
                  ),
                  if (!widget.firstAccess && widget.onComplete == null)
                    NevAction(
                      label: strings.institutionLater,
                      onTap: _saving ? null : _defer,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InstitutionAbout extends StatefulWidget {
  const InstitutionAbout({super.key, required this.preferences});
  final AppearancePreferences preferences;

  @override
  State<InstitutionAbout> createState() => _InstitutionAboutState();
}

class _InstitutionAboutState extends State<InstitutionAbout> {
  late final Future<String?> _version = AppIdentityPlatform.version();
  static final _streak = Uri.https('github.com', '/InlitX/streak');

  static Uri? get _nevkeyGithub {
    const configured = String.fromEnvironment(
      'NEVKEY_GITHUB_URL',
      defaultValue: 'https://github.com/DarkNeves/NevKey',
    );
    final url = Uri.tryParse(configured);
    final repo = RegExp(
      r'^/[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9][A-Za-z0-9._-]*$',
    );
    if (url == null ||
        url.scheme != 'https' ||
        url.authority != 'github.com' ||
        url.hasQuery ||
        url.hasFragment ||
        !repo.hasMatch(url.path)) {
      return null;
    }
    return url;
  }

  Future<void> _open(Uri url) async {
    try {
      await AppIdentityPlatform.openBrowser(url);
    } catch (_) {
      if (mounted) {
        showNevNotice(
          context,
          AppLocalizations.of(context).navInstitutionSiteError,
          kind: NevNoticeKind.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FeaturePage(
      title: strings.settingsAbout,
      child: ScreenBody(
        children: [
          NevFormSections(
            children: [
              Panel(
                child: Column(
                  spacing: NevSpace.sm,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: NevBrand.gradient,
                        borderRadius: BorderRadius.circular(
                          context.tokens.controlRadius,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(NevSpace.md),
                        child: Center(child: NevBrandMark()),
                      ),
                    ),
                    Text(strings.appName, style: context.type.headlineSmall),
                    FutureBuilder<String?>(
                      future: _version,
                      builder: (context, snapshot) => snapshot.data == null
                          ? const SizedBox.shrink()
                          : Text(
                              strings.institutionVersion(snapshot.data!),
                              style: context.type.labelLarge,
                            ),
                    ),
                    Text(strings.institutionAuthor),
                    Text(strings.institutionDescription),
                  ],
                ),
              ),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _InstitutionLink(
                      icon: NevIcons.globe,
                      label: strings.institutionStreakLink,
                      subtitle: strings.institutionStreakCredit,
                      onTap: () => _open(_streak),
                    ),
                    if (_nevkeyGithub case final github?) ...[
                      const Divider(height: NevSize.outline),
                      _InstitutionLink(
                        icon: NevIcons.codeXml,
                        label: strings.institutionGithubLink,
                        onTap: () => _open(github),
                      ),
                    ],
                  ],
                ),
              ),
              _DocumentLinks(
                all: true,
                extra: ListenableBuilder(
                  listenable: widget.preferences,
                  builder: (context, _) {
                    if (widget.preferences.acceptedDocuments) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      children: [
                        const Divider(height: NevSize.outline),
                        _InstitutionLink(
                          icon: NevIcons.circleCheck,
                          label: strings.institutionReview,
                          onTap: () => pushNevKeyPage<void>(
                            context,
                            InstitutionWelcome(
                              preferences: widget.preferences,
                              firstAccess: false,
                              onComplete: () => Navigator.of(context).pop(),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InstitutionLink extends StatelessWidget {
  const _InstitutionLink({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });
  final NevIcons icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NevListRow(
    leading: IconTile(icon),
    title: label,
    subtitle: subtitle,
    trailing: const NevIcon(NevIcons.chevronRight, size: NevSize.iconSmall),
    onTap: onTap,
  );
}

class _DocumentLinks extends StatelessWidget {
  const _DocumentLinks({this.all = false, this.extra});
  final bool all;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _InstitutionLink(
            icon: NevIcons.info,
            label: strings.institutionTerms,
            onTap: () => _openDocument(context, _Document.terms),
          ),
          const Divider(height: NevSize.outline),
          _InstitutionLink(
            icon: NevIcons.shield,
            label: strings.institutionPrivacy,
            onTap: () => _openDocument(context, _Document.privacy),
          ),
          if (all) ...[
            const Divider(height: NevSize.outline),
            _InstitutionLink(
              icon: NevIcons.codeXml,
              label: strings.institutionLicense,
              onTap: () => _openDocument(context, _Document.mit),
            ),
            const Divider(height: NevSize.outline),
            _InstitutionLink(
              icon: NevIcons.layers,
              label: strings.institutionThirdParty,
              onTap: () => _openDocument(context, _Document.thirdParty),
            ),
          ],
          ?extra,
        ],
      ),
    );
  }
}

void _openDocument(BuildContext context, _Document document) {
  pushNevKeyPage<void>(context, _DocumentPage(document: document));
}

class _DocumentPage extends StatefulWidget {
  const _DocumentPage({required this.document});
  final _Document document;

  @override
  State<_DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends State<_DocumentPage> {
  late final Future<String> _text = rootBundle.loadString(widget.document.path);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final document = widget.document;
    return FeaturePage(
      title: document.title(strings),
      child: FutureBuilder<String>(
        future: _text,
        builder: (context, snapshot) => ScreenBody(
          children: [
            if (snapshot.data case final text?)
              Panel(
                child: Column(
                  spacing: NevSpace.md,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final raw in text.trim().split(
                      RegExp(r'\r?\n\s*\r?\n'),
                    ))
                      if (raw.trim().startsWith('## '))
                        Semantics(
                          header: true,
                          child: Text(
                            raw.trim().substring(3),
                            style: context.type.titleMedium,
                          ),
                        )
                      else if (!raw.trim().startsWith('# '))
                        Text(
                          document.path.endsWith('.md')
                              ? raw.replaceAll(RegExp(r'\r?\n'), ' ').trim()
                              : raw.trim(),
                          style: context.type.bodyMedium,
                        ),
                  ],
                ),
              )
            else
              NevStatus(
                title: snapshot.hasError
                    ? strings.institutionReadError
                    : document.title(strings),
                busy: !snapshot.hasError,
                error: snapshot.hasError,
              ),
            if (document == _Document.thirdParty) ...[
              const SizedBox(height: NevSpace.section),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _InstitutionLink(
                      icon: NevIcons.layers,
                      label: strings.institutionLibraryLicenses,
                      onTap: () => pushNevKeyPage<void>(
                        context,
                        const _LibraryLicenses(),
                      ),
                    ),
                    for (final item in [
                      _Document.manrope,
                      _Document.lucide,
                    ]) ...[
                      const Divider(height: NevSize.outline),
                      _InstitutionLink(
                        icon: NevIcons.info,
                        label: item.title(strings),
                        onTap: () => _openDocument(context, item),
                      ),
                    ],
                    const Divider(height: NevSize.outline),
                    _InstitutionLink(
                      icon: NevIcons.globe,
                      label: strings.institutionBrandSources,
                      onTap: () =>
                          pushNevKeyPage<void>(context, const _BrandSources()),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LibraryLicenses extends StatefulWidget {
  const _LibraryLicenses();

  @override
  State<_LibraryLicenses> createState() => _LibraryLicensesState();
}

class _LibraryLicensesState extends State<_LibraryLicenses> {
  late final Future<List<LicenseEntry>> _entries = LicenseRegistry.licenses
      .toList();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final title = strings.institutionLibraryLicenses;
    return FeaturePage(
      title: title,
      child: FutureBuilder<List<LicenseEntry>>(
        future: _entries,
        builder: (context, snapshot) {
          final entries = snapshot.data;
          if (entries == null) {
            return ScreenBody(
              children: [
                NevStatus(
                  title: snapshot.hasError
                      ? strings.institutionReadError
                      : title,
                  busy: !snapshot.hasError,
                  error: snapshot.hasError,
                ),
              ],
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(NevSpace.lg),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final packages = entry.packages.join(', ');
              return _InstitutionLink(
                icon: NevIcons.codeXml,
                label: packages,
                onTap: () => pushNevKeyPage<void>(
                  context,
                  FeaturePage(
                    title: packages,
                    child: ListView(
                      padding: const EdgeInsets.all(NevSpace.xl),
                      children: [
                        for (final paragraph in entry.paragraphs)
                          Padding(
                            padding: const EdgeInsets.only(bottom: NevSpace.md),
                            child: Text(paragraph.text),
                          ),
                      ],
                    ),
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

class _BrandSources extends StatefulWidget {
  const _BrandSources();

  @override
  State<_BrandSources> createState() => _BrandSourcesState();
}

class _BrandSourcesState extends State<_BrandSources> {
  late final Future<List<Map<String, dynamic>>> _sources = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/brands/SOURCES.json'),
    );
    return (json as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final title = strings.institutionBrandSources;
    return FeaturePage(
      title: title,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _sources,
        builder: (context, snapshot) {
          final sources = snapshot.data;
          if (sources == null) {
            return ScreenBody(
              children: [
                NevStatus(
                  title: snapshot.hasError
                      ? strings.institutionReadError
                      : title,
                  busy: !snapshot.hasError,
                  error: snapshot.hasError,
                ),
              ],
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(NevSpace.lg),
            itemCount: sources.length,
            itemBuilder: (context, index) {
              final item = sources[index];
              final references = {
                for (final key in ['source', 'assetSource', 'guidelines'])
                  if (item[key] case final String url) url,
              };
              return NevListRow(
                title: item['title'] as String,
                subtitle: references.join('\n'),
              );
            },
          );
        },
      ),
    );
  }
}
