import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_svg/flutter_svg.dart' show SvgAssetLoader;
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_credential.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_detail.dart';
import 'credential_brand.dart';
import 'logo_image.dart';
import 'service_appearance.dart';
import 'service_catalog.dart';
import 'vault_account.dart';
import 'vault_controller.dart';
import 'vault_widgets.dart';

typedef _Sample = ({LogoImage logo, NevCredentialPalette? colors});
typedef _PublicBrand = ({
  CatalogService? service,
  NevCredentialPalette? palette,
});

class AccountCarousel extends StatefulWidget {
  const AccountCarousel({
    super.key,
    required this.accountIds,
    required this.initialIndex,
    required this.controller,
    required this.clipboardSeconds,
    required this.onFeedback,
    this.axis = Axis.horizontal,
  });

  final List<int> accountIds;
  final int initialIndex;
  final VaultController controller;
  final int clipboardSeconds;
  final Future<void> Function() onFeedback;
  final Axis axis;

  @override
  State<AccountCarousel> createState() => _AccountCarouselState();
}

class _AccountCarouselState extends State<AccountCarousel>
    with SingleTickerProviderStateMixin {
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.initialIndex.toDouble(),
  );
  final _samples = <int, _Sample>{};
  Map<int, _Sample>? _gestureSamples;
  final _sampling = <int, LogoImage>{};
  final _publicCards = <int, _PublicBrand>{};
  final _previews = <(int, double), Widget>{};
  AccountDetail? _detail;
  late int _anchor = widget.initialIndex;
  int? _target;
  ({int target, double velocity})? _paused;
  int? _preparedFront;
  double _reducedDrag = 0;
  bool _dragging = false;
  bool _moving = false;
  bool _preparationScheduled = false;

  bool get _canSwipe => widget.accountIds.length > 1;
  int _idAt(int slot) => widget.accountIds[slot % widget.accountIds.length];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_accountsChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _previews.clear();
    _schedulePreparation();
  }

  void _accountsChanged() {
    setState(() {
      _publicCards.clear();
      _previews.clear();
      _preparedFront = null;
    });
    if (!_moving) _schedulePreparation();
  }

  void _schedulePreparation() {
    if (_preparationScheduled) return;
    _preparationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preparationScheduled = false;
      if (mounted && !_moving) _prepare(_position.value.round());
    });
  }

  _PublicBrand _publicIdentity(int id) => _publicCards.putIfAbsent(id, () {
    final fields = widget.controller.byId(id)?.fields;
    final service = ServiceCatalog.identify(
      id: fields?.serviceId,
      name: fields?.service,
    );
    return (service: service, palette: catalogCredentialPalette(service?.id));
  });

  void _prepare(int slot) {
    final nearby = {
      _idAt(slot),
      if (_canSwipe) ...{_idAt(slot - 1), _idAt(slot + 1)},
    };
    _publicCards.removeWhere((id, _) => !nearby.contains(id));
    _previews.removeWhere((key, _) => !nearby.contains(key.$1));
    _samples.removeWhere((id, _) => !nearby.contains(id));
    _sampling.removeWhere((id, _) => !nearby.contains(id));
    for (final id in nearby) {
      final account = widget.controller.byId(id);
      if (account == null) continue;
      final publicId = _publicIdentity(id).service?.id;
      final mark = ServiceCatalog.mark(publicId);
      if (mark?.assetExtension == 'svg') {
        unawaited(_warmSvg(publicId!));
      } else if (mark?.assetExtension == 'png') {
        unawaited(
          precacheImage(
            ResizeImage(AssetImage('assets/brands/$publicId.png'), width: 128),
            context,
          ),
        );
      }
      final logo = account.appearance.logo.image;
      if (logo != null) {
        unawaited(precacheImage(ServiceBadge.imageProvider(logo), context));
      }
      if (context.visual.serviceColors &&
          logo != null &&
          _samples[id]?.logo != logo &&
          _sampling[id] != logo) {
        _sampling[id] = logo;
        unawaited(_sample(id, logo));
      }
    }
  }

  Future<void> _warmSvg(String id) async {
    try {
      await SvgAssetLoader('assets/brands/$id.svg').loadBytes(context);
    } on Exception {
      // The badge can still resolve its bundled asset when brought into view.
    }
  }

  Future<void> _sample(int id, LogoImage logo) async {
    final colors = await sampleCredentialPalette(logo);
    if (!mounted || _sampling[id] != logo) return;
    _sampling.remove(id);
    _samples[id] = (logo: logo, colors: colors);
    if (!_moving && _idAt(_position.value.round()) == id) {
      setState(() => _detail = null);
    }
  }

  void _begin() {
    _position.stop();
    _paused = null;
    _reducedDrag = 0;
    _dragging = true;
    _anchor = _position.value.round();
    if (_moving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _gestureSamples = Map.of(_samples);
      _moving = true;
    });
  }

  void _drag(double delta, double stride, double direction) {
    final distance = delta * direction / stride;
    if (context.motion == Duration.zero) {
      _reducedDrag -= distance;
    } else {
      _position.value -= distance;
    }
  }

  void _grab() {
    final target = _target;
    if (!_position.isAnimating || target == null) return;
    _paused = (target: target, velocity: _position.velocity);
    _position.stop();
  }

  void _cancel() {
    if (_paused case final motion?) {
      _paused = null;
      unawaited(_settle(motion.target, motion.velocity));
    } else if (_dragging) {
      _release(0);
    }
  }

  Future<void> _settle(int target, double velocity) async {
    _target = target;
    if (context.motion != Duration.zero) {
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
                velocity.clamp(-18.0, 18.0),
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
    _target = null;
    setState(() {
      _gestureSamples = null;
      _moving = false;
    });
    _schedulePreparation();
  }

  void _release(double velocity) {
    if (!_dragging) return;
    _dragging = false;
    if (context.motion == Duration.zero) {
      final delta = _reducedDrag.abs() > .16
          ? _reducedDrag.sign.toInt()
          : velocity.abs() > .65
          ? velocity.sign.toInt()
          : 0;
      unawaited(_settle(_anchor + delta, 0));
      return;
    }
    final projected = _position.value + (velocity * .18).clamp(-3.0, 3.0);
    final target = projected.round();
    unawaited(_settle(target, velocity));
  }

  void _navigate(int direction) {
    _begin();
    _dragging = false;
    unawaited(_settle(_anchor + direction, 0));
  }

  void _warmFront(int front) {
    if (_preparedFront == front) return;
    _preparedFront = front;
    final active = {
      for (var slot = front - 2; slot <= front + 2; slot++) _idAt(slot),
    };
    _previews.removeWhere((key, _) => !active.contains(key.$1));
    _publicCards.removeWhere((id, _) => !active.contains(id));
    for (final id in active) {
      final brand = _publicIdentity(id).service?.id;
      if (brand != null &&
          ServiceCatalog.mark(brand)?.assetExtension == 'svg') {
        unawaited(_warmSvg(brand));
      }
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_accountsChanged);
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final reduced = context.motion == Duration.zero;
    return Semantics(
      customSemanticsActions: {
        if (_canSwipe) ...{
          CustomSemanticsAction(label: strings.carouselPrevious): () =>
              _navigate(-1),
          CustomSemanticsAction(label: strings.carouselNext): () =>
              _navigate(1),
        },
      },
      child: LayoutBuilder(
        builder: (context, space) {
          final vertical = widget.axis == Axis.vertical;
          final direction =
              vertical || Directionality.of(context) == TextDirection.ltr
              ? 1.0
              : -1.0;
          final width = math.min(
            NevSize.dialogMax,
            space.maxWidth * NevSize.carouselPeek,
          );
          final largeText = MediaQuery.textScalerOf(context).scale(14) > 18;
          final preferred = context.visual.compactCards
              ? NevSize.credentialCompactHeight
              : NevSize.credentialHeight;
          final height = math.min(
            vertical && _canSwipe ? space.maxHeight * .78 : space.maxHeight,
            preferred + (largeText ? NevSpace.wide : 0),
          );
          final stride = (vertical ? height : width) * .85;
          void move(DragUpdateDetails event) =>
              _drag(event.primaryDelta ?? 0, stride, direction);
          void release(DragEndDetails event) =>
              _release(-(event.primaryVelocity ?? 0) * direction / stride);
          final horizontalDrag = _canSwipe && !vertical && stride > 0;
          final verticalDrag = _canSwipe && vertical && stride > 0;
          return GestureDetector(
            key: const ValueKey('account-carousel'),
            behavior: HitTestBehavior.translucent,
            dragStartBehavior: DragStartBehavior.down,
            onHorizontalDragDown: horizontalDrag ? (_) => _grab() : null,
            onHorizontalDragStart: horizontalDrag ? (_) => _begin() : null,
            onHorizontalDragUpdate: horizontalDrag ? move : null,
            onHorizontalDragEnd: horizontalDrag ? release : null,
            onHorizontalDragCancel: horizontalDrag ? _cancel : null,
            onVerticalDragDown: verticalDrag ? (_) => _grab() : null,
            onVerticalDragStart: verticalDrag ? (_) => _begin() : null,
            onVerticalDragUpdate: verticalDrag ? move : null,
            onVerticalDragEnd: verticalDrag ? release : null,
            onVerticalDragCancel: verticalDrag ? _cancel : null,
            child: AnimatedBuilder(
              animation: _position,
              builder: (context, _) {
                final page = _position.value;
                final front = page.round();
                _warmFront(front);
                final slots = _canSwipe
                    ? [
                        for (
                          var slot = page.floor() - 1;
                          slot <= page.ceil() + 1;
                          slot++
                        )
                          if (slot != front && (slot - page).abs() < 1.49) slot,
                        front,
                      ]
                    : [front];
                return SizedBox(
                  width: space.maxWidth,
                  height: space.maxHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final slot in slots)
                        _card(slot, page, width, height, direction, reduced),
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
    int slot,
    double page,
    double width,
    double height,
    double direction,
    bool reduced,
  ) {
    final id = _idAt(slot);
    final delta = slot - page;
    final distance = delta.abs().clamp(0.0, 1.0);
    final depth = math.max(0.0, (distance - .42) / .58);
    final active = slot == page.round();
    final blur = reduced ? 0.0 : (depth * 2).round() * .65;
    final card = active
        ? ExcludeSemantics(
            excluding: _moving,
            child: IgnorePointer(ignoring: _moving, child: _detailFor(id)),
          )
        : _previews.putIfAbsent((id, blur), () {
            final brand = _publicIdentity(id);
            return _AccountPreview(
              service: brand.service,
              palette: brand.palette,
              blur: blur,
            );
          });
    final vertical = widget.axis == Axis.vertical;
    final separation =
        (vertical ? height : width) *
        (.125 * delta + .16 * math.sin(distance * math.pi) * delta.sign);
    return Transform.translate(
      key: ValueKey('carousel-card-$slot'),
      offset: vertical
          ? Offset(0, separation)
          : Offset(separation * direction, reduced ? 0 : depth * NevSpace.sm),
      child: Transform.scale(
        scale: 1 - depth * .13 - math.max(0, delta.abs() - 1) * .26,
        child: SizedBox(
          width: width,
          height: height,
          child: RepaintBoundary(child: card),
        ),
      ),
    );
  }

  AccountDetail _detailFor(int id) {
    final detail = _detail;
    if (detail != null && detail.accountId == id && detail.masked == _moving) {
      return detail;
    }
    return _detail = AccountDetail(
      key: ValueKey(id),
      controller: widget.controller,
      accountId: id,
      clipboardSeconds: widget.clipboardSeconds,
      onFeedback: widget.onFeedback,
      masked: _moving,
      paletteFor: (appearance) => _accountPalette(id, appearance),
    );
  }

  NevCredentialPalette? _accountPalette(int id, ServiceAppearance appearance) {
    if (appearance.logo.source == AccountLogoSource.catalog) {
      return catalogCredentialPalette(appearance.logo.catalogId);
    }
    final sample = (_gestureSamples ?? _samples)[id];
    if (sample?.colors != null &&
        identical(sample!.logo, appearance.logo.image)) {
      return sample.colors;
    }
    return _publicIdentity(id).palette;
  }
}

class _AccountPreview extends StatelessWidget {
  const _AccountPreview({
    required this.service,
    required this.palette,
    required this.blur,
  });

  final CatalogService? service;
  final NevCredentialPalette? palette;
  final double blur;

  @override
  Widget build(BuildContext context) {
    Widget header = Row(
      children: [
        ServiceBadge(
          category: service?.category ?? AccountCategory.other,
          serviceId: service?.id,
          size: 56,
        ),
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
    );
    if (blur > 0) {
      header = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: header,
      );
    }
    final radius = BorderRadius.circular(context.tokens.controlRadius);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: NevCredentialSurface(
          palette: context.visual.serviceColors ? palette : null,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: const BoxDecoration(color: Color(0x1c080f1a)),
            child: Padding(
              padding: EdgeInsets.all(
                context.visual.compactCards ? NevSpace.md : NevSpace.lg,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: NevSpace.md,
                  children: [
                    Flexible(child: header),
                    for (var i = 0; i < 2; i++)
                      Flexible(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: radius,
                            color: NevCredentialSurface.fieldFill,
                          ),
                          child: const SizedBox(height: NevSize.action),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
