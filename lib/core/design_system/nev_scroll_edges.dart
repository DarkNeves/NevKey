import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'nevkey_theme.dart';

class NevScrollEdges extends StatefulWidget {
  const NevScrollEdges({
    super.key,
    required this.child,
    this.footer = false,
    this.enabled = true,
  });

  final Widget child;
  final bool footer;
  final bool enabled;

  @override
  State<NevScrollEdges> createState() => _NevScrollEdgesState();
}

class _NevScrollEdgesState extends State<NevScrollEdges> {
  final _edges = ValueNotifier((top: 0.0, bottom: 0.0));

  bool _measure(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      double strength(double extent) => (extent / NevSpace.md).clamp(0.0, 1.0);
      _edges.value = (
        top: strength(metrics.extentBefore),
        bottom: strength(metrics.extentAfter),
      );
    }
    return false;
  }

  @override
  void dispose() {
    _edges.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled =
        widget.enabled &&
        !context.visual.reduceGlass &&
        !MediaQuery.highContrastOf(context);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) => _measure(event.metrics, event.depth),
      child: NotificationListener<ScrollNotification>(
        onNotification: (event) => _measure(event.metrics, event.depth),
        child: _EdgeFade(
          edges: _edges,
          enabled: enabled,
          footer: widget.footer,
          child: widget.child,
        ),
      ),
    );
  }
}

typedef _EdgeStrength = ({double top, double bottom});

class _EdgeFade extends SingleChildRenderObjectWidget {
  const _EdgeFade({
    required this.edges,
    required this.enabled,
    required this.footer,
    required super.child,
  });

  final ValueListenable<_EdgeStrength> edges;
  final bool enabled;
  final bool footer;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEdgeFade(edges, enabled, footer);

  @override
  void updateRenderObject(BuildContext context, _RenderEdgeFade renderObject) =>
      renderObject.configure(enabled: enabled, footer: footer);
}

class _RenderEdgeFade extends RenderProxyBox {
  _RenderEdgeFade(this.edges, this._enabled, this._footer);

  final ValueListenable<_EdgeStrength> edges;
  bool _enabled;
  bool _footer;
  ({Size size, double top, double bottom})? _shaderKey;
  Shader? _shader;

  void configure({required bool enabled, required bool footer}) {
    if (enabled == _enabled && footer == _footer) return;
    _enabled = enabled;
    _footer = footer;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    edges.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    edges.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    final top = edges.value.top;
    final bottom = _footer ? edges.value.bottom : 0.0;
    if (!_enabled ||
        child == null ||
        size.isEmpty ||
        (top == 0 && bottom == 0)) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    final key = (size: size, top: top, bottom: bottom);
    if (_shaderKey != key) {
      _shaderKey = key;
      _shader = _gradient(top, bottom);
    }
    // A single retained alpha layer exposes the real backdrop across the edge.
    final mask = (layer as ShaderMaskLayer?) ?? ShaderMaskLayer();
    layer = mask;
    mask
      ..shader = _shader!
      ..blendMode = BlendMode.dstIn
      ..maskRect = offset & size;
    context.pushLayer(mask, super.paint, offset);
  }

  Shader _gradient(double top, double bottom) {
    final band = (NevSize.edgeFade / size.height).clamp(0.0, .34);
    final a = band * top;
    final b = band * bottom;
    Color opacity(double alpha) => Colors.white.withValues(alpha: alpha);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        opacity(1 - top),
        opacity(1 - top * .93),
        opacity(1 - top * .57),
        opacity(1 - top * .13),
        Colors.white,
        Colors.white,
        opacity(1 - bottom * .13),
        opacity(1 - bottom * .57),
        opacity(1 - bottom * .93),
        opacity(1 - bottom),
      ],
      stops: [
        0,
        a * .12,
        a * .44,
        a * .78,
        a,
        1 - b,
        1 - b * .78,
        1 - b * .44,
        1 - b * .12,
        1,
      ],
    ).createShader(Offset.zero & size);
  }
}
