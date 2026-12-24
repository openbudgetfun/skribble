import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'generated/skribble_glyphs.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_button_base.dart';
import 'wired_focus_frame.dart';
import 'wired_host_states.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_menu_paper.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// A hand-drawn menu bar with sketchy borders.
///
/// Wraps Flutter's [MenuBar] to provide a hand-drawn aesthetic.
///
/// The bar is one stop for Tab. The left and right arrows move along it, and
/// Enter, Space, or the down arrow opens the menu that the focus ring is on.
/// Escape closes a menu and puts the ring back.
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
    // The place on the bar that the keyboard is on, or null while it is
    // elsewhere, and the one it goes back to.
    final cursor = useState<int?>(null);
    final last = useRef(0);
    final slots = useMemoized(
      () => [
        for (var i = 0; i < children.length; i++)
          _BarSlot(onOpen: () => last.value = i),
      ],
      [children.length],
    );

    KeyEventResult onKey(FocusNode node, KeyEvent event) {
      final on = cursor.value;
      // An open menu has keys of its own.
      if (event is KeyUpEvent || !node.hasPrimaryFocus || on == null) {
        return KeyEventResult.ignored;
      }
      final key = event.logicalKey;
      final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
      final step = switch (key) {
        LogicalKeyboardKey.arrowLeft => -forward,
        LogicalKeyboardKey.arrowRight => forward,
        _ => null,
      };
      if (step != null) {
        last.value = cursor.value = (on + step) % children.length;
        return KeyEventResult.handled;
      }
      if (event is KeyDownEvent &&
          (key == LogicalKeyboardKey.enter ||
              key == LogicalKeyboardKey.space ||
              key == LogicalKeyboardKey.arrowDown)) {
        slots[on].activate();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }

    final node = useFocusNode(
      debugLabel: 'WiredMenuBar',
      canRequestFocus: children.isNotEmpty,
    );
    useEffect(() {
      void follow() => cursor.value = node.hasPrimaryFocus
          ? math.min(last.value, children.length - 1)
          : null;
      node.addListener(follow);
      return () => node.removeListener(follow);
    }, [node, children.length]);

    return buildWiredElement(
      child: Focus(
        focusNode: node,
        // Each place on the bar says for itself whether it has the focus.
        includeSemantics: false,
        onKeyEvent: onKey,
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
                        shape: WidgetStateProperty.all(
                          const RoundedRectangleBorder(),
                        ),
                        padding: WidgetStateProperty.all(padding),
                      ),
                      children: [
                        for (final (index, child) in children.indexed)
                          _BarPlace(
                            slot: slots[index],
                            focused: cursor.value == index,
                            child: child,
                          ),
                      ],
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

/// What the keyboard needs to know about one place on a [WiredMenuBar].
class _BarSlot {
  _BarSlot({required this.onOpen});

  /// Opens and closes the menu there.
  final MenuController controller = MenuController();

  /// Called as that menu opens, from the keyboard or not.
  final VoidCallback onOpen;

  /// Set by a button that does something other than open a menu.
  VoidCallback? onPressed;

  /// Whether that button is there in place of a menu.
  bool isItem = false;

  void activate() => isItem ? onPressed?.call() : controller.open();
}

/// Hands its [slot] to the button at one place on a [WiredMenuBar], and draws
/// the focus ring round it.
class _BarPlace extends StatelessWidget {
  const _BarPlace({
    required this.slot,
    required this.focused,
    required this.child,
  });

  final _BarSlot slot;
  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) => _BarSlotScope(
    slot: slot,
    child: WiredFocusFrame(
      focused: focused,
      radius: 14,
      // Between the bar's own lines.
      gap: kWiredInsideRingGap,
      child: MergeSemantics(
        child: Semantics(focusable: true, focused: focused, child: child),
      ),
    ),
  );
}

/// The [_BarSlot] of the button below. The menus it opens have none.
class _BarSlotScope extends InheritedWidget {
  const _BarSlotScope({required this.slot, required super.child});

  final _BarSlot? slot;

  static _BarSlot? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarSlotScope>()?.slot;

  @override
  bool updateShouldNotify(_BarSlotScope old) => slot != old.slot;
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
    final paper = WiredThemeScope.paperOf(context);
    final slot = _BarSlotScope.of(context)?..isItem = false;
    return SubmenuButton(
      controller: slot?.controller,
      onOpen: slot?.onOpen,
      style: _menuRow(theme, onBar: true),
      menuStyle: _menuPaper(paper),
      menuChildren: [
        for (final child in menuChildren)
          _BarSlotScope(
            slot: null,
            child: WiredThemeScope(data: paper, child: child),
          ),
      ],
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
    _BarSlotScope.of(context)
      ?..isItem = true
      ..onPressed = onPressed;
    return MenuItemButton(
      onPressed: onPressed,
      leadingIcon: leadingIcon,
      style: _menuRow(theme),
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
        enabled: onChanged != null,
        semanticLabel: semanticLabel,
      ),
      closeOnActivate: closeOnActivate,
      style: _menuRow(theme),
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
        enabled: onChanged != null,
        semanticLabel: semanticLabel,
      ),
      closeOnActivate: closeOnActivate,
      style: _menuRow(theme),
      child: child,
    );
  }
}

