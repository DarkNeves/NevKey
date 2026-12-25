import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'appearance.dart';
import 'nev_icons.dart';
import 'nev_controls.dart';
import 'nev_interaction.dart';
import 'nevkey_theme.dart';

String accentName(AppLocalizations strings, AccentColor accent) =>
    switch (accent) {
      AccentColor.blue => strings.blue,
      AccentColor.teal => strings.teal,
      AccentColor.violet => strings.violet,
      AccentColor.ocean => strings.accentOcean,
      AccentColor.indigo => strings.accentIndigo,
      AccentColor.purple => strings.accentPurple,
      AccentColor.lavender => strings.accentLavender,
      AccentColor.emerald => strings.accentEmerald,
      AccentColor.petroleum => strings.accentPetroleum,
      AccentColor.turquoise => strings.accentTurquoise,
      AccentColor.pink => strings.accentPink,
      AccentColor.coral => strings.accentCoral,
      AccentColor.red => strings.accentRed,
      AccentColor.amber => strings.accentAmber,
      AccentColor.sapphire => strings.accentSapphire,
      AccentColor.royal => strings.accentRoyal,
      AccentColor.sky => strings.accentSky,
      AccentColor.denim => strings.accentDenim,
      AccentColor.mint => strings.accentMint,
      AccentColor.jade => strings.accentJade,
      AccentColor.forest => strings.accentForest,
      AccentColor.olive => strings.accentOlive,
      AccentColor.plum => strings.accentPlum,
      AccentColor.amethyst => strings.accentAmethyst,
      AccentColor.orchid => strings.accentOrchid,
      AccentColor.raspberry => strings.accentRaspberry,
      AccentColor.rose => strings.accentRose,
      AccentColor.magenta => strings.accentMagenta,
      AccentColor.ruby => strings.accentRuby,
      AccentColor.garnet => strings.accentGarnet,
      AccentColor.scarlet => strings.accentScarlet,
      AccentColor.tangerine => strings.accentTangerine,
      AccentColor.apricot => strings.accentApricot,
      AccentColor.copper => strings.accentCopper,
      AccentColor.gold => strings.accentGold,
      AccentColor.marigold => strings.accentMarigold,
      AccentColor.sand => strings.accentSand,
      AccentColor.slate => strings.accentSlate,
      AccentColor.graphite => strings.accentGraphite,
      AccentColor.stone => strings.accentStone,
      AccentColor.ink => strings.accentInk,
    };

class NevColorGrid extends StatelessWidget {
  const NevColorGrid({super.key, required this.swatches});

  final List<NevColorSwatch> swatches;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (swatches.isEmpty) return const SizedBox.shrink();
      final columns = (constraints.maxWidth / NevSize.touch).floor().clamp(
        1,
        8,
      );
      final rows = (swatches.length / columns).ceil();
      return Column(
        children: [
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (
                  var i = row * swatches.length ~/ rows;
                  i < (row + 1) * swatches.length ~/ rows;
                  i++
                )
                  Expanded(child: Center(child: swatches[i])),
              ],
            ),
        ],
      );
    },
  );
}

class NevColorEditor extends StatefulWidget {
  const NevColorEditor({
    super.key,
    required this.value,
    required this.onChanged,
    this.fieldKey,
    this.onValidityChanged,
  });

  final Color value;
  final ValueChanged<Color> onChanged;
  final Key? fieldKey;
  final ValueChanged<bool>? onValidityChanged;

  @override
  State<NevColorEditor> createState() => _NevColorEditorState();
}

class _NevColorEditorState extends State<NevColorEditor> {
  late final _position = ValueNotifier(HSVColor.fromColor(widget.value));
  late final _hex = TextEditingController(text: _format(widget.value));
  var _valid = true;
  var _focus = false;
  var _hueFocus = false;

  static final _hexPattern = RegExp(r'^#?[a-fA-F0-9]{6}$');

