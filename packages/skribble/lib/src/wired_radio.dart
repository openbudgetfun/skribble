import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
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

  /// Creates a hand-drawn radio button.
  const WiredRadio({
    super.key,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.semanticLabel,
    this.seed,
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
    final ink = !enabled
        ? theme.disabledTextColor
        : isSelected
        ? theme.borderColor
        : theme.controlBorderColor;
    final dotInk = enabled ? theme.onActiveColor : theme.disabledTextColor;

    // One node: the label and state here merge with the inner control's
    // focus and tap actions.
    return MergeSemantics(
      child: Semantics(
        label: semanticLabel,
        checked: isSelected,
        inMutuallyExclusiveGroup: true,
        enabled: onChanged != null,
        child: buildWiredElement(
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 48.0,
                width: 48.0,
                child: WiredCanvas(
                  painter: WiredCircleBase(
                    strokeWidth: isSelected
                        ? theme.strokeWidth
                        : theme.controlStrokeWidth,
                    diameterRatio: .62,
                    // A selected radio fills with the active wash, an idle
                    // one with bare paper.
                    fillColor: isSelected ? theme.activeColor : theme.fillColor,
                    borderColor: ink,
                  ),
                  seed: seed,
                  fillerType: enabled
                      ? RoughFilter.solidFiller
                      : RoughFilter.noFiller,
                ),
              ),
              if (isSelected)
                SizedBox(
                  height: 24.0,
                  width: 24.0,
                  child: WiredCanvas(
                    painter: WiredCircleBase(
                      strokeWidth: theme.strokeWidth,
                      diameterRatio: .52,
                      fillColor: dotInk,
                      borderColor: dotInk,
                    ),
                    seed: seed,
                    fillerType: RoughFilter.solidFiller,
                  ),
                ),
              SizedBox(
                height: 48.0,
                width: 48.0,
                child: Radio<T>(
                  value: value,
                  groupValue: groupValue,
                  fillColor: WidgetStateProperty.all(Colors.transparent),
                  // Null when disabled, so the inner control leaves focus
                  // traversal and reports itself disabled too.
                  onChanged: onChanged == null
                      ? null
                      : (newValue) => onChanged!(newValue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
