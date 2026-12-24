import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_base.dart';
import 'wired_bottom_nav.dart';
import 'wired_cupertino_tab_bar.dart';
import 'wired_scaffold.dart';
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
    return WiredPageLettering(
      child: buildWiredElement(
        child: Scaffold(
          backgroundColor: backgroundColor ?? theme.paperBackgroundColor,
          body: Column(
            children: [
              ?navigationBar,
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// A hand-drawn tab scaffold, corresponding to `CupertinoTabScaffold`.
///
/// Provides a tabbed layout with a [WiredCupertinoTabBar] at its foot and
/// page content that switches with the selected tab. The open tab's icon sits
/// on a marker pill, as in every skribble navigation bar.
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

    return WiredPageLettering(
      child: buildWiredElement(
        child: Scaffold(
          backgroundColor: theme.paperBackgroundColor,
          body: IndexedStack(
            index: currentIndex.value,
            children: [
              for (var i = 0; i < tabs.length; i++) tabBuilder(context, i),
            ],
          ),
          bottomNavigationBar: WiredCupertinoTabBar.destinations(
            items: [
              for (final tab in tabs)
                WiredBottomNavItem(icon: tab.icon, label: tab.label),
            ],
            currentIndex: currentIndex.value,
            onTap: (index) => currentIndex.value = index,
            iconSize: 22,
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
