import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'generated/skribble_glyphs.g.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_icon.dart';
import 'wired_menu_sheet.dart';
import 'wired_theme.dart';

/// A popup menu item for [WiredPopupMenuButton].
class WiredPopupMenuItem<T> {
  /// The value passed to [WiredPopupMenuButton.onSelected] when this item is
  /// chosen.
  final T value;

  /// The item's content, usually a [Text].
  final Widget child;

  /// Whether choosing it destroys something. It is written in the theme's
  /// `errorColor`, under a line that keeps it apart from the items before it.
  final bool isDestructive;

  /// Creates a popup menu item.
  const WiredPopupMenuItem({
    required this.value,
    required this.child,
    this.isDestructive = false,
  });
}

/// A popup menu button with hand-drawn menu items.
class WiredPopupMenuButton<T> extends HookWidget {
  /// The items shown in the menu, in order.
  final List<WiredPopupMenuItem<T>> items;

  /// The current choice. The item with this value is marked with the theme's
  /// highlighter when the menu opens. Mirrors Material's
  /// `PopupMenuButton.initialValue`.
  final T? initialValue;

  /// Called with the chosen item's [WiredPopupMenuItem.value].
  final void Function(T)? onSelected;

  /// The button's icon. Defaults to a hand-drawn vertical ellipsis.
  final Widget? icon;

  /// Creates a popup menu button for [items].
  const WiredPopupMenuButton({
    super.key,
    required this.items,
    this.initialValue,
    this.onSelected,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final open = useState(false);

    Future<void> show() async {
      open.value = true;
      final picked = await showWiredMenu<WiredPopupMenuItem<T>>(
        context: context,
        semanticLabel: 'Menu',
        alignEnd: _nearEnd(context),
        gap: 0,
        rows: (context) => [
          for (final (index, item) in items.indexed) ...[
            if (index > 0 &&
                item.isDestructive &&
                !items[index - 1].isDestructive)
              const WiredMenuRule(),
            WiredMenuRow(
              color: item.isDestructive
                  ? WiredTheme.of(context).errorColor
                  : null,
              picked: initialValue != null && item.value == initialValue,
              autofocus: initialValue == null
                  ? index == 0
                  : item.value == initialValue,
              onActivate: () => Navigator.of(context).pop(item),
              child: item.child,
            ),
          ],
        ],
      );
      if (context.mounted) open.value = false;
      if (picked != null) onSelected?.call(picked.value);
    }

    return buildWiredElement(
      child: Semantics(
        container: true,
        button: true,
        expanded: open.value,
        label: 'Show menu',
        child: WiredActivatable(
          onActivate: () => unawaited(show()),
          showRing: false,
          child: SizedBox.square(
            dimension: 48,
            // A round piece of paper, as behind a WiredIconButton.
            child: WiredBacking(
              radius: 20,
              margin: const EdgeInsets.all(4),
              gap: -1,
              child: Center(
                child:
                    icon ??
                    WiredSvgIcon(
                      data: SkribbleGlyphs.moreVertical,
                      color: theme.textColor,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Whether the button sits in the later half of the screen, where a menu
  /// lines up with the button's end instead of its start.
  bool _nearEnd(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return false;
    final middle = box.localToGlobal(box.size.center(Offset.zero)).dx;
    final later = middle > MediaQuery.sizeOf(context).width / 2;
    return later == (Directionality.of(context) == TextDirection.ltr);
  }
}
