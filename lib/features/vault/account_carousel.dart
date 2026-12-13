import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_credential.dart';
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
    required this.accountIds,
    required this.initialIndex,
    required this.controller,
    required this.clipboardSeconds,
    required this.onFeedback,
  });

  final List<int> accountIds;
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
  final _adjacent =
      <int, ({CatalogService? service, AccountCategory category})>{};
  bool _moving = false;

  int get _last => widget.accountIds.length - 1;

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
                SpringDescription(
                  mass: NevMotion.carouselSpring.mass,
                  stiffness: NevMotion.carouselSpring.stiffness,
                  damping: NevMotion.carouselSpring.damping,
                ),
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
          final stride = width * .85;
          final previousHeight = _previewHeight ?? 350;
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
                _adjacent.removeWhere(
                  (index, _) => index < first || index > last,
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
    double direction,
    bool reduced,
    double previewHeight,
  ) {
    final id = widget.accountIds[index];
    final delta = index - page;
    final distance = delta.abs().clamp(0.0, 1.0);
    final blur = reduced ? 0.0 : (distance * 4).round() * .60;
    final active = !_moving && index == _selected;
    final preview = _adjacent.putIfAbsent(index, () {
      final fields = widget.controller.byId(id)?.fields;
      return (
        service: ServiceCatalog.identify(
          id: fields?.serviceId,
          name: fields?.service,
        ),
        category: fields?.category ?? AccountCategory.other,
      );
    });
    final card = active
        ? AccountDetail(
            key: ValueKey(id),
            controller: widget.controller,
            accountId: id,
            clipboardSeconds: widget.clipboardSeconds,
            onFeedback: widget.onFeedback,
          )
        : ExcludeSemantics(
            child: SizedBox(
              height: previewHeight,
              child: RepaintBoundary(
                child: _AccountPreview(
                  category: preview.category,
                  service: preview.service,
                  blur: blur,
                ),
              ),
            ),
          );
    final separation =
        width *
        (.115 * delta + .12 * math.sin(distance * math.pi) * delta.sign);
    return Transform.translate(
      key: ValueKey('carousel-card-$index'),
      offset: Offset(separation * direction, (reduced ? 0 : distance * 8)),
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
  const _AccountPreview({
    required this.category,
    required this.service,
    required this.blur,
  });

  final AccountCategory category;
  final CatalogService? service;
  final double blur;

  @override
  Widget build(BuildContext context) {
    Widget mark = Padding(
      padding: const EdgeInsets.all(NevSpace.lg),
      child: Row(
        children: [
          ServiceBadge(category: category, serviceId: service?.id, size: 50),
          const SizedBox(width: NevSpace.md),
          Expanded(
            child: Text(
              service?.name ?? AppLocalizations.of(context).carouselAccount,
              style: context.type.titleLarge?.copyWith(
                color: NevCredentialSurface.ink,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    if (blur > 0) {
      mark = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: mark,
      );
    }
    return IgnorePointer(
      child: NevCredentialSurface(
        child: Align(alignment: Alignment.topCenter, child: mark),
      ),
    );
  }
}
