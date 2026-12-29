import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_choice_ink.dart';
import 'wired_choice_style.dart';
import 'wired_focus_frame.dart';
import 'wired_icon_scale.dart';
import 'wired_theme.dart';

/// A hand-drawn radio button, corresponding to Flutter's `Radio`.
///
/// Draws a sketchy circle border. When [value] equals [groupValue],
/// a neat inked dot is drawn in the middle.
///
/// The radio button is wrapped in [Semantics] for accessibility, providing
/// screen readers with the selected state.
///
/// See also:
///  * `WiredRadioListTile`, which combines this with a label.
class WiredRadio<T> extends HookWidget {
  /// The value this radio represents.
  final T value;

  /// The currently selected value of the group. The radio is selected when
  /// it equals [value].
  final T? groupValue;

  /// Called with the radio's value when it is tapped.
  ///
  /// Null disables the radio, matching the framework convention. Taps are
  /// ignored and the ring and selected dot draw in the theme's disabled
  /// color without an active wash. The value is never null from this widget;
  /// the nullable parameter type keeps lambdas written for `Radio.onChanged`
  /// assignable.
  final void Function(T? value)? onChanged;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// The fill while selected, such as a category's own colour. Null takes the
  /// theme's [WiredThemeData.activeColor]. The edge and the dot follow it.
  final Color? activeColor;

  /// The line round the circle. Null takes the theme's
  /// [WiredThemeData.choiceEdge].
  final WiredChoiceEdge? edge;

  /// Creates a hand-drawn radio button.
  const WiredRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.semanticLabel,
    this.seed,
    this.activeColor,
    this.edge,
  });

  /// <!-- {=dartInkSeed|trim|linePrefix:"  /// "} -->
  /// Varies the hand behind this widget's ink. The same seed always draws
  /// the same wobble, so neighbouring shapes of the same size need different
  /// seeds to stop them reading as copies of each other. Null keeps the
  /// theme's seed.
  /// <!-- {/dartInkSeed} -->
  final int? seed;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final isSelected = value == groupValue;
    final enabled = onChanged != null;
    // A disabled radio draws its ring and selected dot in muted ink with no
    // active wash, matching WiredCheckbox.
    final ink = wiredChoiceInk(
      theme,
      chosen: isSelected,
      enabled: enabled,
      activeColor: activeColor,
      edge: edge,
    );
    final grown = wiredControlSize(context, 1);

    return Semantics(
      container: true,
      label: semanticLabel,
      checked: isSelected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      child: WiredActivatable(
        // A radio is picked, never unpicked, so the chosen one keeps its focus
        // and reports nothing.
        onActivate: !enabled
            ? null
            : () {
                if (!isSelected) onChanged!(value);
              },
        // Round the circle, not the room for a finger about it.
        showRing: false,
        child: buildWiredElement(
          child: SizedBox.square(
            dimension: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 30 * grown,
                  child: WiredFocusFrame(
                    radius: 15 * grown,
                    gap: kWiredSmallRingGap,
                    child: const SizedBox.expand(),
                  ),
                ),
                Positioned.fill(
                  child: WiredCanvas(
                    washColor: enabled ? theme.pressedColor(ink.fill) : null,
                    painter: WiredCircleBase(
                      strokeWidth: isSelected
                          ? theme.strokeWidth
                          : theme.controlStrokeWidth,
                      diameterRatio: .62 * grown,
                      // A selected radio fills with the active wash, an idle
                      // one with bare paper.
                      fillColor: ink.fill ?? theme.fillColor,
                      borderColor: ink.edge,
                    ),
                    seed: seed,
                    fillerType: enabled
                        ? RoughFilter.solidFiller
                        : RoughFilter.noFiller,
                  ),
                ),
                if (isSelected)
                  SizedBox.square(
                    dimension: 24 * grown,
                    child: WiredCanvas(
                      painter: WiredCircleBase(
                        strokeWidth: theme.strokeWidth,
                        diameterRatio: .52,
                        fillColor: ink.mark,
                        borderColor: ink.mark,
                      ),
                      seed: seed,
                      fillerType: RoughFilter.solidFiller,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
