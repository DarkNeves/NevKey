import 'package:material_ui/material_ui.dart';

import 'nev_icons.dart';
import 'nevkey_theme.dart';

class NevChoice extends StatelessWidget {
  const NevChoice({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final NevIcons icon;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(15);
    final largeText = MediaQuery.textScalerOf(context).scale(13) > 17;
    return Semantics(
      selected: selected,
      label: label,
      button: true,
      child: AnimatedContainer(
        constraints: BoxConstraints(minHeight: compact ? 48 : 50),
        duration: context.motion,
        curve: context.tokens.curve,
        decoration: BoxDecoration(
          borderRadius: radius,
          color: selected ? palette.primaryContainer : context.tokens.panel,
          border: Border.all(
            color: selected
                ? palette.primary.withValues(alpha: .52)
                : context.tokens.line,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              child: Center(
                child: ExcludeSemantics(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 5,
                    runSpacing: 3,
                    children: [
                      if (!largeText || !compact)
                        NevIcon(
                          icon,
                          size: compact ? 14 : 17,
                          color: selected
                              ? palette.primary
                              : palette.onSurfaceVariant,
                        ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.labelMedium?.copyWith(
                          color: selected
                              ? palette.onPrimaryContainer
                              : palette.onSurface,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w600,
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
    );
  }
}
