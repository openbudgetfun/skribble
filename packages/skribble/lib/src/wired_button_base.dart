import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_ink_interaction.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_element.dart';
import 'wired_ink_seed.dart';
import 'wired_paint.dart';
import 'wired_theme.dart';

/// The padding every rectangular skribble button shares. The surface around
/// the button owns the minimum height, so the ink's own inset is included.
///
/// The density is pinned to standard: Material's adaptive density on
/// desktop platforms takes 8 pixels off the vertical padding, which left a
/// label at large text scales touching the ink on macOS, Windows, and Linux.
final ButtonStyle _layout = TextButton.styleFrom(
  padding: kWiredButtonPadding,
  minimumSize: const Size(64, 0),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  visualDensity: VisualDensity.standard,
);

/// Gives a skribble button exactly one semantics node.
///
/// Internal to the library. The Material control that [control] builds
/// already reports the button role, its enabled state, and its tap and focus
/// actions; this merges them with [label] so assistive technology meets one
/// labelled button rather than an empty wrapper around an unlabelled one.
/// [control] receives [labelChild] to render. When [label] is set, the
/// child's own text is excluded so a screen reader does not announce both.
Widget wiredButtonSemantics({
  required String? label,
  required bool enabled,
  required Widget labelChild,
  required Widget Function(Widget labelChild) control,
}) {
  return MergeSemantics(
    child: Semantics(
      label: label,
      button: true,
      enabled: enabled,
      child: control(
        label == null ? labelChild : ExcludeSemantics(child: labelChild),
      ),
    ),
  );
}

/// Shared construction for the Skribble button family.
///
/// Internal to the library and deliberately not exported from the package
/// barrel. It carries the fields every button exposes and builds the common
/// `WiredInkResponse` > `Semantics` > `RepaintBoundary` chrome so each public
/// button only has to describe its ink decoration and label style.
abstract class WiredButtonBase extends HookWidget {
  /// Creates a button base with the family's shared parameters.
  const WiredButtonBase({
    super.key,
    required this.child,
    this.onPressed,
    this.semanticLabel,
    this.inkInteraction,
    this.seed,
  });

  /// The button label.
  final Widget child;

  /// Called when the button is tapped.
  ///
  /// When null, the button is disabled: taps are ignored and the label is
  /// styled with the disabled foreground of the concrete button.
  final VoidCallback? onPressed;

  /// <!-- {=dartSemanticLabel|trim|linePrefix:"  /// "} -->
  /// Semantic label for accessibility.
  /// <!-- {/dartSemanticLabel} -->
  final String? semanticLabel;

  /// Overrides the theme’s decorative ink feedback for this control.
  final WiredInkInteraction? inkInteraction;

  /// Varies the hand behind this button's ink. The same seed always draws
  /// the same wobble. When null, the hand follows the letters of a text
  /// label, so neighbouring buttons differ on their own, and a label that
  /// only counts ("3 left", "2 left") keeps its ink still.
  final int? seed;

  /// The pen settings for this button: the theme's, in the hand picked by
  /// [seed] or by the label.
  DrawConfig inkConfig(WiredThemeData theme) => theme.drawConfig.copyWith(
    seed: theme.drawConfig.seed + (seed ?? wiredLabelSeed(child) ?? 1) - 1,
  );

  /// Builds the shared button chrome around [decorationBuilder].
  ///
  /// Both builders run inside the ink response so their decorations can read
  /// the control's draw progress and pen pressure from the nearest ancestors.
  /// [backgroundBuilder] paints behind the decorated surface; elevated
  /// buttons use it for the offset shadow. Labels are 16 pixels at medium
  /// weight; a [labelWeight] sets a heavier weight, for labels drawn on a
  /// saturated wash.
  Widget buildWiredButton({
    required RoughBoxDecoration Function(BuildContext context)
    decorationBuilder,
    required ButtonStyle textStyle,
    Widget Function(BuildContext context)? backgroundBuilder,
    FontWeight? labelWeight,
  }) {
    return WiredInkResponse(
      interaction: inkInteraction,
      builder: (context, states) {
        // The button is at least kWiredButtonHeight tall and grows with its
        // label, so larger text never crowds the ink.
        final background = backgroundBuilder?.call(context);

        return wiredButtonSemantics(
          label: semanticLabel,
          enabled: onPressed != null,
          labelChild: child,
          control: (label) {
            final surface = Container(
              constraints: const BoxConstraints(minHeight: kWiredButtonHeight),
              decoration: decorationBuilder(context),
              child: TextButton(
                statesController: states,
                style: textStyle.merge(_layout),
                onPressed: onPressed,
                // Labels are 16 pixels at medium weight with no extra
                // tracking, so they read at a glance in the hand-drawn
                // typeface; the font family and colour still come from the
                // button and the theme.
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: labelWeight ?? FontWeight.w500,
                    letterSpacing: 0,
                  ),
                  child: label,
                ),
              ),
            );

            return buildWiredElement(
              child: CustomPaint(
                foregroundPainter: _FocusRing(
                  states,
                  WiredTheme.of(context).borderColor,
                ),
                child: background == null
                    ? surface
                    : Stack(children: [background, surface]),
              ),
            );
          },
        );
      },
    );
  }
}

// The button updates its states during build, so listen only for paint.
// Keyboard focus stays clear even when decorative ink feedback is off.
class _FocusRing extends CustomPainter {
  _FocusRing(this.states, this.ink) : super(repaint: states);

  final WidgetStatesController states;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    if (!states.value.contains(WidgetState.focused) ||
        states.value.contains(WidgetState.disabled)) {
      return;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (Offset.zero & size).inflate(4),
        const Radius.circular(12),
      ),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_FocusRing oldDelegate) =>
      oldDelegate.states != states || oldDelegate.ink != ink;
}
