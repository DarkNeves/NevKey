import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'components.dart';
import 'nev_controls.dart';
import 'nev_icons.dart';
import 'nevkey_theme.dart';

Future<T?> showNevOverlay<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final duration = context.motion;
  final curve = context.tokens.curve;
  final blurBackdrop =
      context.getInheritedWidgetOfExactType<_NevOverlayScope>() == null;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: duration,
    // The scrim samples the previous route directly. Only the card fades.
    transitionBuilder: (_, _, _, child) => child,
    pageBuilder: (context, animation, _) {
      final progress = duration == Duration.zero
          ? const AlwaysStoppedAnimation(1.0)
          : animation.drive(CurveTween(curve: curve));
      return _NevOverlayScope(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: _NevScrim(progress: progress, blur: blurBackdrop),
              ),
            ),
            SafeArea(
              child: AnimatedPadding(
                duration: duration,
                curve: curve,
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  12 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: NevSize.dialogMax,
                    ),
                    child: FadeTransition(
                      opacity: progress,
                      child: SlideTransition(
                        position: progress.drive(
                          Tween(
                            begin: NevMotion.overlayOrigin,
                            end: Offset.zero,
                          ),
                        ),
                        child: ScaleTransition(
                          scale: progress.drive(Tween(begin: .976, end: 1.0)),
                          child: Builder(builder: builder),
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
    },
  );
}

class _NevOverlayScope extends InheritedWidget {
  const _NevOverlayScope({required super.child});

  @override
  bool updateShouldNotify(_NevOverlayScope oldWidget) => false;
}

class _NevScrim extends StatelessWidget {
  const _NevScrim({required this.progress, required this.blur});

  final Animation<double> progress;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final darkness = context.palette.brightness == Brightness.dark ? .31 : .23;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final value = progress.value;
        final shade = ColoredBox(
          key: const ValueKey('nev-overlay-scrim'),
          color: Colors.black.withValues(alpha: darkness * value),
          child: const SizedBox.expand(),
        );
        if (!blur || value == 0) return shade;
        final radius = (.5 + 5.5 * value * 2).round() / 2 + .5;
        return ClipRect(
          child: BackdropFilter(
            key: const ValueKey('nev-overlay-blur'),
            filter: ui.ImageFilter.blur(sigmaX: radius, sigmaY: radius),
            child: shade,
          ),
        );
      },
    );
  }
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
              Flexible(child: SingleChildScrollView(child: content)),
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
}) => showNevOverlay<T>(
  context,
  builder: (context) => NevDialog(
    title: Text(title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in options)
          Padding(
            padding: const EdgeInsets.only(bottom: NevSpace.xs),
            child: Semantics(
              selected: option.value == selected,
              button: true,
              child: Panel(
                radius: context.tokens.controlRadius,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                tint: option.value == selected ? context.palette.primary : null,
                onTap: () => Navigator.pop(context, option.value),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: NevSize.touch),
                  child: Row(
                    children: [
                      if (leading?.call(option.value) case final icon?) ...[
                        icon,
                        const SizedBox(width: 9),
                      ],
                      Expanded(
                        child: Text(
                          option.label,
                          style: context.type.bodyMedium,
                        ),
                      ),
                      if (option.value == selected)
                        NevIcon(
                          NevIcons.check,
                          size: 19,
                          color: context.palette.primary,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
    actions: [
      NevAction(
        onTap: () => Navigator.pop(context),
        label: AppLocalizations.of(context).cancel,
      ),
    ],
  ),
);

class NevSelector extends StatelessWidget {
  const NevSelector({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(context.tokens.radius * .72),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const NevIcon(NevIcons.chevronsUpDown, size: 18),
        ),
        child: Text(value),
      ),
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
                                        child: IconButton(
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
