import '../../core/design_system/nev_interaction.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_choice.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_carousel.dart';
import 'account_detail.dart';
import 'account_editor.dart';
import 'service_picker.dart';
import 'vault_account.dart';
import 'vault_controller.dart';
import 'vault_widgets.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({
    super.key,
    required this.controller,
    required this.clipboardSeconds,
    required this.onFeedback,
    required this.onLock,
    this.showAddButton = true,
    this.useDockAction = false,
    this.onDockCollapsed,
  });
  final VaultController controller;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;
  final bool showAddButton;
  final bool useDockAction;
  final ValueChanged<bool>? onDockCollapsed;
  final VoidCallback onLock;

  @override
  State<VaultScreen> createState() => VaultScreenState();
}

class VaultScreenState extends State<VaultScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _favorites = false;
  bool _dockCollapsed = false;
  bool _adding = false;
  AccountCategory? _category;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateDock);
  }

  void _updateDock() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final offset =
        position.pixels.clamp(
          position.minScrollExtent,
          position.maxScrollExtent,
        ) -
        position.minScrollExtent;
    final compact = _dockCollapsed
        ? offset > NevSize.dockReturnThreshold
        : offset >= NevSize.dockThreshold;
    if (compact == _dockCollapsed) return;
    _dockCollapsed = compact;
    widget.onDockCollapsed?.call(compact);
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> addAccount() async {
    if (_adding) return;
    _adding = true;
    try {
      await _openEditor();
    } finally {
      _adding = false;
    }
  }

  Future<void> _openEditor() async {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.onFeedback());
    final saved = await pushNevKeyPage<bool>(
      context,
      ServicePicker(
        onSelect: (picker, service) => pushNevKeyPage<bool>(
          picker,
          AccountEditor(
            selection: service,
            cachedLogo: widget.controller.cachedWebsiteLogo,
            persist: (fields, profile, customFields, appearance) =>
                widget.controller.save(
                  fields,
                  profile: profile,
                  customFields: customFields,
                  appearance: appearance,
                ),
            onFeedback: widget.onFeedback,
          ),
        ),
      ),
    );
    if (!mounted || saved != true) return;
    setState(() {
      _search.clear();
      _favorites = false;
      _category = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    showNevNotice(context, AppLocalizations.of(context).accountSaved);
  }

  Future<void> _open(VaultAccount account, List<VaultAccount> ordered) async {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.onFeedback());
    final result = await showNevOverlay<AccountDetailResult>(
      context,
      fullWidth: ordered.length > 1,
      builder: (_) => ordered.length > 1
          ? AccountCarousel(
              accountIds: ordered
                  .map((account) => account.id)
                  .toList(growable: false),
              initialIndex: ordered.indexWhere(
                (entry) => entry.id == account.id,
              ),
              controller: widget.controller,
              clipboardSeconds: widget.clipboardSeconds,
              onFeedback: widget.onFeedback,
            )
          : AccountDetail(
              controller: widget.controller,
              accountId: account.id,
              clipboardSeconds: widget.clipboardSeconds,
              onFeedback: widget.onFeedback,
            ),
    );
    if (mounted && result == AccountDetailResult.deleted) {
      showNevNotice(context, AppLocalizations.of(context).accountDeleted);
    }
  }

  Future<void> _filterByCategory() async {
    final strings = AppLocalizations.of(context);
    FocusManager.instance.primaryFocus?.unfocus();
    final selected = await pickNevOption<({AccountCategory? category})>(
      context,
      title: strings.selectCategory,
      selected: (category: _category),
      leading: (value) =>
          NevIcon(vaultCategoryIcon(value.category), size: NevSize.icon),
      options: [
        (value: (category: null), label: strings.allCategories),
        for (final category in AccountCategory.values)
          (value: (category: category), label: strings.categoryLabel(category)),
      ],
    );
    if (!mounted || selected == null) return;
    setState(() => _category = selected.category);
    unawaited(widget.onFeedback());
  }

  Widget _filters(AppLocalizations strings) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: NevChoice(
            key: const ValueKey('filter-all'),
            compact: true,
            label: strings.all,
            icon: NevIcons.layoutGrid,
            selected: !_favorites && _category == null,
            onTap: () {
              setState(() {
                _favorites = false;
                _category = null;
              });
              unawaited(widget.onFeedback());
            },
          ),
        ),
        const SizedBox(width: NevSpace.sm),
        Expanded(
          child: NevChoice(
            key: const ValueKey('filter-favorite'),
            compact: true,
            label: strings.favorites,
            icon: NevIcons.star,
            selected: _favorites,
            onTap: () {
              setState(() => _favorites = !_favorites);
              unawaited(widget.onFeedback());
            },
          ),
        ),
        const SizedBox(width: NevSpace.sm),
        Expanded(
          child: NevChoice(
            key: const ValueKey('filter-category'),
            compact: true,
            label: _category == null
                ? strings.filterCategory
                : strings.categoryLabel(_category!),
            icon: NevIcons.listFilter,
            selected: _category != null,
            onTap: _filterByCategory,
          ),
        ),
      ],
    ),
  );

  void _reset() {
    setState(() {
      _search.clear();
      _favorites = false;
      _category = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final searching = _search.text.trim().isNotEmpty;
        final matches = widget.controller
            .search(
              _search.text,
              favoritesOnly: _favorites,
              category: _category,
              categoryLabel: strings.categoryLabel,
            )
            .toList();
        final showQuickAccess = !searching && !_favorites && _category == null;
        final pinned = showQuickAccess
            ? matches
                  .where((account) => account.fields.favorite)
                  .take(2)
                  .toList()
            : const <VaultAccount>[];
        final heading = searching
            ? const SizedBox.shrink()
            : _VaultHeading(
                onLock: () {
                  unawaited(widget.onFeedback());
                  widget.onLock();
                },
              );
        final accounts = matches
            .where((account) => !pinned.contains(account))
            .toList();
        final ordered = [...pinned, ...accounts];
        return LayoutBuilder(
          builder: (context, constraints) {
            final margin = math.max(
              NevSize.pageInset(constraints.maxWidth),
              (constraints.maxWidth - NevSize.contentMax) / 2,
            );
            final sideBySide =
                constraints.maxWidth - 2 * margin >= 340 &&
                MediaQuery.textScalerOf(context).scale(14) <= 18;
            return Stack(
              children: [
                CustomScrollView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        NevSpace.section,
                        margin,
                        0,
                      ),
                      sliver: SliverList.list(
                        children: [
                          if (searching)
                            const SizedBox.shrink()
                          else
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: NevSpace.lg,
                              ),
                              child: heading,
                            ),
                          NevField(
                            key: const ValueKey('vault-search-control'),
                            fieldKey: const ValueKey('vault-search'),
                            controller: _search,
                            label: strings.search,
                            icon: NevIcons.search,
                            compact: true,
                            onChanged: (_) => setState(() {}),
                            trailing: _search.text.isEmpty
                                ? null
                                : NevIconButton(
                                    tooltip: strings.clearSearch,
                                    onPressed: () => setState(_search.clear),
                                    icon: const NevIcon(NevIcons.x, size: 18),
                                  ),
                          ),
                          const SizedBox(height: NevSpace.sm),
                          _filters(strings),
                          if (pinned.isNotEmpty) ...[
                            const SizedBox(height: NevSpace.section),
                            SectionTitle(strings.vaultPinned),
                            const SizedBox(height: NevSpace.sm),
                            if (sideBySide && pinned.length > 1)
                              Row(
                                children: [
                                  for (final (index, account)
                                      in pinned.indexed) ...[
                                    if (index > 0) const SizedBox(width: 8),
                                    Expanded(
                                      child: _AccountTile(
                                        account: account,
                                        compact: true,
                                        onTap: () => _open(account, ordered),
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            else
                              for (final account in pinned)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: _AccountTile(
                                    account: account,
                                    compact: true,
                                    onTap: () => _open(account, ordered),
                                  ),
                                ),
                          ],
                          if (accounts.isNotEmpty) ...[
                            const SizedBox(height: NevSpace.section),
                            SectionTitle(strings.vaultSection),
                            const SizedBox(height: NevSpace.sm),
                          ] else
                            const SizedBox(height: 14),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        0,
                        margin,
                        bottom +
                            (widget.showAddButton && !widget.useDockAction
                                ? 85
                                : NevSpace.lg),
                      ),
                      sliver: matches.isEmpty
                          ? SliverToBoxAdapter(
                              child: _EmptyVault(
                                noAccounts: widget.controller.count == 0,
                                searching: searching,
                                favorites: _favorites,
                                category: _category,
                                onAdd: widget.showAddButton ? addAccount : null,
                                onReset:
                                    searching || _favorites || _category != null
                                    ? _reset
                                    : null,
                              ),
                            )
                          : DecoratedSliver(
                              decoration: BoxDecoration(
                                color: context.tokens.panel,
                                border: Border.all(color: context.tokens.line),
                                borderRadius: BorderRadius.circular(
                                  context.tokens.radius,
                                ),
                              ),
                              sliver: SliverList.separated(
                                itemCount: accounts.length,
                                separatorBuilder: (_, _) => const Divider(
                                  height: NevSize.outline,
                                  indent: 64,
                                ),
                                itemBuilder: (context, index) {
                                  final account = accounts[index];
                                  return _AccountTile(
                                    key: ValueKey(account.id),
                                    account: account,
                                    onTap: () => _open(account, ordered),
                                  );
                                },
                              ),
                            ),
                    ),
                  ],
                ),
                if (widget.showAddButton && !widget.useDockAction)
                  PositionedDirectional(
                    end: margin,
                    bottom: bottom + 12,
                    child: NevFloatingAction(
                      key: const ValueKey('vault-add'),
                      label: strings.addAccount,
                      icon: NevIcons.plus,
                      onTap: addAccount,
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _VaultHeading extends StatelessWidget {
  const _VaultHeading({required this.onLock});

  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ScreenHeading(
      title: strings.vaultTitle,
      trailing: Panel(
        radius: context.tokens.controlRadius,
        padding: EdgeInsets.zero,
        child: NevIconButton(
          tooltip: strings.lockVault,
          onPressed: onLock,
          icon: const NevIcon(NevIcons.lock, size: NevSize.icon),
        ),
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    super.key,
    required this.account,
    required this.onTap,
    this.compact = false,
  });

  final VaultAccount account;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fields = account.fields;
    final strings = AppLocalizations.of(context);
    final identifier = account.identifier;
    final palette = context.palette;
    final row = NevListRow(
      title: fields.service,
      subtitle: identifier,
      onTap: onTap,
      compact: compact || context.visual.compactCards,
      leading: ServiceBadge(
        category: fields.category,
        serviceId: fields.serviceId,
        serviceName: fields.service,
        appearance: account.appearance,
        size: compact ? 32 : 40,
      ),
      trailing: fields.favorite
          ? Semantics(
              label: strings.favoriteAccount,
              child: NevIcon(
                NevIcons.star,
                size: NevSize.iconSmall,
                color: palette.primary,
              ),
            )
          : NevIcon(
              NevIcons.chevronRight,
              size: NevSize.iconSmall,
              color: palette.onSurfaceVariant,
            ),
    );
    return compact ? Panel(padding: EdgeInsets.zero, child: row) : row;
  }
}

class _EmptyVault extends StatelessWidget {
  const _EmptyVault({
    required this.noAccounts,
    required this.searching,
    required this.favorites,
    required this.category,
    required this.onReset,
    required this.onAdd,
  });

  final bool noAccounts;
  final bool searching;
  final bool favorites;
  final AccountCategory? category;
  final VoidCallback? onReset;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final (icon, title, body) = switch ((
      searching,
      favorites,
      category,
      noAccounts,
    )) {
      (true, _, _, _) => (
        NevIcons.search,
        strings.emptyTitle,
        strings.emptyBody,
      ),
      (_, true, _, _) => (
        NevIcons.star,
        strings.vaultNoFavorites,
        strings.vaultNoFavoritesBody,
      ),
      (_, _, final category?, _) => (
        vaultCategoryIcon(category),
        strings.vaultEmptyCategory,
        strings.vaultEmptyCategoryBody,
      ),
      (_, _, _, true) => (
        NevIcons.vault,
        strings.noAccounts,
        strings.noAccountsBody,
      ),
      _ => (NevIcons.search, strings.emptyTitle, strings.emptyBody),
    };
    final add = noAccounts && !searching && !favorites && category == null;
    return Panel(
      padding: const EdgeInsets.all(NevSpace.section),
      child: NevStatus(
        icon: icon,
        title: title,
        description: body,
        action: onReset != null
            ? NevAction(
                label: strings.vaultResetFilters,
                onTap: onReset,
                inline: true,
              )
            : add && onAdd != null
            ? NevAction(
                label: strings.newAccount,
                onTap: onAdd,
                inline: true,
                icon: NevIcons.plus,
              )
            : null,
      ),
    );
  }
}
