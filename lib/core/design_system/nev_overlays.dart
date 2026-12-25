import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'components.dart';
import 'nev_controls.dart';
import 'nev_icons.dart';
import 'nev_interaction.dart';
import 'nev_scroll_edges.dart';
import 'nevkey_theme.dart';

Future<T?> showNevOverlay<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
  bool sheet = false,
  double? sheetFraction,
  bool fullWidth = false,
  bool waitForExit = false,
  bool liftCredentials = false,
}) {
  final duration = context.motion;
  final lift = !sheet && liftCredentials && duration != Duration.zero;
  final entrance = lift ? NevMotion.credentialEntrance : duration;
  final curve = context.tokens.curve;
  final navigator = Navigator.of(context, rootNavigator: true);
  final parent = context.getInheritedWidgetOfExactType<_NevOverlayScope>();
  final covered = ValueNotifier(false);
  final route = _NevOverlayRoute<T>(
    barrierDismissible: dismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: entrance,
    exitDuration: lift ? NevMotion.credentialEntrance : duration,
    transitionBuilder: (_, _, _, child) => child,
    pageBuilder: (context, animation, _) => _NevOverlayScope(
      covered: covered,
      child: _OverlayFrame(
        progress: duration == Duration.zero
            ? const AlwaysStoppedAnimation(1.0)
            : animation.drive(CurveTween(curve: curve)),
        covered: covered,
        credentialRoute: lift ? animation : null,
        duration: duration,
        curve: curve,
        sheet: sheet,
        sheetFraction: sheetFraction,
        fullWidth: fullWidth,
        builder: builder,
      ),
    ),
  );
  parent?.covered.value = true;
  final result = navigator.push(route);
  unawaited(route.completed.then((_) => parent?.covered.value = false));
  return waitForExit
      ? result.then((value) async {
          await route.completed;
          return value;
        })
      : result;
}

class _NevOverlayRoute<T> extends RawDialogRoute<T> {
  _NevOverlayRoute({
    required super.pageBuilder,
    required super.barrierDismissible,
    required super.barrierLabel,
    required super.barrierColor,
    required super.transitionDuration,
    required super.transitionBuilder,
    required this.exitDuration,
  });

  final Duration exitDuration;

  @override
  Duration get reverseTransitionDuration => exitDuration;

  void finishDrag() {
    controller?.reverseDuration = Duration.zero;
    navigator?.pop();
  }
}

class _NevOverlayScope extends InheritedWidget {
  const _NevOverlayScope({required this.covered, required super.child});
  final ValueNotifier<bool> covered;

  @override
  bool updateShouldNotify(_NevOverlayScope oldWidget) =>
      covered != oldWidget.covered;
}

class NevCredentialEntrance extends InheritedWidget {
  const NevCredentialEntrance({
    super.key,
    required this.progress,
    required this.closing,
    required super.child,
  });

  final ValueListenable<double> progress;
  final bool closing;

  static NevCredentialEntrance? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NevCredentialEntrance>();

  @override
  bool updateShouldNotify(NevCredentialEntrance oldWidget) =>
      oldWidget.progress != progress || oldWidget.closing != closing;
}

class _OverlayFrame extends StatefulWidget {
  const _OverlayFrame({
    required this.progress,
    required this.covered,
    required this.credentialRoute,
    required this.duration,
    required this.curve,
    required this.sheet,
    required this.sheetFraction,
    required this.fullWidth,
    required this.builder,
  });
  final Animation<double> progress;
  final ValueNotifier<bool> covered;
  final Animation<double>? credentialRoute;
  final Duration duration;
  final Curve curve;
  final bool sheet;
  final double? sheetFraction;
  final bool fullWidth;
  final WidgetBuilder builder;

  @override
  State<_OverlayFrame> createState() => _OverlayFrameState();
}

