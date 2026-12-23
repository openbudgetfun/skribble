import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_bottom_nav.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_navigation_indicator.dart';
import 'wired_theme.dart';

/// A hand-drawn tab bar corresponding to Flutter's [CupertinoTabBar].
///
/// Provides the same API as [CupertinoTabBar] with a sketchy hand-drawn
/// top border and selection indicator.
class WiredCupertinoTabBar extends HookWidget {
  /// The tab items. Should have at least two items.
  final List<BottomNavigationBarItem> items;

  /// The currently selected tab index.
  final int currentIndex;

  /// Called with a tab's index when it is tapped or activated with Enter or
  /// Space. Null disables the tabs.
  final ValueChanged<int>? onTap;

  /// The selected tab's label colour. Null uses the theme's ink.
  ///
  /// The selected icon sits on a marker wash (`markerColor`), like every
  /// skribble navigation control, and takes its contrasting ink.
  final Color? activeColor;

  /// The colour of unselected icons and labels. Null uses the theme's
  /// `secondaryTextColor`, a softer ink.
  final Color? inactiveColor;

  /// The wash behind the selected icon. Null uses the theme's `markerColor`.
  final Color? indicatorColor;

  /// Background color of the tab bar.
  final Color? backgroundColor;

  /// The least height of the tab bar, above the bottom safe area: 74 by
  /// default, room for the selected tab's marker pill and its label. The bar
  /// grows past it when larger text needs the room.
  final double height;

  /// The size of tab bar icons.
  final double iconSize;

  /// Creates a hand-drawn tab bar.
  const WiredCupertinoTabBar({
    super.key,
    required this.items,
    this.currentIndex = 0,
    this.onTap,
    this.activeColor,
    this.inactiveColor,
    this.indicatorColor,
    this.backgroundColor,
    this.height = 74,
    this.iconSize = 26,
  });

  /// Creates tabs from skribble's icon-and-label destinations.
  /// [items] must contain at least two destinations.
  factory WiredCupertinoTabBar.destinations({
    Key? key,
    required List<WiredBottomNavItem> items,
    int currentIndex = 0,
    ValueChanged<int>? onTap,
    Color? activeColor,
    Color? inactiveColor,
    Color? indicatorColor,
    Color? backgroundColor,
    double height = 74,
    double iconSize = 26,
  }) => WiredCupertinoTabBar(
    key: key,
    items: [
      for (final item in items)
        BottomNavigationBarItem(
          icon: WiredIcon(icon: item.icon),
          label: item.label,
        ),
    ],
    currentIndex: currentIndex,
    onTap: onTap,
    activeColor: activeColor,
    inactiveColor: inactiveColor,
    indicatorColor: indicatorColor,
    backgroundColor: backgroundColor,
    height: height,
    iconSize: iconSize,
  );

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final bgColor = backgroundColor ?? theme.paperBackgroundColor;

    return buildWiredElement(
      // The background reaches down through the bottom safe area.
      child: ColoredBox(
        color: bgColor,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          child: Stack(
            children: [
              // Top border line (sketchy)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: theme.inkExtent,
                child: WiredCanvas(
                  painter: WiredLineBase(
                    strokeWidth: theme.surfaceStrokeWidth,
                    x1: 0,
                    y1: 1,
                    x2: double.maxFinite,
                    y2: 1,
                    borderColor: theme.surfaceBorderColor(),
                  ),
                  fillerType: RoughFilter.noFiller,
                ),
              ),
              // Tab items. The bar is at least [height] tall and grows with
              // larger text instead of overflowing.
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: Semantics(
                            container: true,
                            button: true,
                            selected: i == currentIndex,
                            inMutuallyExclusiveGroup: true,
                            enabled: onTap != null,
                            child: WiredActivatable(
                              showRing: false,
                              onActivate: onTap == null
                                  ? null
                                  : () => onTap!(i),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                child: _buildTabItem(context, i, theme),
                              ),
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
      ),
    );
  }

  Widget _buildTabItem(BuildContext context, int index, WiredThemeData theme) {
    final selected = index == currentIndex;
    final wash = indicatorColor ?? theme.markerColor;
    final labelColor = selected
        ? (activeColor ?? theme.textColor)
        : (inactiveColor ?? theme.secondaryTextColor);
    final iconColor = selected
        ? theme.onColor(wash)
        : (inactiveColor ?? theme.textColor);
    final item = items[index];
    final icon = selected ? item.activeIcon : item.icon;
    final grown = wiredControlSize(context, iconSize);
    final marker = wiredMarkerPill(context);
    final pill = Size(marker.width, math.max(marker.height, grown + 10));

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Within a pixel of the room WiredNavigationBar leaves under its line.
        const SizedBox(height: 11),
        // The same marker pill as WiredNavigationBar's, or a taller one round
        // a larger icon.
        WiredDestinationRing(
          children: [
            WiredNavigationIndicator(
              showRing: false,
              visible: selected,
              color: wash,
              width: pill.width,
              height: pill.height,
              radius: pill.height / 2,
              seed: index + 1,
              child: IconTheme(
                data: IconThemeData(color: iconColor, size: grown),
                child: icon,
              ),
            ),
            if (item.label != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  item.label!,
                  style: TextStyle(
                    fontSize: 14,
                    color: labelColor,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
