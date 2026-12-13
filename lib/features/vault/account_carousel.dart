import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_detail.dart';
import 'service_catalog.dart';
import 'vault_account.dart';
import 'vault_controller.dart';
import 'vault_widgets.dart';

class AccountCarousel extends StatefulWidget {
  const AccountCarousel({
    super.key,
    required this.accounts,
    required this.initialIndex,
    required this.controller,
    required this.clipboardSeconds,
    required this.onFeedback,
  });

  final List<VaultAccount> accounts;
  final int initialIndex;
  final VaultController controller;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;

  @override
  State<AccountCarousel> createState() => _AccountCarouselState();
}

class _AccountCarouselState extends State<AccountCarousel>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.initialIndex.toDouble(),
  );
  final _activeCard = GlobalKey();
  late int _selected = widget.initialIndex;
  late int _anchor = widget.initialIndex;
  double? _previewHeight;
  bool _moving = false;

  int get _last => widget.accounts.length - 1;

  void _begin() {
    _position.stop();
    _anchor = _position.value.round().clamp(0, _last);
    if (_moving) return;
    _previewHeight = _activeCard.currentContext?.size?.height;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _moving = true);
  }

  void _drag(double delta, double stride, double direction) {
    final next = _position.value - delta * direction / stride;
    _position.value = next.clamp(
      math.max(0, _anchor - 1).toDouble(),
      math.min(_last, _anchor + 1).toDouble(),
    );
  }

  Future<void> _settle(int target, double velocity) async {
    if (context.motion == Duration.zero) {
      _position.value = target.toDouble();
    } else {
      try {
        await _position
            .animateWith(
              SpringSimulation(
                const SpringDescription(mass: 1, stiffness: 385, damping: 39),
                _position.value,
                target.toDouble(),
                velocity.clamp(-7.0, 7.0),
                tolerance: const Tolerance(distance: .002, velocity: .015),
              ),
            )
            .orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (!mounted) return;
    _position.value = target.toDouble();
    setState(() {
      _selected = target;
      _moving = false;
    });
  }

  void _release(double velocity) {
    final projected = _position.value + velocity.clamp(-7.0, 7.0) * .13;
    final target = projected.round().clamp(
      math.max(0, _anchor - 1),
      math.min(_last, _anchor + 1),
    );
    _settle(target.toInt(), velocity);
  }

  void _navigate(int delta) {
    _begin();
    _settle((_anchor + delta).clamp(0, _last), 0);
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final reduced = context.motion == Duration.zero;
    return Semantics(
      customSemanticsActions: {
        if (_selected > 0)
          CustomSemanticsAction(label: strings.carouselPrevious): () =>
              _navigate(-1),
        if (_selected < _last)
          CustomSemanticsAction(label: strings.carouselNext): () =>
              _navigate(1),
      },
      child: LayoutBuilder(
        builder: (context, space) {
          final dir = Directionality.of(context) == TextDirection.ltr
              ? 1.0
              : -1.0;
          final width = math.min(
            NevSize.dialogMax,
            space.maxWidth * NevSize.carouselPeek,
          );
          final stride = width - NevSize.carouselInset * 1.5;
          final previousHeight = _previewHeight ?? 286;
          return GestureDetector(
            key: const ValueKey('account-carousel'),
            dragStartBehavior: DragStartBehavior.down,
            onHorizontalDragDown: (_) {
              if (_moving) _position.stop();
            },
            onHorizontalDragStart: (_) => _begin(),
            onHorizontalDragUpdate: (event) =>
                _drag(event.delta.dx, stride, dir),
            onHorizontalDragEnd: (event) =>
                _release(-(event.primaryVelocity ?? 0) * dir / stride),
            onHorizontalDragCancel: () {
              if (_moving) _release(0);
            },
            child: AnimatedBuilder(
              animation: _position,
              builder: (context, _) {
                final page = _position.value.clamp(0.0, _last.toDouble());
                final first = math.max(0, page.floor() - 1);
                final last = math.min(_last, page.ceil() + 1);
                final visible = [for (var i = first; i <= last; i++) i]
                  ..sort(
                    (first, second) =>
                        (second - page).abs().compareTo((first - page).abs()),
                  );
                return SizedBox(
                  width: space.maxWidth,
                  height: space.maxHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final index in visible)
                        _card(
                          index,
                          page,
                          width,
                          stride,
                          dir,
                          reduced,
                          previousHeight.clamp(0.0, space.maxHeight),
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _card(
    int index,
    double page,
    double width,
    double stride,
    double direction,
    bool reduced,
    double previewHeight,
  ) {
    final account = widget.accounts[index];
    final delta = index - page;
    final distance = delta.abs().clamp(0.0, 1.0);
    final blur = reduced ? 0.0 : (distance * 4).round() * .7;
    final active = !_moving && index == _selected;
    Widget card = active
        ? AccountDetail(
            key: ValueKey(account.id),
            controller: widget.controller,
            accountId: account.id,
            clipboardSeconds: widget.clipboardSeconds,
            onFeedback: widget.onFeedback,
          )
        : ExcludeSemantics(
            child: SizedBox(
              height: previewHeight,
              child: RepaintBoundary(child: _AccountPreview(account: account)),
            ),
          );
    if (blur > 0 && !active) {
      card = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: card,
      );
    }
    return Transform.translate(
      key: ValueKey('carousel-card-$index'),
      offset: Offset(delta * stride * direction, 0),
      child: Transform.scale(
        scale: reduced ? 1 : 1 - distance * .12,
        child: SizedBox(
          key: active ? _activeCard : null,
          width: width,
          child: card,
        ),
      ),
    );
  }
}

class _AccountPreview extends StatelessWidget {
  const _AccountPreview({required this.account});

  final VaultAccount account;

  @override
  Widget build(BuildContext context) {
    final fields = account.fields;
    final service = ServiceCatalog.identify(
      id: fields.serviceId,
      name: fields.service,
    );
    return IgnorePointer(
      child: Panel(
        elevated: true,
        child: SingleChildScrollView(
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ServiceBadge(
                    category: fields.category,
                    serviceId: service?.id,
                  ),
                  const SizedBox(width: NevSpace.md),
                  Expanded(
                    child: Text(
                      service?.name ??
                          AppLocalizations.of(context).carouselAccount,
                      style: context.type.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NevSpace.section),
              for (final width in [.68, .93, .52])
                Padding(
                  padding: const EdgeInsets.only(bottom: NevSpace.lg),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: width,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.tokens.line,
                        borderRadius: BorderRadius.circular(NevSize.pill),
                      ),
                      child: const SizedBox(height: NevSpace.sm),
                    ),
                  ),
                ),
              const SizedBox(height: NevSpace.wide),
            ],
          ),
        ),
      ),
    );
  }
}
