import 'package:flutter/services.dart';

abstract class NativeFeedback {
  const NativeFeedback();

  Future<void> selection();
}

class FlutterNativeFeedback extends NativeFeedback {
  const FlutterNativeFeedback();

  @override
  Future<void> selection() => HapticFeedback.selectionClick();
}
