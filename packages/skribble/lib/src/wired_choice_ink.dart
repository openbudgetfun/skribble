import 'package:flutter/widgets.dart';

import 'design_tokens.g.dart';
import 'wired_choice_style.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';

/// The inks of a checkbox or a radio.
///
/// Internal to the library: both controls resolve theirs here, so they stay a
/// pair.
typedef WiredChoiceInk = ({
  /// Inside the edge. Null when the control is disabled, which has no fill.
  Color? fill,

  /// The line round it.
  Color edge,

  /// The tick or the dot.
  Color mark,
});

/// Resolves the [WiredChoiceInk] of a control that is [chosen] or empty.
///
/// [activeColor] and [edge] are the control's own; null takes the theme's.
WiredChoiceInk wiredChoiceInk(
  WiredThemeData theme, {
  required bool chosen,
  bool enabled = true,
  Color? activeColor,
  WiredChoiceEdge? edge,
}) {
  if (!enabled) {
    // Switched off, the line fades, and a chosen one keeps the heavier ink of
    // a choice that was made.
    final ink = chosen ? theme.disabledTextColor : theme.disabledBorderColor;
    return (fill: null, edge: ink, mark: ink);
  }
  final line = edge ?? theme.choiceEdge;
  if (!chosen) {
    return (
      fill: theme.fillColor,
      edge: line == WiredChoiceEdge.ink
          ? theme.borderColor
          : theme.controlBorderColor,
      mark: theme.textColor,
    );
  }
  final color = activeColor ?? theme.activeColor;
  final paper = theme.fillColor;
  final night = theme.textColor.computeLuminance() > paper.computeLuminance();
  final fill = line == WiredChoiceEdge.solid ? wiredShade(color, paper) : color;
  return (
    fill: fill,
    edge: switch (line) {
      WiredChoiceEdge.solid => fill,
      WiredChoiceEdge.shaded when !night => wiredShade(
        color,
        paper,
        step: kSkribbleChoiceEdgeStep,
      ),
      WiredChoiceEdge.shaded || WiredChoiceEdge.ink => theme.borderColor,
    },
    mark: theme.onColor(fill),
  );
}
