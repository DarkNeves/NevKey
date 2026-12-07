import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'nev_icons.dart';
import 'nevkey_theme.dart';

enum NevActionTone { neutral, accent, danger }

class NevAction extends StatelessWidget {
  const NevAction({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.selected,
    this.stacked = false,
    this.inline = false,
    this.tone = NevActionTone.neutral,
  });

  final String label;
  final NevIcons? icon;
  final VoidCallback? onTap;
  final bool? selected;
  final bool stacked;
  final bool inline;
  final NevActionTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final active = selected == true;
    final enabled = onTap != null;
    final radius = BorderRadius.circular(tokens.radius * .72);
    final ink = switch (tone) {
      NevActionTone.accent => palette.onPrimary,
      NevActionTone.danger => palette.error,
      NevActionTone.neutral =>
        active ? palette.onPrimaryContainer : palette.onSurface,
    };
    final background = switch (tone) {
      NevActionTone.accent => palette.primary,
      NevActionTone.danger => Color.alphaBlend(
        palette.error.withValues(alpha: .07),
        tokens.panel,
      ),
      NevActionTone.neutral => active ? palette.primaryContainer : tokens.panel,
    };
    final color = enabled ? ink : palette.onSurfaceVariant;
    final iconWidget = icon == null
        ? null
        : NevIcon(icon!, size: 18, color: color);
    final title = Text(
      label,
      textAlign: TextAlign.center,
      style: context.type.labelLarge?.copyWith(color: color),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      toggled: selected,
      child: AnimatedContainer(
        duration: context.motion,
        curve: tokens.curve,
        constraints: BoxConstraints(minHeight: stacked ? 58 : 48),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: enabled ? background : tokens.panel,
          border: Border.all(
            color: active
                ? palette.primary.withValues(alpha: .55)
                : tokens.line,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            overlayColor: WidgetStatePropertyAll(ink.withValues(alpha: .10)),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: stacked ? 3 : 10,
                vertical: 8,
              ),
              child: Center(
                widthFactor: inline ? 1 : null,
                child: stacked
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ?iconWidget,
                          const SizedBox(height: 4),
                          title,
                        ],
                      )
                    : Wrap(
                        spacing: 7,
                        runSpacing: 3,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [?iconWidget, title],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NevActionStrip extends StatelessWidget {
  const NevActionStrip({super.key, required this.actions});

  final List<NevAction> actions;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, action) in actions.indexed) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(child: action),
        ],
      ],
    ),
  );
}

class NevField extends StatefulWidget {
  const NevField({
    super.key,
    this.fieldKey,
    required this.controller,
    required this.label,
    required this.icon,
    this.enabled = true,
    this.secret = false,
    this.canReveal = false,
    this.compact = false,
    this.onChanged,
    this.trailing,
  });

  final Key? fieldKey;
  final TextEditingController controller;
  final String label;
  final NevIcons icon;
  final bool enabled;
  final bool secret;
  final bool canReveal;
  final bool compact;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  @override
  State<NevField> createState() => _NevFieldState();
}

class _NevFieldState extends State<NevField> {
  late final FocusNode _focus = FocusNode()..addListener(_onFocus);
  bool _revealed = false;

  void _onFocus() => setState(() {
    if (!_focus.hasFocus) _revealed = false;
  });

  @override
  void didUpdateWidget(covariant NevField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || widget.controller != oldWidget.controller) {
      _revealed = false;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final palette = context.palette;
    final tokens = context.tokens;
    final focused = _focus.hasFocus;
    final edge = BorderRadius.circular(tokens.radius * .76);
    return AnimatedContainer(
      duration: context.motion,
      curve: tokens.curve,
      decoration: BoxDecoration(
        color: focused
            ? Color.alphaBlend(
                palette.primary.withValues(alpha: .05),
                tokens.panel,
              )
            : tokens.panel,
        borderRadius: edge,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: edge,
        border: Border.all(color: focused ? palette.primary : tokens.line),
      ),
      child: TextField(
        key: widget.fieldKey,
        controller: widget.controller,
        focusNode: _focus,
        enabled: widget.enabled,
        obscureText: widget.secret && !_revealed,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        enableInteractiveSelection: !widget.secret || !_revealed,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          filled: false,
          isDense: widget.compact,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            vertical: widget.compact ? 13 : 16,
          ),
          labelText: widget.label,
          floatingLabelBehavior: widget.compact
              ? FloatingLabelBehavior.never
              : FloatingLabelBehavior.auto,
          prefixIcon: NevIcon(
            widget.icon,
            size: 19,
            color: focused ? palette.primary : palette.onSurfaceVariant,
          ),
          suffixIcon: widget.canReveal
              ? IconButton(
                  tooltip: _revealed
                      ? strings.hidePassword
                      : strings.showPassword,
                  onPressed: !widget.enabled
                      ? null
                      : () {
                          _focus.requestFocus();
                          setState(() => _revealed = !_revealed);
                        },
                  icon: NevIcon(
                    _revealed ? NevIcons.eyeOff : NevIcons.eye,
                    size: 19,
                  ),
                )
              : widget.trailing,
        ),
      ),
    );
  }
}
