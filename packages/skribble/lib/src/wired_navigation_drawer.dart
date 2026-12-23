import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_theme.dart';

/// A hand-drawn M3-style navigation drawer with destination items.
///
/// Corresponds to Flutter's [NavigationDrawer]. Provides a list of
/// selectable destinations with hand-drawn selection indicators. Each
/// destination takes keyboard focus and is announced as a selectable
/// button.
class WiredNavigationDrawer extends HookWidget {
  /// The list of destinations to show.
  final List<WiredNavigationDrawerDestination> destinations;

  /// The currently selected destination index.
  final int selectedIndex;

  /// Called when a destination is tapped.
  final ValueChanged<int>? onDestinationSelected;

  /// Optional header widget shown above the destinations.
  final Widget? header;

  /// Width of the drawer.
  final double width;

  /// Creates a navigation drawer. [width] defaults to 304 logical pixels.
  const WiredNavigationDrawer({
    super.key,
    required this.destinations,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.header,
    this.width = 304,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return buildWiredElement(
      child: Drawer(
        width: width,
        backgroundColor: theme.fillColor,
        child: Stack(
          children: [
            // Hand-drawn right border
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: SizedBox(
                width: theme.inkExtent,
                child: WiredCanvas(
                  painter: WiredLineBase(
                    x1: 0,
                    y1: 0,
                    x2: 0,
                    y2: double.infinity,
                    strokeWidth: theme.surfaceStrokeWidth,
                    borderColor: theme.surfaceBorderColor(),
                  ),
                  fillerType: RoughFilter.noFiller,
                ),
              ),
            ),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (header case final h?) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: h,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      itemCount: destinations.length,
                      itemBuilder: (context, index) {
                        final dest = destinations[index];
                        final isSelected = index == selectedIndex;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: _WiredDrawerItem(
                            icon: dest.icon,
                            selectedIcon: dest.selectedIcon,
                            label: dest.label,
                            isSelected: isSelected,
                            onTap: () => onDestinationSelected?.call(index),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A destination item for [WiredNavigationDrawer].
class WiredNavigationDrawerDestination {
  /// <!-- {=dartDestinationIcon|trim|linePrefix:"  /// "} -->
  /// The icon shown when this destination is not selected.
  /// <!-- {/dartDestinationIcon} -->
  final IconData icon;

  /// <!-- {=dartDestinationSelectedIcon|trim|linePrefix:"  /// "} -->
  /// The icon shown when this destination is selected. Defaults to [icon].
  /// <!-- {/dartDestinationSelectedIcon} -->
  final IconData? selectedIcon;

  /// The destination's label, also read by screen readers.
  final String label;

  /// Creates a navigation drawer destination.
  const WiredNavigationDrawerDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
  });
}

class _WiredDrawerItem extends HookWidget {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _WiredDrawerItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: WiredActivatable(
        onActivate: onTap,
        showRing: false,
        // Transparent paint makes the whole row respond to a tap.
        child: ColoredBox(
          color: const Color(0x00000000),
          // At least 48 tall, taller with larger text, and the label always in
          // the middle, clear of the selection's ink.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                // Inside the row, so it is never cut off at the drawer's edge.
                if (!isSelected)
                  const Positioned.fill(
                    child: WiredBacking(
                      radius: 24,
                      gap: -1,
                      child: SizedBox.expand(),
                    ),
                  )
                else
                  Positioned.fill(
                    child: WiredFocusFrame(
                      radius: 24,
                      child: WiredCanvas(
                        washColor: theme.pressedColor(theme.markerColor),
                        painter: WiredRoundedRectangleBase(
                          strokeWidth: theme.strokeWidth,
                          borderRadius: BorderRadius.circular(24),
                          fillColor: theme.markerColor,
                          borderColor: theme.borderColor,
                        ),
                        fillerType: RoughFilter.solidFiller,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      WiredIcon(
                        icon: isSelected ? (selectedIcon ?? icon) : icon,
                        size: wiredIconSize(context, 22),
                        color: isSelected
                            ? theme.onMarkerColor
                            : theme.textColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            color: isSelected
                                ? theme.onMarkerColor
                                : theme.textColor,
                          ),
                        ),
                      ),
                    ],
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
