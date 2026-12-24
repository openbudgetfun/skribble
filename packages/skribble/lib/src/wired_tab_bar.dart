import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_fit_text.dart';
import 'wired_navigation_indicator.dart';
import 'wired_theme.dart';

/// A tab bar over a hand-drawn underline: the selected tab sits on a marker
/// pill in the theme's `markerColor`, with its label in `onMarkerColor`.
///
/// Each label stays on one line, with an ellipsis when it does not fit, and
/// the underline sits below the labels, clear of their letters. The
/// bar is at least [height] tall and grows with large text, keeping the
/// ink padding between each label and its underline; inside a slot with a
/// fixed height, such as an app bar's `bottom`, it is exactly that tall. Tabs
/// take keyboard focus: the arrow keys move between them and Enter or Space
/// selects one. Screen readers hear each tab as a selectable button, such
/// as `Reviews, tab 2 of 4`.
class WiredTabBar extends HookWidget implements PreferredSizeWidget {
  /// The tab labels, in order.
  final List<String> tabs;

  /// The index of the selected tab.
  final int selectedIndex;

  /// Called with a tab's index when it is tapped or activated.
  final ValueChanged<int>? onTap;

  /// The bar's least height, including its ink line. It is also the
  /// [preferredSize] an app bar's `bottom` slot reserves.
  final double height;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a tab bar from [tabs].
  const WiredTabBar({
    super.key,
    required this.tabs,
    this.selectedIndex = 0,
    this.onTap,
    this.height = 48.0,
    this.semanticLabel,
  });

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      label: semanticLabel ?? 'Tab bar',
      child: Stack(
        children: [
          ConstrainedBox(
            // The tabs reach down over the ink line, which is part of the
            // bar's height, so a finger has all of [preferredSize] to land on.
            constraints: BoxConstraints(minHeight: height),
            // The tallest label sets the row's height, and every tab
            // stretches to it, so their underlines line up.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < tabs.length; i++)
                    Expanded(
                      child: _buildTab(tabs[i], i == selectedIndex, i, theme),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: theme.inkExtent,
            child: IgnorePointer(
              child: WiredCanvas(
                painter: WiredLineBase(
                  strokeWidth: theme.surfaceStrokeWidth,
                  x1: 0,
                  y1: 0,
                  x2: double.infinity,
                  y2: 0,
                  borderColor: theme.surfaceBorderColor(),
                ),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
    String label,
    bool selected,
    int index,
    WiredThemeData theme,
  ) {
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$label, tab ${index + 1} of ${tabs.length}',
      child: WiredActivatable(
        showRing: false,
        onActivate: () => onTap?.call(index),
        // Transparent paint makes the whole cell, not just its letters,
        // respond to a tap.
        child: Container(
          color: const Color(0x00000000),
          // The room the ink line takes at the bottom of the bar.
          padding: EdgeInsets.only(bottom: theme.inkExtent),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Padding(
                    // The marker pill keeps the ink padding around the
                    // label itself, so only a little room is left above and
                    // below it, keeping a one-line bar at its usual height.
                    padding: const EdgeInsets.fromLTRB(4, 2, 4, 3),
                    // The tab's label above already says this, with the
                    // tab's position.
                    // The selected tab sits on a marker pill, the same
                    // selection mark as chips, segments, and navigation.
                    child: ExcludeSemantics(
                      child: WiredNavigationIndicator(
                        visible: selected,
                        color: theme.markerColor,
                        radius: 14,
                        seed: index + 1,
                        padding: kWiredInkPadding,
                        child: WiredFitText(
                          label,
                          style: TextStyle(
                            color: selected
                                ? theme.onMarkerColor
                                : theme.secondaryTextColor,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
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
