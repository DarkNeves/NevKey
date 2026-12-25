import 'package:material_ui/material_ui.dart';

import 'nev_brand.dart';
import 'nevkey_theme.dart';

class NevBrandMark extends StatefulWidget {
  const NevBrandMark({
    super.key,
    this.icon = NevAppIcon.original,
    this.dimension = NevSize.entryMark,
    this.animateOnMount = false,
  });

  final NevAppIcon icon;
  final double dimension;
  final bool animateOnMount;

  @override
  State<NevBrandMark> createState() => _NevBrandMarkState();
}

class _NevBrandMarkState extends State<NevBrandMark>
    with SingleTickerProviderStateMixin {
  AnimationController? _entrance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance?.value = 1;
    } else if (widget.animateOnMount && _entrance == null) {
      _entrance = AnimationController(
        vsync: this,
        duration: NevMotion.brandEntrance,
      )..forward();
    }
  }

  @override
  void dispose() {
    _entrance?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(widget.icon.asset, fit: BoxFit.contain);
    final entrance = _entrance;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.dimension,
        child: entrance == null
            ? image
            : RepaintBoundary(
                child: AnimatedBuilder(
                  animation: entrance,
                  child: image,
                  builder: (context, child) {
                    final progress = entrance.value;
                    if (progress == 1) return child!;
                    return _Formation(progress: progress, artwork: child!);
                  },
                ),
              ),
      ),
    );
  }
}

class _Formation extends StatelessWidget {
  const _Formation({required this.progress, required this.artwork});

  final double progress;
  final Widget artwork;
  static const _pieces = [
    (.19, .39, Offset(-.16, .045)),
    (.39, .59, Offset(0, -.16)),
    (.59, .80, Offset(.15, .065)),
  ];

  @override
  Widget build(BuildContext context) {
    final settle = const Interval(
      .12,
      .72,
      curve: Curves.easeOutCubic,
    ).transform(progress);
    final blend = const Interval(
      .57,
      .82,
      curve: Curves.easeOut,
    ).transform(progress);
    final sweep = const Interval(
      .71,
      1,
      curve: Curves.easeOutCubic,
    ).transform(progress);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return ClipRRect(
          borderRadius: BorderRadius.circular(size.width * .22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (blend < 1)
                Opacity(
                  opacity: 1 - blend,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(gradient: NevBrand.gradient),
                  ),
                ),
              if (blend < 1)
                for (final (start, end, offset) in _pieces)
                  FractionalTranslation(
                    translation: offset * (1 - settle),
                    child: ClipRect(
                      clipper: _BrandSlice(start, end),
                      child: const Image(
                        image: AssetImage('assets/identity/opening_mark.png'),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
              if (blend > 0) Opacity(opacity: blend, child: artwork),
              if (sweep > 0 && sweep < 1)
                IgnorePointer(
                  child: FractionalTranslation(
                    translation: Offset(-1.25 + 2.5 * sweep, 0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          colors: [
                            Colors.transparent,
                            NevBrand.white.withValues(alpha: .16),
                            Colors.transparent,
                          ],
                          stops: const [.34, .5, .66],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _BrandSlice extends CustomClipper<Rect> {
  const _BrandSlice(this.start, this.end);
  final double start;
  final double end;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width * start, 0, size.width * end, size.height);

  @override
  bool shouldReclip(_BrandSlice oldClipper) =>
      oldClipper.start != start || oldClipper.end != end;
}
