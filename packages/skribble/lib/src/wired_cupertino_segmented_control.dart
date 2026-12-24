import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_segment_wash.dart';
import 'wired_theme.dart';

/// A hand-drawn segmented control corresponding to
/// `CupertinoSegmentedControl`.
///
/// Provides the same generic key-based API as `CupertinoSegmentedControl`
/// with sketchy hand-drawn rounded rectangle segments.
class WiredCupertinoSegmentedControl<T extends Object> extends HookWidget {
  /// Map of segment keys to their child widgets.
  final Map<T, Widget> children;

  /// The currently selected segment key.
  final T? groupValue;

  /// Called when a segment is tapped.
  final ValueChanged<T>? onValueChanged;

  /// The color of the selected segment.
  final Color? selectedColor;

  /// The color of unselected segments.
  final Color? unselectedColor;

  /// The border color.
  final Color? borderColor;

  /// Padding inside each segment.
  final EdgeInsetsGeometry padding;

  /// Creates a hand-drawn segmented control.
  const WiredCupertinoSegmentedControl({
    super.key,
    required this.children,
    required this.groupValue,
    required this.onValueChanged,
    this.selectedColor,
    this.unselectedColor,
    this.borderColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final keys = children.keys.toList();
    final theme = WiredTheme.of(context);
    final effectiveSelectedColor = selectedColor ?? theme.markerColor;
    final effectiveBorderColor = borderColor ?? theme.controlBorderColor;

    return buildWiredElement(
      child: Stack(
        children: [
          if (onValueChanged != null)
            const Positioned.fill(
              child: WiredSegmentPaper(radius: _segmentRadius),
            ),
          _SegmentRow(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, key) in keys.indexed)
                  Expanded(
                    child: _SegmentTile<T>(
                      segmentKey: key,
                      isSelected: groupValue == key,
                      isFirst: i == 0,
                      isLast: i == keys.length - 1,
                      followsSelected: i > 0 && groupValue == keys[i - 1],
                      selectedColor: effectiveSelectedColor,
                      unselectedColor: unselectedColor,
                      borderColor: effectiveBorderColor,
                      onTap: onValueChanged != null
                          ? () => onValueChanged!(key)
                          : null,
                      padding: padding,
                      child: children[key]!,
                    ),
                  ),
              ],
            ),
          ),
          // The outline goes on last, over the edge of the selected wash.
          Positioned.fill(
            child: IgnorePointer(
              child: WiredCanvas(
                painter: WiredRoundedRectangleBase(
                  borderRadius: BorderRadius.circular(_segmentRadius),
                  strokeWidth: theme.controlStrokeWidth,
                  borderColor: effectiveBorderColor,
                ),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The corner radius shared by both segmented controls.
const double _segmentRadius = 10;

class _SegmentTile<T> extends HookWidget {
  final T segmentKey;
  final bool isSelected;
  final bool isFirst;
  final bool isLast;

  /// Whether the segment before this one is selected.
  final bool followsSelected;
  final Color selectedColor;
  final Color? unselectedColor;
  final Color borderColor;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _SegmentTile({
    required this.segmentKey,
    required this.isSelected,
    required this.isFirst,
    required this.isLast,
    required this.followsSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.borderColor,
    required this.onTap,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // Switched off, every segment is bare but the picked one.
    final wash = switch ((onTap != null, isSelected)) {
      (true, true) => selectedColor,
      (true, false) => unselectedColor,
      (false, true) => theme.chosenOffColor,
      (false, false) => null,
    };
    // Neighbours with a wash of their own would paint over the full pen.
    final inked = onTap == null || unselectedColor == null;
    return _SegmentSemantics(
      selected: isSelected,
      onTap: onTap,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: WiredSegmentWash(
              color: wash,
              isFirst: isFirst,
              isLast: isLast,
              radius: _segmentRadius,
              enabled: onTap != null,
              outline: !inked || !isSelected
                  ? null
                  : onTap == null
                  ? theme.disabledTextColor
                  : theme.borderColor,
            ),
          ),
          // A selected segment's own outline takes the join's place.
          if (!isFirst && !(inked && (isSelected || followsSelected)))
            PositionedDirectional(
              // Centred on the join between this segment and the last.
              start: -4,
              top: 3,
              bottom: 3,
              width: 8,
              child: WiredCanvas(
                painter: WiredLineBase(
                  x1: 4,
                  y1: 0,
                  x2: 4,
                  y2: double.infinity,
                  strokeWidth: theme.controlStrokeWidth,
                  borderColor: borderColor,
                ),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          Padding(
            padding: padding,
            child: Center(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: onTap == null
                      ? theme.disabledTextColor
                      : wash == null
                      ? theme.textColor
                      : theme.onColor(wash),
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Makes every segment as tall as the tallest, and no shorter than a button,
/// so a finger finds each one.
class _SegmentRow extends StatelessWidget {
  const _SegmentRow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: kWiredButtonHeight),
    child: IntrinsicHeight(child: child),
  );
}

/// One segment's accessibility and input chrome, shared by both segmented
/// controls: a selected, mutually exclusive button that joins focus
/// traversal and activates with a tap, Enter, or Space while [onTap] is set.
class _SegmentSemantics extends StatelessWidget {
  const _SegmentSemantics({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      child: WiredActivatable(
        onActivate: onTap,
        ringRadius: _segmentRadius,
        ringGap: kWiredInsideRingGap,
        // Opaque, so the whole segment is tappable, not just its label.
        child: GestureDetector(behavior: HitTestBehavior.opaque, child: child),
      ),
    );
  }
}

/// A hand-drawn sliding segmented control corresponding to
/// `CupertinoSlidingSegmentedControl`.
///
/// Same API as [WiredCupertinoSegmentedControl] but with an
/// animated sliding selection indicator.
class WiredSlidingSegmentedControl<T extends Object> extends HookWidget {
  /// Map of segment keys to their child widgets.
  final Map<T, Widget> children;

  /// The currently selected segment key.
  final T? groupValue;

  /// Called when a segment is tapped.
  final ValueChanged<T>? onValueChanged;

  /// Background color.
  final Color? backgroundColor;

  /// The color of the sliding thumb.
  final Color? thumbColor;

  /// Padding inside each segment.
  final EdgeInsetsGeometry padding;

  /// Creates a hand-drawn sliding segmented control.
  const WiredSlidingSegmentedControl({
    super.key,
    required this.children,
    required this.groupValue,
    required this.onValueChanged,
    this.backgroundColor,
    this.thumbColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final keys = children.keys.toList();
    final selectedIndex = groupValue != null ? keys.indexOf(groupValue!) : -1;

    final effectiveThumbColor = thumbColor ?? theme.markerColor;
    final effectiveBgColor = backgroundColor ?? theme.fillColor;
    final enabled = onValueChanged != null;

    return buildWiredElement(
      child: Stack(
        children: [
          // Background
          Positioned.fill(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                strokeWidth: theme.controlStrokeWidth,
                borderRadius: BorderRadius.circular(_segmentRadius),
                fillColor: effectiveBgColor,
                borderColor: enabled
                    ? theme.controlBorderColor
                    : theme.disabledBorderColor,
              ),
              fillerType: enabled
                  ? RoughFilter.solidFiller
                  : RoughFilter.noFiller,
            ),
          ),
          // Segments
          _SegmentRow(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < keys.length; i++)
                  Expanded(
                    child: _SegmentSemantics(
                      selected: i == selectedIndex,
                      onTap: enabled ? () => onValueChanged!(keys[i]) : null,
                      child: Stack(
                        children: [
                          if (i != selectedIndex)
                            Positioned.fill(
                              child: WiredSegmentWash(
                                color: null,
                                isFirst: i == 0,
                                isLast: i == keys.length - 1,
                                radius: _segmentRadius,
                                enabled: enabled,
                              ),
                            )
                          else
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: WiredCanvas(
                                  washColor: enabled
                                      ? theme.pressedColor(effectiveThumbColor)
                                      : null,
                                  painter: WiredRoundedRectangleBase(
                                    strokeWidth: theme.strokeWidth,
                                    borderRadius: BorderRadius.circular(8),
                                    fillColor: enabled
                                        ? effectiveThumbColor
                                        : theme.chosenOffColor,
                                    borderColor: enabled
                                        ? theme.borderColor
                                        : theme.disabledTextColor,
                                  ),
                                  fillerType: RoughFilter.solidFiller,
                                ),
                              ),
                            ),
                          Padding(
                            padding: padding,
                            child: Center(
                              child: DefaultTextStyle.merge(
                                style: TextStyle(
                                  color: !enabled
                                      ? theme.disabledTextColor
                                      : i == selectedIndex
                                      ? theme.onColor(effectiveThumbColor)
                                      : theme.textColor,
                                  fontSize: 15,
                                  fontWeight: i == selectedIndex
                                      ? FontWeight.bold
                                      : null,
                                ),
                                child: children[keys[i]]!,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
