import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'generated/skribble_glyphs.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_icon.dart';
import 'wired_menu_paper.dart';
import 'wired_theme.dart';

/// A hand-drawn menu bar with sketchy borders.
///
/// Wraps Flutter's [MenuBar] to provide a hand-drawn aesthetic.
class WiredMenuBar extends HookWidget {
  /// The menu items to display (typically [WiredSubmenuButton] or
  /// [WiredMenuItemButton]).
  final List<Widget> children;

  /// Padding around the menu bar content.
  final EdgeInsets padding;

  /// Creates a hand-drawn menu bar, 48 logical pixels tall.
  const WiredMenuBar({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return buildWiredElement(
      child: SizedBox(
        height: 48,
        child: Stack(
          children: [
            Positioned.fill(
              child: WiredCanvas(
                painter: WiredRoundedRectangleBase(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(kSkribbleRadiusInput),
                  ),
                  strokeWidth: theme.surfaceStrokeWidth,
                  fillColor: theme.fillColor,
                  borderColor: theme.surfaceBorderColor(),
                ),
                fillerType: RoughFilter.solidFiller,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: MenuBar(
                    style: MenuStyle(
                      backgroundColor: WidgetStateProperty.all(
                        Colors.transparent,
                      ),
                      elevation: WidgetStateProperty.all(0),
                      padding: WidgetStateProperty.all(padding),
                    ),
                    children: children,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A hand-drawn submenu button for use in [WiredMenuBar].
class WiredSubmenuButton extends HookWidget {
  /// The button label shown in the menu bar.
  final Widget child;

  /// The items shown when the submenu opens, typically
  /// [WiredMenuItemButton]s.
  final List<Widget> menuChildren;

  /// Creates a submenu button.
  const WiredSubmenuButton({
    super.key,
    required this.child,
    required this.menuChildren,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return SubmenuButton(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(theme.textColor),
      ),
      menuStyle: _menuPaper(theme),
      menuChildren: menuChildren,
      child: child,
    );
  }
}

/// A hand-drawn menu item button for use inside [WiredSubmenuButton].
class WiredMenuItemButton extends HookWidget {
  /// The item label.
  final Widget child;

  /// Called when the item is activated. When null, the item is disabled.
  final VoidCallback? onPressed;

  /// An optional widget shown before [child].
  final Widget? leadingIcon;

  /// Creates a menu item button.
  const WiredMenuItemButton({
    super.key,
    required this.child,
    this.onPressed,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return MenuItemButton(
      onPressed: onPressed,
      leadingIcon: leadingIcon,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(theme.textColor),
      ),
      child: child,
    );
  }
}

/// A menu item showing a hand-drawn checkbox as its leading icon.
///
/// Mirrors Material's `CheckboxMenuButton`: the item toggles [value] when
/// activated. By default the menu stays open after activation
/// ([closeOnActivate] defaults to `false`) so users can flip several
/// options in a row.
///
/// ```dart
/// WiredCheckboxMenuButton(
///   value: starred,
///   onChanged: (v) => setState(() => starred = v ?? false),
///   child: const Text('Starred'),
/// )
/// ```
class WiredCheckboxMenuButton extends HookWidget {
  /// Current checked state. `null` is the indeterminate (tristate) state.
  final bool? value;

  /// Whether `null` values are allowed. Defaults to `false`.
  final bool tristate;

  /// Called when the item is activated with the next checked state.
  final ValueChanged<bool?>? onChanged;

  /// Whether tapping the item closes the containing menu.
  final bool closeOnActivate;

  /// The item label.
  final Widget child;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a checkbox menu item.
  const WiredCheckboxMenuButton({
    super.key,
    required this.value,
    required this.child,
    this.tristate = false,
    this.onChanged,
    this.closeOnActivate = false,
    this.semanticLabel,
  });

  /// Computes the next checked state following Material's tristate cycle.
  bool? get _nextValue {
    switch (value) {
      case null:
        return true;
      case true:
        return tristate ? null : false;
      case false:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return MenuItemButton(
      onPressed: onChanged == null ? null : () => onChanged!(_nextValue),
      leadingIcon: _WiredMenuCheckboxIcon(
        tristate: tristate,
        value: value,
        semanticLabel: semanticLabel,
      ),
      closeOnActivate: closeOnActivate,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(theme.textColor),
      ),
      child: child,
    );
  }
}

/// A menu item showing a hand-drawn radio button as its leading icon.
///
/// Mirrors Material's `RadioMenuButton`: the item selects [value] within
/// [groupValue] when activated, and the menu closes after activation so
/// selection feels immediate (set [closeOnActivate] to `false` to keep
/// the menu open for reviewing a set of options).
///
/// ```dart
/// WiredRadioMenuButton<String>(
///   value: 'light',
///   groupValue: theme,
///   onChanged: (v) => setState(() => theme = v),
///   closeOnActivate: true,
///   child: const Text('Light'),
/// )
/// ```
class WiredRadioMenuButton<T> extends HookWidget {
  /// Value this item represents.
  final T value;

  /// Currently selected value of the radio group.
  final T? groupValue;

  /// Called with [value] when the item is activated, or with `null` when
  /// [toggleable] is set and the item was already selected.
  final ValueChanged<T?>? onChanged;

  /// Whether an already-selected item can be deselected (activated with
  /// `null`). Defaults to `false`.
  final bool toggleable;

  /// Whether tapping the item closes the containing menu.
  final bool closeOnActivate;

  /// The item label.
  final Widget child;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a radio menu item.
  const WiredRadioMenuButton({
    super.key,
    required this.value,
    required this.groupValue,
    required this.child,
    this.onChanged,
    this.toggleable = false,
    this.closeOnActivate = true,
    this.semanticLabel,
  });

  /// Whether the radio in this item is currently selected.
  bool get _selected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return MenuItemButton(
      onPressed: onChanged == null
          ? null
          : () {
              final wasSelected = toggleable && _selected;
              onChanged!(wasSelected ? null : value);
            },
      leadingIcon: _WiredMenuRadioIcon<T>(
        value: value,
        groupValue: groupValue,
        semanticLabel: semanticLabel,
      ),
      closeOnActivate: closeOnActivate,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all(theme.textColor),
      ),
      child: child,
    );
  }
}

/// Controlled hand-drawn checkbox icon for [WiredCheckboxMenuButton].
///
/// Reuses the visual language of `WiredCheckbox` — a rough rectangle
/// with a transparent scaled Material checkbox inside — but is fully
/// controlled by [value] (no internal state) so the menu item can drive it.
class _WiredMenuCheckboxIcon extends HookWidget {
  const _WiredMenuCheckboxIcon({
    required this.value,
    required this.tristate,
    this.semanticLabel,
  });

  final bool? value;
  final bool tristate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      label: semanticLabel,
      checked: value ?? false,
      child: buildWiredElement(
        child: Container(
          padding: EdgeInsets.zero,
          height: 20.0,
          width: 27.0,
          decoration: RoughBoxDecoration(
            progress: WiredDrawTransition.progressOf(context),
            pressure: WiredInkResponse.pressureOf(context),
            drawConfig: theme.drawConfig,
            shape: RoughBoxShape.rectangle,
            borderStyle: RoughDrawingStyle(
              width: theme.strokeWidth,
              color: theme.borderColor,
            ),
          ),
          child: SizedBox(
            height: double.infinity,
            child: Transform.scale(
              scale: 1.1,
              child: Checkbox(
                fillColor: WidgetStateProperty.all(Colors.transparent),
                checkColor: theme.borderColor,
                tristate: tristate,
                value: value,
                onChanged: null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Controlled hand-drawn radio icon for [WiredRadioMenuButton].
///
/// Reuses the visual language of `WiredRadio` — a rough circle with a
/// hachure-filled selected state — but is fully controlled by
/// [groupValue]/[value] (no internal state or gestures).
class _WiredMenuRadioIcon<T> extends HookWidget {
  const _WiredMenuRadioIcon({
    required this.value,
    required this.groupValue,
    this.semanticLabel,
  });

  final T value;
  final T? groupValue;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final isSelected = value == groupValue;
    return Semantics(
      label: semanticLabel,
      checked: isSelected,
      child: buildWiredElement(
        child: SizedBox(
          height: 24,
          width: 32,
          child: Stack(
            alignment: Alignment.center,
            children: [
              WiredCanvas(
                painter: WiredCircleBase(
                  strokeWidth: theme.strokeWidth,
                  diameterRatio: 0.9,
                  borderColor: theme.borderColor,
                ),
                fillerType: RoughFilter.noFiller,
              ),
              if (isSelected)
                SizedBox(
                  height: 12,
                  width: 12,
                  child: WiredCanvas(
                    painter: WiredCircleBase(
                      strokeWidth: theme.strokeWidth,
                      diameterRatio: 0.85,
                      fillColor: theme.textColor,
                      borderColor: theme.borderColor,
                    ),
                    fillerType: RoughFilter.hachureFiller,
                    fillerConfig: FillerConfig.build(hachureGap: 1.0),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A hand-drawn dropdown menu with sketchy borders.
///
/// Wraps Flutter's [DropdownMenu] with hand-drawn borders.
class WiredDropdownMenu<T> extends HookWidget {
  /// See [DropdownMenu.dropdownMenuEntries].
  final List<DropdownMenuEntry<T>> dropdownMenuEntries;

  /// See [DropdownMenu.initialSelection].
  final T? initialSelection;

  /// See [DropdownMenu.onSelected].
  final ValueChanged<T?>? onSelected;

  /// See [DropdownMenu.hintText].
  final String? hintText;

  /// Text for the field's floating label, shown as a [Text]. Null shows no
  /// label.
  final String? label;

  /// See [DropdownMenu.width].
  final double? width;

  /// Creates a hand-drawn dropdown menu.
  const WiredDropdownMenu({
    super.key,
    required this.dropdownMenuEntries,
    this.initialSelection,
    this.onSelected,
    this.hintText,
    this.label,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final chevron = WiredSvgIcon(
      data: SkribbleGlyphs.chevronDown,
      color: theme.textColor,
    );
    return buildWiredElement(
      child: Stack(
        children: [
          Positioned.fill(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                borderRadius: const BorderRadius.all(
                  Radius.circular(kSkribbleRadiusInput),
                ),
                strokeWidth: theme.controlStrokeWidth,
                fillColor: theme.fillColor,
                borderColor: theme.controlBorderColor,
              ),
              fillerType: RoughFilter.solidFiller,
            ),
          ),
          DropdownMenu<T>(
            dropdownMenuEntries: dropdownMenuEntries,
            initialSelection: initialSelection,
            onSelected: onSelected,
            hintText: hintText,
            label: label != null ? Text(label!) : null,
            width: width,
            trailingIcon: chevron,
            selectedTrailingIcon: Transform.flip(flipY: true, child: chevron),
            menuStyle: _menuPaper(theme),
            inputDecorationTheme: InputDecorationTheme(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              hintStyle: TextStyle(color: theme.disabledTextColor),
              // The text starts where a WiredInput's and a WiredCombo's does.
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sheet of paper a menu opens on.
MenuStyle _menuPaper(WiredThemeData theme) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(theme.fillColor),
  surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
  elevation: const WidgetStatePropertyAll(0),
  shape: WidgetStatePropertyAll(wiredMenuShape(theme)),
  padding: const WidgetStatePropertyAll(kWiredMenuPadding),
);
