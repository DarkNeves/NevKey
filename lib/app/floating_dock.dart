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
    final palette = context.palette;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(24, 0, 24, 15),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 338),
          child: GlassSurface(
            radius: 100,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedAlign(
                        duration: context.motion,
                        curve: Curves.easeOutQuart,
                        alignment: Alignment(
                          destinations.length <= 1
                              ? 0
                              : 2 * selected / (destinations.length - 1) - 1,
                          0,
                        ),
                        child: FractionallySizedBox(
                          heightFactor: 1,
                          widthFactor: 1 / destinations.length,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(100),
                              color: palette.primary.withValues(alpha: .14),
                              border: Border.all(
                                color: palette.primary.withValues(alpha: .19),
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
                              label: destination.label,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(100),
                                onTap: () => onSelected(index),
                                child: ExcludeSemantics(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 49,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                        horizontal: 2,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          NevIcon(
                                            destination.icon,
                                            size: 20,
                                            color: selected == index
                                                ? palette.primary
                                                : palette.onSurfaceVariant,
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            destination.label,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: context.type.labelSmall
                                                ?.copyWith(
                                                  fontWeight: selected == index
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                  color: selected == index
                                                      ? palette
                                                            .onPrimaryContainer
                                                      : palette
                                                            .onSurfaceVariant,
                                                ),
                                          ),
                                        ],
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
