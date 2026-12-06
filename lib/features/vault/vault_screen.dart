import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_choice.dart';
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
    this.showAddButton = true,
  });
  final VaultController controller;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;
  final bool showAddButton;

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
      floatingCard: true,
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

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final matches = widget.controller
            .search(
              _search.text,
              favoritesOnly: _favorites,
              category: _category,
              categoryLabel: strings.categoryLabel,
            )
            .toList();
        return LayoutBuilder(
          builder: (context, constraints) {
            final margin = math.max(18.0, (constraints.maxWidth - 760) / 2);
            return Stack(
              children: [
                CustomScrollView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(margin, 12, margin, 0),
                      sliver: SliverList.list(
                        children: [
                          const _VaultHeader(),
                          const SizedBox(height: 15),
                          TextField(
                            key: const ValueKey('vault-search'),
                            controller: _search,
                            enableSuggestions: false,
                            autocorrect: false,
                            enableIMEPersonalizedLearning: false,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: strings.search,
                              prefixIcon: NevIcon(
                                NevIcons.search,
                                size: 21,
                                color: context.palette.primary,
                              ),
                              suffixIcon: _search.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: strings.clearSearch,
                                      onPressed: () => setState(_search.clear),
                                      icon: const NevIcon(NevIcons.x, size: 20),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _filters(strings),
                          const SizedBox(height: 17),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              SectionTitle(strings.vaultSection),
                              Text(
                                strings.vaultItemCount(matches.length),
                                style: context.type.labelMedium?.copyWith(
                                  color: context.palette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        margin,
                        0,
                        margin,
                        bottom + (widget.showAddButton ? 84 : 16),
                      ),
                      sliver: matches.isEmpty
                          ? SliverToBoxAdapter(
                              child: _EmptyVault(
                                noAccounts: widget.controller.count == 0,
                              ),
                            )
                          : SliverList.builder(
                              itemCount: matches.length,
                              itemBuilder: (context, index) => Padding(
                                key: ValueKey(matches[index].id),
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _AccountTile(
                                  account: matches[index],
                                  onTap: () => _open(matches[index]),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
                PositionedDirectional(
                  end: margin,
                  bottom: bottom + 12,
                  child: AnimatedSwitcher(
                    duration: context.motion,
                    child: widget.showAddButton
                        ? FloatingActionButton(
                            key: const ValueKey('vault-add'),
                            heroTag: null,
                            tooltip: strings.addAccount,
                            onPressed: _add,
                            backgroundColor: context.palette.primary,
                            foregroundColor: context.palette.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 5,
                            child: const SizedBox(
                              width: 48,
                              height: 48,
                              child: Center(
                                child: NevIcon(NevIcons.plus, size: 24),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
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

class _VaultHeader extends StatelessWidget {
  const _VaultHeader();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final tokens = context.tokens;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius + 4),
        gradient: LinearGradient(
          begin: const Alignment(-1, .42),
          end: Alignment.topRight,
          colors: [tokens.hero, tokens.heroEnd],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: .19)),
        boxShadow: [
          BoxShadow(
            color: tokens.heroEnd.withValues(alpha: .20),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _VaultBlueprint()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    strings.vaultTitle,
                    style: context.type.headlineLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.vaultSubtitle,
                  style: context.type.bodyMedium?.copyWith(
                    color: const Color(0xFFF3F7FF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultBlueprint extends CustomPainter {
  const _VaultBlueprint();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (final radius in [25.0, 45.0, 65.0, 85.0]) {
      paint.color = Colors.white.withValues(alpha: .13);
      canvas.drawCircle(
        Offset(size.width - 32, size.height * .11),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_VaultBlueprint oldDelegate) => false;
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({required this.account, required this.onTap});
  final VaultAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fields = account.fields;
    final strings = AppLocalizations.of(context);
    final identifier = account.identifier;
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          ServiceBadge(category: fields.category, serviceId: fields.serviceId),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fields.service, style: context.type.titleMedium),
                if (identifier.isNotEmpty)
                  Text(
                    identifier,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodySmall?.copyWith(
                      color: context.palette.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (fields.favorite)
            Tooltip(
              message: strings.favoriteAccount,
              child: NevIcon(
                NevIcons.star,
                size: 16,
                color: context.palette.primary,
              ),
            ),
          const SizedBox(width: 7),
          NevIcon(
            NevIcons.chevronRight,
            size: 17,
            color: context.palette.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _EmptyVault extends StatelessWidget {
  const _EmptyVault({required this.noAccounts});
  final bool noAccounts;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Panel(
      padding: const EdgeInsets.all(23),
      child: Column(
        children: [
          IconTile(noAccounts ? NevIcons.vault : NevIcons.search),
          const SizedBox(height: 9),
          Text(
            noAccounts ? strings.noAccounts : strings.emptyTitle,
            textAlign: TextAlign.center,
            style: context.type.titleMedium,
          ),
          const SizedBox(height: 5),
          Text(
            noAccounts ? strings.noAccountsBody : strings.emptyBody,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
