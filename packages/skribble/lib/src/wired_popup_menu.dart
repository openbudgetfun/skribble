import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'generated/skribble_glyphs.g.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_icon.dart';
import 'wired_menu_paper.dart';
import 'wired_theme.dart';

/// A popup menu item for [WiredPopupMenuButton].
class WiredPopupMenuItem<T> {
  /// The value passed to [WiredPopupMenuButton.onSelected] when this item is
  /// chosen.
  final T value;

  /// The item's content, usually a [Text].
  final Widget child;

  /// Creates a popup menu item.
  const WiredPopupMenuItem({required this.value, required this.child});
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
    return buildWiredElement(
      child: PopupMenuButton<T>(
        icon:
            icon ??
            WiredSvgIcon(
              data: SkribbleGlyphs.moreVertical,
              color: theme.textColor,
            ),
        onSelected: onSelected,
        color: theme.fillColor,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        shape: wiredMenuShape(theme),
        menuPadding: kWiredMenuPadding,
        itemBuilder: (context) => [
          for (final item in items)
            PopupMenuItem<T>(
              value: item.value,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              labelTextStyle: WidgetStatePropertyAll(
                DefaultTextStyle.of(
                  context,
                ).style.copyWith(color: theme.textColor, fontSize: 16),
              ),
              child: _MenuRow(
                theme: theme,
                picked: initialValue != null && item.value == initialValue,
                child: item.child,
              ),
            ),
        ],
      ),
    );
  }
}

/// One item of an open menu, washed with the marker while it is [picked].
class _MenuRow extends HookWidget {
  const _MenuRow({
    required this.theme,
    required this.picked,
    required this.child,
  });

  /// The theme round the button. The menu opens above it, in the navigator.
  final WiredThemeData theme;
  final bool picked;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: picked ? true : null,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 40),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: picked
            ? RoughBoxDecoration(
                drawConfig: theme.drawConfig,
                shape: RoughBoxShape.roundedRectangle,
                borderRadius: BorderRadius.circular(10),
                borderStyle: RoughDrawingStyle(
                  width: theme.strokeWidth,
                  color: theme.borderColor,
                ),
                fillStyle: RoughDrawingStyle(color: theme.markerColor),
                filler: SolidFiller(
                  FillerConfig.build(drawConfig: theme.drawConfig),
                ),
              )
            : null,
        child: DefaultTextStyle.merge(
          style: picked
              ? TextStyle(
                  color: theme.onMarkerColor,
                  fontWeight: FontWeight.bold,
                )
              : null,
          child: child,
        ),
      ),
    );
  }
}
