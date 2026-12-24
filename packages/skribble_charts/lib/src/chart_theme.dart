import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart' show WiredPalette, WiredThemeData;
import 'package:skribble_charts/src/chart_indicators.dart';

/// The price representation used by a financial chart.
enum WiredPriceSeries {
  /// Open and close bodies with exact high and low wicks.
  candlesticks,

  /// Connected closing prices.
  line,

  /// Connected closing prices shaded down to the pane boundary.
  area,

  /// OHLC bars with open ticks on the left and close ticks on the right.
  bars,
}

/// Ink, paper, and drawing policy shared by every chart pane.
@immutable
final class WiredChartStyle {
  /// Creates a chart palette.
  ///
  /// [roughness] controls decorative sideways displacement in logical pixels.
  /// Price boundaries and wick endpoints never move. [indicatorColors] cycles
  /// across indicator lines; an empty list uses [foreground]. Supply an
  /// immutable list, such as a const list or [List.unmodifiable], and create a
  /// new style to change it. Mutating an existing palette is unsupported.
  const WiredChartStyle({
    this.background = const Color(0xFFFFFCF5),
    this.foreground = const Color(0xFF302E2A),
    this.grid = const Color(0xFFDCD8CF),
    this.rise = const Color(0xFF267755),
    this.fall = const Color(0xFFBA4945),
    this.riseWash,
    this.fallWash,
    this.outline,
    this.marker,
    this.indicatorColors = const [
      Color(0xFF4864A4),
      Color(0xFFB47627),
      Color(0xFF845596),
      Color(0xFF31818A),
    ],
    this.handDrawn = true,
    this.roughness = 0.35,
  }) : assert(
         roughness >= 0 && roughness <= 2,
         'Roughness must be between zero and two.',
       );

  /// Creates a palette that matches a skribble [theme].
  ///
  /// Paper and ink come from the theme's fill and text colors, and the grid
  /// blends the two. On a dark theme, rising, falling, and indicator inks
  /// glow in skribble's vivid washes, and on day paper they take deeper tones
  /// of the same hues, keeping at least 3:1 against the paper either way.
  /// Roomy candles are coloured in with mint and bubblegum marker and
  /// outlined in the theme's ink.
  factory WiredChartStyle.fromTheme(
    WiredThemeData theme, {
    bool handDrawn = true,
    double roughness = 0.35,
  }) {
    final dark = theme.fillColor.computeLuminance() < 0.18;

    return WiredChartStyle(
      background: theme.fillColor,
      foreground: theme.textColor,
      // Ruled in lilac, like the lines of a notebook.
      grid: WiredPalette.mix(WiredPalette.grape, theme.fillColor, 0.5),
      // Vivid inks from skribble's palette: on night paper the washes
      // themselves glow; on day paper deeper tones of the same hues keep at
      // least 3:1 against the paper.
      rise: dark ? WiredPalette.mint : const Color(0xFF0E9F6E),
      // A berry rather than a stock-ticker red, so falling candles sit in
      // skribble's palette next to the tomato accent instead of fighting it.
      fall: dark ? WiredPalette.cherryGlow : const Color(0xFFD81B60),
      // Leaf and blossom, coloured in between ink outlines.
      riseWash: WiredPalette.mint,
      fallWash: WiredPalette.bubblegum,
      outline: theme.textColor,
      marker: theme.markerColor,
      indicatorColors: dark
          ? const [
              WiredPalette.grape,
              WiredPalette.sky,
              WiredPalette.sunshine,
              WiredPalette.tangerine,
            ]
          : const [
              Color(0xFF7C4DDB),
              Color(0xFF1C7ED6),
              Color(0xFFD9731A),
              Color(0xFFCF1748),
            ],
      handDrawn: handDrawn,
      roughness: roughness,
    );
  }

  /// Background paper color.
  final Color background;

  /// Axis text and annotation ink.
  final Color foreground;

  /// Subtle grid line ink.
  final Color grid;

  /// Ink for candles closing at or above their open.
  final Color rise;

  /// Ink for candles closing below their open.
  final Color fall;

  /// Marker wash inside rising candles and volume bars that are roomy enough
  /// for an [outline]. Null uses [rise].
  final Color? riseWash;

  /// Marker wash inside falling candles and volume bars that are roomy
  /// enough for an [outline]. Null uses [fall].
  final Color? fallWash;

  /// Ink around candles and volume bars at least six pixels wide, so they
  /// read as coloured-in drawings like every other skribble surface.
  /// Narrower ones, and every candle when this is null, draw their lines in
  /// [rise] and [fall] instead.
  final Color? outline;

  /// Marker behind the picked price and time and the labels of drawings, and
  /// in the ribbons and areas that drawings are made of. Null keeps them in
  /// quiet [foreground] ink.
  final Color? marker;

  /// Immutable colors assigned successively to indicators. The lines of one
  /// price overlay, such as the three of a Bollinger band, share a color.
  final List<Color> indicatorColors;

  /// Whether candle sides and interior hatching have hand-drawn texture.
  final bool handDrawn;

  /// Maximum decorative displacement in logical pixels, from zero to two.
  final double roughness;

  /// Returns a palette color without requiring a nonempty indicator palette.
  Color indicatorColor(int index) => indicatorColors.isEmpty
      ? foreground
      : indicatorColors[index % indicatorColors.length];

  // Value equality lets a style rebuilt with the same settings, such as one
  // from [WiredChartStyle.fromTheme], reuse the laid-out chart scene.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WiredChartStyle &&
          background == other.background &&
          foreground == other.foreground &&
          grid == other.grid &&
          rise == other.rise &&
          fall == other.fall &&
          riseWash == other.riseWash &&
          fallWash == other.fallWash &&
          outline == other.outline &&
          marker == other.marker &&
          listEquals(indicatorColors, other.indicatorColors) &&
          handDrawn == other.handDrawn &&
          roughness == other.roughness;

  @override
  int get hashCode => Object.hash(
    background,
    foreground,
    grid,
    rise,
    fall,
    riseWash,
    fallWash,
    outline,
    marker,
    Object.hashAll(indicatorColors),
    handDrawn,
    roughness,
  );
}

/// A pane below the main price chart with the same horizontal time scale.
@immutable
sealed class WiredChartPane {
  /// Sets the relative height of this pane compared with other lower panes.
  const WiredChartPane({this.weight = 1})
    : assert(weight > 0, 'Pane weight must be positive.');

  /// Relative share of the lower-pane area.
  final double weight;
}

/// Volume bars colored by each candle's price direction.
final class WiredVolumePane extends WiredChartPane {
  /// Creates a volume pane with optional relative [weight].
  const WiredVolumePane({super.weight});
}

/// A separate indicator scale, for example RSI or MACD.
final class WiredIndicatorPane extends WiredChartPane {
  /// Creates a pane for [indicator] with optional relative [weight].
  const WiredIndicatorPane({required this.indicator, super.weight});

  /// Indicator whose lines and optional histogram fill this pane.
  final WiredChartIndicator indicator;
}
