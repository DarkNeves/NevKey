import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'service_catalog.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

typedef ServiceSelection = ({CatalogService? service, String customName});

class ServicePicker extends StatefulWidget {
  const ServicePicker({super.key});

  @override
  State<ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends State<ServicePicker> {
  final _search = TextEditingController();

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
      child: ScreenBody(
        children: [
          Text(
            strings.chooseServiceSubtitle,
            style: context.type.bodyLarge?.copyWith(
              color: context.palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('service-search'),
            controller: _search,
            autocorrect: false,
            enableIMEPersonalizedLearning: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: strings.searchServices,
              prefixIcon: const Icon(LucideIcons.search, size: 20),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: strings.clearSearch,
                      onPressed: () => setState(_search.clear),
                      icon: const Icon(LucideIcons.x, size: 20),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          _ServiceTile(
            label: strings.customService,
            subtitle: strings.customServiceSubtitle,
            category: AccountCategory.other,
            onTap: () => Navigator.of(context).pop<ServiceSelection>((
              service: null,
              customName: _search.text.trim(),
            )),
          ),
          const SizedBox(height: 21),
          SectionTitle(
            options.isEmpty ? strings.noServices : strings.popularServices,
          ),
          const SizedBox(height: 8),
          if (options.isEmpty)
            DemoNotice(strings.noServicesBody)
          else
            for (final service in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ServiceTile(
                  label: service.name,
                  subtitle: strings.categoryLabel(service.category),
                  category: service.category,
                  serviceId: service.id,
                  onTap: () => Navigator.of(
                    context,
                  ).pop<ServiceSelection>((service: service, customName: '')),
                ),
              ),
        ],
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
    onTap: onTap,
    padding: const EdgeInsets.all(11),
    child: Row(
      children: [
        ServiceBadge(category: category, serviceId: serviceId, size: 41),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.type.titleMedium),
              Text(
                subtitle,
                style: context.type.bodySmall?.copyWith(
                  color: context.palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ExcludeSemantics(
          child: Icon(
            serviceId == null ? LucideIcons.plus : LucideIcons.chevronRight,
            size: 18,
            color: context.palette.primary,
          ),
        ),
      ],
    ),
  );
}
