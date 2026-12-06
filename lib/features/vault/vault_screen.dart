import 'dart:async';
import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_detail.dart';
import 'account_editor.dart';
import 'vault_controller.dart';
import 'service_picker.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({
    super.key,
    required this.controller,
    required this.clipboardSeconds,
    required this.onFeedback,
  });
  final VaultController controller;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;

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
    final record = await pushNevKeyPage<AccountFields>(
      context,
      AccountEditor(selection: service),
    );
    if (!mounted || record == null) return;
    try {
      await widget.controller.save(record);
    } catch (_) {
      if (mounted) _notice(AppLocalizations.of(context).accountWriteFailed);
      return;
    }
    if (!mounted) return;
    setState(() {
      _search.clear();
      _favorites = false;
      _category = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _notice(AppLocalizations.of(context).accountSaved);
  }

  Future<void> _open(VaultAccount account) async {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.onFeedback());
    final result = await pushNevKeyPage<AccountDetailResult>(
      context,
      AccountDetail(
        controller: widget.controller,
        accountId: account.id,
        clipboardSeconds: widget.clipboardSeconds,
      ),
    );
    if (mounted && result == AccountDetailResult.deleted) {
      _notice(AppLocalizations.of(context).accountDeleted);
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _filterByCategory() async {
    final strings = AppLocalizations.of(context);
    FocusManager.instance.primaryFocus?.unfocus();
    final selected = await showModalBottomSheet<({AccountCategory? category})>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      sheetAnimationStyle: context.motion == Duration.zero
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => FractionallySizedBox(
        heightFactor: .68,
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              SectionTitle(strings.selectCategory),
              for (final value in [null, ...AccountCategory.values])
                ListTile(
                  selected: _category == value,
                  title: Text(
                    value == null
                        ? strings.allCategories
                        : strings.categoryLabel(value),
                  ),
                  trailing: _category == value
                      ? const Icon(LucideIcons.check)
                      : null,
                  onTap: () => Navigator.pop(context, (category: value)),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => _category = selected.category);
    unawaited(widget.onFeedback());
  }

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
            return CustomScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(margin, 10, margin, 0),
                  sliver: SliverList.list(
                    children: [
                      _VaultHeader(count: widget.controller.count, onAdd: _add),
                      const SizedBox(height: 13),
                      TextField(
                        key: const ValueKey('vault-search'),
                        controller: _search,
                        enableSuggestions: false,
                        autocorrect: false,
                        enableIMEPersonalizedLearning: false,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: strings.search,
                          prefixIcon: Icon(
                            LucideIcons.search,
                            size: 21,
                            color: context.palette.primary,
                          ),
                          suffixIcon: _search.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: strings.clearSearch,
                                  onPressed: () => setState(_search.clear),
                                  icon: const Icon(LucideIcons.x, size: 20),
                                ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 7,
                        children: [
                          ChoiceChip(
                            label: Text(strings.all),
                            selected: !_favorites && _category == null,
                            showCheckmark: false,
                            onSelected: (_) {
                              setState(() {
                                _favorites = false;
                                _category = null;
                              });
                              unawaited(widget.onFeedback());
                            },
                          ),
                          FilterChip(
                            label: Text(strings.favorites),
                            avatar: const Icon(LucideIcons.star, size: 15),
                            selected: _favorites,
                            showCheckmark: false,
                            onSelected: (selected) {
                              setState(() => _favorites = selected);
                              unawaited(widget.onFeedback());
                            },
                          ),
                          FilterChip(
                            label: Text(
                              _category == null
                                  ? strings.category
                                  : strings.categoryLabel(_category!),
                            ),
                            avatar: const Icon(
                              LucideIcons.listFilter,
                              size: 15,
                            ),
                            selected: _category != null,
                            showCheckmark: false,
                            onSelected: (_) => _filterByCategory(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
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
                      const SizedBox(height: 9),
                    ],
                  ),
                ),
                if (matches.isEmpty)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: margin),
                    sliver: SliverToBoxAdapter(
                      child: _EmptyVault(
                        noAccounts: widget.controller.count == 0,
                        onAdd: _add,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: margin),
                    sliver: SliverList.builder(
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
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(margin, 12, margin, bottom + 20),
                  sliver: SliverToBoxAdapter(
                    child: DemoNotice(strings.developmentNotice),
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
  const _VaultHeader({required this.count, required this.onAdd});
  final int count;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final tokens = context.tokens;
    final narrow = MediaQuery.textScalerOf(context).scale(14) > 21;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius + 4),
        gradient: LinearGradient(
          begin: const Alignment(-1, .42),
          end: Alignment.topRight,
          colors: [
            tokens.hero,
            Color.lerp(tokens.hero, tokens.heroEnd, .68)!,
            tokens.heroEnd,
          ],
          stops: const [0, .61, 1],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: .23)),
        boxShadow: [
          BoxShadow(
            color: tokens.heroEnd.withValues(alpha: .24),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (!narrow)
            const Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(painter: _VaultBlueprint()),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(17, 14, narrow ? 17 : 22, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  style: context.type.bodySmall?.copyWith(
                    color: const Color(0xFFEAF3FF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 13),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: onAdd,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF5F9FF),
                        foregroundColor: const Color(0xFF15366A),
                        minimumSize: const Size(48, 46),
                      ),
                      icon: const Icon(LucideIcons.plus, size: 19),
                      label: Text(strings.addAccount),
                    ),
                    Text(
                      strings.vaultItemCount(count),
                      style: context.type.labelMedium?.copyWith(
                        color: const Color(0xFFEAF3FF),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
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
    final origin = Offset(size.width - 43, 24);
    final paint = Paint()
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke;
    for (final radius in [30.0, 51.0, 79.0, 109.0]) {
      paint.color = Colors.white.withValues(alpha: radius < 52 ? .25 : .13);
      canvas.drawCircle(origin, radius, paint);
    }
    paint.color = Colors.white.withValues(alpha: .16);
    canvas.drawLine(origin.translate(-107, 0), origin.translate(44, 0), paint);
    canvas.drawLine(origin.translate(0, -18), origin.translate(0, 110), paint);
    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF9CD7FF);
    for (final point in [
      const Offset(-51, 0),
      const Offset(0, 79),
      const Offset(-72, 34),
    ]) {
      canvas.drawCircle(origin + point, 2.7, paint);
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
    final primaryLine = fields.username.isEmpty
        ? fields.email
        : fields.username;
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
                Text(
                  fields.name,
                  style: context.type.bodyMedium?.copyWith(
                    color: context.palette.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (primaryLine.isNotEmpty)
                  Text(
                    primaryLine,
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
              child: Icon(
                LucideIcons.star,
                size: 16,
                color: context.palette.primary,
              ),
            ),
          const SizedBox(width: 7),
          ExcludeSemantics(
            child: Icon(
              LucideIcons.chevronRight,
              size: 19,
              color: context.palette.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyVault extends StatelessWidget {
  const _EmptyVault({required this.noAccounts, required this.onAdd});
  final bool noAccounts;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Panel(
      padding: const EdgeInsets.all(23),
      child: Column(
        children: [
          IconTile(noAccounts ? LucideIcons.vault : LucideIcons.search),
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
          if (noAccounts)
            TextButton(onPressed: onAdd, child: Text(strings.addShort)),
        ],
      ),
    );
  }
}
