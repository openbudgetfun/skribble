import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_choice_ink.dart';
import 'wired_choice_style.dart';
import 'wired_icon_scale.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';
import 'wired_tick.dart';

/// A hand-drawn checkbox, corresponding to Flutter's `Checkbox`.
///
/// Draws a sketchy square border with a checkmark when [value] is `true`.
/// A `null` value is treated as unchecked; tapping toggles between false and true.
///
/// The checkbox is controlled: it shows [value] and reports taps through
/// [onChanged], and only checks once its parent rebuilds it with the new
/// value, as Material's `Checkbox` does.
///
/// Passing `null` for [onChanged] disables the checkbox, matching Material's
/// `Checkbox.onChanged == null` convention: the box renders disabled and no tap
/// action is advertised to assistive technology.
///
/// The checkbox is wrapped in [Semantics] for accessibility, providing
/// screen readers with the current checked state.
///
/// See also:
///  * `WiredCheckboxListTile`, which combines this with a label.
class WiredCheckbox extends HookWidget {
  /// The box with the room its wobble needs. The ink itself is about as wide
  /// as a radio's.
  static const double _side = 30;

  /// Whether the box is checked. A `null` value is treated as unchecked.
  final bool? value;

  /// Called with the new value when the box is toggled.
  ///
  /// Null disables the checkbox: taps are ignored and the box and its check
  /// are drawn in the theme's disabled color.
  final ValueChanged<bool?>? onChanged;

  /// Soft corners for the box. Use [BorderRadius.zero] for square ink.
  final BorderRadius borderRadius;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// How much room the control claims for taps. [WiredTapTargetSize.padded],
  /// the default, pads it to at least 48 by 48 logical pixels around the
  /// drawing; [WiredTapTargetSize.shrinkWrap] claims only the drawing.
  final WiredTapTargetSize tapTargetSize;

  /// The fill while checked, such as a category's own colour. Null takes the
  /// theme's [WiredThemeData.activeColor]. The edge and the tick follow it.
  final Color? activeColor;

  /// The line round the box. Null takes the theme's
  /// [WiredThemeData.choiceEdge].
  final WiredChoiceEdge? edge;

  /// How big the tick is. Null takes the theme's [WiredThemeData.tickSize].
  final WiredTickSize? tickSize;

  /// Creates a hand-drawn checkbox. It draws 30 by 30 logical pixels and, by
  /// default, takes taps across a 48 by 48 area.
  const WiredCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(kSkribbleRadiusCheckbox),
    ),
    this.tapTargetSize = WiredTapTargetSize.padded,
    this.activeColor,
    this.edge,
    this.tickSize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final checked = value ?? false;
    final enabled = onChanged != null;
    // A checked box fills with the active colour, so a ticked list carries
    // colour, and its tick is whichever ink reads on it.
    final ink = wiredChoiceInk(
      theme,
      chosen: checked,
      enabled: enabled,
      activeColor: activeColor,
      edge: edge,
    );
    final side = wiredControlSize(context, _side);

    return Semantics(
      container: true,
      label: semanticLabel,
      checked: checked,
      enabled: enabled,
      child: WiredTapTarget(
        size: tapTargetSize,
        child: WiredActivatable(
          onActivate: !enabled ? null : () => onChanged!(!checked),
          ringRadius: borderRadius.topLeft.x,
          child: buildWiredElement(
            child: Builder(
              builder: (context) => Container(
                height: side,
                width: side,
                decoration: RoughBoxDecoration(
                  progress: WiredDrawTransition.progressOf(context),
                  pressure: WiredInkResponse.pressureOf(context),
                  wash: WiredInkResponse.washOf(context),
                  washColor: enabled ? theme.pressedColor(ink.fill) : null,
                  drawConfig: theme.drawConfig,
                  shape: RoughBoxShape.roundedRectangle,
                  borderRadius: borderRadius,
                  color: ink.fill,
                  borderStyle: RoughDrawingStyle(
                    width: checked
                        ? theme.strokeWidth
                        : theme.controlStrokeWidth,
                    color: ink.edge,
                  ),
                ),
                child: WiredTick(
                  checked: checked,
                  color: ink.mark,
                  tickSize: tickSize ?? theme.tickSize,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
