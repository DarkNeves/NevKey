import '../../core/design_system/nev_interaction.dart';

import 'package:nevkey/core/design_system/nev_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';

import 'dart:math' as math;

import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'service_catalog.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

typedef ServiceSelection = ({CatalogService? service, String customName});

class ServicePicker extends StatefulWidget {
  const ServicePicker({super.key, this.onSelect});

  final Future<bool?> Function(BuildContext, ServiceSelection)? onSelect;

  @override
  State<ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends State<ServicePicker> {
  final _search = TextEditingController();
  bool _opening = false;

  Future<void> _select(ServiceSelection value) async {
    final open = widget.onSelect;
    if (open == null) {
      Navigator.of(context).pop(value);
      return;
    }
    if (_opening) return;
    _opening = true;
    try {
      final saved = await open(context, value);
      if (mounted &&
          saved == true &&
          ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop(true);
      }
    } finally {
      _opening = false;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final options = ServiceCatalog.search(_search.text).toList();
    return FeaturePage(
      title: strings.chooseService,
      child: LayoutBuilder(
        builder: (context, viewport) {
          final margin = math.max(
            NevSize.pageInset(viewport.maxWidth),
            (viewport.maxWidth - NevSize.contentMax) / 2,
          );
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  MediaQuery.paddingOf(context).top + NevSpace.section,
                  margin,
                  0,
                ),
                sliver: SliverList.list(
                  children: [
                    Text(
                      strings.chooseServiceSubtitle,
                      style: context.type.bodyLarge?.copyWith(
                        color: context.palette.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: NevSpace.lg),
                    NevField(
                      fieldKey: const ValueKey('service-search'),
                      controller: _search,
                      label: strings.searchServices,
                      icon: NevIcons.search,
                      compact: true,
                      onChanged: (_) => setState(() {}),
                      trailing: _search.text.isEmpty
                          ? null
                          : NevIconButton(
                              tooltip: strings.clearSearch,
                              onPressed: () => setState(_search.clear),
                              icon: const NevIcon(
                                NevIcons.x,
                                size: NevSize.icon,
                              ),
                            ),
                    ),
                    const SizedBox(height: NevSpace.md),
                    _ServiceTile(
                      label: strings.customService,
                      subtitle: strings.customServiceSubtitle,
                      category: AccountCategory.other,
                      onTap: () => _select((
                        service: null,
                        customName: _search.text.trim(),
                      )),
                    ),
                    const SizedBox(height: NevSpace.xl),
                    SectionTitle(
                      options.isEmpty
                          ? strings.noServices
                          : strings.popularServices,
                    ),
                    const SizedBox(height: 8),
                    if (options.isEmpty) DemoNotice(strings.noServicesBody),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  0,
                  margin,
                  MediaQuery.paddingOf(context).bottom + NevSpace.section,
                ),
                sliver: SliverList.builder(
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final service = options[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: NevSpace.sm),
                      child: _ServiceTile(
                        label: service.name,
                        subtitle: strings.categoryLabel(service.category),
                        category: service.category,
                        serviceId: service.id,
                        onTap: () =>
                            _select((service: service, customName: '')),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.label,
    required this.subtitle,
    required this.category,
    required this.onTap,
    this.serviceId,
  });

  final String label;
  final String subtitle;
  final AccountCategory category;
  final VoidCallback onTap;
  final String? serviceId;

  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    child: NevListRow(
      title: label,
      subtitle: subtitle,
      onTap: onTap,
      leading: ServiceBadge(category: category, serviceId: serviceId, size: 40),
      trailing: NevIcon(
        serviceId == null ? NevIcons.plus : NevIcons.chevronRight,
        size: NevSize.iconSmall,
        color: context.palette.onSurfaceVariant,
      ),
    ),
  );
}
