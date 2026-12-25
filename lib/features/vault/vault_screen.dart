import '../../core/design_system/nev_interaction.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_choice.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nev_scroll_edges.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_carousel.dart';
import 'account_detail.dart' show AccountDetailResult;
import 'account_editor.dart';
import 'service_picker.dart';
import 'vault_account.dart';
import 'vault_controller.dart';
import 'vault_snapshot.dart';
import 'category_editor.dart';
import 'vault_layout.dart';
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
    this.organization = VaultOrder.alphabetical,
    this.carouselAxis = Axis.horizontal,
  });
  final VaultController controller;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;
  final bool showAddButton;
  final bool useDockAction;
  final ValueChanged<bool>? onDockCollapsed;
  final VoidCallback onLock;
  final VaultOrder organization;
  final Axis carouselAxis;

  @override
  State<VaultScreen> createState() => VaultScreenState();
}

class VaultScreenState extends State<VaultScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _favorites = false;
  bool _dockCollapsed = false;
  bool _adding = false;
  bool _openingAccount = false;
  CategoryChoice? _category;
  CategoryChoice? get _activeCategory {
    final category = _category;
    return category?.custom != null &&
            widget.controller.categoryById(category?.custom) == null
        ? null
        : category;
  }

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
    final saved = await showNevOverlay<bool>(
      context,
      sheet: true,
      sheetFraction: NevSize.serviceSheetFraction,
      builder: (_) => ServicePicker(
        onSelect: (picker, service) => pushNevKeyPage<bool>(
          picker,
          AccountEditor(
            selection: service,
            controller: widget.controller,
            clipboardSeconds: widget.clipboardSeconds,
            cachedLogo: widget.controller.cachedWebsiteLogo,
            persist: (fields, profile, customFields, appearance, category) =>
                widget.controller.save(
                  fields,
                  profile: profile,
                  customFields: customFields,
                  appearance: appearance,
                  categoryChoice: category,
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
    if (_openingAccount) return;
    _openingAccount = true;
    try {
      FocusManager.instance.primaryFocus?.unfocus();
      unawaited(widget.onFeedback());
      final result = await showNevOverlay<AccountDetailResult>(
        context,
        fullWidth: true,
        liftCredentials: true,
        waitForExit: true,
        builder: (_) => AccountCarousel(
          axis: widget.carouselAxis,
          accountIds: ordered
              .map((account) => account.id)
              .toList(growable: false),
          initialIndex: ordered.indexWhere((entry) => entry.id == account.id),
          controller: widget.controller,
          clipboardSeconds: widget.clipboardSeconds,
          onFeedback: widget.onFeedback,
        ),
      );
      if (mounted && result == AccountDetailResult.deleted) {
        showNevNotice(context, AppLocalizations.of(context).accountDeleted);
      }
    } finally {
      _openingAccount = false;
    }
  }

  Future<void> _filterByCategory() async {
    final strings = AppLocalizations.of(context);
    FocusManager.instance.primaryFocus?.unfocus();
    final selected = await pickVaultCategory(
      context,
      widget.controller,
      title: strings.selectCategory,
      selected: _activeCategory,
      allowAll: true,
    );
    if (!mounted || selected == null) return;
    setState(
      () => _category = selected == allVaultCategories ? null : selected,
    );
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
            selected: !_favorites && _activeCategory == null,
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
            label: _activeCategory == null
                ? strings.filterCategory
                : vaultCategoryLabel(
                    strings,
                    widget.controller,
                    _activeCategory!,
                  ),
            icon: NevIcons.listFilter,
            selected: _activeCategory != null,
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
        final matches = widget.controller.search(
          _search.text,
          favoritesOnly: _favorites,
          category: _activeCategory?.custom == null
              ? _activeCategory?.builtin
              : null,
          customCategoryId: _activeCategory?.custom,
          categoryLabel: strings.categoryLabel,
        );
        final groups = groupVaultAccounts(
          matches,
          widget.organization,
          categories: widget.controller.categories,
        );
        final ordered = [for (final group in groups) ...group.accounts];
        return LayoutBuilder(
          builder: (context, constraints) {
            final margin = math.max(
              NevSize.pageInset(constraints.maxWidth),
              (constraints.maxWidth - NevSize.contentMax) / 2,
            );
            final floatingAdd = widget.showAddButton && !widget.useDockAction;
            final roomForDock = widget.useDockAction && widget.showAddButton;
            return Stack(
              fit: StackFit.expand,
              children: [
                NevScrollEdges(
                  footer: floatingAdd || roomForDock,
                  child: CustomScrollView(
                    controller: _scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          margin,
                          NevSpace.section,
                          margin,
                          NevSpace.md,
                        ),
                        sliver: SliverList.list(
                          children: [
                            if (!searching)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: NevSpace.lg,
                                ),
                                child: _VaultHeading(
                                  onLock: () {
                                    unawaited(widget.onFeedback());
                                    widget.onLock();
                                  },
                                ),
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
                                      icon: const NevIcon(NevIcons.x),
                                    ),
                            ),
                            const SizedBox(height: NevSpace.sm),
                            _filters(strings),
                          ],
                        ),
                      ),
                      if (ordered.isEmpty)
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: margin),
                          sliver: SliverToBoxAdapter(
                            child: _EmptyVault(
                              noAccounts: widget.controller.count == 0,
                              searching: searching,
                              favorites: _favorites,
                              category: _activeCategory?.builtin,
                              onAdd: widget.showAddButton ? addAccount : null,
                              onReset:
                                  searching ||
                                      _favorites ||
                                      _activeCategory != null
                                  ? _reset
                                  : null,
                            ),
                          ),
                        ),
                      for (final group in groups)
                        SliverPadding(
                          key: ValueKey(group.heading),
                          padding: EdgeInsets.fromLTRB(
                            margin,
                            NevSpace.xs,
                            margin,
                            NevSpace.sm,
                          ),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              if (group.heading != null)
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding:
                                        const EdgeInsetsDirectional.fromSTEB(
                                          NevSpace.sm,
                                          0,
                                          0,
                                          NevSpace.xs,
                                        ),
                                    child: Semantics(
                                      header: true,
                                      child: Row(
                                        spacing: NevSpace.xs,
                                        children: [
                                          if (group.heading
                                              case final AccountCategory
                                                  category)
                                            NevIcon(
                                              vaultCategoryIcon(category),
                                              size: NevSize.iconSmall,
                                            ),
                                          if (group.heading case final int id)
                                            if (widget.controller.categoryById(
                                                  id,
                                                )
                                                case final category?)
                                              CategoryBadge(
                                                category: category,
                                                compact: true,
                                              ),
                                          Flexible(
                                            child: Text(
                                              switch (group.heading) {
                                                final AccountCategory
                                                category =>
                                                  strings.categoryLabel(
                                                    category,
                                                  ),
                                                final int id =>
                                                  widget.controller
                                                          .categoryById(id)
                                                          ?.name ??
                                                      strings.stageCategoryNone,
                                                '' => strings.vaultOtherInitial,
                                                final String initial =>
                                                  initial.toUpperCase(),
                                                _ => '',
                                              },
                                              style: context.type.labelMedium
                                                  ?.copyWith(
                                                    color: context
                                                        .palette
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              DecoratedSliver(
                                decoration: BoxDecoration(
                                  color: context.tokens.panel,
                                  border: Border.all(
                                    color: context.tokens.line,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    context.tokens.radius,
                                  ),
                                ),
                                sliver: SliverList.separated(
                                  itemCount: group.accounts.length,
                                  separatorBuilder: (_, _) => const Divider(
                                    height: NevSize.outline,
                                    indent: 64,
                                  ),
                                  itemBuilder: (context, index) {
                                    final account = group.accounts[index];
                                    return _AccountTile(
                                      key: ValueKey(account.id),
                                      account: account,
                                      onTap: () => _open(account, ordered),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height:
                              bottom +
                              (floatingAdd
                                  ? NevSize.dockClearance
                                  : NevSpace.lg),
                        ),
                      ),
                    ],
                  ),
                ),
                if (floatingAdd)
                  PositionedDirectional(
                    end: margin,
                    bottom: bottom + NevSpace.md,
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
  const _AccountTile({super.key, required this.account, required this.onTap});

  final VaultAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fields = account.fields;
    final strings = AppLocalizations.of(context);
    final identifier = account.identifier;
    final palette = context.palette;
    return NevListRow(
      title: fields.service,
      subtitle: identifier,
      onTap: onTap,
      compact: context.visual.compactCards,
      leading: ServiceBadge(
        category: fields.category,
        serviceId: fields.serviceId,
        serviceName: fields.service,
        appearance: account.appearance,
        listSurface: true,
        size: 40,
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
