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
  });
  final VaultController controller;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;
  final bool showAddButton;
  final VoidCallback onLock;

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _favorites = false;
  AccountCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.onFeedback());
    final service = await pushNevKeyPage<ServiceSelection>(
      context,
      const ServicePicker(),
    );
    if (!mounted || service == null) return;
    final saved = await pushNevKeyPage<bool>(
      context,
      AccountEditor(
        selection: service,
        persist: (fields, profile) =>
            widget.controller.save(fields, profile: profile),
        onFeedback: widget.onFeedback,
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

  Future<void> _open(VaultAccount account) async {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.onFeedback());
    final result = await showNevOverlay<AccountDetailResult>(
      context,
      builder: (_) => AccountDetail(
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
      leading: (value) => IconTile(vaultCategoryIcon(value.category), size: 32),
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
        const SizedBox(width: 7),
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
        const SizedBox(width: 7),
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
        return LayoutBuilder(
          builder: (context, constraints) {
            final margin = math.max(18.0, (constraints.maxWidth - 760) / 2);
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
                      padding: EdgeInsets.fromLTRB(margin, 10, margin, 0),
                      sliver: SliverList.list(
                        children: [
                          if (context.motion == Duration.zero)
                            heading
                          else
                            AnimatedSize(
                              alignment: Alignment.topCenter,
                              duration: context.motion,
                              curve: context.tokens.curve,
                              child: heading,
                            ),
                          NevField(
                            fieldKey: const ValueKey('vault-search'),
                            controller: _search,
                            label: strings.search,
                            icon: NevIcons.search,
                            compact: true,
                            onChanged: (_) => setState(() {}),
                            trailing: _search.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: strings.clearSearch,
                                    onPressed: () => setState(_search.clear),
                                    icon: const NevIcon(NevIcons.x, size: 18),
                                  ),
                          ),
                          const SizedBox(height: 10),
                          _filters(strings),
                          if (pinned.isNotEmpty) ...[
                            const SizedBox(height: 19),
                            SectionTitle(strings.vaultPinned),
                            const SizedBox(height: 8),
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
                                        onTap: () => _open(account),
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
                                    onTap: () => _open(account),
                                  ),
                                ),
                          ],
                          if (accounts.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            SectionTitle(strings.vaultSection),
                            const SizedBox(height: 8),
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
                        bottom + (widget.showAddButton ? 85 : 16),
                      ),
                      sliver: matches.isEmpty
                          ? SliverToBoxAdapter(
                              child: _EmptyVault(
                                noAccounts: widget.controller.count == 0,
                                searching: searching,
                                favorites: _favorites,
                                category: _category,
                                onReset:
                                    searching || _favorites || _category != null
                                    ? _reset
                                    : null,
                              ),
                            )
                          : SliverList.builder(
                              itemCount: accounts.length,
                              itemBuilder: (context, index) {
                                final account = accounts[index];
                                return Padding(
                                  key: ValueKey(account.id),
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _AccountTile(
                                    account: account,
                                    onTap: () => _open(account),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
                if (widget.showAddButton)
                  PositionedDirectional(
                    end: margin,
                    bottom: bottom + 12,
                    child: FloatingActionButton(
                      key: const ValueKey('vault-add'),
                      heroTag: null,
                      tooltip: strings.addAccount,
                      onPressed: _add,
                      backgroundColor: context.palette.primary,
                      foregroundColor: context.palette.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(19),
                      ),
                      elevation: 3,
                      child: const NevIcon(NevIcons.plus, size: 24),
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
    return Padding(
      padding: const EdgeInsets.only(top: 5, bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                strings.vaultTitle,
                style: context.type.headlineLarge,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: strings.lockVault,
            child: Panel(
              radius: 15,
              padding: EdgeInsets.zero,
              child: IconButton(
                onPressed: onLock,
                icon: NevIcon(
                  NevIcons.lock,
                  size: 20,
                  color: context.palette.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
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
    return Panel(
      onTap: onTap,
      tint: compact ? palette.primary : vaultCategoryColor(fields.category),
      radius: context.tokens.radius + (compact ? 0 : 2),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 12,
        vertical: compact ? 8 : 9,
      ),
      child: Row(
        children: [
          ServiceBadge(
            category: fields.category,
            serviceId: fields.serviceId,
            size: compact ? 35 : 42,
          ),
          SizedBox(width: compact ? 8 : 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fields.service,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: compact
                      ? context.type.labelLarge
                      : context.type.titleMedium,
                ),
                if (identifier.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    identifier,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodySmall?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (fields.favorite)
            Tooltip(
              message: strings.favoriteAccount,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: NevIcon(
                  NevIcons.star,
                  size: compact ? 13 : 16,
                  color: palette.primary,
                ),
              ),
            ),
          if (!compact) ...[
            const SizedBox(width: 4),
            NevIcon(
              NevIcons.chevronRight,
              size: 17,
              color: palette.onSurfaceVariant,
            ),
          ],
        ],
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
  });

  final bool noAccounts;
  final bool searching;
  final bool favorites;
  final AccountCategory? category;
  final VoidCallback? onReset;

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
    return Panel(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            width: 75,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: -.21,
                  child: Container(
                    width: 48,
                    height: 49,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.tokens.line),
                    ),
                  ),
                ),
                IconTile(icon, size: 39),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.type.titleMedium,
          ),
          const SizedBox(height: 5),
          Text(
            body,
            textAlign: TextAlign.center,
            style: context.type.bodySmall?.copyWith(
              color: context.palette.onSurfaceVariant,
            ),
          ),
          if (onReset != null) ...[
            const SizedBox(height: 12),
            NevAction(label: strings.vaultResetFilters, onTap: onReset),
          ],
        ],
      ),
    );
  }
}
