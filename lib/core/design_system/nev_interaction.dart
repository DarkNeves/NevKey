import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoActivityIndicator,
        CupertinoAdaptiveTextSelectionToolbar,
        CupertinoSlider,
        CupertinoSwitch;
import 'package:material_ui/material_ui.dart';

import 'nevkey_theme.dart';

Widget nevTextMenu(BuildContext context, EditableTextState field) =>
    CupertinoAdaptiveTextSelectionToolbar.editableText(
      editableTextState: field,
    );

Widget nevSensitiveTextMenu(BuildContext context, EditableTextState field) =>
    CupertinoAdaptiveTextSelectionToolbar.buttonItems(
      anchors: field.contextMenuAnchors,
      buttonItems: field.contextMenuButtonItems
          .where(
            (item) =>
                item.type == ContextMenuButtonType.paste ||
                item.type == ContextMenuButtonType.selectAll,
          )
          .toList(),
    );

class NevPressable extends StatefulWidget {
  const NevPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius,
    this.semanticLabel,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final bool? selected;

  @override
  State<NevPressable> createState() => _NevPressableState();
}

class _NevPressableState extends State<NevPressable> {
  bool _pressed = false;
  bool _focused = false;

  void _press(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final tap = widget.onTap;
    if (tap == null) return widget.child;
    final motion = context.motion != Duration.zero;
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (focused) => setState(() => _focused = focused),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => tap()),
      },
      child: Semantics(
        container: widget.semanticLabel != null,
        button: true,
        label: widget.semanticLabel,
        selected: widget.selected,
        onTap: tap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (_) => _press(true),
          onTapCancel: () => _press(false),
          onTapUp: (_) => _press(false),
          onTap: tap,
          child: AnimatedScale(
            scale: motion && _pressed ? .975 : 1,
            duration: motion ? NevMotion.feedback : Duration.zero,
            curve: Curves.easeOut,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius:
                    widget.borderRadius ??
                    BorderRadius.circular(context.tokens.controlRadius),
                border: _focused
                    ? Border.all(
                        color: context.palette.primary,
                        width: NevSize.focusOutline,
                      )
                    : null,
              ),
              child: Opacity(
                opacity: !motion && _pressed ? .80 : 1,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NevIconButton extends StatelessWidget {
  const NevIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.constraints,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    final button = NevPressable(
      onTap: onPressed,
      semanticLabel: tooltip,
      child: ConstrainedBox(
        constraints:
            constraints ??
            const BoxConstraints.tightFor(
              width: NevSize.touch,
              height: NevSize.touch,
            ),
        child: Center(child: icon),
      ),
    );
    return tooltip == null
        ? button
        : Tooltip(message: tooltip!, excludeFromSemantics: true, child: button);
  }
}

class NevToggleRow extends StatelessWidget {
  const NevToggleRow({
    super.key,
    required this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding = const EdgeInsets.symmetric(vertical: NevSpace.xs),
    required this.value,
    required this.onChanged,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry contentPadding;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: contentPadding,
      child: Row(
        children: [
          if (secondary case final glyph?) ...[
            glyph,
            const SizedBox(width: NevSpace.md),
          ],
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: onChanged == null ? null : () => onChanged!(!value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: NevSize.touch),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DefaultTextStyle(
                      style: context.type.bodyLarge!,
                      child: title,
                    ),
                    if (subtitle case final supporting?)
                      DefaultTextStyle(
                        style: context.type.bodySmall!.copyWith(
                          color: context.palette.onSurfaceVariant,
                        ),
                        child: supporting,
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: NevSpace.sm),
          SizedBox(
            height: NevSize.touch,
            child: CupertinoSwitch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: context.solidAccent,
              thumbColor: value ? context.onSolidAccent : null,
              inactiveTrackColor: context.tokens.line,
              focusColor: context.palette.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

class NevSlider extends StatelessWidget {
  const NevSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.semanticFormatterCallback,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final String Function(double)? semanticFormatterCallback;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label ?? semanticFormatterCallback?.call(value),
    child: SizedBox(
      width: double.infinity,
      height: NevSize.touch,
      child: CupertinoSlider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        activeColor: context.palette.primary,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      ),
    ),
  );
}

class NevActivityIndicator extends StatelessWidget {
  const NevActivityIndicator({super.key});

  @override
  Widget build(BuildContext context) => CupertinoActivityIndicator(
    color: context.palette.onSurfaceVariant,
    animating: context.motion != Duration.zero,
  );
}
