import 'dart:math' as math;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:skribble_rough/skribble_rough.dart';

/// The three roughness presets skribble's Flutter themes ship with.
///
/// Values mirror `WiredThemeData`'s gentle, playful, and expressive pens so
/// the landing page draws with the same hand as the widgets it advertises.
enum Pen {
  /// Calm lines for dense, readable screens.
  gentle(
    roughness: 0.9,
    maxRandomnessOffset: 1,
    lineWobble: 0,
    nib: RoughPen.fineliner,
  ),

  /// The default: lively but tidy.
  playful(
    roughness: 1.1,
    maxRandomnessOffset: 1.2,
    lineWobble: 0.35,
    nib: RoughPen.ink,
  ),

  /// Loose, energetic lines for splash screens and games.
  expressive(
    roughness: 1.8,
    maxRandomnessOffset: 2,
    lineWobble: 1,
    nib: RoughPen.brush,
  );

  const Pen({
    required this.roughness,
    required this.maxRandomnessOffset,
    required this.lineWobble,
    required this.nib,
  });

  /// How far the hand wanders from the ideal line.
  final double roughness;

  /// The largest random nudge applied to a point.
  final double maxRandomnessOffset;

  /// Low-frequency drift along long strokes.
  final double lineWobble;

  /// The tip that lays down the ink, for a [Mark] drawn with its nib.
  final RoughPen nib;

  /// A draw configuration for this pen that replays from [seed].
  ///
  /// The hand wanders [magnify] times as far, for a drawing of its line held
  /// under a lens.
  DrawConfig config(int seed, {double magnify = 1}) => DrawConfig.build(
    seed: seed,
    roughness: roughness,
    maxRandomnessOffset: maxRandomnessOffset * magnify,
    lineWobble: lineWobble,
    pen: nib,
  );

  /// A generator for this pen whose outline and fill both replay from [seed].
  ///
  /// [magnify] draws the outline as a lens would show it (see [config]).
  Generator generator(
    int seed, {
    RoughFillStyle fill = RoughFillStyle.none,
    double gap = 8,
    double angle = 320,
    double magnify = 1,
  }) {
    return Generator(
      config(seed, magnify: magnify),
      fill.filler(
        FillerConfig.build(
          drawConfig: config(seed),
          hachureGap: gap,
          hachureAngle: angle,
          dashOffset: gap,
          // Wide enough to read as dashes from across a card.
          dashGap: gap * .75,
          zigzagOffset: gap * 0.6,
        ),
      ),
    );
  }
}

/// A named colour from the site palette, used as an SVG paint.
enum Tone {
  /// Plum ink: outlines and lettering.
  ink,

  /// Secondary copy and quiet rules.
  quiet,

  /// The filled-action accent.
  coral,

  /// Marker yellow.
  sun,

  /// Pale purple.
  lilac,

  /// Pale green.
  mint,

  /// Pale blue.
  sky,

  /// Bubblegum pink.
  pink,

  /// The page's paper colour.
  paper,

  /// Quiet rules, such as chart grids.
  rule,

  /// Deep purple, for fine lines over a chart or a map.
  grape,

  /// Deep green, for pencil strokes over mint.
  leaf,

  /// Plum ink that stays dark at night, for lines over a wash.
  plum;

  /// The CSS custom property holding this tone.
  String get paint => this == plum ? 'var(--on-coral)' : 'var(--$name)';
}

/// One rough shape inside a [doodle], with the tones it is painted in.
final class Mark {
  /// Creates a mark from a generated [drawable].
  const Mark(
    this.drawable, {
    this.stroke = Tone.ink,
    this.fill = Tone.coral,
    this.width = 2,
    this.fillWidth = 1.4,
    this.nib = false,
    this.classes,
  });

  /// The shape, as produced by a [Generator].
  final Drawable drawable;

  /// Paint for the outline.
  final Tone stroke;

  /// Paint for sketched and solid fills.
  final Tone fill;

  /// Outline width in the doodle's own units.
  final double width;

  /// Width of sketched fill lines.
  final double fillWidth;

  /// Whether the outline swells and tapers as its pen's nib would, the way
  /// skribble's Flutter widgets draw it, rather than keeping one [width]. It
  /// is a filled shape, so it fades in instead of drawing itself on.
  final bool nib;

  /// Extra classes on this mark's `<g>`, for targeted animation.
  final String? classes;
}

