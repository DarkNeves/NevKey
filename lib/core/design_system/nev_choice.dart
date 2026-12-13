import 'nev_interaction.dart';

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
    final radius = BorderRadius.circular(context.tokens.controlRadius);
    final largeText = MediaQuery.textScalerOf(context).scale(13) > 17;
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        label: label,
        button: true,
        child: AnimatedContainer(
          constraints: BoxConstraints(
            minHeight: compact ? NevSize.touch : NevSize.action,
          ),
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
            child: NevPressable(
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
                            size: compact ? NevSize.iconSmall : NevSize.icon,
                            color: selected
                                ? palette.primary
                                : palette.onSurfaceVariant,
                          ),
                        Text(
                          label,
                          textAlign: TextAlign.center,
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
      ),
    );
  }
}
