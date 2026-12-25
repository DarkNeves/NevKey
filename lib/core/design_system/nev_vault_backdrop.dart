import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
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
  Animation<double>? _behindRoute;

  void _routeStatus(AnimationStatus _) => _sync();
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
    final behindRoute = ModalRoute.of(context)?.secondaryAnimation;
    if (behindRoute != _behindRoute) {
      _behindRoute?.removeStatusListener(_routeStatus);
      _behindRoute = behindRoute?..addStatusListener(_routeStatus);
    }
    _visible =
        !widget.preview &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        context.visual.animatedBackdrop &&
        !MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  void _sync() {
    if (_visible &&
        _foreground &&
        _shader != null &&
        (_behindRoute?.isDismissed ?? true)) {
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
    _behindRoute?.removeStatusListener(_routeStatus);
    _lifecycle.dispose();
    _shader?.dispose();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = context.palette.surface;
    final seed = widget.preview
        ? widget.previewSeed ?? context.visual.seed
        : context.visual.ambientSeed ?? context.visual.seed;
    final dark = context.palette.brightness == Brightness.dark;
    final strength = MediaQuery.highContrastOf(context)
        ? .045
        : base == Colors.black
        ? .076
        : dark
        ? .115
        : .105;
    final animated =
        !widget.preview &&
        context.visual.animatedBackdrop &&
        !MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: RepaintBoundary(
        key: const ValueKey('nev-vault-mesh'),
        child: SizedBox.expand(
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: seed),
            duration: widget.preview || context.motion == Duration.zero
                ? Duration.zero
                : NevMotion.backdropColorChange,
            curve: context.tokens.curve,
            builder: (_, color, _) => CustomPaint(
              painter: _AuroraPainter(
                shader: _shader,
                phase: animated ? _phase : null,
                colors: [
                  base,
                  ...nevBackdropTints(color ?? seed, dark: dark),
                ],
                strength: strength,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

List<Color> nevBackdropTints(Color seed, {required bool dark}) {
  final tone = HSLColor.fromColor(seed);
  Color tint(double intensity, double lightness) => tone
      .withSaturation((tone.saturation * intensity).clamp(0.0, 1.0))
      .withLightness((lightness + (tone.lightness - .5) * .2).clamp(0.0, 1.0))
      .toColor();
  return [
    tint(.60, dark ? .47 : .55),
    tint(.49, dark ? .52 : .60),
    tint(.70, dark ? .58 : .57),
  ];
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
  final _paint = Paint();
  Size? _shaderSize;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    if (shader case final effect?) {
      if (_shaderSize != size) {
        _shaderSize = size;
        effect.setFloat(0, size.width);
        effect.setFloat(1, size.height);
        for (final (index, tint) in colors.indexed) {
          final offset = 2 + index * 3;
          effect.setFloat(offset, tint.r);
          effect.setFloat(offset + 1, tint.g);
          effect.setFloat(offset + 2, tint.b);
        }
        effect.setFloat(14, strength);
        _paint.shader = effect;
      }
      final angle = (phase?.value ?? 0) * 2 * math.pi;
      // Coherent paths with matching positions and tangents at the loop seam.
      // The fragment pass only evaluates the fields around these anchors.
      effect
        ..setFloat(15, .32 + .37 * math.sin(angle + .45))
        ..setFloat(16, .34 + .40 * math.cos(angle + 1.8))
        ..setFloat(17, .68 + .38 * math.cos(angle + .85))
        ..setFloat(18, .64 + .39 * math.sin(angle + .4))
        ..setFloat(19, .50 + .43 * math.sin(angle - 2.1))
        ..setFloat(20, .51 + .44 * math.cos(angle - 1.9))
        ..setFloat(21, .18 + .12 * math.sin(angle * 2 + .4))
        ..setFloat(22, -.15 + .13 * math.cos(angle + .55));
      canvas.drawRect(bounds, _paint);
      return;
    }
    if (_shaderSize != size) {
      _shaderSize = size;
      final base = colors.first;
      _paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          for (final tint in colors.skip(1)) Color.lerp(base, tint, strength)!,
        ],
      ).createShader(bounds);
    }
    canvas.drawRect(bounds, _paint);
  }

  @override
  bool shouldRepaint(_AuroraPainter oldDelegate) =>
      shader != oldDelegate.shader ||
      phase != oldDelegate.phase ||
      strength != oldDelegate.strength ||
      !listEquals(colors, oldDelegate.colors);
}
