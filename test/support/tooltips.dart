import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Packaged Material tooltips can carry a visual message without a RawTooltip
// semantics message. The button supplies its own accessible label and action.
Finder findNevTooltip(String message) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == message,
  description: 'NevKey tooltip "$message"',
);
