import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'generated/skribble_glyphs.g.dart';
import 'wired_base.dart';
import 'wired_field_frame.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_theme.dart';

/// A hand-drawn search text field corresponding to Flutter's
/// `CupertinoSearchTextField`.
///
/// A rounded, stadium-shaped input with a hand-drawn rough border and a
/// magnifier, the one `WiredSearchBar` has. Supports [placeholder], [onChanged],
/// [onSubmitted], and optional custom [prefixWidget] / [suffixWidget].
///
/// The input uses `EditableText` directly, keeping the widget on
/// `flutter/widgets` only.
///
/// ## Example
///
/// ```dart
/// WiredCupertinoSearchTextField(
///   placeholder: 'Search widgets',
///   onSubmitted: (query) => runSearch(query),
/// )
/// ```
class WiredCupertinoSearchTextField extends HookWidget {
  /// Controls the text being edited.
  final TextEditingController? controller;

  /// Placeholder text shown when the field is empty.
  final String? placeholder;

  /// Style for the placeholder text.
  final TextStyle? placeholderStyle;

  /// Style for the input text.
  final TextStyle? style;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits (done/search key).
  final ValueChanged<String>? onSubmitted;

  /// A widget displayed before the text. Defaults to a hand-drawn
  /// magnifier.
  final Widget? prefixWidget;

  /// A widget displayed after the text.
  final Widget? suffixWidget;

  /// Whether the field is enabled. Disabled fields ignore input and
  /// render in muted ink.
  final bool enabled;

  /// Whether to request focus on first build.
  final bool autofocus;

  /// Focus node for the field. One is created automatically when null.
  final FocusNode? focusNode;

  /// Text input action. Defaults to `TextInputAction.search`.
  final TextInputAction? textInputAction;

  /// The least height of the field. Defaults to [kWiredButtonHeight], taller
  /// than the iOS search field so the text clears the hand-drawn pill and a
  /// finger finds it. The field grows past it with larger text.
  final double height;

  /// Border radius of the field. Defaults to a stadium shape matching
  /// [height].
  final BorderRadius? borderRadius;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a hand-drawn Cupertino-style search text field.
  const WiredCupertinoSearchTextField({
    super.key,
    this.controller,
    this.placeholder,
    this.placeholderStyle,
    this.style,
    this.onChanged,
    this.onSubmitted,
    this.prefixWidget,
    this.suffixWidget,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.textInputAction,
    this.height = kWiredButtonHeight,
    this.borderRadius,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final ownedController = useTextEditingController();
    final effectiveController = controller ?? ownedController;
    // Always call the hook, so supplying or dropping [focusNode] between
    // builds keeps the hook order stable.
    final ownedFocusNode = useFocusNode();
    final effectiveFocusNode = focusNode ?? ownedFocusNode;
    final effectiveBorderRadius =
        borderRadius ?? BorderRadius.circular(height / 2);

    // Rebuild on every text change so the placeholder can hide/show.
    useListenable(effectiveController);

    final showPlaceholder =
        placeholder != null && effectiveController.text.isEmpty;

    return Semantics(
      // One node with the editor's own, which knows that it is a text field.
      container: true,
      label: semanticLabel ?? placeholder ?? 'Search',
      enabled: enabled,
      // A disabled field takes neither pointer input nor keyboard focus.
      child: ExcludeFocus(
        excluding: !enabled,
        child: IgnorePointer(
          ignoring: !enabled,
          child: WiredFieldFrame(
            focusNode: effectiveFocusNode,
            enabled: enabled,
            borderRadius: effectiveBorderRadius,
            // The magnifier and the padding belong to the field, so a tap
            // anywhere on the paper starts typing.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: effectiveFocusNode.requestFocus,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height - 16),
                  child: Row(
                    children: [
                      prefixWidget ??
                          WiredSvgIcon(
                            data: SkribbleGlyphs.search,
                            color: theme.disabledTextColor,
                            size: wiredIconSize(context, 20),
                          ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Stack(
                          // The placeholder starts where typed text starts,
                          // including under right-to-left text.
                          alignment: AlignmentDirectional.centerStart,
                          children: [
                            if (showPlaceholder)
                              ExcludeSemantics(
                                child: Text(
                                  placeholder!,
                                  style:
                                      placeholderStyle ??
                                      TextStyle(
                                        color: theme.disabledTextColor,
                                        fontSize: 16,
                                      ),
                                ),
                              ),
                            EditableText(
                              controller: effectiveController,
                              focusNode: effectiveFocusNode,
                              autofocus: autofocus,
                              readOnly: !enabled,
                              style:
                                  style ??
                                  TextStyle(
                                    color: enabled
                                        ? theme.textColor
                                        : theme.secondaryTextColor,
                                    fontSize: 16,
                                  ),
                              cursorColor: theme.borderColor,
                              backgroundCursorColor: theme.disabledTextColor,
                              onChanged: enabled ? onChanged : null,
                              onSubmitted: enabled ? onSubmitted : null,
                              textInputAction:
                                  textInputAction ?? TextInputAction.search,
                            ),
                          ],
                        ),
                      ),
                      if (suffixWidget != null) ...[
                        const SizedBox(width: 6),
                        suffixWidget!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
