import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_color_options.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'credential_brand.dart';
import 'generic_icon_catalog.dart';
import 'logo_pickers.dart';
import 'vault_account.dart';
import 'vault_controller.dart';
import 'vault_snapshot.dart';
import 'vault_widgets.dart';

String vaultCategoryLabel(
  AppLocalizations strings,
  VaultController controller,
  CategoryChoice choice,
) =>
    controller.categoryById(choice.custom)?.name ??
    strings.categoryLabel(choice.builtin);

Widget vaultCategoryLeading(
  VaultController controller,
  CategoryChoice? choice,
) {
  final custom = controller.categoryById(choice?.custom);
  return custom == null
      ? NevIcon(vaultCategoryIcon(choice?.builtin), size: NevSize.icon)
      : CategoryBadge(category: custom);
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.category,
    this.compact = false,
  });

  final VaultCategory category;
  final bool compact;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: compact ? NevSize.icon : NevSize.credentialAssist,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: accountInk(category.fill),
        borderRadius: BorderRadius.circular(context.tokens.controlRadius * .75),
        border: Border.all(color: context.tokens.line),
      ),
      child: NevIcon.fromAsset(
        genericAccountIconIds.contains(category.icon)
            ? category.icon
            : 'layers',
        color: accountInk(category.ink),
        size: compact ? NevSize.iconSmall : NevSize.icon,
      ),
    ),
  );
}

const _newCategory = (builtin: AccountCategory.other, custom: -1);

Future<CategoryChoice?> pickVaultCategory(
  BuildContext context,
  VaultController controller, {
  CategoryChoice? selected,
  required String title,
  bool allowNew = false,
  bool allowAll = false,
  int? exclude,
}) async {
  final strings = AppLocalizations.of(context);
  // The wrapper distinguishes a cleared filter from a dismissed sheet.
  final result = await pickNevOption<({CategoryChoice? choice})>(
    context,
    title: title,
    selected: (choice: selected),
    waitForExit: true,
    leading: (value) => value.choice == _newCategory
        ? const NevIcon(NevIcons.plus, size: NevSize.icon)
        : vaultCategoryLeading(controller, value.choice),
    options: [
      if (allowAll) (value: (choice: null), label: strings.allCategories),
      for (final category in AccountCategory.values)
        (
          value: (choice: builtinCategory(category)),
          label: strings.categoryLabel(category),
        ),
      for (final category in controller.categories)
        if (category.id != exclude)
          (value: (choice: customCategory(category.id)), label: category.name),
      if (allowNew && controller.categories.length < VaultCategoryLimits.count)
        (value: (choice: _newCategory), label: strings.stageCategoryNew),
    ],
  );
  if (!context.mounted || result == null) return null;
  if (result.choice == _newCategory) {
    final id = await editVaultCategory(context, controller);
    return id == null ? null : customCategory(id);
  }
  return result.choice ?? allVaultCategories;
}

// No persistent category can have a negative ID.
const allVaultCategories = (builtin: AccountCategory.uncategorized, custom: -2);

