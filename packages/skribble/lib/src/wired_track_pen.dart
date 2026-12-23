import 'package:flutter/widgets.dart';

import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// How tall a slider's coloured bar is, with its outline.
const double kWiredTrackBar = 13;

/// The chosen part of a slider's track: the theme's `activeColor` between two
/// lines of the control pen, as a progress bar is filled.
///
/// A [color] of the caller's own fills it instead. One that is not [enabled]
/// keeps only its outline, in the theme's disabled ink; draw it without a
/// filler.
WiredRoundedRectangleBase wiredTrackBar(
  WiredThemeData theme, {
  Color? color,
  bool enabled = true,
}) => WiredRoundedRectangleBase(
  strokeWidth: theme.controlStrokeWidth,
  borderRadius: BorderRadius.circular(5),
  fillColor: color ?? theme.activeColor,
  borderColor: enabled ? theme.borderColor : theme.disabledTextColor,
);

/// The hand that rules a slider's track.
///
/// Internal to the library. A pen that lifts early leaves the far end of the
/// track too faint to find, so the line keeps an even width from the minimum
/// to the maximum.
DrawConfig wiredTrackConfig(WiredThemeData theme) =>
    theme.drawConfig.copyWith(pen: RoughPen.fineliner);
