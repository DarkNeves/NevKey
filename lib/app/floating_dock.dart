import 'package:material_ui/material_ui.dart';

import '../core/design_system/nev_icons.dart';
import '../core/design_system/nevkey_theme.dart';
import '../core/design_system/surfaces.dart';

typedef DockDestination = ({String label, NevIcons icon});

class FloatingDock extends StatelessWidget {
  const FloatingDock({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelected,
  });

  final List<DockDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final target = selected.toDouble();
    final duration = context.motion;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(22, 0, 22, 13),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 352),
          child: GlassSurface(
            radius: 100,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / destinations.length;
                  Widget track(double position) => _DockTrack(
                    position: position,
                    itemWidth: itemWidth,
                    destinations: destinations,
                    selected: selected,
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
      ),
    );
  }
}

class _DockTrack extends StatelessWidget {
  const _DockTrack({
    required this.position,
    required this.itemWidth,
    required this.destinations,
    required this.selected,
    required this.onSelected,
  });

  final double position;
  final double itemWidth;
  final List<DockDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final pill = BorderRadius.circular(100);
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
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        palette.primary.withValues(alpha: .23),
                        palette.primary.withValues(alpha: .11),
                      ],
                    ),
                    border: Border.all(
                      color: palette.primary.withValues(alpha: .26),
                    ),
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
                  child: Semantics(
                    selected: selected == index,
                    button: true,
                    label: entry.label,
                    child: InkWell(
                      key: ValueKey('dock-destination-$index'),
                      borderRadius: pill,
                      onTap: () => onSelected(index),
                      overlayColor: WidgetStatePropertyAll(
                        palette.primary.withValues(alpha: .09),
                      ),
                      child: ExcludeSemantics(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 5,
                              horizontal: 3,
                            ),
                            child: _DockLabel(
                              destination: entry,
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
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DockLabel extends StatelessWidget {
  const _DockLabel({required this.destination, required this.emphasis});

  final DockDestination destination;
  final double emphasis;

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
        NevIcon(destination.icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          destination.label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.type.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
