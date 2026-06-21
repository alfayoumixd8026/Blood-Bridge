import 'package:flutter/material.dart';

/// Layout values for [CircleBottomNav] when [Scaffold.extendBody] is true.
class BottomNavLayout {
  BottomNavLayout._();

  static const double barHeight = 72;
  static const double barOuterPadding = 12;
  static const double fabSize = 58;
  static const double fabProtrusion = 26;
  static const double iconSlotHeight = 40;
  static const double contentGap = 24;

  static double totalBarHeight(BuildContext context) {
    return barHeight +
        fabProtrusion +
        barOuterPadding +
        MediaQuery.paddingOf(context).bottom;
  }

  static double scrollBottomPadding(BuildContext context) {
    final media = MediaQuery.of(context);
    return barHeight +
        fabProtrusion +
        barOuterPadding +
        media.padding.bottom +
        contentGap +
        media.viewInsets.bottom;
  }
}
