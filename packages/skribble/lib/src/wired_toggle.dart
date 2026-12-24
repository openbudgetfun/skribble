import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';

/// A simple hand-drawn on/off toggle.
///
/// Draws a sketchy rounded rectangle track with a circle thumb that
/// animates between on and off positions. Uses `WiredRoundedRectangleBase`
/// for the track and `WiredCircleBase` for the thumb.
///
/// See also:
///  * `WiredSwitch`, which wraps Flutter's `Switch`.
///  * `WiredCupertinoSwitch`, for Cupertino styling.
class WiredToggle extends HookWidget {
  /// Creates a hand-drawn toggle. [thumbRadius] defaults to 24 logical
  /// pixels.
  const WiredToggle({
    super.key,
    required this.value,
    this.onChanged,
    @Deprecated(
      'Use onChanged, which follows the framework convention of a '
      'void callback where null disables the toggle',
    )
    bool Function(bool)? onChange,
    this.thumbRadius = 24.0,
    this.semanticLabel,
    this.seed,
    this.tapTargetSize = WiredTapTargetSize.padded,
  }) : _legacyOnChange = onChange;

  /// <!-- {=dartInkSeed|trim|linePrefix:"  /// "} -->
  /// Varies the hand behind this widget's ink. The same seed always draws
  /// the same wobble, so neighbouring shapes of the same size need different
  /// seeds to stop them reading as copies of each other. Null keeps the
  /// theme's seed.
  /// <!-- {/dartInkSeed} -->
  final int? seed;

  /// Whether the toggle is on. The thumb moves when the parent rebuilds with
  /// a new value.
  final bool value;

  /// Called when the thumb settles on a new side.
  ///
  /// Null disables the toggle. Return-style vetoes belong to the deprecated
  /// onChange parameter.
  final void Function(bool)? onChanged;

  /// Called when the thumb settles on a new side; returning false vetoes the
  /// change.
  @Deprecated(
    'Use onChanged, which follows the framework convention of a '
    'void callback where null disables the toggle',
  )
  bool Function(bool)? get onChange => _legacyOnChange;

  final bool Function(bool)? _legacyOnChange;

  /// Radius of the thumb in logical pixels. The track is `2.5 * thumbRadius`
  /// wide and `thumbRadius` tall.
  final double thumbRadius;

  /// <!-- {=dartSemanticLabel|trim|linePrefix:"  /// "} -->
  /// Semantic label for accessibility.
  /// <!-- {/dartSemanticLabel} -->
  final String? semanticLabel;

  /// How much room the control claims for taps. [WiredTapTargetSize.padded],
  /// the default, pads it to at least 48 by 48 logical pixels around the
  /// drawing; [WiredTapTargetSize.shrinkWrap] claims only the drawing.
  final WiredTapTargetSize tapTargetSize;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final isSwitched = useRef(value);
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 250),
    );
    // The thumb position animates inside an AnimatedBuilder around a
    // prebuilt child, so a tick repositions the thumb without rebuilding the
    // toggle or regenerating any rough geometry.
    final thumbTravel = useMemoized(
      () => Tween<double>(
        // The drawn circle is 0.7 of the thumb's box, so these ends put
        // its edge on the ends of the track instead of past them.
        begin: -thumbRadius * 0.3,
        end: thumbRadius * 0.8,
      ).chain(CurveTween(curve: Curves.easeIn)),
      [thumbRadius],
    );
    final toggle = useCallback(() {
      unawaited(isSwitched.value ? controller.forward() : controller.reverse());
    });

    useEffect(() {
      // Keep the painted position in sync with the controlled value: the
      // widget may be rebuilt with a new value by its parent at any time.
      isSwitched.value = value;
      toggle();
      return null;
    }, [value]);

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final enabled = onChanged != null || _legacyOnChange != null;
    final track = SizedBox(
      width: thumbRadius * 2.5,
      height: thumbRadius,
      child: WiredCanvas(
        washColor: enabled
            ? theme.pressedColor(value ? theme.activeColor : null)
            : null,
        painter: WiredRoundedRectangleBase(
          strokeWidth: value ? theme.strokeWidth : theme.controlStrokeWidth,
          borderRadius: BorderRadius.circular(thumbRadius / 2),
          // Switched on, the track fills with the active colour.
          fillColor: value && enabled ? theme.activeColor : theme.fillColor,
          borderColor: switch ((enabled, value)) {
            (true, true) => theme.borderColor,
            (true, false) => theme.controlBorderColor,
            (false, true) => theme.disabledTextColor,
            (false, false) => theme.disabledBorderColor,
          },
        ),
        seed: seed,
        fillerType: RoughFilter.solidFiller,
      ),
    );
    final thumb = SizedBox(
      height: thumbRadius * 2,
      width: thumbRadius * 2,
      child: WiredCanvas(
        painter: WiredCircleBase(
          strokeWidth: enabled || value
              ? theme.strokeWidth
              : theme.controlStrokeWidth,
          diameterRatio: .7,
          fillColor: theme.fillColor,
          borderColor: switch ((enabled, value)) {
            (true, _) => theme.borderColor,
            (false, true) => theme.disabledTextColor,
            (false, false) => theme.disabledBorderColor,
          },
        ),
        seed: seed,
        fillerType: RoughFilter.solidFiller,
      ),
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      toggled: value,
      enabled: enabled,
      child: buildWiredElement(
        child: WiredTapTarget(
          size: tapTargetSize,
          child: WiredActivatable(
            enabled: enabled,
            // Clear of the thumb, which is taller than its track.
            ringRadius: thumbRadius * .7,
            ringGap: thumbRadius * .2 + kWiredFocusRingGap,
            onActivate: enabled
                ? () {
                    final nextValue = !isSwitched.value;
                    bool accepted;
                    if (_legacyOnChange != null) {
                      accepted = _legacyOnChange(nextValue);
                    } else {
                      onChanged?.call(nextValue);
                      accepted = true;
                    }

                    if (accepted) {
                      isSwitched.value = nextValue;
                      toggle();
                    }
                  }
                : null,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                track,
                AnimatedBuilder(
                  animation: controller,
                  child: thumb,
                  builder: (context, child) => Positioned(
                    // Mirror the thumb travel so "on" sits at the inline end.
                    left: isRtl
                        ? thumbRadius * 0.5 - thumbTravel.evaluate(controller)
                        : thumbTravel.evaluate(controller),
                    top: -thumbRadius / 2,
                    child: child!,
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
