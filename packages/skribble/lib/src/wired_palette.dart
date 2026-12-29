import 'dart:math' as math;
import 'dart:ui';

import 'design_tokens.g.dart';

/// Clean paper, deep indigo ink, a deep night, and loud marker colours shared
/// with the Figma kit and the `skribble_jaspr` stylesheet.
///
/// Every vivid colour ([sunshine] through [lime]) sits at the edge of the
/// sRGB gamut for its lightness: the most saturated colour a screen can show
/// there. They are defined in OKLCH, the perceptual colour space of modern
/// CSS (`oklch(L C h)`), and the stylesheet pushes each one further into the
/// Display P3 gamut on screens that can show it. Each reads with indigo [ink]
/// or [night] lettering on top at 4.5:1 or better, so labels on a vivid wash
/// stay legible in light and dark themes alike.
abstract final class WiredPalette {
  /// Notebook white paper and the ink on night paper.
  static const paper = Color(kSkribbleColorPaper);

  /// The dark background: a deep indigo night, `oklch(21% 0.06 288)`, which
  /// the vivid colours glow against.
  static const night = Color(kSkribbleColorNight);

  /// The light foreground and outline: deep indigo ink,
  /// `oklch(26% 0.07 300)`.
  static const ink = Color(kSkribbleColorInk);

  /// Face of the sunny logo on night paper.
  static const nightFace = Color(kSkribbleColorNightFace);

  /// A pale purple accent wash: the quiet colourway's marker.
  static const lilac = Color(kSkribbleColorLilac);

  /// A warm pink accent wash.
  static const peach = Color(kSkribbleColorPeach);

  /// A pale green accent wash.
  static const sage = Color(kSkribbleColorSage);

  /// A soft yellow accent wash.
  static const butter = Color(kSkribbleColorButter);

  /// Secondary text on light paper, `oklch(50% 0.07 305)`.
  static const mutedInk = Color(kSkribbleColorMutedInk);

  /// Secondary text on dark paper, `oklch(78% 0.05 300)`.
  static const mutedPaper = Color(kSkribbleColorMutedPaper);

  /// A deep violet, a little lighter than [night], for a wash that keeps
  /// paper ink, `oklch(36% 0.08 296)`.
  static const dusk = Color(kSkribbleColorDusk);

  /// A soft warm coral (stamp ink).
  static const coral = Color(kSkribbleColorCoral);

  /// Rosy cheeks: the blush on the logo's face and on happy emoji.
  static const blush = Color(kSkribbleColorBlush);

  /// A loud highlighter yellow: the sunny marker, `oklch(89% 0.175 98)`.
  static const sunshine = Color(kSkribbleColorSunshine);

  /// A hot red-orange: the sunny accent for primary actions,
  /// `oklch(70% 0.183 32)`.
  static const tomato = Color(kSkribbleColorTomato);

  /// A juicy orange, `oklch(79% 0.138 58)`.
  static const tangerine = Color(kSkribbleColorTangerine);

  /// A clear, bright sky blue: the sunny colour for switched-on and filled
  /// controls, `oklch(80% 0.12 230)`.
  static const sky = Color(kSkribbleColorSky);

  /// A clear aqua, like shallow water, `oklch(84% 0.123 203)`.
  static const aqua = Color(kSkribbleColorAqua);

  /// A neon mint green, `oklch(84% 0.181 160)`.
  static const mint = Color(kSkribbleColorMint);

  /// A zesty lime, `oklch(88% 0.194 126)`.
  static const lime = Color(kSkribbleColorLime);

  /// A hot bubblegum pink, `oklch(75% 0.163 355)`.
  static const bubblegum = Color(kSkribbleColorBubblegum);

  /// A hot magenta: the loudest colour skribble has, `oklch(70% 0.222 344)`.
  static const magenta = Color(kSkribbleColorMagenta);

