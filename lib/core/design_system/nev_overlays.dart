import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'nev_icons.dart';
import 'nevkey_theme.dart';
import 'surfaces.dart';

Future<T?> showNevOverlay<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool floatingCard = false,
  bool dismissible = true,
}) {
  final duration = context.motion;
  final curve = context.tokens.curve;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: .29),
    transitionDuration: duration,
    pageBuilder: (context, _, _) => Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        SafeArea(
          child: AnimatedPadding(
            duration: duration,
            curve: curve,
            padding: EdgeInsets.fromLTRB(
              15,
              12,
              15,
              12 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Align(
              alignment: floatingCard && MediaQuery.sizeOf(context).width < 600
                  ? Alignment.bottomCenter
                  : Alignment.center,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: builder(context),
              ),
            ),
          ),
        ),
      ],
    ),
    transitionBuilder: (_, animation, _, child) {
      if (duration == Duration.zero) return child;
      final curved = animation.drive(CurveTween(curve: curve));
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: curved.drive(
            Tween(
              begin: Offset(0, floatingCard ? .055 : .024),
              end: Offset.zero,
            ),
          ),
          child: child,
        ),
      );
    },
  );
}

class NevDialog extends StatelessWidget {
  const NevDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });
  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Material(
    color: context.tokens.glass.withValues(alpha: .97),
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(27),
      side: BorderSide(color: context.tokens.line),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Column(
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
          const SizedBox(height: 12),
          Flexible(child: SingleChildScrollView(child: content)),
          const SizedBox(height: 10),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 6,
            children: actions,
          ),
        ],
      ),
    ),
  );
}

Future<T?> pickNevOption<T>(
  BuildContext context, {
  required String title,
  required List<({T value, String label})> options,
  T? selected,
}) => showNevOverlay<T>(
  context,
  floatingCard: true,
  builder: (context) => NevDialog(
    title: Text(title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final option in options)
          Semantics(
            selected: option.value == selected,
            child: ListTile(
              dense: false,
              selected: option.value == selected,
              selectedTileColor: context.palette.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              title: Text(option.label),
              trailing: option.value == selected
                  ? const NevIcon(NevIcons.check, size: 19)
                  : null,
              onTap: () => Navigator.pop(context, option.value),
            ),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppLocalizations.of(context).cancel),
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
    if (kind != NevNoticeKind.error) {
      _timeout = Timer(const Duration(seconds: 3), _close);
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
                        : GlassSurface(
                            key: ValueKey(notice),
                            radius: 22,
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
