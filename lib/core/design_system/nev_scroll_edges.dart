import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'nevkey_theme.dart';

class NevScrollEdges extends StatefulWidget {
  const NevScrollEdges({super.key, required this.child, required this.footer});

  final Widget child;
  final bool footer;

  @override
  State<NevScrollEdges> createState() => _NevScrollEdgesState();
}

class _NevScrollEdgesState extends State<NevScrollEdges> {
  static final _program = ui.ImageFilter.isShaderFilterSupported
      ? ui.FragmentProgram.fromAsset('assets/shaders/nev_scroll_edge.frag')
      : null;
  ui.FragmentShader? _top;
  ui.FragmentShader? _bottom;
  ui.ImageFilter? _topFilter;
  ui.ImageFilter? _bottomFilter;
  bool _before = false;
  bool _after = false;

  @override
  void initState() {
    super.initState();
    _program?.then((program) {
      if (!mounted) return;
      final top = _top = program.fragmentShader()..setFloat(2, 0);
      final bottom = _bottom = program.fragmentShader()..setFloat(2, 1);
      setState(() {
        _topFilter = ui.ImageFilter.shader(top);
        _bottomFilter = ui.ImageFilter.shader(bottom);
      });
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _top?.dispose();
    _bottom?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final plain =
        context.visual.reduceGlass || MediaQuery.highContrastOf(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.depth != 0 ||
            notification.metrics.axis != Axis.vertical) {
          return false;
        }
        final before = notification.metrics.extentBefore > 2;
        final after = notification.metrics.extentAfter > 2;
        if (before != _before || after != _after) {
          setState(() {
            _before = before;
            _after = after;
          });
        }
        return false;
      },
      child: LayoutBuilder(
        builder: (context, viewport) {
          final top = padding.top;
          final bottom = padding.bottom;
          return Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: (top + NevSpace.section).clamp(
                  0.0,
                  viewport.maxHeight * .48,
                ),
                child: _edge(
                  context,
                  bottom: false,
                  plain: plain,
                  filter: _before ? _topFilter : null,
                ),
              ),
              if (widget.footer)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: (bottom + NevSpace.section).clamp(
                    0.0,
                    viewport.maxHeight * .48,
                  ),
                  child: _edge(
                    context,
                    bottom: true,
                    plain: plain,
                    filter: _after ? _bottomFilter : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _edge(
    BuildContext context, {
    required bool bottom,
    required bool plain,
    ui.ImageFilter? filter,
  }) {
    final tone = context.palette.surface;
    final solid = bottom ? Alignment.bottomCenter : Alignment.topCenter;
    final transparent = bottom ? Alignment.topCenter : Alignment.bottomCenter;
    final gradient = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: solid,
          end: transparent,
          colors: [
            tone,
            tone.withValues(alpha: plain ? .97 : .91),
            tone.withValues(alpha: 0),
          ],
          stops: const [0, .57, 1],
        ),
      ),
      child: const SizedBox.expand(),
    );
    return IgnorePointer(
      child: plain || filter == null
          ? gradient
          : ClipRect(
              child: BackdropFilter(filter: filter, child: gradient),
            ),
    );
  }
}
