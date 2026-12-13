import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../core/design_system/nev_controls.dart';
import '../core/design_system/nev_icons.dart';
import '../core/design_system/nev_interaction.dart';
import '../core/design_system/nevkey_theme.dart';
import '../core/design_system/surfaces.dart';

typedef DockDestination = ({String label, NevIcons icon});

class FloatingDock extends StatelessWidget {
  const FloatingDock({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.availableWidth,
    this.collapsed = false,
    this.onAdd,
    this.addLabel,
  });

  final List<DockDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final double availableWidth;
  final bool collapsed;
  final VoidCallback? onAdd;
  final String? addLabel;

  @override
  Widget build(BuildContext context) {
    final target = selected.toDouble();
    final duration = context.motion;
    final liveBlur =
        (ModalRoute.isCurrentOf(context) ?? true) &&
        !MediaQuery.highContrastOf(context) &&
        !context.visual.reduceGlass;
    final media = MediaQuery.of(context);
    final lines = media.textScaler.scale(11) > 15 ? 3 : 2;
    final action = onAdd;
    final reduction = NevSize.action + NevSpace.sm;
    final usable =
        availableWidth -
        math.max(NevSpace.lg, media.padding.left) -
        math.max(NevSpace.lg, media.padding.right) -
        NevSpace.sm -
        (action == null ? 0 : reduction);
    final cellWidth = math.max(1.0, usable / destinations.length - 6);
    final labelStyle = context.type.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
    );
    var labelHeight = 0.0;
    for (final item in destinations) {
      final painter = TextPainter(
        text: TextSpan(text: item.label, style: labelStyle),
        textDirection: Directionality.of(context),
        textScaler: media.textScaler,
        maxLines: lines,
      )..layout(maxWidth: cellWidth);
      labelHeight = math.max(labelHeight, painter.height);
      painter.dispose();
    }
    final dockHeight = math.max(60.0, 42 + labelHeight);
    final addButton = action == null
        ? null
        : NevFloatingAction(
            key: const ValueKey('vault-add'),
            label: addLabel!,
            icon: NevIcons.plus,
            onTap: action,
            externalFilter: true,
          );
    final dockTarget = collapsed && action != null ? 1.0 : 0.0;
    Widget layout(BuildContext context, double progress, Widget? add) {
      final end = reduction * progress;
      final addBottom =
          (dockHeight + NevSpace.sm) * (1 - progress) +
          (dockHeight - NevSize.action) / 2 * progress;
      final shareBackdrop = liveBlur && add != null;
      return Stack(
        children: [
          if (shareBackdrop)
            Positioned.fill(
              child: IgnorePointer(
                child: ClipPath(
                  clipper: _DockBackdropClip(
                    direction: Directionality.of(context),
                    dockHeight: dockHeight,
                    dockEnd: end,
                    addBottom: addBottom,
                  ),
                  child: BackdropFilter(
                    key: const ValueKey('dock-shared-blur'),
                    filter: ui.ImageFilter.blur(
                      sigmaX: context.tokens.blur,
                      sigmaY: context.tokens.blur,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          PositionedDirectional(
            key: const ValueKey('dock-capsule-position'),
            start: 0,
            end: end,
            bottom: 0,
            height: dockHeight,
            child: GlassSurface(
              key: const ValueKey('dock-surface'),
              liveBlur: liveBlur,
              externalFilter: shareBackdrop,
              radius: NevSize.pill,
              child: Padding(
                padding: const EdgeInsets.all(NevSpace.xs),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    Widget track(double position) => _DockTrack(
                      position: position,
                      itemWidth: constraints.maxWidth / destinations.length,
                      destinations: destinations,
                      selected: selected,
                      maxLines: lines,
                      onSelected: onSelected,
                    );
                    if (duration == Duration.zero) return track(target);
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: target, end: target),
                      duration: duration,
                      curve: context.tokens.curve,
                      builder: (context, position, _) => track(position),
                    );
                  },
                ),
              ),
            ),
          ),
          if (add != null)
            PositionedDirectional(
              end: 0,
              bottom: addBottom,
              width: NevSize.action,
              height: NevSize.action,
              child: add,
            ),
        ],
      );
    }

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        NevSpace.lg,
        0,
        NevSpace.lg,
        NevSpace.md,
      ),
      child: SizedBox(
        height: dockHeight + (action == null ? 0 : reduction),
        child: duration == Duration.zero
            ? layout(context, dockTarget, addButton)
            : TweenAnimationBuilder<double>(
                tween: Tween(end: dockTarget),
                duration: duration,
                curve: context.tokens.curve,
                builder: layout,
                child: addButton,
              ),
      ),
    );
  }
}

