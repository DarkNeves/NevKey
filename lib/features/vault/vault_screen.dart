import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'sample_vault.dart';

enum _VaultFilter { all, favorites, notes }

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key, required this.onFeedback});
  final Future<void> Function() onFeedback;

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final _search = TextEditingController();
  _VaultFilter _filter = _VaultFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final query = _search.text.trim().toLowerCase();
    final matches = sampleVault.where((item) {
      final inFilter = switch (_filter) {
        _VaultFilter.all => true,
        _VaultFilter.favorites => item.favorite,
        _VaultFilter.notes => item.kind == SampleKind.note,
      };
      return inFilter &&
          (item.title.toLowerCase().contains(query) ||
              item.subtitle.toLowerCase().contains(query));
    }).toList();
    final spacing = context.tokens.spacing;

    return ScreenBody(
      children: [
        ScreenHeading(
          title: strings.vaultTitle,
          subtitle: strings.vaultSubtitle,
        ),
        SizedBox(height: spacing + 3),
        _VaultOverview(count: sampleVault.length),
        SizedBox(height: spacing),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: strings.search,
            prefixIcon: const Icon(LucideIcons.search, size: 20),
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: strings.clearSearch,
                    onPressed: () => setState(_search.clear),
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
          ),
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8,
          children: [
            for (final (filter, label) in [
              (_VaultFilter.all, strings.all),
              (_VaultFilter.favorites, strings.favorites),
              (_VaultFilter.notes, strings.notes),
            ])
              ChoiceChip(
                label: Text(label),
                selected: filter == _filter,
                showCheckmark: false,
                onSelected: (selected) {
                  if (!selected) return;
                  setState(() => _filter = filter);
                  unawaited(widget.onFeedback());
                },
              ),
          ],
        ),
        SizedBox(height: spacing),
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
        if (matches.isEmpty)
          Panel(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                IconTile(LucideIcons.search),
                const SizedBox(height: 12),
                Text(
                  strings.emptyTitle,
                  textAlign: TextAlign.center,
                  style: context.type.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(strings.emptyBody, textAlign: TextAlign.center),
              ],
            ),
          )
        else
          for (final item in matches)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _VaultItemRow(
                item: item,
                onTap: () => _showItem(context, item),
              ),
            ),
        SizedBox(height: spacing),
        DemoNotice(strings.developmentNotice),
      ],
    );
  }

  void _showItem(BuildContext context, SampleVaultItem item) {
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(widget.onFeedback());
    final strings = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      sheetAnimationStyle: context.motion == Duration.zero
          ? AnimationStyle.noAnimation
          : AnimationStyle(
              duration: context.motion,
              reverseDuration: context.motion,
            ),
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 2, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.sample,
                style: context.type.labelLarge?.copyWith(
                  color: context.palette.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(item.title, style: context.type.headlineSmall),
              Text(item.subtitle, style: context.type.bodyMedium),
              const SizedBox(height: 18),
              DemoNotice(strings.sampleDetail),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(strings.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VaultOverview extends StatelessWidget {
  const _VaultOverview({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final tokens = context.tokens;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radius + 3),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tokens.hero, tokens.heroEnd],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: ExcludeSemantics(child: CustomPaint(painter: _VaultDial())),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.sampleItems,
                        style: context.type.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$count',
                        style: context.type.headlineLarge?.copyWith(
                          color: Colors.white,
                          height: 1.05,
                          fontSize: 43,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        strings.vaultHeroCaption,
                        style: context.type.bodySmall?.copyWith(
                          color: const Color(0xFFE6F0FF),
                        ),
                      ),
                    ],
                  ),
                ),
                if (MediaQuery.textScalerOf(context).scale(14) <= 20) ...[
                  const SizedBox(width: 10),
                  ExcludeSemantics(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: .22),
                        ),
                        borderRadius: BorderRadius.circular(
                          tokens.radius * .75,
                        ),
                      ),
                      child: const Icon(
                        LucideIcons.fingerprint,
                        size: 29,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultDial extends CustomPainter {
  const _VaultDial();

  @override
  void paint(Canvas canvas, Size size) {
    final dial = Offset(size.width - 56, size.height / 2);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .13)
      ..style = PaintingStyle.stroke;
    for (final radius in [46.0, 64.0, 82.0, 100.0]) {
      canvas.drawCircle(dial, radius, paint);
    }
    for (final offset in [
      const Offset(-46, 0),
      const Offset(0, -64),
      const Offset(79, 23),
    ]) {
      canvas.drawCircle(dial + offset, 3.2, paint..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(_VaultDial oldDelegate) => false;
}

class _VaultItemRow extends StatelessWidget {
  const _VaultItemRow({required this.item, required this.onTap});
  final SampleVaultItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = context.palette;
    final (icon, tint) = switch (item.symbol) {
      SampleSymbol.studio => (LucideIcons.aperture, colors.primary),
      SampleSymbol.mail => (LucideIcons.mail, colors.tertiary),
      SampleSymbol.note => (LucideIcons.notebookPen, colors.secondary),
      SampleSymbol.archive => (LucideIcons.archive, colors.primary),
    };

    return Panel(
      onTap: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: context.tokens.spacing * .68,
      ),
      child: Row(
        children: [
          IconTile(icon, tint: tint),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: context.type.titleMedium),
                Text(
                  item.subtitle,
                  style: context.type.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (item.favorite)
            Semantics(
              label: strings.favorite,
              child: Icon(LucideIcons.star, size: 15, color: colors.primary),
            ),
          const SizedBox(width: 9),
          ExcludeSemantics(
            child: Icon(
              LucideIcons.chevronRight,
              color: colors.onSurfaceVariant,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
