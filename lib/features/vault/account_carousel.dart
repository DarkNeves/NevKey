import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_credential.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_detail.dart';
import 'credential_brand.dart';
import 'logo_image.dart';
import 'service_appearance.dart';
import 'service_catalog.dart';
import 'vault_controller.dart';

typedef _Sample = ({LogoImage logo, NevCredentialPalette? colors});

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
  static const _residentRadius = 2;
  final _samples = <int, _Sample>{};
  final _sampling = <int, LogoImage>{};
  final _catalogPalettes = <int, NevCredentialPalette?>{};
  final _cards = <int, ({bool active, Widget child})>{};
  final _deferredColors = <int>{};
  late int _windowCenter = widget.initialIndex;
  late int _activeSlot = widget.initialIndex;
  late int _anchor = widget.initialIndex;
  int? _target;
  ({int target, double velocity})? _paused;
  double _reducedDrag = 0;
  bool _dragging = false;
  bool _moving = false;
  bool _preparationScheduled = false;

  bool get _canSwipe => widget.accountIds.length > 1;
  int _idAt(int slot) => widget.accountIds[slot % widget.accountIds.length];
  int get _firstSlot =>
      _canSwipe ? _windowCenter - _residentRadius : _activeSlot;
  int get _residentCount => _canSwipe ? 2 * _residentRadius + 1 : 1;

  @override
  void initState() {
    super.initState();
    _position.addListener(_advanceWindow);
    widget.controller.addListener(_accountsChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (NevCredentialEntrance.of(context)?.closing == true) {
      _paused = null;
      _dragging = false;
      _position.stop();
      return;
    }
    _schedulePreparation();
  }

  void _advanceWindow() {
    if (!_canSwipe) return;
    final center = _position.value.round();
    if (center == _windowCenter) return;
    setState(() {
      _windowCenter = center;
      _cards.removeWhere((slot, _) => (slot - center).abs() > _residentRadius);
    });
    _schedulePreparation();
  }

  void _accountsChanged() {
    _catalogPalettes.clear();
    _schedulePreparation();
  }

  void _schedulePreparation() {
    if (_preparationScheduled) return;
    _preparationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preparationScheduled = false;
      if (mounted) _prepare();
    });
  }

  void _prepare() {
    final nearby = {
      for (var i = 0; i < _residentCount; i++) _idAt(_firstSlot + i),
    };
    _catalogPalettes.removeWhere((id, _) => !nearby.contains(id));
    _samples.removeWhere((id, _) => !nearby.contains(id));
    _sampling.removeWhere((id, _) => !nearby.contains(id));
    _deferredColors.removeWhere((id) => !nearby.contains(id));
    if (!context.visual.serviceColors) return;
    for (final id in nearby) {
      final logo = widget.controller.byId(id)?.appearance.logo.image;
      if (logo == null || _samples[id]?.logo == logo || _sampling[id] == logo) {
        continue;
      }
      _sampling[id] = logo;
      unawaited(_sample(id, logo));
    }
  }

  Future<void> _sample(int id, LogoImage logo) async {
    final colors = await sampleCredentialPalette(logo);
    if (!mounted || _sampling[id] != logo) return;
    _sampling.remove(id);
    _samples[id] = (logo: logo, colors: colors);
    if (_moving) {
      _deferredColors.add(id);
    } else {
      setState(() => _cards.removeWhere((slot, _) => _idAt(slot) == id));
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
      _moving = true;
    });
  }

  void _drag(double delta, double stride, double direction) {
    final distance = delta * direction / stride;
    if (context.motion == Duration.zero) {
      _reducedDrag -= distance;
    } else {
      final next = _position.value - distance;
      _position.value = next.clamp(_anchor - 3.0, _anchor + 3.0);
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
      _activeSlot = target;
      _moving = false;
      _cards.removeWhere((slot, _) => _deferredColors.contains(_idAt(slot)));
      _deferredColors.clear();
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
    final target = projected.round().clamp(_anchor - 3, _anchor + 3);
    unawaited(_settle(target, velocity));
  }

  void _navigate(int direction) {
    _begin();
    _dragging = false;
    unawaited(_settle(_anchor + direction, 0));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_accountsChanged);
    _position.removeListener(_advanceWindow);
    _position.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final reduced = context.motion == Duration.zero;
    final entrance = NevCredentialEntrance.of(context);
    final closing = entrance?.closing ?? false;
    return Semantics(
      customSemanticsActions: {
        if (_canSwipe && !closing) ...{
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
          final horizontalDrag =
              _canSwipe && !closing && !vertical && stride > 0;
          final verticalDrag = _canSwipe && !closing && vertical && stride > 0;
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
            child: Flow(
              key: const ValueKey('credential-stack'),
              clipBehavior: Clip.none,
              delegate: _CredentialStack(
                position: _position,
                entrance:
                    entrance?.progress ?? const AlwaysStoppedAnimation(1.0),
                firstSlot: _firstSlot,
                card: Size(width, height),
                axis: widget.axis,
                direction: direction,
                reduced: reduced,
              ),
              children: [
                for (var i = 0; i < _residentCount; i++)
                  _card(_firstSlot + i, closing: closing),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _card(int slot, {required bool closing}) {
    final active = !closing && !_moving && _activeSlot == slot;
    final cached = _cards[slot];
    if (cached != null && cached.active == active) return cached.child;
    final id = _idAt(slot);
    final child = ExcludeSemantics(
      key: ValueKey<String>('carousel-card-$slot'),
      excluding: !active,
      child: ExcludeFocus(
        excluding: !active,
        child: IgnorePointer(
          ignoring: !active,
          child: AccountDetail(
            controller: widget.controller,
            accountId: id,
            clipboardSeconds: widget.clipboardSeconds,
            onFeedback: widget.onFeedback,
            verticalSwipe: widget.axis == Axis.vertical && _canSwipe,
            masked: !active,
            paletteFor: (appearance) => _accountPalette(id, appearance),
          ),
        ),
      ),
    );
    _cards[slot] = (active: active, child: child);
    return child;
  }

  NevCredentialPalette? _accountPalette(int id, ServiceAppearance appearance) {
    if (appearance.logo.source == AccountLogoSource.catalog) {
      return catalogCredentialPalette(appearance.logo.catalogId);
    }
    final sample = _samples[id];
    if (!_deferredColors.contains(id) &&
        sample?.colors != null &&
        identical(sample!.logo, appearance.logo.image)) {
      return sample.colors;
    }
    return _catalogPalettes.putIfAbsent(id, () {
      final fields = widget.controller.byId(id)?.fields;
      final brand = ServiceCatalog.identify(
        id: fields?.serviceId,
        name: fields?.service,
      );
      return catalogCredentialPalette(brand?.id);
    });
  }
}

class _CredentialStack extends FlowDelegate {
  _CredentialStack({
    required this.position,
    required this.entrance,
    required this.firstSlot,
    required this.card,
    required this.axis,
    required this.direction,
    required this.reduced,
  }) : super(repaint: Listenable.merge([position, entrance]));

  final Animation<double> position;
  final ValueListenable<double> entrance;
  final int firstSlot;
  final Size card;
  final Axis axis;
  final double direction;
  final bool reduced;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tight(card);

  @override
  bool shouldRelayout(_CredentialStack oldDelegate) => oldDelegate.card != card;

  @override
  bool shouldRepaint(_CredentialStack oldDelegate) =>
      oldDelegate.position != position ||
      oldDelegate.entrance != entrance ||
      oldDelegate.firstSlot != firstSlot ||
      oldDelegate.card != card ||
      oldDelegate.axis != axis ||
      oldDelegate.direction != direction ||
      oldDelegate.reduced != reduced;

  @override
  void paintChildren(FlowPaintingContext context) {
    final page = position.value;
    final floor = page.floor();
    final leading = floor - firstSlot;
    final trailing = leading + 1;
    final origin = context.size.center(Offset.zero) - card.center(Offset.zero);
    final horizontal = axis == Axis.horizontal;
    final lift = reduced ? 1.0 : entrance.value;

    void paint(int index) {
      if (index < 0 || index >= context.childCount) return;
      final delta = index + firstSlot - page;
      final distance = delta.abs();
      if (distance >= 2.5) return;
      final travel = _travel(distance) * delta.sign;
      final scale = _scale(distance);
      final inset = card.center(Offset.zero) * (1 - scale);
      final tail = _ease(((distance - 2) * 2).clamp(0.0, 1.0));
      final depthOffset = horizontal
          ? (inset.dy +
                    (1 - scale) *
                        NevSize.credentialDepthPeek /
                        (1 - NevSize.credentialSecondDepth)) *
                (1 - tail)
          : 0.0;
      final lag = math.min(2.0, distance) * NevMotion.credentialLiftLag;
      final rise = ((lift - lag) / (1 - lag)).clamp(0.0, 1.0);
      final fromBottom = rise < 1
          ? (context.size.height -
                    origin.dy +
                    card.height * .18 +
                    NevSpace.xs) *
                (1 - NevMotion.credentialLift.transform(rise))
          : 0.0;
      context.paintChild(
        index,
        transform: Matrix4.translationValues(
          origin.dx +
              inset.dx +
              (horizontal ? card.width * travel * direction : 0),
          origin.dy +
              inset.dy +
              depthOffset +
              fromBottom +
              (horizontal ? 0 : card.height * travel),
          0,
        )..scaleByDouble(scale, scale, 1, 1),
      );
    }

    // The center pair still changes order only after their footprints clear.
    paint(leading - 2);
    paint(trailing + 2);
    paint(leading - 1);
    paint(trailing + 1);
    if (page - floor < .5) {
      paint(trailing);
      paint(leading);
    } else {
      paint(leading);
      paint(trailing);
    }
  }

  static double _travel(double distance) {
    if (distance <= .5) return distance;
    if (distance < 1) {
      final t = (distance - .5) * 2;
      // Continuous velocity at the handoff and a resting overlap.
      return .5 + t * (.5 + t * (-2.125 + 1.25 * t));
    }
    const secondPeek = .165;
    if (distance <= 2) {
      return .125 + (secondPeek - .125) * _ease(distance - 1);
    }
    // Exit the resident window behind the card on the same side.
    final t = distance - 2;
    return secondPeek + (t - secondPeek) * _ease(2 * t);
  }

  static double _scale(double distance) {
    const first = NevSize.credentialFirstDepth;
    const second = NevSize.credentialSecondDepth;
    return distance <= 1
        ? 1 + (first - 1) * _ease(distance)
        : first + (second - first) * _ease(math.min(1.0, distance - 1));
  }

  static double _ease(double t) => t * t * (3 - 2 * t);
}
