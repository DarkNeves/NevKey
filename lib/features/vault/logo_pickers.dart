import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'generic_icon_catalog.dart';
import 'service_catalog.dart';
import 'vault_widgets.dart';

class GenericIconPicker extends StatefulWidget {
  const GenericIconPicker({super.key, this.initial});

  final String? initial;

  @override
  State<GenericIconPicker> createState() => _GenericIconPickerState();
}

class _GenericIconPickerState extends State<GenericIconPicker> {
  late String _selected = genericAccountIconIds.contains(widget.initial)
      ? widget.initial!
      : 'key-round';

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final groups = genericIconGroups(strings);
    final label = groups
        .expand((group) => group.$2)
        .firstWhere((item) => item.$1 == _selected)
        .$2;
    return NevSheetPage(
      title: strings.chooseGenericIcon,
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
        itemCount: groups.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Panel(
              child: Row(
                spacing: NevSpace.md,
                children: [
                  IconTile.fromAsset(_selected, size: 54),
                  Expanded(child: Text(label, style: context.type.titleMedium)),
                ],
              ),
            );
          }
          final (group, items) = groups[index - 1];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: NevSpace.lg),
              SectionTitle(group),
              const SizedBox(height: NevSpace.sm),
              Wrap(
                spacing: NevSpace.xs,
                runSpacing: NevSpace.xs,
                children: [
                  for (final (id, label) in items)
                    Tooltip(
                      message: label,
                      excludeFromSemantics: true,
                      child: NevPressable(
                        selected: id == _selected,
                        semanticLabel: label,
                        borderRadius: BorderRadius.circular(
                          context.tokens.controlRadius,
                        ),
                        onTap: () => setState(() => _selected = id),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: id == _selected
                                ? context.solidAccent
                                : context.tokens.panel,
                            borderRadius: BorderRadius.circular(
                              context.tokens.controlRadius,
                            ),
                            border: Border.all(color: context.tokens.line),
                          ),
                          child: SizedBox.square(
                            dimension: NevSize.touch,
                            child: NevIcon.fromAsset(
                              id,
                              size: NevSize.icon,
                              color: id == _selected
                                  ? context.onSolidAccent
                                  : context.palette.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
      actions: NevActionStrip(
        actions: [
          NevAction(
            label: strings.cancel,
            compact: true,
            onTap: () => Navigator.pop(context),
          ),
          NevAction(
            label: strings.confirmChoice,
            compact: true,
            tone: NevActionTone.accent,
            onTap: () => Navigator.pop(context, _selected),
          ),
        ],
      ),
    );
  }
}

class LogoCatalogPicker extends StatefulWidget {
  const LogoCatalogPicker({super.key});

  @override
  State<LogoCatalogPicker> createState() => _LogoCatalogPickerState();
}

class _LogoCatalogPickerState extends State<LogoCatalogPicker> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final results = ServiceCatalog.search(_search.text);
    return NevSheetPage(
      title: strings.serviceLogoCatalog,
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
              child: NevField(
                controller: _search,
                label: strings.searchServices,
                icon: NevIcons.search,
                compact: true,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          if (results.isEmpty)
            SliverToBoxAdapter(child: DemoNotice(strings.noServices)),
          SliverList.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final service = results[index];
              return NevListRow(
                title: service.name,
                leading: ServiceBadge(
                  category: service.category,
                  serviceId: service.id,
                  size: 34,
                ),
                onTap: () => Navigator.pop(context, service),
              );
            },
          ),
        ],
      ),
      actions: NevAction(
        label: strings.cancel,
        compact: true,
        tone: NevActionTone.cancel,
        onTap: () => Navigator.pop(context),
      ),
    );
  }
}