  /// A bright ultraviolet grape, `oklch(68% 0.186 298)`.
  static const grape = Color(kSkribbleColorGrape);

  /// An electric cobalt blue, `oklch(68% 0.162 258)`.
  static const cobalt = Color(kSkribbleColorCobalt);

  /// A deep cherry red: error ink on light paper (5.3:1 on [paper]),
  /// `oklch(55% 0.21 15)`.
  static const cherry = Color(kSkribbleColorCherry);

  /// A bright cherry: error ink on [night] (6.7:1), `oklch(72% 0.17 12)`.
  static const cherryGlow = Color(kSkribbleColorCherryGlow);

  /// [wash] where a marker has gone over it twice: a little of the colour
  /// multiplied by itself, so it deepens without turning grey.
  static Color overlap(Color wash) => Color.lerp(
    wash,
    Color.from(
      alpha: wash.a,
      red: wash.r * wash.r,
      green: wash.g * wash.g,
      blue: wash.b * wash.b,
    ),
    .28,
  )!;

  /// [amount] of [color] mixed into [base] in the OKLab colour space: the
  /// same colour as CSS `color-mix(in oklab, color amount, base)`.
  ///
  /// OKLab mixes perceptually, so a tint of a vivid wash keeps its hue
  /// instead of greying out the way an sRGB blend does. [amount] is clamped
  /// to 0 (all [base]) through 1 (all [color]); alpha blends linearly, and
  /// the result is rounded to 8 bits a channel.
  static Color mix(Color color, Color base, double amount) {
    final t = amount.clamp(0.0, 1.0);
    if (t == 0) return base;
    if (t == 1) return color;
    final a = _toOklab(color);
    final b = _toOklab(base);
    return _fromOklab(
      b.$1 + (a.$1 - b.$1) * t,
      b.$2 + (a.$2 - b.$2) * t,
      b.$3 + (a.$3 - b.$3) * t,
      base.a + (color.a - base.a) * t,
    );
  }

  /// A tint of [wash] for a big surface on dark paper ([night]): [amount] of
  /// the wash mixed into the night in OKLab, as [mix] does, with the
  /// result's colourfulness (OKLab chroma) lifted 1.8 times.
  ///
  /// A plain mix greys out on night paper. The lift keeps the tint glowing
  /// faintly in the wash's own hue, leaning to the night's indigo, while
  /// staying dark enough for paper ink.
  ///
  /// Warm washes (yellows and oranges, OKLCH hue 20° to 140°) cancel the
  /// night's blue and come out grey-mauve, and a dark yellow or orange is
  /// olive or brown. They take the evening sky instead: sunshine the indigo
  /// just after sunset, tangerine the berry red along its horizon, each as
  /// colourful as the cool tints. A yellow outline and heading glow on that
  /// indigo, so the panel still says which wash it is.
  ///
  /// Use it for panels, banners, and sections in a dark theme, with the full
  /// wash in the surface's outline or heading.
  static Color nightTint(
    Color wash,
    Color night, {
    double amount = kSkribbleNightTintAmount,
  }) {
    final t = amount.clamp(0.0, 1.0);
    if (t == 0) return night;
    final a = _toOklab(wash);
    final b = _toOklab(night);
    final lightness = b.$1 + (a.$1 - b.$1) * t;
    final washChroma = math.sqrt(a.$2 * a.$2 + a.$3 * a.$3);
    final washHue = (math.atan2(a.$3, a.$2) * 180 / math.pi) % 360;
    if (washHue >= kSkribbleNightTintWarmHueMin &&
        washHue <= kSkribbleNightTintWarmHueMax &&
        washChroma > kSkribbleNightTintWarmChromaMin) {
      // Tangerine (about 58°) lands on berry (354°) and sunshine (about 98°)
      // on indigo (288°), and anything redder than tangerine stays berry. The
      // strength follows the wash's own colourfulness and the amount. A pastel
      // stays gentle, but not so faint that a peach comes out brown.
      final hue =
          (kSkribbleNightTintWarmHueTo -
              math.max(0, washHue - kSkribbleNightTintWarmHueFrom) *
                  kSkribbleNightTintWarmHueScale) *
          math.pi /
          180;
      final strength =
          math.max(
            math.min(1, washChroma / kSkribbleNightTintWarmChromaDivisor),
            kSkribbleNightTintWarmPastelStrength *
                math.min(1, washChroma / kSkribbleNightTintWarmPastelChroma),
          ) *
          math.min(1, t / kSkribbleNightTintAmount);
      final chroma = kSkribbleNightTintWarmChroma * strength;
      return _fromOklab(
        lightness + kSkribbleNightTintWarmLightnessLift * strength,
        chroma * math.cos(hue),
        chroma * math.sin(hue),
        night.a,
      );
    }
    return _fromOklab(
      lightness,
      (b.$2 + (a.$2 - b.$2) * t) * kSkribbleNightTintLift,
      (b.$3 + (a.$3 - b.$3) * t) * kSkribbleNightTintLift,
      night.a,
    );
  }
}