  static String _format(Color value) =>
      '#${(value.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  void _setValidity(bool valid) {
    if (_valid == valid) return;
    setState(() => _valid = valid);
    widget.onValidityChanged?.call(valid);
  }

  void _select(HSVColor next, {bool updateHex = true}) {
    final previous = _position.value;
    _position.value = next;
    final color = next.toColor();
    if (updateHex) _hex.text = _format(color);
    _setValidity(true);
    if (previous.toColor().toARGB32() != color.toARGB32()) {
      widget.onChanged(color);
    }
  }

  void _type(String source) {
    final hex = source.trim();
    if (!_hexPattern.hasMatch(hex)) {
      _setValidity(false);
      return;
    }
    final rgb = int.parse(
      hex.startsWith('#') ? hex.substring(1) : hex,
      radix: 16,
    );
    _select(HSVColor.fromColor(Color(0xff000000 | rgb)), updateHex: false);
  }

  void _adjust(double saturation, double value) {
    final color = _position.value;
    _select(
      color
          .withSaturation((color.saturation + saturation).clamp(0.0, 1.0))
          .withValue((color.value + value).clamp(0.0, 1.0)),
    );
  }

  void _adjustHue(double degrees) => _select(
    _position.value.withHue(
      (_position.value.hue + degrees).clamp(0.0, 359.999),
    ),
  );

  @override
  void didUpdateWidget(covariant NevColorEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value.toARGB32() != _position.value.toColor().toARGB32()) {
      _position.value = HSVColor.fromColor(widget.value);
      _hex.text = _format(widget.value);
      _valid = true;
    }
  }

  @override
  void dispose() {
    _hex.dispose();
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final suggestions = [
      AccentColor.blue,
      AccentColor.teal,
      AccentColor.violet,
      AccentColor.coral,
      AccentColor.amber,
      AccentColor.slate,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NevSpace.sm,
      children: [
        _control(context, hue: false, label: strings.refinementColorSurface),
        _control(context, hue: true, label: strings.stageHue),
        if (MediaQuery.accessibleNavigationOf(context))
          ValueListenableBuilder(
            valueListenable: _position,
            builder: (_, color, _) => Column(
              children: [
                NevSlider(
                  label: strings.stageSaturation,
                  value: color.saturation,
                  onChanged: (value) =>
                      _select(_position.value.withSaturation(value)),
                ),
                NevSlider(
                  label: strings.refinementColorValue,
                  value: color.value,
                  onChanged: (value) =>
                      _select(_position.value.withValue(value)),
                ),
              ],
            ),
          ),
        Row(
          spacing: NevSpace.sm,
          children: [
            ValueListenableBuilder(
              valueListenable: _position,
              builder: (context, color, _) => ExcludeSemantics(
                child: Container(
                  width: NevSize.touch,
                  height: NevSize.touch,
                  decoration: BoxDecoration(
                    color: color.toColor(),
                    shape: BoxShape.circle,
                    border: Border.all(color: context.tokens.line),
                  ),
                ),
              ),
            ),
            Expanded(
              child: NevField(
                fieldKey: widget.fieldKey,
                controller: _hex,
                label: strings.stageColorHex,
                onChanged: _type,
              ),
            ),
          ],
        ),
        if (!_valid)
          Semantics(
            liveRegion: true,
            child: Text(
              strings.stageColorHexInvalid,
              style: context.type.bodySmall,
            ),
          ),
        ValueListenableBuilder(
          valueListenable: _position,
          builder: (context, color, _) => NevColorGrid(
            swatches: [
              for (final suggestion in suggestions)
                NevColorSwatch(
                  label: accentName(strings, suggestion),
                  colors: [suggestion.color],
                  selected:
                      color.toColor().toARGB32() == suggestion.color.toARGB32(),
                  onTap: () => _select(HSVColor.fromColor(suggestion.color)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _control(
    BuildContext context, {
    required bool hue,
    required String label,
  }) {
    final radius = BorderRadius.circular(
      hue ? NevSize.pill : context.tokens.controlRadius,
    );
    final focused = hue ? _hueFocus : _focus;
    return Focus(
      onFocusChange: (value) => setState(() {
        if (hue) {
          _hueFocus = value;
        } else {
          _focus = value;
        }
      }),
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
          return KeyEventResult.ignored;
        }
        final adjustment = switch (event.logicalKey) {
          LogicalKeyboardKey.arrowLeft => (-.05, 0.0),
          LogicalKeyboardKey.arrowRight => (.05, 0.0),
          LogicalKeyboardKey.arrowUp => (0.0, .05),
          LogicalKeyboardKey.arrowDown => (0.0, -.05),
          _ => null,
        };
        if (adjustment == null) return KeyEventResult.ignored;
        if (hue) {
          _adjustHue((adjustment.$1 + adjustment.$2) * 360);
        } else {
          _adjust(adjustment.$1, adjustment.$2);
        }
        return KeyEventResult.handled;
      },
      child: ValueListenableBuilder(
        valueListenable: _position,
        builder: (context, color, child) => Semantics(
          label: label,
          value: hue ? color.hue.round().toString() : _format(color.toColor()),
          increasedValue: hue
              ? (color.hue + 15).clamp(0, 360).round().toString()
              : _format(
                  color
                      .withValue((color.value + .05).clamp(0.0, 1.0))
                      .toColor(),
                ),
          decreasedValue: hue
              ? (color.hue - 15).clamp(0, 360).round().toString()
              : _format(
                  color
                      .withValue((color.value - .05).clamp(0.0, 1.0))
                      .toColor(),
                ),
          onIncrease: hue ? () => _adjustHue(15) : () => _adjust(0, .05),
          onDecrease: hue ? () => _adjustHue(-15) : () => _adjust(0, -.05),
          child: child,
        ),
        child: SizedBox(
          height: hue ? NevSize.touch : NevSize.colorPlane,
          child: LayoutBuilder(
            builder: (context, bounds) {
              const rim = NevSpace.sm + NevSpace.xs;
              void select(Offset point) {
                double progress(double point, double extent) =>
                    ((point - rim) /
                            (extent - rim * 2).clamp(1.0, double.infinity))
                        .clamp(0.0, 1.0);
                final across = progress(point.dx, bounds.maxWidth);
                _select(
                  hue
                      ? _position.value.withHue(across * 359.999)
                      : _position.value
                            .withSaturation(across)
                            .withValue(
                              1 - progress(point.dy, bounds.maxHeight),
                            ),
                );
              }

              return GestureDetector(
                key: ValueKey(hue ? 'nev-color-spectrum' : 'nev-color-plane'),
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onPanDown: (event) => select(event.localPosition),
                onPanUpdate: (event) => select(event.localPosition),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: hue ? NevSpace.sm : 0,
                  ),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: focused
                            ? context.solidAccent
                            : context.tokens.line,
                        width: focused ? NevSize.focusOutline : NevSize.outline,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: radius,
                      child: CustomPaint(
                        painter: _ColorPainter(_position, hue: hue),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ColorPainter extends CustomPainter {
  _ColorPainter(this.position, {required this.hue}) : super(repaint: position);

  final ValueNotifier<HSVColor> position;
  final bool hue;
  ({Size size, double tone})? _key;
  Shader? _spectrum;
  Shader? _shade;

  @override
  void paint(Canvas canvas, Size size) {
    final color = position.value;
    final key = (size: size, tone: hue ? 0.0 : color.hue);
    final bounds = Offset.zero & size;
    if (key != _key) {
      _key = key;
      _spectrum = LinearGradient(
        colors: hue
            ? [
                for (var stop = 0; stop <= 360; stop += 60)
                  HSVColor.fromAHSV(1, (stop % 360).toDouble(), 1, 1).toColor(),
              ]
            : [Colors.white, HSVColor.fromAHSV(1, color.hue, 1, 1).toColor()],
      ).createShader(bounds);
      _shade = hue
          ? null
          : const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black],
            ).createShader(bounds);
    }
    canvas.drawRect(bounds, Paint()..shader = _spectrum);
    if (_shade case final shade?) {
      canvas.drawRect(bounds, Paint()..shader = shade);
    }
    const rim = NevSpace.sm + NevSpace.xs;
    final y = hue
        ? size.height / 2
        : rim + (1 - color.value) * (size.height - rim * 2);
    final along = hue ? color.hue / 359.999 : color.saturation;
    final marker = Offset(rim + along * (size.width - rim * 2), y);
    canvas.drawCircle(
      marker,
      NevSpace.sm + NevSize.outline,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(marker, NevSpace.sm, Paint()..color = Colors.white);
    canvas.drawCircle(
      marker,
      NevSpace.sm - NevSize.focusOutline,
      Paint()
        ..color = hue
            ? color.withSaturation(1).withValue(1).toColor()
            : color.toColor(),
    );
  }

  @override
  bool shouldRepaint(_ColorPainter oldDelegate) =>
      oldDelegate.position != position || oldDelegate.hue != hue;
}

class NevColorSwatch extends StatelessWidget {
  const NevColorSwatch({
    super.key,
    required this.label,
    required this.colors,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final List<Color> colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: NevPressable(
      selected: selected,
      semanticLabel: label,
      borderRadius: BorderRadius.circular(NevSize.pill),
      onTap: onTap,
      child: SizedBox.square(
        dimension: NevSize.touch,
        child: Padding(
          padding: const EdgeInsets.all(NevSpace.xs),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.first,
              gradient: colors.length == 1
                  ? null
                  : LinearGradient(colors: colors),
              border: Border.all(
                color: selected ? context.solidAccent : context.tokens.line,
                width: selected ? NevSize.focusOutline : NevSize.outline,
              ),
            ),
            child: selected
                ? NevIcon(
                    NevIcons.check,
                    size: NevSize.iconSmall,
                    color: nevAccentInk(colors.first),
                  )
                : null,
          ),
        ),
      ),
    ),
  );
}
