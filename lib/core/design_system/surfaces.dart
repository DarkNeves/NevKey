import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'nevkey_theme.dart';

class BlueprintBackdrop extends StatelessWidget {
  const BlueprintBackdrop({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.surface,
        gradient: RadialGradient(
          center: const Alignment(.70, -.98),
          radius: .94,
          colors: [context.tokens.glow, Colors.transparent],
          stops: const [0, .91],
        ),
      ),
      child: const SizedBox.expand(),
    ),
  );
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({super.key, required this.child, this.radius = 29});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: [
          BoxShadow(
            color: tokens.hero.withValues(alpha: .27),
            blurRadius: 26,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: tokens.blur, sigmaY: tokens.blur),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.glass,
              borderRadius: corners,
              border: Border.all(
                color: context.palette.primary.withValues(alpha: .31),
              ),
            ),
            child: child,
          ),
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
        return FadeTransition(
          opacity: motion,
          child: SlideTransition(
            position: motion.drive(
              Tween(begin: const Offset(.022, .012), end: Offset.zero),
            ),
            child: child,
          ),
        );
      },
    ),
  );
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
    appBar: AppBar(title: Text(title)),
    body: Stack(
      fit: StackFit.expand,
      children: [
        const BlueprintBackdrop(),
        SafeArea(top: false, child: child),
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
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 5, 20, 9),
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
