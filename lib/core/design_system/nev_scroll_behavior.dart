import 'package:material_ui/material_ui.dart';

/// Shared touch inertia and progressive resistance, without Android stretch.
class NevScrollBehavior extends MaterialScrollBehavior {
  const NevScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? const ClampingScrollPhysics()
      : const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