class _OverlayFrameState extends State<_OverlayFrame>
    with SingleTickerProviderStateMixin {
  late final _drag = AnimationController.unbounded(vsync: this);
  final _sheetKey = GlobalKey();
  bool _committed = false;
  double? _dragExtent;

  bool _closingCredentials = false;

  @override
  void initState() {
    super.initState();
    widget.credentialRoute?.addStatusListener(_credentialStatus);
  }

  void _credentialStatus(AnimationStatus status) {
    final closing =
        status == AnimationStatus.reverse ||
        status == AnimationStatus.dismissed;
    if (_closingCredentials != closing) {
      if (closing) FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _closingCredentials = closing);
    }
  }

  Future<void> _end(double velocity, double threshold) async {
    if (_committed) return;
    final springVelocity = velocity.clamp(-1800, 1800).toDouble();
    if (_drag.value >= threshold || (_drag.value > 16 && velocity > 700)) {
      final route = ModalRoute.of(context);
      final height = _dragExtent ?? threshold;
      _committed = true;
      if (widget.duration != Duration.zero && _drag.value < height) {
        try {
          await _drag
              .animateWith(
                SpringSimulation(
                  const SpringDescription(mass: 1, stiffness: 430, damping: 42),
                  _drag.value,
                  height + NevSpace.sm,
                  springVelocity,
                  tolerance: const Tolerance(distance: 1, velocity: 8),
                ),
              )
              .orCancel;
        } on TickerCanceled {
          return;
        }
      }
      if (mounted && route is _NevOverlayRoute && route.isCurrent) {
        route.finishDrag();
      }
    } else if (widget.duration == Duration.zero) {
      _drag.value = 0;
    } else {
      _drag.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 420, damping: 42),
          _drag.value,
          0,
          springVelocity,
        ),
      );
    }
  }

  @override
  void dispose() {
    if (widget.sheet) _drag.dispose();
    widget.credentialRoute?.removeStatusListener(_credentialStatus);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.viewInsetsOf(context);
    final lift = widget.credentialRoute;
    final child = Builder(builder: widget.builder);
    if (!widget.sheet) {
      final content = lift != null
          ? NevCredentialEntrance(
              progress: lift,
              closing: _closingCredentials,
              child: RepaintBoundary(child: child),
            )
          : FadeTransition(
              opacity: widget.progress.drive(
                CurveTween(curve: const Interval(0, .72)),
              ),
              child: ScaleTransition(
                scale: widget.progress.drive(Tween(begin: .965, end: 1.0)),
                child: RepaintBoundary(child: child),
              ),
            );
      final stack = Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([widget.progress, widget.covered]),
              builder: (context, _) => _NevScrim(
                progress: widget.progress.value,
                blur: !widget.covered.value,
              ),
            ),
          ),
          SafeArea(
            child: AnimatedPadding(
              duration: widget.duration,
              curve: widget.curve,
              padding: EdgeInsets.fromLTRB(
                widget.fullWidth ? 0 : NevSpace.lg,
                NevSpace.md,
                widget.fullWidth ? 0 : NevSpace.lg,
                NevSpace.md + insets.bottom,
              ),
              child: Align(
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: widget.fullWidth
                        ? NevSize.contentMax
                        : NevSize.dialogMax,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ],
      );
      return lift != null ? ClipRect(child: stack) : stack;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = (constraints.maxHeight - insets.bottom).clamp(
          0.0,
          double.infinity,
        );
        final threshold = (available * .15).clamp(60.0, 135.0);
        final sheet = RepaintBoundary(
          child: _SheetSurface(
            key: _sheetKey,
            height: widget.sheetFraction == null
                ? null
                : available * (insets.bottom > 0 ? 1 : widget.sheetFraction!),
            onDragDown: (_) {
              if (!_committed) {
                _dragExtent = _sheetKey.currentContext?.size?.height;
                _drag.stop();
              }
            },
            onDragUpdate: (event) {
              if (!_committed) {
                _drag.value = (_drag.value + event.delta.dy).clamp(
                  0.0,
                  available,
                );
              }
            },
            onDragEnd: (event) => _end(event.primaryVelocity ?? 0, threshold),
            onDragCancel: () => _end(0, double.infinity),
            child: child,
          ),
        );
        final motion = Listenable.merge([widget.progress, _drag]);
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge([motion, widget.covered]),
                builder: (context, _) {
                  final extent = (_dragExtent ?? available).clamp(
                    1.0,
                    double.infinity,
                  );
                  final drag = _drag.value.clamp(0.0, available);
                  final backdrop =
                      widget.progress.value *
                      (1 - drag / extent).clamp(0.0, 1.0);
                  return _NevScrim(
                    progress: backdrop,
                    blur: !widget.covered.value,
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: insets.bottom),
              child: SafeArea(
                bottom: false,
                left: false,
                right: false,
                minimum: const EdgeInsets.only(top: NevSpace.lg),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedBuilder(
                    animation: motion,
                    child: sheet,
                    builder: (context, sheet) {
                      final progress = widget.progress.value;
                      final drag = _drag.value.clamp(0.0, available);
                      return FractionalTranslation(
                        translation: Offset(0, 1 - progress),
                        child: Transform.translate(
                          offset: Offset(0, drag * progress),
                          child: sheet,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NevScrim extends StatelessWidget {
  const _NevScrim({required this.progress, required this.blur});
  final double progress;
  final bool blur;

  static final _filters = [
    for (final sigma in [1.3, 2.6, 3.9, 5.2])
      ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
  ];

  @override
  Widget build(BuildContext context) {
    final darkness = context.palette.brightness == Brightness.dark ? .10 : .06;
    final shade = ColoredBox(
      key: const ValueKey('nev-overlay-scrim'),
      color: Colors.black.withValues(alpha: darkness * progress),
      child: const SizedBox.expand(),
    );
    if (!blur ||
        context.visual.reduceGlass ||
        MediaQuery.highContrastOf(context)) {
      return IgnorePointer(child: shade);
    }
    final step =
        (progress * _filters.length).ceil().clamp(1, _filters.length) - 1;
    return IgnorePointer(
      child: ClipRect(
        child: BackdropFilter(
          key: const ValueKey('nev-overlay-blur'),
          enabled: progress > 0,
          filter: _filters[step],
          child: shade,
        ),
      ),
    );
  }
}

class _SheetSurface extends StatelessWidget {
  const _SheetSurface({
    super.key,
    this.height,
    required this.child,
    required this.onDragDown,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onDragCancel,
  });
  final Widget child;
  final double? height;
  final GestureDragDownCallback onDragDown;
  final GestureDragUpdateCallback onDragUpdate;
  final GestureDragEndCallback onDragEnd;
  final VoidCallback onDragCancel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: Radius.circular(context.tokens.modalRadius),
    );
    return ConstrainedBox(
      key: const ValueKey('nev-sheet'),
      constraints: const BoxConstraints(maxWidth: NevSize.sheetMax),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Material(
          color:
              context.visual.reduceGlass || MediaQuery.highContrastOf(context)
              ? context.tokens.panel
              : context.tokens.glass,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  key: const ValueKey('nev-sheet-handle'),
                  behavior: HitTestBehavior.opaque,
                  dragStartBehavior: DragStartBehavior.down,
                  onVerticalDragDown: onDragDown,
                  onVerticalDragUpdate: onDragUpdate,
                  onVerticalDragEnd: onDragEnd,
                  onVerticalDragCancel: onDragCancel,
                  child: SizedBox(
                    height: NevSize.touch,
                    child: Align(
                      child: Container(
                        width: NevSize.sheetHandleWidth,
                        height: NevSpace.xs,
                        decoration: BoxDecoration(
                          color: context.tokens.line,
                          borderRadius: BorderRadius.circular(NevSpace.xs),
                        ),
                      ),
                    ),
                  ),
                ),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> showNevConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
}) async =>
    await showNevOverlay<bool>(
      context,
      builder: (context) => NevConfirmation(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        destructive: destructive,
      ),
    ) ==
    true;

class NevConfirmation extends StatelessWidget {
  const NevConfirmation({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.destructive,
  });
  final String title;
  final String message;
  final String confirmLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = AppLocalizations.of(context);
    final large = MediaQuery.textScalerOf(context).scale(14) > 19;
    final actions = [
      NevAlertAction(
        label: strings.cancel,
        color: palette.onSurface,
        onTap: () => Navigator.pop(context, false),
      ),
      NevAlertAction(
        label: confirmLabel,
        color: destructive ? palette.error : palette.primary,
        onTap: () => Navigator.pop(context, true),
      ),
    ];
    return ConstrainedBox(
      key: const ValueKey('nev-confirmation'),
      constraints: const BoxConstraints(maxWidth: NevSize.alertMax),
      child: Panel(
        radius: context.tokens.modalRadius,
        padding: EdgeInsets.zero,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(NevSpace.xl),
                child: Column(
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: context.type.titleLarge,
                      ),
                    ),
                    const SizedBox(height: NevSpace.sm),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: context.type.bodyMedium?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: NevSize.outline),
              if (large)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    actions.first,
                    const Divider(height: NevSize.outline),
                    actions.last,
                  ],
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: actions.first),
                      const VerticalDivider(width: NevSize.outline),
                      Expanded(child: actions.last),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NevAlertAction extends StatelessWidget {
  const NevAlertAction({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => NevPressable(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: NevSize.touch,
        minWidth: NevSize.touch,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NevSpace.md,
          vertical: NevSpace.sm,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.type.labelLarge?.copyWith(
              color: onTap == null ? context.palette.onSurfaceVariant : color,
            ),
          ),
        ),
      ),
    ),
  );
}

class NevDialog extends StatelessWidget {
  const NevDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
    this.actionBar,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final Widget? actionBar;

  @override
  Widget build(BuildContext context) => Panel(
    key: const ValueKey('nev-overlay-card'),
    radius: context.tokens.modalRadius,
    elevated: true,
    padding: const EdgeInsets.all(NevSpace.lg),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
        final scrollTogether = largeText || constraints.maxHeight < 320;
        final card = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: DefaultTextStyle(
                style: context.type.titleLarge!,
                child: title,
              ),
            ),
            const SizedBox(height: NevSpace.md),
            if (scrollTogether)
              content
            else
              Flexible(
                child: NevScrollEdges(
                  footer: actionBar != null || actions.isNotEmpty,
                  child: SingleChildScrollView(child: content),
                ),
              ),
            if (actionBar != null || actions.isNotEmpty) ...[
              const SizedBox(height: NevSpace.md),
              actionBar ??
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: NevSpace.sm,
                    overflowSpacing: NevSpace.xs,
                    children: actions,
                  ),
            ],
          ],
        );
        return scrollTogether ? SingleChildScrollView(child: card) : card;
      },
    ),
  );
}

