import 'package:material_ui/material_ui.dart';

abstract final class NevBrand {
  static const blue = Color(0xFF2C67C5);
  static const deepBlue = Color(0xFF163A81);
  static const brightBlue = Color(0xFF5189E8);
  static const nightBlue = Color(0xFF111C30);
  static const polarWhite = Color(0xFFF5F8FF);
  static const premiumBlack = Color(0xFF080C14);
  static const white = Color(0xFFFFFFFF);
  static const blueGray = Color(0xFFDCE4F2);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepBlue, blue, brightBlue],
  );
}

enum NevAppIcon {
  original,
  black,
  white;

  String get asset => 'assets/identity/$name.png';
}
