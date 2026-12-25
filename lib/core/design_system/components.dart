import 'nev_interaction.dart';

import 'package:material_ui/material_ui.dart';
import 'package:nevkey/core/design_system/nev_icons.dart';

import 'nevkey_theme.dart';
import 'nev_scroll_edges.dart';

class NevFormSections extends StatelessWidget {
  const NevFormSections({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.tokens.formSectionGap,
    children: children,
  );
}

class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children, this.edges = false});
  final List<Widget> children;
  final bool edges;

  @override
  Widget build(BuildContext context) {
    final content = LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          NevSize.pageInset(constraints.maxWidth),
          NevSpace.section,
          NevSize.pageInset(constraints.maxWidth),
          NevSpace.section + MediaQuery.paddingOf(context).bottom,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: NevSize.contentMax),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
    return edges ? NevScrollEdges(footer: true, child: content) : content;
  }
}

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.type.headlineLarge),
            ),
          ),
          if (trailing case final action?) ...[
            const SizedBox(width: NevSpace.sm),
            action,
          ],
        ],
      ),
      if (subtitle case final description?) ...[
        const SizedBox(height: NevSpace.xs),
        Text(
          description,
          style: context.type.bodyMedium?.copyWith(
            color: context.palette.onSurfaceVariant,
          ),
        ),
      ],
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(NevSpace.lg),
    this.radius,
    this.tint,
    this.elevated = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double? radius;
  final Color? tint;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.palette;
    final corners = BorderRadius.circular(radius ?? tokens.radius);
    final surface = tokens.panel;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        color: tint == null
            ? surface
            : Color.alphaBlend(tint!.withValues(alpha: .035), surface),
        border: Border.all(color: tokens.line),
        boxShadow: elevated ? tokens.elevation(palette.brightness) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: NevPressable(
          borderRadius: corners,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.tint, this.fill, this.size = 40})
    : assetName = null,
      _graphic = null;
  const IconTile.fromAsset(
    this.assetName, {
    super.key,
    this.tint,
    this.fill,
    this.size = 40,
  }) : icon = null,
       _graphic = null;
  const IconTile.withGraphic(
    this._graphic, {
    super.key,
    this.fill,
    this.size = 40,
  }) : icon = null,
       assetName = null,
       tint = null;

  final Widget? _graphic;
  final NevIcons? icon;
  final String? assetName;
  final Color? tint;
  final Color? fill;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? context.palette.primary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: fill ?? color.withValues(alpha: .11),
          borderRadius: BorderRadius.circular(
            context.tokens.controlRadius * .75,
          ),
        ),
        child:
            _graphic ??
            (assetName != null
                ? NevIcon.fromAsset(
                    assetName!,
                    color: color,
                    size: size < 38 ? NevSize.iconSmall : NevSize.icon,
                  )
                : NevIcon(
                    icon!,
                    color: color,
                    size: size < 38 ? NevSize.iconSmall : NevSize.icon,
                  )),
      ),
    );
  }
}

class NevListRow extends StatelessWidget {
  const NevListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.compact = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      type: MaterialType.transparency,
      child: NevPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.tokens.controlRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NevSize.touch),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: compact ? NevSpace.sm : NevSpace.md,
              horizontal: compact ? NevSpace.sm : NevSpace.md,
            ),
            child: Row(
              children: [
                if (leading case final icon?) ...[
                  icon,
                  SizedBox(width: compact ? NevSpace.sm : NevSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: compact
                            ? context.type.labelLarge
                            : context.type.titleMedium,
                      ),
                      if (subtitle case final label? when label.isNotEmpty)
                        Text(
                          label,
                          style: context.type.bodySmall?.copyWith(
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing case final accessory?) ...[
                  const SizedBox(width: NevSpace.sm),
                  accessory,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NevStatus extends StatelessWidget {
  const NevStatus({
    super.key,
    required this.title,
    this.description,
    this.icon,
    this.action,
    this.busy = false,
    this.error = false,
  });

  final String title;
  final String? description;
  final NevIcons? icon;
  final Widget? action;
  final bool busy;
  final bool error;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: busy || error,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (icon case final symbol?) ...[
          Center(
            child: IconTile(symbol, tint: error ? context.palette.error : null),
          ),
          const SizedBox(height: NevSpace.md),
        ],
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.type.titleMedium?.copyWith(
            color: error ? context.palette.error : null,
          ),
        ),
        if (description case final text?) ...[
          const SizedBox(height: NevSpace.xs),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.type.bodyMedium?.copyWith(
              color: context.palette.onSurfaceVariant,
            ),
          ),
        ],
        if (busy && context.motion != Duration.zero) ...[
          const SizedBox(height: NevSpace.md),
          const ExcludeSemantics(child: Center(child: NevActivityIndicator())),
        ],
        if (action case final control?) ...[
          const SizedBox(height: NevSpace.lg),
          Center(child: control),
        ],
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(title, style: context.type.titleLarge),
  );
}

class DemoNotice extends StatelessWidget {
  const DemoNotice(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: NevIcon(NevIcons.info, size: 16, color: context.palette.primary),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          label,
          style: context.type.bodySmall?.copyWith(
            color: context.palette.onSurfaceVariant,
            height: 1.45,
          ),
        ),
      ),
    ],
  );
}

class PlannedFeatureTile extends StatelessWidget {
  const PlannedFeatureTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.status,
  });

  final NevIcons icon;
  final String title;
  final String description;
  final String status;

  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon, size: 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.type.titleMedium),
              const SizedBox(height: 2),
              Text(
                description,
                style: context.type.bodySmall?.copyWith(
                  color: context.palette.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                status,
                style: context.type.labelSmall?.copyWith(
                  color: context.palette.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
