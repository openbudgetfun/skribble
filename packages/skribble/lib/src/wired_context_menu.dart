import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_base.dart';
import 'wired_icon.dart';
import 'wired_menu_sheet.dart';
import 'wired_theme.dart';

/// A hand-drawn context menu, corresponding to `CupertinoContextMenu`.
///
/// Long-pressing [child], or right-clicking it with a mouse, opens a menu of
/// [actions] on the theme's paper, below the child, or above it when there is
/// no room below. While something in the child has keyboard focus, the menu key
/// and Shift+F10 open it too, so give the child a focusable control. The menu is a
/// modal route: it stays inside the screen's safe area, traps focus, and
/// closes on a tap outside it, the Escape key, or the system back gesture.
/// Activating an action closes the menu, then calls its
/// [WiredContextMenuAction.onPressed].
class WiredContextMenu extends HookWidget {
  /// The widget that triggers the context menu on long press.
  final Widget child;

  /// The action items shown in the context menu.
  final List<WiredContextMenuAction> actions;

  /// Name of the open menu for screen readers. Defaults to `Menu`.
  final String? semanticLabel;

  /// Creates a context menu that opens [actions] when [child] is
  /// long-pressed.
  const WiredContextMenu({
    super.key,
    required this.child,
    required this.actions,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    void open() => _showMenu(context);
    return buildWiredElement(
      // While something in the child has focus, the keys that open a context
      // menu open this one.
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.contextMenu): open,
          const SingleActivator(LogicalKeyboardKey.f10, shift: true): open,
        },
        child: GestureDetector(
          onLongPress: open,
          // A right-click or a two-finger trackpad tap on desktop and web.
          onSecondaryTap: open,
          child: child,
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    // The long-press can land after the widget has been unmounted; there is
    // nothing to anchor a menu to in that case.
    if (!context.mounted) return;
    unawaited(
      showWiredMenu<void>(
        context: context,
        semanticLabel: semanticLabel ?? 'Menu',
        scrim: true,
        gap: 8,
        rows: (context) => [
          for (final (index, action) in actions.indexed) ...[
            // A line keeps the actions that destroy something apart.
            if (index > 0 &&
                action.isDestructive &&
                !actions[index - 1].isDestructive)
              const WiredMenuRule(),
            _row(context, action, autofocus: index == 0),
          ],
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    WiredContextMenuAction action, {
    required bool autofocus,
  }) {
    final theme = WiredTheme.of(context);
    final ink = action.isDestructive ? theme.errorColor : theme.textColor;
    return WiredMenuRow(
      autofocus: autofocus,
      color: ink,
      leading: switch (action.icon) {
        null => null,
        final icon => WiredIcon(icon: icon, size: 20, color: ink),
      },
      onActivate: () {
        Navigator.of(context).pop();
        action.onPressed?.call();
      },
      child: Text(action.label),
    );
  }
}

/// An action item for [WiredContextMenu].
class WiredContextMenuAction {
  /// The item's label.
  final String label;

  /// Optional icon shown before [label].
  final IconData? icon;

  /// Called after the menu closes when the item is activated.
  final VoidCallback? onPressed;

  /// Whether the action destroys something, drawn in the theme's
  /// `errorColor`.
  final bool isDestructive;

  /// Creates a context menu action.
  const WiredContextMenuAction({
    required this.label,
    this.icon,
    this.onPressed,
    this.isDestructive = false,
  });
}