/// Renders [marks] as an inline SVG that can draw itself on.
///
/// Every stroked path gets `pathLength="1"`, so the stylesheet can animate
/// `stroke-dashoffset` from 1 to 0 regardless of the path's real length.
/// Each mark is staggered through the `--i` custom property. When [label]
/// is null the drawing is decorative and hidden from assistive technology.
///
/// With [stretch] the SVG fills its positioned parent; keep the parent close
/// to [width] by [height] so strokes are not visibly squashed.
Component doodle({
  required double width,
  required double height,
  required List<Mark> marks,
  String? classes,
  String? label,
  bool stretch = false,
  Map<String, String> attributes = const {},
}) {
  final svg = StringBuffer()
    ..write('<svg xmlns="http://www.w3.org/2000/svg" ')
    ..write(
      'class="${['ink', if (stretch) 'ink--stretch', ?classes].join(' ')}" ',
    )
    ..write('viewBox="0 0 ${_n(width)} ${_n(height)}" ');

  if (stretch) {
    svg.write('preserveAspectRatio="none" ');
  } else {
    svg.write('width="${_n(width)}" height="${_n(height)}" ');
  }

  if (label == null) {
    svg.write('aria-hidden="true" focusable="false"');
  } else {
    svg.write('role="img" aria-label="${_escape(label)}"');
  }

  for (final MapEntry(:key, :value) in attributes.entries) {
    svg.write(' $key="${_escape(value)}"');
  }

  svg.write('>');

  for (final (index, mark) in marks.indexed) {
    final ink = RoughSvg.fromDrawable(
      mark.drawable,
      lightRepeats: stretch,
    ).compact(fractionDigits: 1);
    final solid = ink.solid;
    final sketch = ink.sketch;
    final outline = ink.outline;
    final group = ['mark', ?mark.classes].join(' ');
    svg.write('<g class="$group" style="--i:$index">');

    if (solid.isNotEmpty) {
      svg.write(
        '<path class="ink-solid" d="$solid" '
        'fill="${mark.fill.paint}" stroke="none"/>',
      );
    }

    if (sketch.isNotEmpty) {
      svg.write(
        '<path class="ink-hatch" d="$sketch" pathLength="1" '
        'fill="none" stroke="${mark.fill.paint}" '
        'stroke-width="${_n(mark.fillWidth)}" '
        'stroke-linecap="round" stroke-linejoin="round"/>',
      );
    }

    if (mark.nib) {
      final strokes = [
        for (final path in DrawableInk(
          mark.drawable,
          outlineWidth: mark.width,
          sketchWidth: 0,
          inkSketch: false,
        ).svgPaths())
          if (path.type == OpSetType.path) compactSvgPath(path.data),
      ];
      svg.write(
        '<path class="ink-solid" d="${strokes.join()}" '
        'fill="${mark.stroke.paint}" stroke="none"/>',
      );
    } else if (outline.isNotEmpty) {
      svg.write(
        '<path class="ink-line" d="$outline" pathLength="1" '
        'fill="none" stroke="${mark.stroke.paint}" '
        'stroke-width="${_n(mark.width)}" '
        'stroke-linecap="round" stroke-linejoin="round"/>',
      );
    }

    if (!mark.nib && ink.repeat.isNotEmpty) {
      svg.write(
        '<path class="ink-line" d="${ink.repeat}" pathLength="1" '
        'fill="none" stroke="${mark.stroke.paint}" '
        'stroke-width="${_n(mark.width * RoughPen.ink.repeatWidth)}" '
        'stroke-linecap="round" stroke-linejoin="round"/>',
      );
    }

    svg.write('</g>');
  }

  svg.write('</svg>');

  return RawText(svg.toString());
}

/// Renders one drawing once per pen in [pens].
///
/// With several pens, each copy carries `pen pen--<name>` classes so the
/// stylesheet can show whichever pen the nearest `data-pen` attribute
/// selects. With a single pen the drawing renders once, unclassed.
Component penDoodle({
  required double width,
  required double height,
  required List<Mark> Function(Pen pen) marks,
  List<Pen> pens = Pen.values,
  String? classes,
  bool stretch = false,
}) {
  if (pens.length == 1) {
    return doodle(
      width: width,
      height: height,
      stretch: stretch,
      classes: classes,
      marks: marks(pens.single),
    );
  }

  return Component.fragment([
    for (final pen in pens)
      doodle(
        width: width,
        height: height,
        stretch: stretch,
        classes: ['pen', 'pen--${pen.name}', ?classes].join(' '),
        marks: marks(pen),
      ),
  ]);
}