Future<int?> editVaultCategory(
  BuildContext context,
  VaultController controller, [
  VaultCategory? category,
]) => showNevOverlay<int>(
  context,
  sheet: true,
  sheetFraction: .86,
  waitForExit: true,
  builder: (_) => _CategoryEditor(controller: controller, initial: category),
);

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor({required this.controller, required this.initial});

  final VaultController controller;
  final VaultCategory? initial;

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late String _icon = widget.initial?.icon ?? 'briefcase';
  Color? _ink;
  Color? _fill;
  bool? _editFill;
  bool _saving = false;
  bool _error = false;
  bool _validColor = true;
  final _previewRevision = ValueNotifier(0);
  Color _inkFor(BuildContext context) =>
      _ink ?? accountInk(widget.initial?.ink) ?? context.palette.primary;
  Color _fillFor(BuildContext context) =>
      _fill ?? accountInk(widget.initial?.fill) ?? context.tokens.panel;
  int _rgb(Color value) => value.toARGB32() & 0xffffff;

  @override
  void dispose() {
    _previewRevision.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save(Color ink, Color fill) async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _error = false;
    });
    try {
      final id = await widget.controller.saveCategory(
        id: widget.initial?.id,
        name: _name.text,
        icon: _icon,
        ink: _rgb(ink),
        fill: _rgb(fill),
      );
      if (mounted) Navigator.pop(context, id);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final ink =
        _ink ?? accountInk(widget.initial?.ink) ?? context.palette.primary;
    final fill =
        _fill ?? accountInk(widget.initial?.fill) ?? context.tokens.panel;
    final title = widget.initial == null
        ? strings.stageCategoryNew
        : strings.stageCategoryEdit;
    final label =
        genericIconGroups(strings)
            .expand((group) => group.$2)
            .where((item) => item.$1 == _icon)
            .firstOrNull
            ?.$2 ??
        strings.stageCategorySymbol;
    return NevSheetPage(
      title: title,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
        children: [
          ListenableBuilder(
            listenable: _previewRevision,
            builder: (context, _) => Panel(
              child: Row(
                spacing: NevSpace.md,
                children: [
                  CategoryBadge(
                    category: (
                      id: 0,
                      name: _name.text,
                      icon: _icon,
                      ink: _rgb(_inkFor(context)),
                      fill: _rgb(_fillFor(context)),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _name.text.trim().isEmpty ? title : _name.text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: NevSpace.md),
          NevField(
            controller: _name,
            label: strings.stageCategoryName,
            enabled: !_saving,
            onChanged: (_) => setState(() => _error = false),
          ),
          if (_error)
            Text(
              strings.stageCategoryError,
              style: context.type.bodySmall?.copyWith(
                color: context.palette.error,
              ),
            ),
          const SizedBox(height: NevSpace.sm),
          NevSelector(
            label: strings.stageCategorySymbol,
            value: label,
            onTap: () async {
              if (_saving) return;
              FocusManager.instance.primaryFocus?.unfocus();
              final icon = await showNevOverlay<String>(
                context,
                sheet: true,
                sheetFraction: .86,
                waitForExit: true,
                builder: (_) => GenericIconPicker(initial: _icon),
              );
              if (mounted && icon != null) setState(() => _icon = icon);
            },
          ),
          const SizedBox(height: NevSpace.sm),
          Wrap(
            spacing: NevSpace.sm,
            runSpacing: NevSpace.xs,
            children: [
              NevAction(
                label: strings.stageColorIcon,
                compact: true,
                selected: _editFill == false,
                onTap: _saving || _editFill == false
                    ? null
                    : () => setState(() {
                        _editFill = false;
                        _validColor = true;
                      }),
              ),
              NevAction(
                label: strings.stageColorIconBackground,
                compact: true,
                selected: _editFill == true,
                onTap: _saving || _editFill == true
                    ? null
                    : () => setState(() {
                        _editFill = true;
                        _validColor = true;
                      }),
              ),
            ],
          ),
          if (_editFill case final editingFill?) ...[
            const SizedBox(height: NevSpace.sm),
            NevColorEditor(
              key: ValueKey(editingFill),
              value: editingFill ? fill : ink,
              onValidityChanged: (valid) => setState(() => _validColor = valid),
              onChanged: (value) {
                if (_saving) return;
                if (editingFill) {
                  _fill = value;
                } else {
                  _ink = value;
                }
                _previewRevision.value++;
              },
            ),
          ],
        ],
      ),
      actions: NevActionStrip(
        actions: [
          NevAction(
            label: strings.cancel,
            compact: true,
            onTap: _saving ? null : () => Navigator.pop(context),
          ),
          NevAction(
            label: strings.confirmChoice,
            tone: NevActionTone.accent,
            compact: true,
            onTap: _saving || !_validColor || _name.text.trim().isEmpty
                ? null
                : () => _save(_inkFor(context), _fillFor(context)),
          ),
        ],
      ),
    );
  }
}

enum _CategoryAction { edit, up, down, delete }

class CategoryManagementPage extends StatelessWidget {
  const CategoryManagementPage({super.key, required this.controller});

  final VaultController controller;

  Future<void> _open(
    BuildContext context,
    VaultCategory category,
    int index,
  ) async {
    final strings = AppLocalizations.of(context);
    final action = await pickNevOption<_CategoryAction>(
      context,
      title: category.name,
      waitForExit: true,
      options: [
        (value: _CategoryAction.edit, label: strings.stageCategoryEdit),
        if (index > 0)
          (value: _CategoryAction.up, label: strings.stageCategoryMoveUp),
        if (index < controller.categories.length - 1)
          (value: _CategoryAction.down, label: strings.stageCategoryMoveDown),
        (value: _CategoryAction.delete, label: strings.stageCategoryDelete),
      ],
    );
    if (!context.mounted || action == null) return;
    try {
      switch (action) {
        case _CategoryAction.edit:
          await editVaultCategory(context, controller, category);
        case _CategoryAction.up:
          await controller.moveCategory(category.id, -1);
        case _CategoryAction.down:
          await controller.moveCategory(category.id, 1);
        case _CategoryAction.delete:
          final linked = controller.accounts.any(
            (account) => account.categoryId == category.id,
          );
          final target = linked
              ? await pickVaultCategory(
                  context,
                  controller,
                  title: strings.stageCategoryTransfer,
                  exclude: category.id,
                )
              : builtinCategory(AccountCategory.uncategorized);
          if (!context.mounted || target == null) return;
          final confirm = await showNevConfirmation(
            context,
            title: strings.stageCategoryDelete,
            message: strings.stageCategoryDeleteBody,
            confirmLabel: strings.stageCategoryDelete,
          );
          if (context.mounted && confirm) {
            await controller.deleteCategory(category.id, target);
          }
      }
    } catch (_) {
      if (context.mounted) {
        showNevNotice(
          context,
          strings.stageCategoryError,
          kind: NevNoticeKind.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FeaturePage(
      title: strings.stageCategoryManage,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => ScreenBody(
          children: [
            NevAction(
              label: strings.stageCategoryNew,
              icon: NevIcons.plus,
              onTap: controller.categories.length >= VaultCategoryLimits.count
                  ? null
                  : () => editVaultCategory(context, controller),
            ),
            const SizedBox(height: NevSpace.md),
            Panel(
              child: controller.categories.isEmpty
                  ? Text(
                      strings.stageCategoryEmpty,
                      style: context.type.bodyMedium,
                    )
                  : Column(
                      children: [
                        for (final (index, category)
                            in controller.categories.indexed) ...[
                          if (index > 0) const Divider(height: NevSize.outline),
                          NevListRow(
                            title: category.name,
                            leading: CategoryBadge(category: category),
                            trailing: const NevIcon(
                              NevIcons.chevronRight,
                              size: NevSize.iconSmall,
                            ),
                            onTap: () => _open(context, category, index),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