Future<T?> pickNevOption<T>(
  BuildContext context, {
  required String title,
  required List<({T value, String label})> options,
  T? selected,
  Widget? Function(T value)? leading,
  bool waitForExit = false,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showNevOverlay<T>(
    context,
    sheet: true,
    waitForExit: waitForExit,
    builder: (context) => LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 240;
        final header = Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NevSpace.xl,
              vertical: NevSpace.sm,
            ),
            child: Text(title, style: context.type.titleLarge),
          ),
        );
        final rows = [
          for (final option in options)
            Semantics(
              selected: option.value == selected,
              child: NevListRow(
                title: option.label,
                leading: leading?.call(option.value),
                trailing: option.value == selected
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.solidAccent,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox.square(
                          dimension: NevSize.iconLarge,
                          child: NevIcon(
                            NevIcons.check,
                            size: NevSize.iconSmall,
                            color: context.onSolidAccent,
                          ),
                        ),
                      )
                    : null,
                onTap: () => Navigator.pop(context, option.value),
              ),
            ),
        ];
        final cancel = Padding(
          padding: const EdgeInsets.fromLTRB(
            NevSpace.lg,
            NevSpace.xs,
            NevSpace.lg,
            NevSpace.sm,
          ),
          child: NevAction(
            label: AppLocalizations.of(context).cancel,
            compact: true,
            tone: NevActionTone.cancel,
            onTap: () => Navigator.pop(context),
          ),
        );
        if (compact) {
          return NevScrollEdges(
            child: ListView(
              shrinkWrap: true,
              children: [header, ...rows, cancel],
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Flexible(
              child: NevScrollEdges(
                footer: true,
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(NevSpace.sm),
                  children: rows,
                ),
              ),
            ),
            cancel,
          ],
        );
      },
    ),
  );
}

