import 'package:skribble_rough/skribble_rough.dart' show RoughPen;

import 'design_tokens.g.dart';

/// Coordinated icon, border, pen, and lettering presets for a Wired theme.
///
/// Each level bundles regular, bold, italic, and bold italic fonts and the
/// pen its lines are inked with. Borders remain seed-stable; changing levels
/// does not randomize the drawing.
enum WiredRoughness {
  /// The gentler original lettering and tidy, softly bowed borders.
  gentle(
    fontFamily: kSkribbleRoughnessGentleFontFamily,
    roughness: kSkribbleRoughnessGentleAmplitude,
    maxRandomnessOffset: kSkribbleRoughnessGentleOffset,
    lineWobble: kSkribbleRoughnessGentleLineWobble,
    pen: kSkribbleRoughnessGentlePen,
  ),

  /// The default: neat, lightly wavering ink, like a careful drawing in a
  /// notebook, with playful lettering.
  playful(
    fontFamily: kSkribbleRoughnessPlayfulFontFamily,
    roughness: kSkribbleRoughnessPlayfulAmplitude,
    maxRandomnessOffset: kSkribbleRoughnessPlayfulOffset,
    lineWobble: kSkribbleRoughnessPlayfulLineWobble,
    pen: kSkribbleRoughnessPlayfulPen,
  ),

  /// Strongly hand-drawn lettering and locally wandering borders.
  expressive(
    fontFamily: kSkribbleRoughnessExpressiveFontFamily,
    roughness: kSkribbleRoughnessExpressiveAmplitude,
    maxRandomnessOffset: kSkribbleRoughnessExpressiveOffset,
    lineWobble: kSkribbleRoughnessExpressiveLineWobble,
    pen: kSkribbleRoughnessExpressivePen,
  );

  const WiredRoughness({
    required this.fontFamily,
    required this.roughness,
    required this.maxRandomnessOffset,
    required this.lineWobble,
    required this.pen,
  });

  /// The font family bundled by the `skribble` package for this level.
  final String fontFamily;

  /// The amplitude multiplier for rough geometry.
  final double roughness;

  /// The base displacement in logical pixels.
  final double maxRandomnessOffset;

  /// The strength of local direction changes along long edges.
  final double lineWobble;

  /// How ink is laid along every line drawn at this level.
  final RoughPen pen;
}
