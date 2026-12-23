import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A badge overlay: a hand-drawn dot, or a pill around a short [label].
///
/// The badge is washed with the theme's first accent and inked like the
/// rest of the interface, with the label in whichever of the theme's text
/// and paper colours reads better on the wash.
class WiredBadge extends HookWidget {
  /// The widget the badge sits on.
  final Widget child;

  /// Short text in the badge, such as a count or "new". Null draws a dot.
  final String? label;

  /// Whether the badge is shown.
  final bool isVisible;

  /// Wash behind the badge. Defaults to the theme's first accent, so it never
  /// passes for the screen's primary action. The
  /// label switches to the theme's paper colour on a dark wash.
  final Color? backgroundColor;

  /// Creates a hand-drawn badge over [child].
  const WiredBadge({
    super.key,
    required this.child,
    this.label,
    this.isVisible = true,
    this.backgroundColor,
    this.seed,
  });

  /// <!-- {=dartInkSeed|trim|linePrefix:"  /// "} -->
  /// Varies the hand behind this widget's ink. The same seed always draws
  /// the same wobble, so neighbouring shapes of the same size need different
  /// seeds to stop them reading as copies of each other. Null keeps the
  /// theme's seed.
  /// <!-- {/dartInkSeed} -->
  final int? seed;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final fill = backgroundColor ?? theme.accentAt(0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (isVisible)
          Positioned(
            // A dot sits on the corner itself, touching what it marks.
            right: label == null ? -2 : 0,
            top: label == null ? -2 : 0,
            // A label pill hangs off the corner, most of it past the child,
            // so it marks the child without covering it.
            child: FractionalTranslation(
              translation: label == null
                  ? Offset.zero
                  : const Offset(0.6, -0.5),
              child: label == null
                  ? SizedBox.square(
                      dimension: 16,
                      child: WiredCanvas(
                        painter: WiredCircleBase(
                          strokeWidth: theme.strokeWidth,
                          fillColor: fill,
                          diameterRatio: 0.9,
                          borderColor: theme.borderColor,
                        ),
                        seed: seed,
                        fillerType: RoughFilter.solidFiller,
                      ),
                    )
                  // A label sits in a pill that grows with it, so the text
                  // never spills past the ink.
                  : Stack(
                      children: [
                        Positioned.fill(
                          child: WiredCanvas(
                            painter: WiredRoundedRectangleBase(
                              strokeWidth: theme.strokeWidth,
                              fillColor: fill,
                              borderColor: theme.borderColor,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(11),
                              ),
                            ),
                            seed: seed,
                            fillerType: RoughFilter.solidFiller,
                          ),
                        ),
                        Container(
                          // Wide enough that a single digit sits in a
                          // round badge.
                          constraints: const BoxConstraints(minWidth: 24),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          child: Text(
                            label!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: theme.onColor(fill),
                              // Readable numerals: 13 pixels, bold.
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
      ],
    );
  }
}