/// The handle belongs to the overlay. Only the content scrolls in this frame.
class NevSheetPage extends StatelessWidget {
  const NevSheetPage({
    super.key,
    required this.title,
    required this.body,
    this.actions,
  });

  final String title;
  final Widget body;
  final Widget? actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NevSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.type.titleLarge),
        ),
        const SizedBox(height: NevSpace.sm),
        Expanded(
          child: NevScrollEdges(footer: actions != null, child: body),
        ),
        if (actions case final bar?) ...[
          const SizedBox(height: NevSpace.sm),
          bar,
          const SizedBox(height: NevSpace.sm),
        ],
      ],
    ),
  );
}

class NevSelector extends StatelessWidget {
  const NevSelector({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
  });
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Panel(
    radius: context.tokens.controlRadius,
    padding: EdgeInsets.zero,
    child: NevListRow(
      title: label,
      subtitle: value,
      leading: leading,
      trailing: NevIcon(
        NevIcons.chevronsUpDown,
        size: NevSize.iconSmall,
        color: context.palette.onSurfaceVariant,
      ),
      onTap: onTap,
    ),
  );
}

enum NevNoticeKind { success, error, warning, info }

void showNevNotice(
  BuildContext context,
  String message, {
  NevNoticeKind kind = NevNoticeKind.success,
}) {
  context.getInheritedWidgetOfExactType<_NevNoticeScope>()?.host.show(
    message,
    kind,
  );
}

