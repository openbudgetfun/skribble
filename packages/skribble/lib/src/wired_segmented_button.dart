import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_segment_wash.dart';
import 'wired_theme.dart';

/// A segment in a segmented button.
class WiredButtonSegment<T> {
  /// The value this segment selects.
  final T value;

  /// The segment's label, written in the theme's text colour.
  final Widget label;

  /// An optional icon drawn before [label].
  final IconData? icon;

  /// Creates a segment for a [WiredSegmentedButton].
  const WiredButtonSegment({
    required this.value,
    required this.label,
    this.icon,
  });
}

/// A segmented button with hand-drawn connected rounded rectangles.
///
/// Each segment is its own focusable button that reports whether it is
/// selected and activates with a tap, Enter, or Space.
class WiredSegmentedButton<T> extends HookWidget {
  /// The segments, in reading order.
  final List<WiredButtonSegment<T>> segments;

  /// The values of the selected segments.
  final Set<T> selected;

  /// Called with the new selection when a segment is activated. Null
  /// disables every segment and removes them from focus traversal.
  final void Function(Set<T>)? onSelectionChanged;

  /// Whether more than one segment can be selected at once. When false,
  /// activating a segment selects only that segment.
  final bool multiSelectionEnabled;

  /// Whether the segments share the full width equally. By default each is
  /// as wide as its label. An expanded button needs a bounded width, and
  /// shrinks a label that is too long for its share.
  final bool expanded;

  /// Creates a segmented button.
  const WiredSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    this.onSelectionChanged,
    this.multiSelectionEnabled = false,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final outline = onSelectionChanged == null
        ? theme.disabledBorderColor
        : theme.controlBorderColor;
    return buildWiredElement(
      // At least a button's height, and taller when the labels are.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kWiredButtonHeight),
        child: IntrinsicHeight(
          child: Stack(
            children: [
              if (onSelectionChanged != null)
                const Positioned.fill(child: WiredSegmentPaper()),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, segment) in segments.indexed)
                    if (expanded)
                      Expanded(
                        child: _buildSegment(
                          context,
                          segment,
                          theme,
                          i,
                          outline,
                        ),
                      )
                    else
                      _buildSegment(context, segment, theme, i, outline),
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
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context,
    WiredButtonSegment<T> segment,
    WiredThemeData theme,
    int index,
    Color outline,
  ) {
    final isSelected = selected.contains(segment.value);
    final onChanged = onSelectionChanged;
    final VoidCallback? onActivate = onChanged == null
        ? null
        : () {
            final newSelection = Set<T>.from(selected);
            if (multiSelectionEnabled) {
              if (isSelected) {
                newSelection.remove(segment.value);
              } else {
                newSelection.add(segment.value);
              }
            } else {
              newSelection
                ..clear()
                ..add(segment.value);
            }

            onChanged(newSelection);
          };
    final ink = onActivate == null
        ? theme.disabledTextColor
        : isSelected
        ? theme.onMarkerColor
        : theme.idleLabelColor;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: !multiSelectionEnabled,
      enabled: onActivate != null,
      child: WiredActivatable(
        onActivate: onActivate,
        // Inside the segment, so it never crosses into the next one.
        ringRadius: 8,
        ringGap: kWiredInsideRingGap,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // A marker wash, like a selected toggle button: hachure lines
            // ran straight through the label and hid it.
            Positioned.fill(
              child: WiredSegmentWash(
                color: !isSelected
                    ? null
                    : onActivate == null
                    ? theme.chosenOffColor
                    : theme.markerColor,
                isFirst: index == 0,
                isLast: index == segments.length - 1,
                enabled: onActivate != null,
                outline: !isSelected
                    ? null
                    : onActivate == null
                    ? theme.disabledTextColor
                    : theme.borderColor,
              ),
            ),
            // A selected segment's own outline takes the join's place.
            if (index > 0 &&
                !isSelected &&
                !selected.contains(segments[index - 1].value))
              PositionedDirectional(
                // Centred on the join between this segment and the last.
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
                    borderColor: outline,
                  ),
                  fillerType: RoughFilter.noFiller,
                ),
              ),
            Padding(
              padding: kWiredButtonPadding,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: ink,
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (segment.icon != null) ...[
                      WiredIcon(
                        icon: segment.icon!,
                        size: wiredIconSize(context, 18),
                        color: isSelected || onActivate == null
                            ? ink
                            : theme.textColor,
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (expanded)
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: segment.label,
                        ),
                      )
                    else
                      segment.label,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
