import 'nev_interaction.dart';

import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'nevkey_theme.dart';
import 'nev_scroll_edges.dart';
import 'nev_icons.dart';

class BlueprintBackdrop extends StatelessWidget {
  const BlueprintBackdrop({super.key, this.vault = false});

  final bool vault;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.surface,
        gradient: RadialGradient(
          center: vault
              ? const Alignment(-.42, -.95)
              : const Alignment(.70, -.98),
          radius: vault ? .82 : .94,
          colors: [
            if (vault)
              Color.alphaBlend(
                context.palette.primary.withValues(
                  alpha: context.palette.brightness == Brightness.dark
                      ? .20
                      : .17,
                ),
                context.palette.surface,
              )
            else
              context.tokens.glow,
            if (vault) context.tokens.glow else Colors.transparent,
            if (vault) Colors.transparent,
          ],
          stops: vault ? const [0, .52, 1] : const [0, .91],
        ),
      ),
      child: const SizedBox.expand(),
    ),
  );
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 29,
    this.liveBlur = true,
    this.externalFilter = false,
    this.fill,
  });
  final Widget child;
  final double radius;
  final bool liveBlur;
  final bool externalFilter;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    final tokens = context.tokens;
    final palette = context.palette;
    final blur =
        liveBlur &&
        !MediaQuery.highContrastOf(context) &&
        !context.visual.reduceGlass;
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: fill ?? (blur ? tokens.glass : tokens.panel),
        borderRadius: corners,
        border: Border.all(color: tokens.line),
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: liveBlur ? tokens.elevation(palette.brightness) : null,
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: BackdropFilter(
          enabled: blur && !externalFilter,
          filter: ui.ImageFilter.blur(sigmaX: tokens.blur, sigmaY: tokens.blur),
          child: surface,
        ),
      ),
    );
  }
}

Future<T?> pushNevKeyPage<T>(BuildContext context, Widget page) {
  final duration = context.motion;
  final curve = context.tokens.curve;
  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (duration == Duration.zero) return child;
        final motion = animation.drive(CurveTween(curve: curve));
        final forward = Directionality.of(context);
        final behind = secondaryAnimation.drive(CurveTween(curve: curve));
        return SlideTransition(
          textDirection: forward,
          position: behind.drive(
            Tween(begin: Offset.zero, end: NevMotion.pageUnder),
          ),
          child: SlideTransition(
            textDirection: forward,
            position: motion.drive(
              Tween(begin: NevMotion.pageForward, end: Offset.zero),
            ),
            child: ScaleTransition(
              scale: motion.drive(Tween(begin: .986, end: 1.0)),
              child: child,
            ),
          ),
        );
      },
    ),
  );
}

class NevEntrance extends StatelessWidget {
  const NevEntrance({super.key, required this.child, this.scale = false});

  final Widget child;
  final bool scale;

  @override
  Widget build(BuildContext context) {
    if (context.motion == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: context.motion,
      curve: context.tokens.curve,
      builder: (context, value, child) => Opacity(
        opacity: .64 + .36 * value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 7),
          child: scale
              ? Transform.scale(scale: .94 + .06 * value, child: child)
              : child,
        ),
      ),
      child: child,
    );
  }
}

class FeaturePage extends StatelessWidget {
  const FeaturePage({
    super.key,
    required this.title,
    required this.child,
    this.footer,
  });
  final String title;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      automaticallyImplyLeading: false,
      leading: Navigator.canPop(context)
          ? NevIconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.maybePop(context),
              icon: const NevIcon(
                NevIcons.chevronLeft,
                size: NevSize.iconLarge,
              ),
            )
          : null,
    ),
    body: Stack(
      fit: StackFit.expand,
      children: [
        const BlueprintBackdrop(),
        SafeArea(
          top: false,
          bottom: false,
          child: NevScrollEdges(footer: footer != null, child: child),
        ),
      ],
    ),
    bottomNavigationBar: switch (footer) {
      final content? => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: NevSize.contentMax),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  NevSpace.xl,
                  NevSpace.xs,
                  NevSpace.xl,
                  NevSpace.sm,
                ),
                child: SizedBox(width: double.infinity, child: content),
              ),
            ),
          ),
        ),
      ),
      null => null,
    },
  );
}