class NevNoticeHost extends StatefulWidget {
  const NevNoticeHost({super.key, required this.child});
  final Widget child;

  @override
  State<NevNoticeHost> createState() => _NevNoticeHostState();
}

class _NevNoticeHostState extends State<NevNoticeHost> {
  ({String message, NevNoticeKind kind})? _notice;
  Timer? _timeout;

  void show(String message, NevNoticeKind kind) {
    final next = (message: message, kind: kind);
    if (_notice == next) return;
    _timeout?.cancel();
    setState(() => _notice = next);
    if (kind == NevNoticeKind.success || kind == NevNoticeKind.info) {
      _timeout = Timer(NevMotion.resultNotice, _close);
    }
  }

  void _close() {
    _timeout?.cancel();
    if (mounted) setState(() => _notice = null);
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notice = _notice;
    return _NevNoticeScope(
      host: this,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          Positioned(
            top: 0,
            left: 12,
            right: 12,
            child: SafeArea(
              bottom: false,
              minimum: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 446),
                  child: AnimatedSwitcher(
                    duration: context.motion,
                    layoutBuilder: (current, previous) =>
                        current ??
                        previous.lastOrNull ??
                        const SizedBox.shrink(),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: animation.drive(
                          Tween(begin: const Offset(0, -.18), end: Offset.zero),
                        ),
                        child: child,
                      ),
                    ),
                    child: notice == null
                        ? null
                        : Panel(
                            key: ValueKey(notice),
                            radius: 22,
                            elevated: true,
                            padding: EdgeInsets.zero,
                            child: Material(
                              type: MaterialType.transparency,
                              borderRadius: BorderRadius.circular(22),
                              child: Semantics(
                                liveRegion: true,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 13,
                                    top: 4,
                                    bottom: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      NevIcon(
                                        switch (notice.kind) {
                                          NevNoticeKind.success =>
                                            NevIcons.circleCheck,
                                          NevNoticeKind.error =>
                                            NevIcons.circleAlert,
                                          NevNoticeKind.warning =>
                                            NevIcons.triangleAlert,
                                          NevNoticeKind.info => NevIcons.info,
                                        },
                                        size: 21,
                                        color:
                                            notice.kind == NevNoticeKind.error
                                            ? context.palette.error
                                            : context.palette.primary,
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: Text(
                                          notice.message,
                                          style: context.type.bodyMedium,
                                        ),
                                      ),
                                      Semantics(
                                        label: AppLocalizations.of(context)
                                            .close,
                                        child: NevIconButton(
                                          key: const ValueKey('notice-close'),
                                          onPressed: _close,
                                          icon: const NevIcon(
                                            NevIcons.x,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NevNoticeScope extends InheritedWidget {
  const _NevNoticeScope({required this.host, required super.child});
  final _NevNoticeHostState host;

  @override
  bool updateShouldNotify(_NevNoticeScope oldWidget) => false;
}
