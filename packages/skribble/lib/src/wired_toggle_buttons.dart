import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_icon_scale.dart';
import 'wired_segment_wash.dart';
import 'wired_theme.dart';

/// A hand-drawn multi-toggle button group, corresponding to Flutter's
/// [ToggleButtons].
///
/// The buttons join into one row with a single rounded outline, like a
/// `WiredSegmentedButton`, and a line between neighbours. Selected buttons are
/// washed with the theme's `markerColor` and inked all the way round in the
/// full pen.
///
/// Each button is its own focusable control that reports its toggled state
/// to assistive technology and activates with a tap, Enter, or Space.
class WiredToggleButtons extends HookWidget {
  /// The widgets to use as button labels.
  final List<Widget> children;

  /// Selection state for each button. Must match [children] length.
  final List<bool> isSelected;

  /// Called when a button is tapped. Receives the tapped index. Null
  /// disables every button and removes them from focus traversal.
  final ValueChanged<int>? onPressed;

  /// The least height of each toggle button. Buttons grow past it when a
  /// label needs more room, such as at a larger text scale.
  final double height;

  /// Horizontal padding inside each button.
  final double horizontalPadding;

  /// Creates a toggle button group. [children] and [isSelected] must have
  /// the same length. [height] defaults to 44 and [horizontalPadding] to 16
  /// logical pixels.
  const WiredToggleButtons({
    super.key,
    required this.children,
    required this.isSelected,
    this.onPressed,
    this.height = kWiredButtonHeight,
    this.horizontalPadding = 16,
  }) : assert(
         children.length == isSelected.length,
         'children and isSelected must have the same length',
       );

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final outline = onPressed == null
        ? theme.disabledBorderColor
        : theme.controlBorderColor;
    return buildWiredElement(
      // Every button in the row matches the tallest label.
      child: IntrinsicHeight(
        child: Stack(
          children: [
            if (onPressed != null)
              const Positioned.fill(child: WiredSegmentPaper()),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++)
                  _WiredToggleButton(
                    selected: isSelected[i],
                    isFirst: i == 0,
                    isLast: i == children.length - 1,
                    // A selected button's own outline takes the join's place.
                    join:
                        i == 0 ||
                            onPressed != null &&
                                (isSelected[i] || isSelected[i - 1])
                        ? null
                        : outline,
                    height: height,
                    horizontalPadding: horizontalPadding,
                    onPressed: onPressed != null ? () => onPressed!(i) : null,
                    child: children[i],
                  ),
              ],
            ),
            // The outline goes on last, over the edge of any marker wash.
            Positioned.fill(
              child: IgnorePointer(
                child: WiredCanvas(
                  painter: WiredRoundedRectangleBase(
                    strokeWidth: theme.controlStrokeWidth,
                    borderRadius: BorderRadius.circular(8),
                    borderColor: outline,
                  ),
                  fillerType: RoughFilter.noFiller,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WiredToggleButton extends HookWidget {
  final Widget child;
  final bool selected;
  final bool isFirst;
  final bool isLast;

  /// The line between this button and the one before it, or null for none.
  final Color? join;
  final double height;
  final double horizontalPadding;
  final VoidCallback? onPressed;

  const _WiredToggleButton({
    required this.child,
    required this.selected,
    required this.isFirst,
    required this.isLast,
    required this.join,
    required this.height,
    required this.horizontalPadding,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final ink = onPressed == null
        ? theme.disabledTextColor
        : selected
        ? theme.onMarkerColor
        : theme.idleLabelColor;
    return Semantics(
      container: true,
      button: true,
      toggled: selected,
      enabled: onPressed != null,
      child: WiredActivatable(
        onActivate: onPressed,
        // Inside the button, so it never crosses into the next one.
        ringRadius: 8,
        ringGap: kWiredInsideRingGap,
        // A minimum, so a larger font or text scale grows the button
        // instead of clipping its label.
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: WiredSegmentWash(
                  color: !selected
                      ? null
                      : onPressed == null
                      ? theme.chosenOffColor
                      : theme.markerColor,
                  isFirst: isFirst,
                  isLast: isLast,
                  enabled: onPressed != null,
                  outline: !selected
                      ? null
                      : onPressed == null
                      ? theme.disabledTextColor
                      : theme.borderColor,
                ),
              ),
              if (join case final join?)
                PositionedDirectional(
                  // Centred on the join between this button and the last.
                  start: -4,
                  top: 3,
                  bottom: 3,
                  width: 8,
                  child: WiredCanvas(
                    painter: WiredLineBase(
                      strokeWidth: theme.controlStrokeWidth,
                      x1: 4,
                      y1: 0,
                      x2: 4,
                      y2: double.infinity,
                      borderColor: join,
                    ),
                    fillerType: RoughFilter.noFiller,
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: kWiredInkPadding.top,
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    color: ink,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : null,
                  ),
                  child: IconTheme(
                    data: IconThemeData(
                      color: selected || onPressed == null
                          ? ink
                          : theme.textColor,
                      size: wiredIconSize(context, 20),
                    ),
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
