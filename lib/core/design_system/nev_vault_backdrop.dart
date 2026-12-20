import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'nevkey_theme.dart';

class NevVaultBackdrop extends StatefulWidget {
  const NevVaultBackdrop({super.key, this.previewSeed, this.preview = false});

  final Color? previewSeed;
  final bool preview;

  @override
  State<NevVaultBackdrop> createState() => _NevVaultBackdropState();
}

class _NevVaultBackdropState extends State<NevVaultBackdrop> {
  static final _program = ui.FragmentProgram.fromAsset(
    'assets/shaders/nev_vault_aurora.frag',
  );
  final _phase = ValueNotifier(0.0);
  final _elapsed = Stopwatch();
  late final AppLifecycleListener _lifecycle;
  ui.FragmentShader? _shader;
  Timer? _timer;
  bool _visible = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _foreground = state == null || state == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _foreground = state == AppLifecycleState.resumed;
        _sync();
      },
    );
    unawaited(
      _program.then((program) {
        if (!mounted) return;
        setState(() => _shader = program.fragmentShader());
        _sync();
      }, onError: (Object _) {}),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible =
        !widget.preview &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        context.visual.animatedBackdrop &&
        !MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  void _sync() {
    if (_visible && _foreground && _shader != null) {
      _elapsed.start();
      _timer ??= Timer.periodic(NevMotion.ambientFrame, (_) {
        _phase.value =
            (_elapsed.elapsedMilliseconds %
                NevMotion.ambientCycle.inMilliseconds) /
            NevMotion.ambientCycle.inMilliseconds;
      });
    } else {
      _timer?.cancel();
      _timer = null;
      _elapsed.stop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    _shader?.dispose();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.palette.surface;
    final seed = HSLColor.fromColor(
      widget.preview
          ? widget.previewSeed ?? context.visual.seed
          : context.visual.ambientSeed ?? context.visual.seed,
    );
    final dark = context.palette.brightness == Brightness.dark;
    final strength = MediaQuery.highContrastOf(context)
        ? .06
        : base == Colors.black
        ? .11
        : dark
        ? .18
        : .17;
    Color tint(double hue, double lightness) => seed
        .withHue((seed.hue + hue) % 360)
        .withSaturation(seed.saturation.clamp(.38, .78))
        .withLightness(lightness)
        .toColor();
    final colors = [
      base,
      tint(-38, dark ? .49 : .55),
      tint(34, dark ? .55 : .61),
      tint(0, dark ? .62 : .52),
    ];
    final animated =
        !widget.preview &&
        context.visual.animatedBackdrop &&
        !MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: ColoredBox(
        color: base,
        child: Align(
          alignment: Alignment.topCenter,
          child: FractionallySizedBox(
            widthFactor: 1,
            heightFactor: .59,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _AuroraPainter(
                  shader: _shader,
                  phase: animated ? _phase : null,
                  colors: colors,
                  strength: strength,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.shader,
    required this.phase,
    required this.colors,
    required this.strength,
  }) : super(repaint: phase);

  final ui.FragmentShader? shader;
  final ValueNotifier<double>? phase;
  final List<Color> colors;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    if (shader case final effect?) {
      effect.setFloat(0, size.width);
      effect.setFloat(1, size.height);
      effect.setFloat(2, (phase?.value ?? 0) * 2 * math.pi);
      for (final (index, tint) in colors.indexed) {
        final offset = 3 + index * 3;
        effect.setFloat(offset, tint.r);
        effect.setFloat(offset + 1, tint.g);
        effect.setFloat(offset + 2, tint.b);
      }
      effect.setFloat(15, strength);
      canvas.drawRect(bounds, Paint()..shader = effect);
      return;
    }
    final base = colors.first;
    final fill = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        for (final tint in colors.skip(1)) Color.lerp(base, tint, strength)!,
      ],
    );
    final envelope = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        base,
        base.withValues(alpha: 0),
        base.withValues(alpha: 0),
        base,
      ],
      stops: const [0, .14, .29, 1],
    );
    canvas.drawRect(bounds, Paint()..shader = fill.createShader(bounds));
    canvas.drawRect(bounds, Paint()..shader = envelope.createShader(bounds));
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) =>
      shader != oldDelegate.shader ||
      phase != oldDelegate.phase ||
      strength != oldDelegate.strength ||
      !identical(colors, oldDelegate.colors);
}
