import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'nevkey_theme.dart';

class NevScrollEdges extends StatefulWidget {
  const NevScrollEdges({
    super.key,
    required this.child,
    this.footer = false,
    this.surface,
    this.footerSurface,
  });

  final Widget child;
  final bool footer;
  final Color? surface;
  final Color? footerSurface;

  @override
  State<NevScrollEdges> createState() => _NevScrollEdgesState();
}

class _NevScrollEdgesState extends State<NevScrollEdges> {
  final _extents = ValueNotifier((before: 0.0, after: 0.0));

  bool _measure(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      _extents.value = (
        before: metrics.extentBefore,
        after: metrics.extentAfter,
      );
    }
    return false;
  }

  @override
  void dispose() {
    _extents.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final surface = widget.surface ?? context.palette.surface;
    final needsClearEdges =
        context.visual.reduceGlass || MediaQuery.highContrastOf(context);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) => _measure(event.metrics, event.depth),
      child: NotificationListener<ScrollNotification>(
        onNotification: (event) => _measure(event.metrics, event.depth),
        child: Stack(
          children: [
            widget.child,
            if (!needsClearEdges)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _EdgePainter(
                        _extents,
                        surface: surface,
                        footerSurface: widget.footer
                            ? widget.footerSurface ?? surface
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(
    this.extents, {
    required this.surface,
    required this.footerSurface,
  }) : super(repaint: extents);

  final ValueNotifier<({double before, double after})> extents;
  final Color surface;
  final Color? footerSurface;

  @override
  void paint(Canvas canvas, Size size) {
    final extent = math.min(NevSize.edgeFade, size.height / 3);
    if (extent <= 0 || size.width <= 0) return;
    final metrics = extents.value;
    _edge(canvas, size, surface, extent, metrics.before);
    if (footerSurface case final color?) {
      _edge(canvas, size, color, extent, metrics.after, bottom: true);
    }
  }

  void _edge(
    Canvas canvas,
    Size size,
    Color color,
    double extent,
    double remaining, {
    bool bottom = false,
  }) {
    if (remaining <= 0) return;
    final strength = (remaining / NevSpace.sm).clamp(0.0, 1.0);
    final rect = Rect.fromLTWH(
      0,
      bottom ? size.height - extent : 0,
      size.width,
      extent,
    );
    final gradient = LinearGradient(
      begin: bottom ? Alignment.bottomCenter : Alignment.topCenter,
      end: bottom ? Alignment.topCenter : Alignment.bottomCenter,
      colors: [
        color.withValues(alpha: strength),
        color.withValues(alpha: .76 * strength),
        color.withValues(alpha: .28 * strength),
        color.withValues(alpha: 0),
      ],
      stops: const [0, .28, .67, 1],
    );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
  }

  @override
  bool shouldRepaint(_EdgePainter oldDelegate) =>
      oldDelegate.surface != surface ||
      oldDelegate.footerSurface != footerSurface ||
      oldDelegate.extents != extents;
}