class _DockBackdropClip extends CustomClipper<Path> {
  const _DockBackdropClip({
    required this.direction,
    required this.dockHeight,
    required this.dockEnd,
    required this.addBottom,
  });

  final TextDirection direction;
  final double dockHeight;
  final double dockEnd;
  final double addBottom;

  @override
  Path getClip(Size size) {
    final rtl = direction == TextDirection.rtl;
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            rtl ? dockEnd : 0,
            size.height - dockHeight,
            size.width - dockEnd,
            dockHeight,
          ),
          const Radius.circular(NevSize.pill),
        ),
      )
      ..addOval(
        Rect.fromLTWH(
          rtl ? 0 : size.width - NevSize.action,
          size.height - addBottom - NevSize.action,
          NevSize.action,
          NevSize.action,
        ),
      );
  }

  @override
  bool shouldReclip(_DockBackdropClip old) =>
      direction != old.direction ||
      dockHeight != old.dockHeight ||
      dockEnd != old.dockEnd ||
      addBottom != old.addBottom;
}

class NevNavigationRail extends StatelessWidget {
  const NevNavigationRail({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.expanded,
  });
  final List<DockDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool expanded;

  @override
  Widget build(BuildContext context) => GlassSurface(
    liveBlur: false,
    radius: context.tokens.radius,
    child: SizedBox(
      width: expanded ? 208 : 104,
      child: ListView(
        padding: const EdgeInsets.all(NevSpace.sm),
        children: [
          for (final (index, destination) in destinations.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: NevSpace.xs),
              child: NevPressable(
                semanticLabel: destination.label,
                selected: index == selected,
                onTap: () => onSelected(index),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: index == selected
                        ? context.palette.primaryContainer
                        : null,
                    borderRadius: BorderRadius.circular(
                      context.tokens.controlRadius,
                    ),
                  ),
                  child: ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.all(NevSpace.sm),
                      child: _DockLabel(
                        destination: destination,
                        emphasis: index == selected ? 1 : 0,
                        maxLines: 3,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _DockTrack extends StatelessWidget {
  const _DockTrack({
    required this.position,
    required this.itemWidth,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.maxLines,
  });

  final double position;
  final double itemWidth;
  final int maxLines;
  final List<DockDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final pill = BorderRadius.circular(NevSize.pill);
    return Stack(
      children: [
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: itemWidth,
          child: IgnorePointer(
            child: Transform.translate(
              key: const ValueKey('dock-indicator'),
              offset: Offset(itemWidth * position * direction, 0),
              child: Padding(
                padding: const EdgeInsets.all(1),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: pill,
                    color: palette.primaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: Row(
            children: [
              for (final (index, entry) in destinations.indexed)
                Expanded(
                  child: NevPressable(
                    key: ValueKey('dock-destination-$index'),
                    borderRadius: pill,
                    selected: selected == index,
                    semanticLabel: entry.label,
                    onTap: () => onSelected(index),
                    child: ExcludeSemantics(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: NevSize.action,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 3,
                          ),
                          child: _DockLabel(
                            destination: entry,
                            maxLines: maxLines,
                            emphasis: (1 - (position - index).abs()).clamp(
                              0.0,
                              1.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DockLabel extends StatelessWidget {
  const _DockLabel({
    required this.destination,
    required this.emphasis,
    required this.maxLines,
  });

  final DockDestination destination;
  final double emphasis;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = Color.lerp(
      palette.onSurfaceVariant,
      palette.onPrimaryContainer,
      emphasis,
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        NevIcon(destination.icon, color: color, size: NevSize.icon),
        const SizedBox(height: NevSpace.xs),
        Flexible(
          child: Text(
            destination.label,
            textAlign: TextAlign.center,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: context.type.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
