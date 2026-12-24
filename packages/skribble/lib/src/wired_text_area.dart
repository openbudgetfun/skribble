import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_field_frame.dart';
import 'wired_ink_seed.dart';
import 'wired_input.dart';
import 'wired_selection_handles.dart';
import 'wired_selection_menu.dart';
import 'wired_theme.dart';

/// A multi-line text input with a hand-drawn border.
///
/// The text area is wrapped in [Semantics] for accessibility, providing
/// screen readers with the field label and current value.
class WiredTextArea extends HookWidget {
  /// Controller for the editable value. An internal controller is used if
  /// absent.
  final TextEditingController? controller;

  /// Text style for the value, merged over the theme's text colour.
  final TextStyle? style;

  /// A label written above the area. It stays in place while the user types,
  /// and names the field for screen readers unless [semanticLabel] does.
  final String? labelText;

  /// Style for the label.
  final TextStyle? labelStyle;

  /// Hint displayed while the area is empty.
  final String? hintText;

  /// Style for the hint, merged over the theme's disabled text colour.
  final TextStyle? hintStyle;

  /// Called when the user edits the value.
  final void Function(String)? onChanged;

  /// The most lines shown before the area scrolls.
  final int maxLines;

  /// The fewest lines the area is tall.
  final int minLines;

  /// Whether the area accepts input. A disabled one loses its paper and draws
  /// dimmed ink, like a disabled `WiredInput`.
  final bool enabled;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a multi-line text area with a hand-drawn border.
  const WiredTextArea({
    super.key,
    this.controller,
    this.style,
    this.labelText,
    this.labelStyle,
    this.hintText,
    this.hintStyle,
    this.onChanged,
    this.maxLines = 5,
    this.minLines = 3,
    this.enabled = true,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // The TextField owns `canRequestFocus`, which `useFocusNode` would reset on
    // every rebuild.
    final focus = useMemoized(() => FocusNode(debugLabel: 'WiredTextArea'));
    useEffect(() => focus.dispose, [focus]);
    final area = WiredFieldFrame(
      focusNode: focus,
      enabled: enabled,
      seed: wiredTextSeed(labelText ?? hintText),
      // The label joins the field's own node, so a screen reader finds one
      // named field.
      child: Semantics(
        container: true,
        label: semanticLabel ?? labelText,
        child: TextField(
          contextMenuBuilder: wiredFieldMenu(context),
          selectionControls: wiredSelectionHandles(theme.borderColor),
          focusNode: focus,
          controller: controller,
          enabled: enabled,
          // The theme's ink, so the value stays readable on dark paper.
          style: TextStyle(
            // Between a live value and a hint, so it still reads as one.
            color: enabled ? theme.textColor : theme.secondaryTextColor,
          ).merge(style),
          cursorColor: theme.borderColor,
          maxLines: maxLines,
          minLines: minLines,
          decoration: InputDecoration(
            // Desktop's compact density would take 4 pixels off each side of
            // the padding, bringing text within the ink's breathing room.
            visualDensity: VisualDensity.standard,
            filled: false,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            border: InputBorder.none,
            hintText: hintText,
            hintStyle: TextStyle(
              color: theme.disabledTextColor,
            ).merge(hintStyle),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
          ),
          onChanged: onChanged,
        ),
      ),
    );
    if (labelText == null) return area;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          // The field's ink is drawn a little inside its box; the label
          // starts where the line does.
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: theme.inkExtent / 2),
            child: Text(
              labelText!,
              style: kWiredFieldLabelStyle
                  .copyWith(color: enabled ? null : theme.disabledTextColor)
                  .merge(labelStyle),
            ),
          ),
        ),
        const SizedBox(height: 8),
        area,
      ],
    );
  }
}
