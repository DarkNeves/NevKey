import 'package:material_ui/material_ui.dart';
import 'package:nevkey/core/design_system/nev_icons.dart';

import 'nevkey_theme.dart';

class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        constraints.maxWidth >= 700 ? 32 : 20,
        14,
        constraints.maxWidth >= 700 ? 32 : 20,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: context.type.headlineLarge),
      ),
      const SizedBox(height: 6),
      Text(
        subtitle,
        style: context.type.bodyMedium?.copyWith(
          color: context.palette.onSurfaceVariant,
          height: 1.4,
        ),
      ),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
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
    final light = Color.alphaBlend(
      (tint ?? palette.onSurface).withValues(alpha: .036),
      surface,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, surface, surface],
          stops: const [0, .48, 1],
        ),
        border: Border.all(color: tokens.line),
        boxShadow: [
          if (elevated)
            BoxShadow(
              color: Colors.black.withValues(alpha: .14),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: corners,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.tint, this.size = 44});
  final NevIcons icon;
  final Color? tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = tint ?? context.palette.primary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(context.tokens.radius * .55),
        ),
        child: NevIcon(icon, color: color, size: size * .46),
      ),
    );
  }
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
