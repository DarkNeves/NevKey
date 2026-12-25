import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_brand.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nevkey_theme.dart';

class UnlockMascot extends StatefulWidget {
  const UnlockMascot({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  State<UnlockMascot> createState() => _UnlockMascotState();
}

class _UnlockMascotState extends State<UnlockMascot>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final AppLifecycleListener _lifecycle;
  bool _foreground = true;
  bool _visible = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    final phase = WidgetsBinding.instance.lifecycleState;
    _foreground = phase == null || phase == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (phase) {
        _foreground = phase == AppLifecycleState.resumed;
        _sync();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    _reduced = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(covariant UnlockMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (_reduced) {
      _motion.value = 1;
    } else if (_visible && _foreground && widget.onTap != null) {
      if (!_motion.isCompleted && !_motion.isAnimating) _motion.forward();
    } else {
      _motion.stop();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edge = (NevSize.touch * 2) + NevSpace.sm;
    return Center(
      child: NevPressable(
        semanticLabel: widget.label,
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(context.tokens.modalRadius),
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: edge,
            child: AnimatedBuilder(
              animation: _motion,
              child: RepaintBoundary(
                child: Image.asset(
                  'assets/identity/nevkey-mascot.webp',
                  fit: BoxFit.contain,
                ),
              ),
              builder: (context, artwork) {
                final swell = math.sin(math.pi * _motion.value);
                return Transform.translate(
                  offset: Offset(0, -3 * swell),
                  child: Transform.scale(
                    scale: 1 + .035 * swell,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(child: artwork!),
                        if (!_reduced && swell >= .01)
                          Align(
                            alignment: const Alignment(-.26, -.25),
                            child: SizedBox.square(
                              dimension: NevSize.iconSmall + 3 * swell,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: NevBrand.polarWhite.withValues(
                                    alpha: .17 * swell,
                                  ),
                                  border: Border.all(
                                    color: NevBrand.polarWhite.withValues(
                                      alpha: .37 * swell,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
