import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show TextInputFormatter;
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';
import 'wired_field_frame.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_ink_seed.dart';
import 'wired_selection_handles.dart';
import 'wired_selection_menu.dart';
import 'wired_theme.dart';

/// How a field's label is written: a size up from the hint and heavier than
/// what is typed under it, so a form scans by its labels.
const TextStyle kWiredFieldLabelStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
);

/// A hand-drawn text field, corresponding to Flutter's `TextField`.
///
/// Wraps a `TextField` with a sketchy rounded-rectangle border drawn using
/// `WiredRoundedRectangleBase`. Supports a wrapping label, a hint,
/// prefix and suffix widgets and icons, error text, input formatters,
/// keyboard configuration, and the common text input callbacks.
///
/// The text field is wrapped in [Semantics] for accessibility, providing
/// screen readers with the field label and current value.
///
/// See also:
///  * `WiredTextArea`, for multiline text input.
///  * `WiredSearchBar`, for a search-specific input.
///  * `WiredCupertinoTextField`, for Cupertino styling.
class WiredInput extends HookWidget {
  /// Controller for the editable value. An internal controller is used if absent.
  final TextEditingController? controller;

  /// Text style for the value, merged over the theme's text colour.
  final TextStyle? style;

  /// Wrapping label placed above the field.
  final String? labelText;

  /// Optional style for the label.
  final TextStyle? labelStyle;

  /// Hint displayed while the field is empty.
  final String? hintText;

  /// Optional style for the hint.
  final TextStyle? hintStyle;

  /// Called when the user edits the value.
  final void Function(String)? onChanged;

  /// Called when the user submits the field.
  final ValueChanged<String>? onSubmitted;

  /// Input formatters applied to every edit, such as deny-listing characters.
  final List<TextInputFormatter>? inputFormatters;

  /// The keyboard's input type, such as `TextInputType.emailAddress`.
  final TextInputType? keyboardType;

  /// The keyboard's action button, such as `TextInputAction.search`.
  final TextInputAction? textInputAction;

  /// Limits the value's length when set, and shows a `length/maxLength`
  /// counter below the ink.
  final int? maxLength;

  /// Whether the field accepts input; disabled fields draw dimmed ink.
  final bool enabled;

  /// Grabs focus as soon as the field appears.
  final bool autofocus;

  /// Widget placed before the editable value, inside the ink.
  final Widget? prefix;

  /// Widget placed after the editable value, inside the ink.
  final Widget? suffix;

  /// Icon placed before the editable value, inside the ink.
  final Widget? prefixIcon;

  /// Icon placed after the editable value, inside the ink.
  final Widget? suffixIcon;

  /// Error text written below the ink, outside the hand-drawn border, and
  /// announced as a live region; the border is drawn from the error color
  /// while it is set.
  final String? errorText;

  /// Whether to conceal the entered text.
  final bool obscureText;

  /// Soft corners for the ink outline. Use [BorderRadius.zero] for square ink.
  final BorderRadius borderRadius;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates an input with a single sketch border on a sheet of the theme's
  /// paper, so it stands out on a tinted panel, an optional label, and the
  /// common `TextField` parameters.
  const WiredInput({
    super.key,
    this.controller,
    this.style,
    this.labelText,
    this.labelStyle,
    this.hintText,
    this.hintStyle,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    this.enabled = true,
    this.autofocus = false,
    this.prefix,
    this.suffix,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.obscureText = false,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(kSkribbleRadiusInput),
    ),
    this.semanticLabel,
    this.seed,
  });

  /// Varies the hand behind this field's ink. The same seed always draws the
  /// same wobble. Null picks one from [labelText], or else [hintText], so
  /// neighbouring fields differ.
  final int? seed;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // The TextField owns `canRequestFocus`. `useFocusNode` would reset it on
    // every rebuild, so a field that is switched off would rebuild forever.
    final focus = useMemoized(() => FocusNode(debugLabel: 'WiredInput'));
    useEffect(() => focus.dispose, [focus]);
    // The counter below the ink reads the length from whichever controller
    // the field uses.
    final ownedController = useTextEditingController();
    final effectiveController = controller ?? ownedController;
    final hasError = errorText != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null) ...[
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
        ],
        WiredFieldFrame(
          focusNode: focus,
          enabled: enabled,
          hasError: hasError,
          borderRadius: borderRadius,
          seed: seed ?? wiredTextSeed(labelText ?? hintText),
          child: Semantics(
            container: true,
            label: semanticLabel ?? labelText,
            child: TextField(
              contextMenuBuilder: wiredFieldMenu(context),
              selectionControls: wiredSelectionHandles(theme.borderColor),
              controller: effectiveController,
              focusNode: focus,
              // The theme's ink, so the value stays readable on dark paper.
              style: TextStyle(
                // Between a live value and a hint, so it still reads as one.
                color: enabled ? theme.textColor : theme.secondaryTextColor,
              ).merge(style),
              cursorColor: theme.borderColor,
              enabled: enabled,
              autofocus: autofocus,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              maxLength: maxLength,
              inputFormatters: inputFormatters,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                // Desktop's compact density would take 4 pixels off each side of
                // the padding, bringing text within the ink's breathing room.
                visualDensity: VisualDensity.standard,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                hintText: hintText,
                hintStyle: TextStyle(
                  color: theme.disabledTextColor,
                ).merge(hintStyle),
                prefix: prefix,
                suffix: suffix,
                prefixIcon: prefixIcon,
                suffixIcon: suffixIcon,
                // The error and the counter are written below the ink
                // (see the end of this column), so they never crowd the
                // hand-drawn line.
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onChanged: onChanged,
            ),
          ),
        ),
        if (hasError || maxLength != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              hasError ? theme.inkExtent / 2 : 16,
              // Clear of the focus ring round the field.
              8,
              16,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: hasError
                      ? Semantics(
                          liveRegion: true,
                          // In the page's ink, which reads on every wash.
                          // The field's outline carries the error colour, until
                          // the field is switched off.
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: WiredIcon(
                                  icon: Icons.error_outline,
                                  size: wiredIconSize(context, 18),
                                  color: enabled
                                      ? theme.errorColor
                                      : theme.disabledTextColor,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  errorText!,
                                  style: TextStyle(
                                    color: enabled
                                        ? theme.textColor
                                        : theme.disabledTextColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (maxLength != null)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: effectiveController,
                    builder: (context, value, _) => Padding(
                      padding: const EdgeInsetsDirectional.only(start: 16),
                      child: Text(
                        '${value.text.characters.length}/$maxLength',
                        style: TextStyle(
                          color: theme.disabledTextColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
