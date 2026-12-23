import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'generated/skribble_glyphs.g.dart';
import 'rough/skribble_rough.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_fit_text.dart';
import 'wired_icon.dart';
import 'wired_icon_scale.dart';
import 'wired_ink_seed.dart';
import 'wired_segment_wash.dart';
import 'wired_tap_target.dart';
import 'wired_theme.dart';

/// A filter chip with a hand-drawn border and optional checkmark.
///
/// The filter chip is wrapped in [Semantics] for accessibility, providing
/// screen readers with the selected and enabled state. It joins focus
/// traversal while enabled and toggles with a tap, Enter, or Space.
class WiredFilterChip extends HookWidget {
  /// <!-- {=dartChipLabel|trim|linePrefix:"  /// "} -->
  /// The chip's label, usually a [Text].
  /// <!-- {/dartChipLabel} -->
  final Widget label;

  /// Whether the filter is on. A selected chip shows a checkmark.
  final bool selected;

  /// Called with the toggled selection when the chip is activated.
  ///
  /// Null disables the chip: it ignores taps and keys, leaves focus
  /// traversal, and reports itself disabled.
  final ValueChanged<bool>? onSelected;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a filter chip with a hand-drawn border.
  const WiredFilterChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final onActivate = onSelected == null ? null : () => onSelected!(!selected);
    final enabled = onActivate != null;
    final fill = switch ((enabled, selected)) {
      (true, true) => theme.markerColor,
      (false, true) => theme.chosenOffColor,
      (_, false) => theme.fillColor,
    };
    final ink = !enabled
        ? theme.disabledTextColor
        : selected
        ? theme.onMarkerColor
        : theme.idleLabelColor;
    return Semantics(
      label: semanticLabel,
      selected: selected,
      button: true,
      enabled: enabled,
      // At least 48 pixels to tap, around the drawn chip.
      child: WiredTapTarget(
        child: buildWiredElement(
          child: WiredActivatable(
            onActivate: onActivate,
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
                          strokeWidth: selected
                              ? theme.strokeWidth
                              : theme.controlStrokeWidth,
                          borderRadius: BorderRadius.circular(
                            kWiredChipHeight / 2,
                          ),
                          fillColor: fill,
                          // Switched off, a picked chip loses its marker but
                          // keeps a faint wash and the heavier line.
                          borderColor: switch ((enabled, selected)) {
                            (true, true) => theme.borderColor,
                            (true, false) => theme.controlBorderColor,
                            (false, true) => theme.disabledTextColor,
                            (false, false) => theme.disabledBorderColor,
                          },
                        ),
                        washColor: enabled ? theme.pressedColor(fill) : null,
                        seed: wiredLabelSeed(label),
                        // Bare paper keeps an unpicked chip clear of a
                        // tinted panel; a switched-off one lets it through.
                        fillerType: enabled || selected
                            ? RoughFilter.solidFiller
                            : RoughFilter.noFiller,
                        fillerConfig: FillerConfig.build(hachureGap: 3.0),
                      ),
                    ),
                    Padding(
                      padding: kWiredButtonPadding,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selected) ...[
                            WiredSvgIcon(
                              data: SkribbleGlyphs.check,
                              size: wiredIconSize(context, 16),
                              color: ink,
                              weight: 600,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Flexible(
                            child: WiredFitText.wrap(
                              style: TextStyle(
                                color: ink,
                                fontSize: 14,
                                fontWeight: selected ? FontWeight.bold : null,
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