/// The WCAG contrast ratio of [a] and [b], from 1 to 21.
///
/// Internal to the library.
double wiredContrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

/// [color] deepened on light [paper], or brightened on dark, until its
/// contrast with it is [kSkribbleChoiceEdgeContrast]. It keeps its hue and its
/// strength, so a pink edge is raspberry and not brown.
///
/// It moves at least [step] in OKLab lightness, or not at all where that is 0
/// and [color] stands out already.
///
/// Internal to the library.
Color wiredShade(Color color, Color paper, {double step = 0}) {
  final (from, a, b) = _toOklab(color);
  final way = paper.computeLuminance() > .2 ? -1 : 1;
  var shade = color;
  var moved = step;
  while (moved == step ||
      wiredContrast(shade, paper) < kSkribbleChoiceEdgeContrast) {
    final lightness = from + way * moved;
    if (lightness <= 0 || lightness >= 1) break;
    if (moved > 0) shade = _fromOklab(lightness, a, b, color.a);
    moved += .01;
  }
  return shade;
}

double _toLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _toGamma(double c) {
  final v = c <= 0.0031308 ? 12.92 * c : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return v.clamp(0.0, 1.0);
}

double _cbrt(double x) =>
    x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();

(double, double, double) _toOklab(Color color) {
  final r = _toLinear(color.r);
  final g = _toLinear(color.g);
  final b = _toLinear(color.b);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

Color _fromOklab(double lightness, double a, double b, double alpha) {
  final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
  final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
  final s = math.pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3);
  // Rounded to 8 bits a channel, like every other palette colour.
  int channel(double value) => (value * 255).round();
  return Color.fromARGB(
    channel(alpha.clamp(0.0, 1.0)),
    channel(_toGamma(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s)),
    channel(
      _toGamma(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    ),
    channel(
      _toGamma(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
    ),
  );
}

/// A named set of vivid colours for a `WiredThemeData`: the highlighter
/// under selected things, the accent on primary actions, the colour of
/// switched-on and filled controls, and a run of washes for colour-coding
/// content.
///
/// Each role takes a different colour, so a screen with a primary button, a
/// switch, a slider, and a selected chip shows three colours, not one.
/// Every colourway keeps skribble's indigo ink on clean paper (or paper ink
/// on night) and changes only the colour. Pick one with
/// `WiredThemeData.colorway(WiredColorway.berry)`. [sunny] is the default;
/// [quiet] is the calm lilac look for briefs that ask for one.
enum WiredColorway {
  /// Highlighter yellow, tomato red, and sky blue, with bubblegum, mint,
  /// grape, and tangerine washes. The default.
  sunny(
    marker: Color(kSkribbleColorwaySunnyMarker),
    accent: Color(kSkribbleColorwaySunnyAccent),
    active: Color(kSkribbleColorwaySunnyActive),
    accents: [
      Color(kSkribbleColorwaySunnyWash1),
      Color(kSkribbleColorwaySunnyWash2),
      Color(kSkribbleColorwaySunnyWash3),
      Color(kSkribbleColorwaySunnyWash4),
      Color(kSkribbleColorwaySunnyWash5),
      Color(kSkribbleColorwaySunnyWash6),
    ],
  ),

  /// Bubblegum pink, grape violet, and clear aqua, with magenta,
  /// tangerine, and sunshine.
  berry(
    marker: Color(kSkribbleColorwayBerryMarker),
    accent: Color(kSkribbleColorwayBerryAccent),
    active: Color(kSkribbleColorwayBerryActive),
    accents: [
      Color(kSkribbleColorwayBerryWash1),
      Color(kSkribbleColorwayBerryWash2),
      Color(kSkribbleColorwayBerryWash3),
      Color(kSkribbleColorwayBerryWash4),
      Color(kSkribbleColorwayBerryWash5),
      Color(kSkribbleColorwayBerryWash6),
    ],
  ),

  /// Clear aqua, cobalt blue, and mint, with sunshine on the water, grape,
  /// and a tangerine spark.
  ocean(
    marker: Color(kSkribbleColorwayOceanMarker),
    accent: Color(kSkribbleColorwayOceanAccent),
    active: Color(kSkribbleColorwayOceanActive),
    accents: [
      Color(kSkribbleColorwayOceanWash1),
      Color(kSkribbleColorwayOceanWash2),
      Color(kSkribbleColorwayOceanWash3),
      Color(kSkribbleColorwayOceanWash4),
      Color(kSkribbleColorwayOceanWash5),
      Color(kSkribbleColorwayOceanWash6),
    ],
  ),

  /// Zesty lime, juicy tangerine, and hot magenta, with sunshine, bubblegum,
  /// and sky.
  citrus(
    marker: Color(kSkribbleColorwayCitrusMarker),
    accent: Color(kSkribbleColorwayCitrusAccent),
    active: Color(kSkribbleColorwayCitrusActive),
    accents: [
      Color(kSkribbleColorwayCitrusWash1),
      Color(kSkribbleColorwayCitrusWash2),
      Color(kSkribbleColorwayCitrusWash3),
      Color(kSkribbleColorwayCitrusWash4),
      Color(kSkribbleColorwayCitrusWash5),
      Color(kSkribbleColorwayCitrusWash6),
    ],
  ),

  /// The calm lilac, peach, sage, and butter washes, for apps that want to
  /// whisper.
  quiet(
    marker: Color(kSkribbleColorwayQuietMarker),
    accent: Color(kSkribbleColorwayQuietAccent),
    active: Color(kSkribbleColorwayQuietActive),
    accents: [
      Color(kSkribbleColorwayQuietWash1),
      Color(kSkribbleColorwayQuietWash2),
      Color(kSkribbleColorwayQuietWash3),
      Color(kSkribbleColorwayQuietWash4),
    ],
  );

  const WiredColorway({
    required this.marker,
    required this.accent,
    required this.active,
    required this.accents,
  });

  /// The highlighter under selected and active things.
  final Color marker;

  /// The fill of primary actions.
  final Color accent;

  /// The fill of switched-on and filled controls: switch
  /// tracks, slider and progress fills, and completed steps.
  final Color active;

  /// Washes for colour-coding content, in order.
  final List<Color> accents;

  /// The marker for [brightness]. Every colourway glows the same on night.
  Color markerFor(Brightness brightness) => marker;

  /// The accent for [brightness].
  Color accentFor(Brightness brightness) => accent;

  /// The active colour for [brightness].
  Color activeFor(Brightness brightness) => active;

  /// The colour-coding washes for [brightness].
  List<Color> accentsFor(Brightness brightness) => accents;
}