/// A rough rounded rectangle inset by [inset] inside a [width] by [height]
/// canvas.
///
/// The corners match skribble's Flutter controls: [radius] defaults to a
/// little under a quarter of the short side, at most 12 units, so a
/// checkbox gets soft corners and a card the same curve as `WiredCard`.
Drawable roughBox(
  Generator g,
  double width,
  double height, {
  double inset = 3,
  double? radius,
}) {
  final w = width - inset * 2;
  final h = height - inset * 2;
  final r = radius ?? math.min(12, math.min(w, h) * 0.22);
  return g.roundedRectangle(inset, inset, w, h, r, r, r, r);
}

/// A rough ellipse inset by [inset] inside a [width] by [height] canvas.
Drawable roughOval(
  Generator g,
  double width,
  double height, {
  double inset = 3,
}) => g.ellipse(width / 2, height / 2, width - inset * 2, height - inset * 2);

/// A small circle inset by [inset] inside a [size] square, such as a radio's
/// ring or a switch's knob.
///
/// Drawn in one pass like a round-cornered box. At this size [roughOval]'s
/// two loose passes pull a circle out of shape.
Drawable roughDisc(Generator g, double size, {double inset = 3}) {
  final side = size - inset * 2;
  final r = side / 2;
  return g.roundedRectangle(inset, inset, side, side, r, r, r, r);
}

/// The tick of a checked box [size] wide: two strokes that meet in a point,
/// as `WiredCheckbox` draws it.
Drawable roughTick({double size = 28}) {
  final config = DrawConfig.build(roughness: 0, maxRandomnessOffset: 0);
  return Drawable(
    sets: [
      OpSet(
        type: OpSetType.path,
        ops: [
          Op.move(PointD(size * .23, size * .52)),
          Op.lineTo(PointD(size * .42, size * .71)),
          Op.lineTo(PointD(size * .79, size * .29)),
        ],
      ),
    ],
    options: config,
  );
}

/// A smooth rough curve through [points].
Drawable roughCurve(Generator g, List<(num, num)> points) => g.curvePath([
  for (final (x, y) in points) PointD(x.toDouble(), y.toDouble()),
]);

/// A rough curve through [points] ending in two arrowhead barbs.
List<Drawable> roughArrow(Generator g, List<(num, num)> points) {
  final path = [
    for (final (x, y) in points) PointD(x.toDouble(), y.toDouble()),
  ];
  final tip = path.last;
  final from = path[path.length - 2];
  final angle = math.atan2(tip.y - from.y, tip.x - from.x);
  const spread = math.pi / 6;
  const length = 13.0;

  return [
    g.curvePath(path),
    for (final side in [-1, 1])
      g.line(
        tip.x,
        tip.y,
        tip.x - length * math.cos(angle + side * spread),
        tip.y - length * math.sin(angle + side * spread),
      ),
  ];
}

/// A five-pointed star centred on ([cx], [cy]).
Drawable roughStar(Generator g, double cx, double cy, double radius) {
  return g.polygon([
    for (var i = 0; i < 10; i++)
      PointD(
        cx +
            (i.isEven ? radius : radius * 0.45) *
                math.cos(-math.pi / 2 + i * math.pi / 5),
        cy +
            (i.isEven ? radius : radius * 0.45) *
                math.sin(-math.pi / 2 + i * math.pi / 5),
      ),
  ]);
}

/// A heart that fits a [size] square at ([x], [y]).
Drawable roughHeart(Generator g, double x, double y, double size) {
  return g.curvePath([
    PointD(x + size / 2, y + size * 0.95),
    PointD(x + size * 0.08, y + size * 0.5),
    PointD(x + size * 0.12, y + size * 0.15),
    PointD(x + size * 0.38, y + size * 0.08),
    PointD(x + size / 2, y + size * 0.3),
    PointD(x + size * 0.62, y + size * 0.08),
    PointD(x + size * 0.88, y + size * 0.15),
    PointD(x + size * 0.92, y + size * 0.5),
    PointD(x + size / 2, y + size * 0.95),
  ]);
}

/// A loopy squiggle across a [width] by [height] canvas.
Drawable roughSquiggle(
  Generator g,
  double width,
  double height, {
  int loops = 4,
}) {
  final step = width / (loops * 2);

  return g.curvePath([
    for (var i = 0; i <= loops * 2; i++)
      PointD(4 + i * step * 0.96, i.isEven ? height * 0.7 : height * 0.3),
  ]);
}

String _n(double value) => value == value.roundToDouble()
    ? '${value.toInt()}'
    : value.toStringAsFixed(2);

String _escape(String value) => value
    .replaceAll('&', '&amp;')
    .replaceAll('"', '&quot;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');
