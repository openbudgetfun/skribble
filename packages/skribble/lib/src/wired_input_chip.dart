import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_chip_delete_button.dart';
import 'wired_fit_text.dart';
import 'wired_ink_seed.dart';
import 'wired_segment_wash.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';

/// A hand-drawn input chip, corresponding to Flutter's [InputChip].
///
/// Supports selection, deletion, and an optional avatar, all wrapped
/// in a sketchy rounded-rectangle border.
///
/// The input chip is wrapped in [Semantics] for accessibility, providing
/// screen readers with the selected and enabled state. It joins focus
/// traversal when it can be pressed or selected, and activates with a tap,
/// Enter, or Space. The close mark is a separate, focusable button labelled
/// [deleteButtonSemanticLabel].
class WiredInputChip extends HookWidget {
  /// <!-- {=dartChipLabel|trim|linePrefix:"  /// "} -->
  /// The chip's label, usually a [Text].
  /// <!-- {/dartChipLabel} -->
  final Widget label;

  /// A widget shown before the label, such as an avatar.
  final Widget? avatar;

  /// Whether the chip is selected. A selected chip is filled with the
  /// theme's `markerColor` and writes its label in the contrasting ink.
  final bool selected;

  /// Whether the chip responds to input. A disabled chip is drawn in muted
  /// ink, ignores taps and keys, and leaves focus traversal.
  final bool enabled;

  /// Called with the toggled selection when the chip is activated.
  final ValueChanged<bool>? onSelected;

  /// Called when the close mark is activated. Adds the close mark when set.
  final VoidCallback? onDeleted;

  /// Called when the chip is activated, before [onSelected].
  final VoidCallback? onPressed;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// The label read for the close mark's button. Defaults to `Delete`.
  final String? deleteButtonSemanticLabel;

  /// Creates a hand-drawn input chip.
  const WiredInputChip({
    super.key,
    required this.label,
    this.avatar,
    this.selected = false,
    this.enabled = true,
    this.onSelected,
    this.onDeleted,
    this.onPressed,
    this.semanticLabel,
    this.deleteButtonSemanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final canActivate = enabled && (onPressed != null || onSelected != null);
    final onActivate = canActivate
        ? () {
            onPressed?.call();
            onSelected?.call(!selected);
          }
        : null;
    // Selected chips use the same marker wash as choice and filter chips,
    // with a label that keeps its contrast in light and dark themes.
    final foreground = !enabled
        ? theme.disabledTextColor
        : selected
        ? theme.onMarkerColor
        : theme.idleLabelColor;

    return Semantics(
      label: semanticLabel,
      selected: selected,
      button: canActivate,
      enabled: canActivate,
      // At least 48 pixels to tap, around the drawn chip.
      child: WiredTapTarget(
        child: buildWiredElement(
          child: WiredActivatable(
            onActivate: onActivate,
            ringRadius: kWiredChipHeight / 2,
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kWiredChipHeight,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: WiredCanvas(
                        painter: WiredRoundedRectangleBase(
                          strokeWidth: selected
                              ? theme.strokeWidth
                              : theme.controlStrokeWidth,
                          borderRadius: BorderRadius.circular(
                            kWiredChipHeight / 2,
                          ),
                          fillColor: switch ((enabled, selected)) {
                            (true, true) => theme.markerColor,
                            (false, true) => theme.chosenOffColor,
                            (_, false) => theme.fillColor,
                          },
                          borderColor: switch ((enabled, selected)) {
                            (true, true) => theme.borderColor,
                            (true, false) => theme.controlBorderColor,
                            (false, true) => theme.disabledTextColor,
                            (false, false) => theme.disabledBorderColor,
                          },
                        ),
                        washColor: canActivate
                            ? theme.pressedColor(
                                selected ? theme.markerColor : null,
                              )
                            : null,
                        seed: wiredLabelSeed(label),
                        fillerType: selected || enabled
                            ? RoughFilter.solidFiller
                            : RoughFilter.noFiller,
                      ),
                    ),
                    WiredChipContent(
                      avatar: avatar,
                      enabled: enabled,
                      label: WiredFitText.wrap(
                        style: TextStyle(
                          color: foreground,
                          fontSize: 14,
                          fontWeight: selected ? FontWeight.bold : null,
                        ),
                        // A semantic label replaces the label's own text, not joins it.
                        child: semanticLabel == null
                            ? label
                            : ExcludeSemantics(child: label),
                      ),
                      delete: onDeleted == null
                          ? null
                          : IgnorePointer(
                              ignoring: !enabled,
                              child: ExcludeFocus(
                                excluding: !enabled,
                                child: WiredChipDeleteButton(
                                  onDeleted: onDeleted!,
                                  color: foreground,
                                  semanticLabel: deleteButtonSemanticLabel,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A hand-drawn action chip, corresponding to Flutter's [ActionChip].
///
/// Tappable chip with an optional avatar and hand-drawn border.
///
/// The action chip is wrapped in [Semantics] for accessibility, providing
/// screen readers with the tap action and enabled state. It joins focus
/// traversal while enabled and activates with a tap, Enter, or Space.
class WiredActionChip extends HookWidget {
  /// <!-- {=dartChipLabel|trim|linePrefix:"  /// "} -->
  /// The chip's label, usually a [Text].
  /// <!-- {/dartChipLabel} -->
  final Widget label;

  /// A widget shown before the label, such as an icon.
  final Widget? avatar;

  /// Called when the chip is activated. Null disables the chip.
  final VoidCallback? onPressed;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a hand-drawn action chip.
  const WiredActionChip({
    super.key,
    required this.label,
    this.avatar,
    this.onPressed,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      label: semanticLabel,
      button: true,
      enabled: onPressed != null,
      // At least 48 pixels to tap, around the drawn chip.
      child: WiredTapTarget(
        child: buildWiredElement(
          child: WiredActivatable(
            onActivate: onPressed,
            ringRadius: kWiredChipHeight / 2,
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kWiredChipHeight),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: WiredCanvas(
                        painter: WiredRoundedRectangleBase(
                          strokeWidth: theme.controlStrokeWidth,
                          borderRadius: BorderRadius.circular(
                            kWiredChipHeight / 2,
                          ),
                          fillColor: theme.fillColor,
                          borderColor: onPressed == null
                              ? theme.disabledBorderColor
                              : theme.controlBorderColor,
                        ),
                        washColor: onPressed == null
                            ? null
                            : theme.pressedColor(),
                        seed: wiredLabelSeed(label),
                        fillerType: onPressed == null
                            ? RoughFilter.noFiller
                            : RoughFilter.solidFiller,
                      ),
                    ),
                    WiredChipContent(
                      avatar: avatar,
                      enabled: onPressed != null,
                      label: WiredFitText.wrap(
                        style: TextStyle(
                          color: onPressed == null
                              ? theme.disabledTextColor
                              : theme.textColor,
                          fontSize: 14,
                        ),
                        // A semantic label replaces the label's own text, not joins it.
                        child: semanticLabel == null
                            ? label
                            : ExcludeSemantics(child: label),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
