import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_scroll_edges.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'service_catalog.dart';
import 'vault_widgets.dart';

typedef ServiceSelection = ({CatalogService? service, String customName});

class ServicePicker extends StatefulWidget {
  const ServicePicker({super.key, required this.onSelect});

  final Future<bool?> Function(BuildContext, ServiceSelection) onSelect;

  @override
  State<ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends State<ServicePicker> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _opening = false;
  List<CatalogService> _options = ServiceCatalog.all;

  void _searchChanged(String value) =>
      setState(() => _options = ServiceCatalog.search(value));

  void _clearSearch() {
    _search.clear();
    _searchChanged('');
  }

  Future<void> _select(ServiceSelection value) async {
    if (_opening) return;
    _opening = true;
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      final saved = await widget.onSelect(context, value);
      if (mounted && saved == true && ModalRoute.isCurrentOf(context) == true) {
        Navigator.of(context).pop(true);
      }
    } finally {
      _opening = false;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final options = _options;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: NevSpace.xl),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    strings.chooseService,
                    style: context.type.titleLarge,
                  ),
                ),
              ),
              NevIconButton(
                tooltip: strings.close,
                onPressed: () => Navigator.maybePop(context),
                icon: const NevIcon(NevIcons.x),
              ),
            ],
          ),
        ),
        Expanded(
          child: NevScrollEdges(
            footer: true,
            child: CustomScrollView(
              controller: _scroll,
              scrollCacheExtent: const ScrollCacheExtent.pixels(
                NevSize.touch * 2,
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    NevSpace.xl,
                    NevSpace.md,
                    NevSpace.xl,
                    NevSpace.sm,
                  ),
                  sliver: SliverList.list(
                    children: [
                      NevField(
                        fieldKey: const ValueKey('service-search'),
                        controller: _search,
                        label: strings.searchServices,
                        icon: NevIcons.search,
                        compact: true,
                        onChanged: _searchChanged,
                        trailing: _search.text.isEmpty
                            ? null
                            : NevIconButton(
                                tooltip: strings.clearSearch,
                                onPressed: _clearSearch,
                                icon: const NevIcon(NevIcons.x),
                              ),
                      ),
                      const SizedBox(height: NevSpace.md),
                      NevAction(
                        label: strings.customService,
                        icon: NevIcons.plus,
                        tone: NevActionTone.accent,
                        onTap: () => _select((
                          service: null,
                          customName: _search.text.trim(),
                        )),
                      ),
                      const SizedBox(height: NevSpace.section),
                      SectionTitle(strings.popularServices),
                      if (options.isEmpty) ...[
                        const SizedBox(height: NevSpace.sm),
                        DemoNotice(strings.noServices),
                      ],
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    NevSpace.xl,
                    0,
                    NevSpace.xl,
                    NevSpace.section,
                  ),
                  sliver: SliverList.builder(
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final service = options[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: NevSpace.sm),
                        child: Panel(
                          padding: EdgeInsets.zero,
                          child: NevListRow(
                            title: service.name,
                            subtitle: strings.categoryLabel(service.category),
                            onTap: () =>
                                _select((service: service, customName: '')),
                            leading: ServiceBadge(
                              category: service.category,
                              serviceId: service.id,
                              size: 40,
                            ),
                            trailing: NevIcon(
                              NevIcons.chevronRight,
                              size: NevSize.iconSmall,
                              color: context.palette.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
