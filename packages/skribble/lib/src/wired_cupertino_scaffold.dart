import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A hand-drawn page scaffold, corresponding to `CupertinoPageScaffold`.
///
/// Provides a page with a hand-drawn navigation bar at the top and
/// content below.
class WiredPageScaffold extends HookWidget {
  /// The navigation bar at the top. Typically a `WiredAppBar` or similar.
  final Widget? navigationBar;

  /// The content of the page.
  final Widget child;

  /// Background color. Defaults to the skribble cream background.
  final Color? backgroundColor;

  /// Creates a hand-drawn page scaffold.
  const WiredPageScaffold({
    super.key,
    this.navigationBar,
    required this.child,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return buildWiredElement(
      child: Scaffold(
        backgroundColor:
            backgroundColor ?? theme.fillColor.withValues(alpha: 0.3),
        body: Column(
          children: [
            ?navigationBar,
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// A hand-drawn tab scaffold, corresponding to `CupertinoTabScaffold`.
///
/// Provides a tabbed layout with a hand-drawn bottom tab bar and
/// page content that switches based on the selected tab.
class WiredTabScaffold extends HookWidget {
  /// Tab bar items. Each needs an icon and label.
  final List<WiredTabItem> tabs;

  /// Builder for the page content at each tab index.
  final Widget Function(BuildContext context, int index) tabBuilder;

  /// Initial tab index.
  final int initialIndex;

  /// Creates a hand-drawn tab scaffold.
  const WiredTabScaffold({
    super.key,
    required this.tabs,
    required this.tabBuilder,
    this.initialIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final currentIndex = useState(initialIndex);

    return buildWiredElement(
      child: Scaffold(
        backgroundColor: theme.fillColor.withValues(alpha: 0.3),
        body: IndexedStack(
          index: currentIndex.value,
          children: [
            for (var i = 0; i < tabs.length; i++) tabBuilder(context, i),
          ],
        ),
        bottomNavigationBar: SizedBox(
          height: 64,
          child: Stack(
            children: [
              Positioned.fill(
                child: WiredCanvas(
                  painter: WiredRectangleBase(
                    strokeWidth: theme.surfaceStrokeWidth,
                    fillColor: theme.fillColor,
                    borderColor: theme.surfaceBorderColor(),
                  ),
                  fillerType: RoughFilter.noFiller,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => currentIndex.value = i,
                        behavior: HitTestBehavior.opaque,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              tabs[i].icon,
                              color: currentIndex.value == i
                                  ? theme.borderColor
                                  : theme.textColor.withValues(alpha: 0.5),
                              size: 22,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tabs[i].label,
                              style: TextStyle(
                                fontSize: 11,
                                color: currentIndex.value == i
                                    ? theme.borderColor
                                    : theme.textColor.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tab item definition for [WiredTabScaffold].
class WiredTabItem {
  /// The icon drawn for this tab in the bottom tab bar.
  final IconData icon;

  /// The text shown under [icon] in the bottom tab bar.
  final String label;

  /// Creates a tab item with an [icon] and a [label].
  const WiredTabItem({required this.icon, required this.label});
}
