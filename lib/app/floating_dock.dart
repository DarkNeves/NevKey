import 'package:material_ui/material_ui.dart';

import '../core/design_system/nevkey_theme.dart';
import '../core/design_system/surfaces.dart';

typedef DockDestination = ({String label, IconData icon});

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
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(16, 0, 16, 13),
    child: Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: GlassSurface(
          radius: context.tokens.radius + 7,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedAlign(
                      alignment: Alignment(
                        2 * selected / (destinations.length - 1) - 1,
                        0,
                      ),
                      duration: context.motion,
                      curve: context.tokens.curve,
                      child: FractionallySizedBox(
                        heightFactor: 1,
                        widthFactor: 1 / destinations.length,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              context.tokens.radius,
                            ),
                            gradient: LinearGradient(
                              colors: [
                                context.tokens.hero,
                                context.tokens.heroEnd,
                              ],
                              stops: const [.06, 1],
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
                      for (final (index, destination) in destinations.indexed)
                        Expanded(
                          child: Semantics(
                            selected: selected == index,
                            button: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                context.tokens.radius,
                              ),
                              onTap: () => onSelected(index),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 2,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ExcludeSemantics(
                                      child: Icon(
                                        destination.icon,
                                        size: 21,
                                        color: selected == index
                                            ? Colors.white
                                            : context.palette.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      destination.label,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: context.type.labelSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: selected == index
                                            ? Colors.white
                                            : context.palette.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
