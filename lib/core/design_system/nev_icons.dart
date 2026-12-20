import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

enum NevIcons {
  alignJustify('align-justify'),
  briefcase('briefcase'),
  camera('camera'),
  check('check'),
  chevronRight('chevron-right'),
  chevronLeft('chevron-left'),
  chevronsUpDown('chevrons-up-down'),
  clapperboard('clapperboard'),
  codeXml('code-xml'),
  copy('copy'),
  creditCard('credit-card'),
  eye('eye'),
  eyeOff('eye-off'),
  fingerprint('fingerprint'),
  info('info'),
  keyRound('key-round'),
  landmark('landmark'),
  layers('layers'),
  layoutGrid('layout-grid'),
  listFilter('list-filter'),
  mail('mail'),
  music2('music-2'),
  palette('palette'),
  pencil('pencil'),
  plus('plus'),
  refreshCw('refresh-cw'),
  search('search'),
  settings('settings'),
  shield('shield'),
  shuffle('shuffle'),
  sparkles('sparkles'),
  star('star'),
  sunMoon('sun-moon'),
  trash2('trash-2'),
  usersRound('users-round'),
  vault('vault'),
  vibrate('vibrate'),
  wifi('wifi'),
  x('x'),
  circleCheck('circle-check'),
  circleAlert('circle-alert'),
  triangleAlert('triangle-alert'),
  globe('globe'),
  phone('phone'),
  gamepad2('gamepad-2'),
  messageCircle('message-circle'),
  shoppingBag('shopping-bag'),
  lock('lock'),
  columns2('columns-2'),
  rows2('rows-2'),
  ellipsis('ellipsis');

  const NevIcons(this.asset);
  final String asset;
}

class NevIcon extends StatelessWidget {
  const NevIcon(this.icon, {super.key, this.size, this.color})
    : assetName = null;
  const NevIcon.fromAsset(this.assetName, {super.key, this.size, this.color})
    : icon = null;

  final NevIcons? icon;
  final String? assetName;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final edge = size ?? theme.size ?? 24;
    final paint =
        color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    return ExcludeSemantics(
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: SvgPicture.asset(
          'assets/icons/${assetName ?? icon!.asset}.svg',
          width: edge,
          height: edge,
          colorFilter: ColorFilter.mode(paint, BlendMode.srcIn),
        ),
      ),
    );
  }
}
