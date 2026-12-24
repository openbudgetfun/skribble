import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_ink_interaction.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_element.dart';
import 'wired_focus_frame.dart';
import 'wired_ink_seed.dart';
import 'wired_paint.dart';
import 'wired_scaffold.dart';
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

/// Leaves hovering, pressing, and focus to the ink.
///
/// Internal to the library. Material's own grey veils are cut to a perfect
/// shape that spills past a hand-drawn outline.
final ButtonStyle wiredBareButtonStyle = ButtonStyle(
  overlayColor: const WidgetStatePropertyAll(Color(0x00000000)),
  splashFactory: NoSplash.splashFactory,
);

/// Gives a skribble button exactly one semantics node.
///
/// Internal to the library. The Material control that [control] builds
/// already reports the button role, its enabled state, and its tap and focus
/// actions; this merges them with [label] so assistive technology meets one
/// labelled button rather than an empty wrapper around an unlabelled one.
/// [control] receives [labelChild] to render. When [label] is set, the
/// child's own text is excluded so a screen reader does not announce both.
///
/// [control] ignores the look an app's Material theme gives its own text
/// buttons. A skribble button draws itself; an outline or a label size meant
/// for Material's would land on top of the ink.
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
      child: TextButtonTheme(
        data: const TextButtonThemeData(),
        child: control(
          label == null ? labelChild : ExcludeSemantics(child: labelChild),
        ),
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
  /// the control's draw progress, pen pressure, and wash from the nearest
  /// ancestors. [backgroundBuilder] paints behind the decorated surface, which
  /// sinks towards it while the button is held; elevated buttons use it for
  /// the offset shadow. The focus ring follows [borderRadius]. Labels are 16
  /// pixels at medium weight; a [labelWeight] sets a heavier weight, for labels
  /// drawn on a saturated wash.
  Widget buildWiredButton({
    required RoughBoxDecoration Function(BuildContext context)
    decorationBuilder,
    required ButtonStyle textStyle,
    required BorderRadius borderRadius,
    Widget Function(BuildContext context)? backgroundBuilder,
    FontWeight? labelWeight,
  }) {
    return WiredInkResponse(
      interaction: inkInteraction,
      builder: (context, states) {
        // The button is at least kWiredButtonHeight tall and grows with its
        // label, so larger text never crowds the ink.
        final background = backgroundBuilder?.call(context);
        final lettering = bareLettering(context);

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
                // First, so no style brings Material's veils back.
                style: wiredBareButtonStyle.merge(textStyle).merge(_layout),
                onPressed: onPressed,
                // Labels are 16 pixels at medium weight with no extra
                // tracking, so they read at a glance in the hand-drawn
                // typeface; the colour comes from the button, and the font
                // from the Material theme, or from skribble's without one.
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontFamily: lettering?.qualifiedFontFamily,
                    fontFamilyFallback: lettering?.fontFamilyFallback,
                    fontSize: 16,
                    fontWeight: labelWeight ?? FontWeight.w500,
                    letterSpacing: 0,
                  ),
                  child: label,
                ),
              ),
            );

            return buildWiredElement(
              child: WiredFocusFrame(
                radius: borderRadius.topLeft.x,
                child: background == null
                    ? surface
                    : Stack(
                        children: [
                          background,
                          _Sink(child: surface),
                        ],
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Moves a raised face down onto its shadow while the button is held.
class _Sink extends StatelessWidget {
  const _Sink({required this.child});

  final Widget child;

  /// How far the face travels: nearly to the shadow, which stays in sight.
  static const double _depth = 2;

  @override
  Widget build(BuildContext context) {
    final wash = WiredInkResponse.washOf(context);
    if (wash == null) return child;
    return AnimatedBuilder(
      animation: wash,
      child: child,
      builder: (context, child) => Transform.translate(
        // Hovering only colours the face. The second half of the way sinks it.
        offset: Offset.zero.translate(
          math.max(0, wash.value * 2 - 1) * _depth,
          math.max(0, wash.value * 2 - 1) * _depth,
        ),
        child: child,
      ),
    );
  }
}
