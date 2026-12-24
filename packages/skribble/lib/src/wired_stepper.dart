import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'generated/skribble_glyphs.g.dart';
import 'motion/wired_ink_response.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_icon.dart';
import 'wired_theme.dart';

/// A step in [WiredStepper].
class WiredStep {
  /// The step's title, shown next to its numbered circle.
  final Widget title;

  /// Optional text shown below [title].
  final Widget? subtitle;

  /// The step's body, shown only while this is the current step.
  final Widget content;

  /// Creates a step with a [title] and [content].
  const WiredStep({required this.title, this.subtitle, required this.content});
}

/// A stepper with hand-drawn connected circles and lines.
///
/// The stepper is wrapped in [Semantics] for accessibility, providing
/// screen readers with the current step information.
class WiredStepper extends HookWidget {
  /// The steps shown from top to bottom.
  final List<WiredStep> steps;

  /// The index of the active step in [steps]. Earlier steps are drawn as
  /// completed. Defaults to 0.
  final int currentStep;

  /// Called with the index of a step when its header is tapped.
  final ValueChanged<int>? onStepTapped;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a vertical stepper from [steps].
  const WiredStepper({
    super.key,
    required this.steps,
    this.currentStep = 0,
    this.onStepTapped,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      label:
          semanticLabel ??
          'Stepper, step ${currentStep + 1} of ${steps.length}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, step) in steps.indexed)
            _buildStep(i, step, theme, MediaQuery.textScalerOf(context)),
        ],
      ),
    );
  }

  Widget _buildStep(
    int index,
    WiredStep step,
    WiredThemeData theme,
    TextScaler textScaler,
  ) {
    final onStepTapped = this.onStepTapped;
    final isActive = index == currentStep;
    final isCompleted = index < currentStep;
    final isLast = index == steps.length - 1;
    final circle = _circleSize(textScaler);

    final row = Padding(
      // Room for the line down to the next circle.
      padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(
            // The circle keeps the ink's breathing room as text grows.
            dimension: circle,
            child: Stack(
              alignment: Alignment.center,
              children: [
                WiredFocusFrame(
                  radius: circle / 2,
                  gap: -1,
                  child: WiredCanvas(
                    washColor: onStepTapped == null
                        ? null
                        : theme.pressedColor(
                            isCompleted || isActive ? theme.activeColor : null,
                          ),
                    painter: WiredCircleBase(
                      strokeWidth: theme.strokeWidth,
                      fillColor: isCompleted || isActive
                          ? theme.activeColor
                          : theme.fillColor,
                      borderColor: theme.borderColor,
                    ),
                    fillerType: RoughFilter.solidFiller,
                  ),
                ),
                if (isCompleted)
                  WiredSvgIcon(
                    data: SkribbleGlyphs.check,
                    size: 16,
                    color: theme.onActiveColor,
                    weight: 500,
                  )
                else
                  Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isActive ? theme.onActiveColor : theme.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DefaultTextStyle.merge(
                  style: TextStyle(
                    color: isActive
                        ? theme.textColor
                        : theme.secondaryTextColor,
                    fontSize: 16,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                  child: step.title,
                ),
                if (step.subtitle != null)
                  DefaultTextStyle.merge(
                    style: TextStyle(
                      color: theme.secondaryTextColor,
                      fontSize: 14,
                    ),
                    child: step.subtitle!,
                  ),
                if (isActive)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    // Its own controls answer for themselves.
                    child: WiredInkRest(child: step.content),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return WiredActivatable(
      onActivate: onStepTapped == null ? null : () => onStepTapped(index),
      // Round the step's circle.
      showRing: false,
      child: isLast
          // The others have the line below to stand on.
          ? ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: onStepTapped == null ? 0 : kWiredButtonHeight,
              ),
              child: row,
            )
          : Stack(
              children: [
                // One pen line from this circle's edge to the next one's,
                // however tall the step's content makes the gap.
                PositionedDirectional(
                  key: ValueKey('wired-step-connector-$index'),
                  start: circle / 2 - _connectorExtent / 2,
                  top: circle - _circleInset,
                  bottom: -_circleInset,
                  width: _connectorExtent,
                  child: WiredCanvas(
                    painter: WiredLineBase(
                      strokeWidth: theme.strokeWidth,
                      x1: _connectorExtent / 2,
                      y1: 0,
                      x2: _connectorExtent / 2,
                      y2: double.infinity,
                      borderColor: theme.borderColor,
                    ),
                    fillerType: RoughFilter.noFiller,
                  ),
                ),
                row,
              ],
            ),
    );
  }
}

/// The width of the box the connector's pen wobbles in.
const double _connectorExtent = 8;

/// How far a step circle's ink sits inside its box.
const double _circleInset = 4;

/// The step circle's diameter: 36 pixels, or enough for its number and the
/// ink's breathing room when the text is scaled up.
double _circleSize(TextScaler textScaler) =>
    math.max(36, textScaler.scale(14) * 1.5 + 15);
