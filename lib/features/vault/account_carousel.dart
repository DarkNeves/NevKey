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
  final _samples = <int, _Sample>{};
  Map<int, _Sample>? _gestureSamples;
  final _sampling = <int, LogoImage>{};
  final _publicCards = <int, _PublicBrand>{};
  final _previews = <(int, double), Widget>{};
  AccountDetail? _detail;
  late int _anchor = widget.initialIndex;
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
    _anchor = _position.value.round();
    if (_moving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _gestureSamples = Map.of(_samples);
      _moving = true;
    });
  }

  void _drag(double delta, double stride, double direction) {
    if (context.motion == Duration.zero) return;
    _position.value = (_position.value - delta * direction / stride).clamp(
      (_anchor - 1).toDouble(),
      (_anchor + 1).toDouble(),
    );
  }

  Future<void> _settle(int target, double velocity) async {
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
      _gestureSamples = null;
      _moving = false;
    });
    _schedulePreparation();
  }

  void _release(double velocity, double reducedDistance) {
    if (!_moving) return;
    if (context.motion == Duration.zero) {
      final delta = reducedDistance.abs() > .16
          ? reducedDistance.sign.toInt()
          : velocity.abs() > .65
          ? velocity.sign.toInt()
          : 0;
      unawaited(_settle(_anchor + delta, 0));
      return;
    }
    final projected = _position.value + velocity.clamp(-7.0, 7.0) * .13;
    final target = projected.round().clamp(_anchor - 1, _anchor + 1);
    unawaited(_settle(target, velocity));
  }

  void _navigate(int direction) {
    _begin();
    unawaited(_settle(_anchor + direction, 0));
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
          final direction = Directionality.of(context) == TextDirection.ltr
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
            space.maxHeight,
            preferred + (largeText ? NevSpace.wide : 0),
          );
          final stride = width * .85;
          var reducedDistance = 0.0;
          return GestureDetector(
            key: const ValueKey('account-carousel'),
            dragStartBehavior: DragStartBehavior.down,
            onHorizontalDragStart: !_canSwipe
                ? null
                : (_) {
                    reducedDistance = 0;
                    _begin();
                  },
            onHorizontalDragUpdate: !_canSwipe
                ? null
                : (event) {
                    reducedDistance -= event.delta.dx * direction / stride;
                    _drag(event.delta.dx, stride, direction);
                  },
            onHorizontalDragEnd: !_canSwipe
                ? null
                : (event) => _release(
                    -(event.primaryVelocity ?? 0) * direction / stride,
                    reducedDistance,
                  ),
            onHorizontalDragCancel: !_canSwipe ? null : () => _release(0, 0),
            child: AnimatedBuilder(
              animation: _position,
              builder: (context, _) {
                final page = _position.value;
                final front = page.round();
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
    final depth = math.max(0.0, (distance - .5) * 2);
    final active = slot == page.round();
    final blur = reduced ? 0.0 : (depth * 3).round() * .55;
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
    final separation =
        width *
        (.125 * delta + .16 * math.sin(distance * math.pi) * delta.sign);
    return Transform.translate(
      key: ValueKey('carousel-card-$slot'),
      offset: Offset(separation * direction, reduced ? 0 : depth * NevSpace.sm),
      child: Transform.scale(
        scale: 1 - depth * .13 - math.max(0, delta.abs() - 1) * .26,
        child: SizedBox(width: width, height: height, child: card),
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
          child: ClipRect(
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