/// Controlled hand-drawn checkbox icon for [WiredCheckboxMenuButton].
///
/// Reuses the visual language of `WiredCheckbox`, which fills with the
/// theme's active wash once checked, but is fully controlled by [value] (no
/// internal state) so the menu item can drive it.
class _WiredMenuCheckboxIcon extends HookWidget {
  const _WiredMenuCheckboxIcon({
    required this.value,
    required this.tristate,
    required this.enabled,
    this.semanticLabel,
  });

  final bool? value;
  final bool tristate;
  final bool enabled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // A tristate box holding null is marked too, with a dash.
    final marked = value ?? true;
    final ink = _menuMarkInk(theme, marked: marked, enabled: enabled);
    return Semantics(
      label: semanticLabel,
      checked: value ?? false,
      child: buildWiredElement(
        child: Container(
          padding: EdgeInsets.zero,
          height: 24.0,
          width: 24.0,
          decoration: RoughBoxDecoration(
            progress: WiredDrawTransition.progressOf(context),
            pressure: WiredInkResponse.pressureOf(context),
            drawConfig: theme.drawConfig,
            shape: RoughBoxShape.roundedRectangle,
            // Tighter than a full-size checkbox's corners, so a small one
            // is not mistaken for a radio.
            borderRadius: BorderRadius.circular(kSkribbleRadiusCheckbox / 2),
            color: marked && enabled ? theme.activeColor : null,
            borderStyle: RoughDrawingStyle(
              width: marked ? theme.strokeWidth : theme.controlStrokeWidth,
              color: ink,
            ),
          ),
          child: SizedBox(
            height: double.infinity,
            child: Transform.scale(
              scale: 1.1,
              child: Checkbox(
                // The box is drawn above, so Material's own has no edge in any
                // state, whatever an app's theme gives its checkboxes.
                side: WidgetStateBorderSide.resolveWith((_) => BorderSide.none),
                shape: const RoundedRectangleBorder(),
                fillColor: WidgetStateProperty.all(Colors.transparent),
                checkColor: marked && enabled ? theme.onActiveColor : ink,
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

/// The ink of a menu item's checkbox or radio: the full pen's when [marked],
/// the control pen's when idle, and muted when the item is disabled.
Color _menuMarkInk(
  WiredThemeData theme, {
  required bool marked,
  required bool enabled,
}) => !enabled
    ? theme.disabledTextColor
    : marked
    ? theme.borderColor
    : theme.controlBorderColor;

/// Controlled hand-drawn radio icon for [WiredRadioMenuButton].
///
/// Reuses the visual language of `WiredRadio`, which fills with the theme's
/// active wash once selected, but is fully controlled by
/// [groupValue]/[value] (no internal state or gestures).
class _WiredMenuRadioIcon<T> extends HookWidget {
  const _WiredMenuRadioIcon({
    required this.value,
    required this.groupValue,
    required this.enabled,
    this.semanticLabel,
  });

  final T value;
  final T? groupValue;
  final bool enabled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final isSelected = value == groupValue;
    final dotInk = enabled ? theme.onActiveColor : theme.disabledTextColor;
    return Semantics(
      label: semanticLabel,
      checked: isSelected,
      child: buildWiredElement(
        child: SizedBox(
          height: 24,
          width: 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              WiredCanvas(
                painter: WiredCircleBase(
                  strokeWidth: isSelected
                      ? theme.strokeWidth
                      : theme.controlStrokeWidth,
                  diameterRatio: 0.9,
                  fillColor: theme.activeColor,
                  borderColor: _menuMarkInk(
                    theme,
                    marked: isSelected,
                    enabled: enabled,
                  ),
                ),
                fillerType: isSelected && enabled
                    ? RoughFilter.solidFiller
                    : RoughFilter.noFiller,
              ),
              if (isSelected)
                SizedBox(
                  height: 12,
                  width: 12,
                  child: WiredCanvas(
                    painter: WiredCircleBase(
                      strokeWidth: theme.strokeWidth,
                      diameterRatio: 0.7,
                      fillColor: dotInk,
                      borderColor: dotInk,
                    ),
                    fillerType: RoughFilter.solidFiller,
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
    final paper = WiredThemeScope.paperOf(context);
    final isOpen = useState(false);
    final chevron = WiredSvgIcon(
      data: SkribbleGlyphs.chevronDown,
      size: wiredIconSize(context, 24),
      color: theme.textColor,
    );
    final height = math.max(
      48.0,
      MediaQuery.textScalerOf(context).scale(24) + 24,
    );
    return buildWiredElement(
      child: WiredHostStates(
        enabled: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: WiredFocusFrame(
                radius: kSkribbleRadiusInput,
                child: WiredCanvas(
                  washColor: theme.pressedColor(),
                  painter: WiredRoundedRectangleBase(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(kSkribbleRadiusInput),
                    ),
                    // The open field takes the full pen, as a WiredCombo does.
                    strokeWidth: isOpen.value
                        ? theme.strokeWidth
                        : theme.controlStrokeWidth,
                    fillColor: theme.fillColor,
                    borderColor: isOpen.value
                        ? theme.borderColor
                        : theme.controlBorderColor,
                  ),
                  fillerType: RoughFilter.solidFiller,
                ),
              ),
            ),
            // The field shows its states. Material's grey veil behind the
            // chevron goes.
            IconButtonTheme(
              data: IconButtonThemeData(style: wiredBareButtonStyle),
              child: DropdownMenu<T>(
                alignmentOffset: const Offset(0, 4),
                dropdownMenuEntries: [
                  for (final entry in dropdownMenuEntries)
                    DropdownMenuEntry(
                      value: entry.value,
                      label: entry.label,
                      labelWidget: entry.labelWidget,
                      leadingIcon: entry.leadingIcon,
                      trailingIcon: entry.trailingIcon,
                      enabled: entry.enabled,
                      style: entry.style ?? _menuRow(paper, marked: true),
                    ),
                ],
                initialSelection: initialSelection,
                onSelected: onSelected,
                hintText: hintText,
                label: label != null ? Text(label!) : null,
                width: width,
                trailingIcon: chevron,
                selectedTrailingIcon: _WhileOpen(
                  onChanged: ({required open}) =>
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) isOpen.value = open;
                      }),
                  child: Transform.flip(flipY: true, child: chevron),
                ),
                menuStyle: _menuPaper(paper),
                inputDecorationTheme: InputDecorationTheme(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  hintStyle: TextStyle(color: theme.disabledTextColor),
                  // As tall as the other fields it stands beside. A label floats
                  // in the room Material leaves for it.
                  constraints: label == null
                      ? BoxConstraints.tightFor(height: height)
                      : null,
                  // The text starts where a WiredInput's and a WiredCombo's does.
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reports a menu as open for as long as it is shown.
///
/// Material shows a dropdown's `selectedTrailingIcon` while its menu is open,
/// and says so in no other way.
class _WhileOpen extends HookWidget {
  const _WhileOpen({required this.onChanged, required this.child});

  final void Function({required bool open}) onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    useEffect(() {
      onChanged(open: true);
      return () => onChanged(open: false);
    }, const []);
    return child;
  }
}

/// A row of a menu: soft washes with the pen round them under the pointer or
/// the keyboard, as in every menu skribble opens itself.
///
/// [marked] washes the row with the marker instead, for a menu that points out
/// its current choice.
ButtonStyle _menuRow(
  WiredThemeData theme, {
  bool onBar = false,
  bool marked = false,
}) {
  Color? wash(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled) ||
          !states.contains(WidgetState.hovered) &&
              !states.contains(WidgetState.focused) &&
              !states.contains(WidgetState.pressed)
      ? null
      : marked && states.contains(WidgetState.focused)
      ? theme.markerColor
      : !onBar
      ? theme.tintAt(1)
      // A button, which answers like every other one.
      : states.contains(WidgetState.pressed)
      ? theme.pressedColor()
      : Color.lerp(theme.fillColor, theme.pressedColor(), .5);
  final ink = WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled)
        ? theme.disabledTextColor
        : theme.onColor(wash(states) ?? theme.fillColor),
  );
  return ButtonStyle(
    foregroundColor: ink,
    iconColor: ink,
    // The wash is the whole of the change; Material's grey veil goes.
    overlayColor: const WidgetStatePropertyAll(Color(0x00000000)),
    backgroundColor: WidgetStateProperty.resolveWith(wash),
    textStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        fontSize: 16,
        fontWeight: marked && states.contains(WidgetState.focused)
            ? FontWeight.bold
            : null,
        fontFamily: theme.qualifiedFontFamily,
        fontFamilyFallback: theme.fontFamilyFallback,
      ),
    ),
    minimumSize: WidgetStatePropertyAll(Size(64, onBar ? 40 : 48)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 14),
    ),
    shape: WidgetStateProperty.resolveWith(
      (states) => RoughOutlinedBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        drawConfig: theme.drawConfig,
        side: wash(states) == null
            ? BorderSide.none
            : BorderSide(
                color: states.contains(WidgetState.focused)
                    ? theme.borderColor
                    : wash(states)!,
                width: marked ? theme.strokeWidth : theme.controlStrokeWidth,
              ),
      ),
    ),
  );
}

/// The sheet of paper a menu opens on.
MenuStyle _menuPaper(WiredThemeData theme) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(theme.fillColor),
  surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
  elevation: const WidgetStatePropertyAll(0),
  shape: WidgetStatePropertyAll(wiredMenuShape(theme)),
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: 8, vertical: 6),
  ),
);
