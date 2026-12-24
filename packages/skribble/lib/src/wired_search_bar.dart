import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'generated/skribble_glyphs.g.dart';
import 'wired_field_frame.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_selection_handles.dart';
import 'wired_selection_menu.dart';
import 'wired_theme.dart';

/// A search bar with a hand-drawn rounded rectangle border.
class WiredSearchBar extends HookWidget {
  /// Controls the text being edited. When null, the field manages its own.
  final TextEditingController? controller;

  /// Hint shown while the field is empty. Defaults to 'Search...'.
  final String? hintText;

  /// Called with the new text whenever it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user submits the search.
  final ValueChanged<String>? onSubmitted;

  /// Widget shown before the field. Defaults to a hand-drawn search icon.
  final Widget? leading;

  /// Optional widget shown after the field.
  final Widget? trailing;

  /// Called when the search bar is tapped. Use with `WiredSearchAnchor` to
  /// open the suggestions view: `onTap: controller.openView`.
  final VoidCallback? onTap;

  /// Whether the internal text field should request focus on first build.
  final bool autoFocus;

  /// Creates a hand-drawn search bar.
  const WiredSearchBar({
    super.key,
    this.controller,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.leading,
    this.trailing,
    this.onTap,
    this.autoFocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focus = useFocusNode();
    // A pill at least 48 pixels tall that grows with its text, with room
    // for the curve at each end.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: WiredFieldFrame(
        focusNode: focus,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
        alignment: Alignment.center,
        child: Row(
          children: [
            // The icon and the padding belong to the field, so a tap
            // anywhere on the paper starts typing.
            Expanded(
              child: TextField(
                contextMenuBuilder: wiredFieldMenu(context),
                selectionControls: wiredSelectionHandles(theme.borderColor),
                focusNode: focus,
                controller: controller,
                // Every border and the fill are spelled out: the Material
                // bridge theme supplies outlined, filled defaults that
                // would otherwise draw a second box inside the ink.
                decoration: InputDecoration(
                  // Desktop's compact density would take 4 pixels off each side of
                  // the padding, bringing text within the ink's breathing room.
                  visualDensity: VisualDensity.standard,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  hintText: hintText ?? 'Search...',
                  hintStyle: TextStyle(color: theme.disabledTextColor),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  prefixIconConstraints: const BoxConstraints(),
                  prefixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      // The field adds the other 4 of the gap itself.
                      end: 4,
                    ),
                    child:
                        leading ??
                        WiredSvgIcon(
                          data: SkribbleGlyphs.search,
                          color: theme.disabledTextColor,
                          size: wiredIconSize(context, 20),
                        ),
                  ),
                ),
                style: TextStyle(color: theme.textColor),
                autofocus: autoFocus,
                onTap: onTap,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, end: 16),
                child: trailing,
              )
            else
              const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}
