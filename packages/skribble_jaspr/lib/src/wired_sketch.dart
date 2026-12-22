import 'dart:math' as math;

import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/src/ink.dart';
import 'package:skribble_rough/skribble_rough.dart';

/// A point in a [WiredSketch]'s coordinate space, from its top-left corner.
typedef SketchPoint = (num x, num y);

/// A standalone hand-drawn doodle at an explicit size.
///
/// Each constructor draws one shape into an `<svg>` [width] by [height]
/// units across, using those units as its intrinsic size and `viewBox`.
/// Use it for arrows, scribbles, and annotations that the layout components
/// do not cover. CSS can resize it; strokes keep their width.
///
/// A sketch is decorative and hidden from assistive technology unless it
/// has a [label], which gives it `role="img"`.
///
/// ```dart
/// WiredSketch.curve(
///   width: 120,
///   height: 60,
///   points: [(4, 50), (40, 10), (80, 40), (116, 12)],
///   arrowhead: true,
///   label: 'Points to the sign-up form',
/// )
/// ```
class WiredSketch extends StatelessComponent {
  const WiredSketch._(
    this._draw, {
    required this.width,
    required this.height,
    this.seed = 1,
    this.roughness = kWiredRoughness,
    this.fill,
    this.fillStyle = RoughFillStyle.none,
    this.color,
    this.label,
    this.classes,
    super.key,
  }) : layers = const [];

  /// Several shapes, each in its own colour, drawn into one `<svg>`.
  ///
  /// Use it for an illustration made of parts: a brand mark, a sun with
  /// rays, a jar with a lid. Layers paint in order, the first at the
  /// bottom. Each layer draws with its own wobble: layer `i` uses
  /// `seed + i` unless it sets its own [SketchLayer.seed].
  ///
  /// ```dart
  /// WiredSketch.layers(
  ///   width: 120,
  ///   height: 80,
  ///   label: 'A sun over a hill',
  ///   layers: [
  ///     SketchLayer.ellipse(center: (84, 28), width: 36, height: 36,
  ///         fill: 'var(--skribble-wash-1)', fillStyle: RoughFillStyle.hachure),
  ///     SketchLayer.curve(points: const [(4, 76), (40, 44), (116, 76)],
  ///         classes: 'skribble-wash-4'),
  ///   ],
  /// )
  /// ```
  ///
  /// Throws an [ArgumentError] when [layers] is empty.
  WiredSketch.layers({
    required this.width,
    required this.height,
    required List<SketchLayer> layers,
    this.seed = 1,
    this.roughness = kWiredRoughness,
    this.label,
    this.classes,
    super.key,
  }) : layers = List.unmodifiable(layers),
       _draw = null,
       fill = null,
       fillStyle = RoughFillStyle.none,
       color = null {
    if (layers.isEmpty) {
      throw ArgumentError.value(layers, 'layers', 'needs at least one layer');
    }
  }

  /// A rough rectangle inset [inset] units from the sketch's edges.
  factory WiredSketch.rectangle({
    required double width,
    required double height,
    double inset = 3,
    int seed = 1,
    double roughness = kWiredRoughness,
    String? fill,
    RoughFillStyle fillStyle = RoughFillStyle.none,
    String? color,
    String? label,
    String? classes,
    Key? key,
  }) => WiredSketch._(
    (generator) => generator.rectangle(
      inset,
      inset,
      width - inset * 2,
      height - inset * 2,
    ),
    width: width,
    height: height,
    seed: seed,
    roughness: roughness,
    fill: fill,
    fillStyle: fillStyle,
    color: color,
    label: label,
    classes: classes,
    key: key,
  );

  /// A rough ellipse inset [inset] units from the sketch's edges.
  factory WiredSketch.ellipse({
    required double width,
    required double height,
    double inset = 3,
    int seed = 1,
    double roughness = kWiredRoughness,
    String? fill,
    RoughFillStyle fillStyle = RoughFillStyle.none,
    String? color,
    String? label,
    String? classes,
    Key? key,
  }) => WiredSketch._(
    (generator) => generator.ellipse(
      width / 2,
      height / 2,
      width - inset * 2,
      height - inset * 2,
    ),
    width: width,
    height: height,
    seed: seed,
    roughness: roughness,
    fill: fill,
    fillStyle: fillStyle,
    color: color,
    label: label,
    classes: classes,
    key: key,
  );

  /// A rough straight line from [from] to [to], optionally ending in an
  /// [arrowhead].
  factory WiredSketch.line({
    required double width,
    required double height,
    required SketchPoint from,
    required SketchPoint to,
    bool arrowhead = false,
    int seed = 1,
    double roughness = kWiredRoughness,
    String? color,
    String? label,
    String? classes,
    Key? key,
  }) => WiredSketch._(
    (generator) {
      final start = _point(from);
      final end = _point(to);
      final line = generator.line(start.x, start.y, end.x, end.y);

      return arrowhead ? _withArrowhead(generator, line, start, end) : line;
    },
    width: width,
    height: height,
    seed: seed,
    roughness: roughness,
    color: color,
    label: label,
    classes: classes,
    key: key,
  );

  /// A rough closed polygon through [points].
  factory WiredSketch.polygon({
    required double width,
    required double height,
    required List<SketchPoint> points,
    int seed = 1,
    double roughness = kWiredRoughness,
    String? fill,
    RoughFillStyle fillStyle = RoughFillStyle.none,
    String? color,
    String? label,
    String? classes,
    Key? key,
  }) => WiredSketch._(
    (generator) => generator.polygon(points.map(_point).toList()),
    width: width,
    height: height,
    seed: seed,
    roughness: roughness,
    fill: fill,
    fillStyle: fillStyle,
    color: color,
    label: label,
    classes: classes,
    key: key,
  );

  /// A smooth rough curve through [points], optionally ending in an
  /// [arrowhead] that follows the last segment.
  ///
  /// Needs at least two points.
  factory WiredSketch.curve({
    required double width,
    required double height,
    required List<SketchPoint> points,
    bool arrowhead = false,
    int seed = 1,
    double roughness = kWiredRoughness,
    String? color,
    String? label,
    String? classes,
    Key? key,
  }) {
    if (points.length < 2) {
      throw ArgumentError.value(points, 'points', 'needs at least two points');
    }

    return WiredSketch._(
      (generator) {
        final path = points.map(_point).toList();
        final curve = generator.curvePath(path);

        if (!arrowhead) {
          return curve;
        }

        return _withArrowhead(
          generator,
          curve,
          path[path.length - 2],
          path.last,
        );
      },
      width: width,
      height: height,
      seed: seed,
      roughness: roughness,
      color: color,
      label: label,
      classes: classes,
      key: key,
    );
  }

  /// Intrinsic width and `viewBox` width, in CSS pixels.
  final double width;

  /// Intrinsic height and `viewBox` height, in CSS pixels.
  final double height;

  /// Chooses the wobble. The same seed always draws the same doodle.
  final int seed;

  /// How far the hand wanders from the ideal shape. Defaults to
  /// [kWiredRoughness], Flutter's playful amplitude.
  final double roughness;

  /// The fill colour, as any CSS colour. Only closed shapes are filled.
  ///
  /// Rendering throws an [ArgumentError] when [fill] or [color] contains
  /// `;`, `{`, or `}`, which would inject other declarations.
  final String? fill;

  /// The fill pattern for closed shapes.
  final RoughFillStyle fillStyle;

  /// The ink colour, as any CSS colour. Defaults to `--skribble-ink`.
  final String? color;

  /// An accessible description. When null the sketch is decorative.
  final String? label;

  /// Extra CSS classes, added after `skribble-sketch`.
  final String? classes;

  /// The shapes of a [WiredSketch.layers] sketch, bottom first. Empty for
  /// the single-shape constructors.
  final List<SketchLayer> layers;

  final Drawable Function(Generator generator)? _draw;

  @override
  Component build(BuildContext context) {
    final canvas = InkCanvas(width, height);
    final draw = _draw;
    if (draw == null) return _buildLayers(canvas);

    final generator = inkGenerator(
      seed: seed,
      roughness: roughness,
      fillStyle: fillStyle,
    );
    final label = this.label;
    final style = joinStyles([
      if (color case final color?)
        customProperty('--skribble-ink', color, 'color'),
      if (fill case final fill?)
        customProperty('--skribble-fill', fill, 'fill'),
    ]);

    return inkSvg(
      RoughSvg.fromDrawable(draw(generator)),
      canvas,
      classes: joinClasses(['skribble-sketch', classes]),
      stretch: false,
      decorative: label == null,
      attributes: {
        if (style.isNotEmpty) 'style': style,
        if (label != null) ...{'role': 'img', 'aria-label': label},
      },
    );
  }

  Component _buildLayers(InkCanvas canvas) {
    final label = this.label;

    return Component.element(
      tag: 'svg',
      classes: joinClasses(['skribble-sketch', classes]),
      attributes: {
        'viewBox': canvas.viewBox,
        'width': _number(width),
        'height': _number(height),
        if (label == null) 'aria-hidden': 'true',
        'focusable': 'false',
        if (label != null) ...{'role': 'img', 'aria-label': label},
      },
      children: [
        for (final (index, layer) in layers.indexed)
          layer._build(seed: seed + index, roughness: roughness),
      ],
    );
  }
}

/// One shape in a [WiredSketch.layers] sketch, with its own ink, fill, and
/// wobble.
///
/// Coordinates are in the sketch's own space, from its top-left corner.
/// Colours are any CSS colour, such as `var(--skribble-wash-2)`, and
/// [classes] such as `skribble-wash-3` set the fill from the stylesheet.
/// A colour that contains `;`, `{`, or `}` is rejected with an
/// [ArgumentError] when the sketch renders.
final class SketchLayer {
  const SketchLayer._(
    this._draw, {
    this.color,
    this.fill,
    this.fillStyle = RoughFillStyle.none,
    this.seed,
    this.roughness,
    this.classes,
  });

  /// A rough rectangle with its top-left corner at [origin].
  factory SketchLayer.rectangle({
    required SketchPoint origin,
    required double width,
    required double height,
    String? color,
    String? fill,
    RoughFillStyle fillStyle = RoughFillStyle.none,
    int? seed,
    double? roughness,
    String? classes,
  }) => SketchLayer._(
    (generator) => generator.rectangle(_x(origin), _y(origin), width, height),
    color: color,
    fill: fill,
    fillStyle: fillStyle,
    seed: seed,
    roughness: roughness,
    classes: classes,
  );

  /// A rough ellipse [width] by [height] around [center].
  factory SketchLayer.ellipse({
    required SketchPoint center,
    required double width,
    required double height,
    String? color,
    String? fill,
    RoughFillStyle fillStyle = RoughFillStyle.none,
    int? seed,
    double? roughness,
    String? classes,
  }) => SketchLayer._(
    (generator) => generator.ellipse(_x(center), _y(center), width, height),
    color: color,
    fill: fill,
    fillStyle: fillStyle,
    seed: seed,
    roughness: roughness,
    classes: classes,
  );

  /// A rough straight line from [from] to [to], optionally ending in an
  /// [arrowhead].
  factory SketchLayer.line({
    required SketchPoint from,
    required SketchPoint to,
    bool arrowhead = false,
    String? color,
    int? seed,
    double? roughness,
    String? classes,
  }) => SketchLayer._(
    (generator) {
      final start = _point(from);
      final end = _point(to);
      final line = generator.line(start.x, start.y, end.x, end.y);

      return arrowhead ? _withArrowhead(generator, line, start, end) : line;
    },
    color: color,
    seed: seed,
    roughness: roughness,
    classes: classes,
  );

  /// A rough closed polygon through [points].
  factory SketchLayer.polygon({
    required List<SketchPoint> points,
    String? color,
    String? fill,
    RoughFillStyle fillStyle = RoughFillStyle.none,
    int? seed,
    double? roughness,
    String? classes,
  }) => SketchLayer._(
    (generator) => generator.polygon(points.map(_point).toList()),
    color: color,
    fill: fill,
    fillStyle: fillStyle,
    seed: seed,
    roughness: roughness,
    classes: classes,
  );

  /// A smooth rough curve through [points], optionally ending in an
  /// [arrowhead]. Needs at least two points.
  factory SketchLayer.curve({
    required List<SketchPoint> points,
    bool arrowhead = false,
    String? color,
    int? seed,
    double? roughness,
    String? classes,
  }) {
    if (points.length < 2) {
      throw ArgumentError.value(points, 'points', 'needs at least two points');
    }

    return SketchLayer._(
      (generator) {
        final path = points.map(_point).toList();
        final curve = generator.curvePath(path);

        return arrowhead
            ? _withArrowhead(generator, curve, path[path.length - 2], path.last)
            : curve;
      },
      color: color,
      seed: seed,
      roughness: roughness,
      classes: classes,
    );
  }

  /// The ink colour. Defaults to the sketch's `--skribble-ink`.
  final String? color;

  /// The fill colour for a closed shape. Defaults to `--skribble-fill`, then
  /// the accent.
  final String? fill;

  /// The fill pattern for a closed shape.
  final RoughFillStyle fillStyle;

  /// This layer's wobble. Null uses the sketch's seed plus the layer's
  /// index.
  final int? seed;

  /// How far the hand wanders. Null uses the sketch's roughness.
  final double? roughness;

  /// Extra CSS classes on the layer's `<g>`, after `skribble-sketch-layer`,
  /// such as `skribble-wash-2`.
  final String? classes;

  final Drawable Function(Generator generator) _draw;

  Component _build({required int seed, required double roughness}) {
    final generator = inkGenerator(
      seed: this.seed ?? seed,
      roughness: this.roughness ?? roughness,
      fillStyle: fillStyle,
    );
    final style = joinStyles([
      if (color case final color?)
        customProperty('--skribble-ink', color, 'color'),
      if (fill case final fill?)
        customProperty('--skribble-fill', fill, 'fill'),
    ]);

    return Component.element(
      tag: 'g',
      classes: joinClasses(['skribble-sketch-layer', classes]),
      attributes: {if (style.isNotEmpty) 'style': style},
      children: inkPaths(RoughSvg.fromDrawable(_draw(generator))),
    );
  }
}

double _x(SketchPoint point) => point.$1.toDouble();

double _y(SketchPoint point) => point.$2.toDouble();

String _number(double value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value';

PointD _point(SketchPoint point) =>
    PointD(point.$1.toDouble(), point.$2.toDouble());

/// Adds two short barbs at [tip], angled back along the [from] direction.
Drawable _withArrowhead(
  Generator generator,
  Drawable shaft,
  PointD from,
  PointD tip,
) {
  const spread = math.pi / 7;
  final angle = math.atan2(tip.y - from.y, tip.x - from.x);
  final length = math.min(14, from.distanceTo(tip) * 0.6);
  final barbs = [
    for (final side in [-spread, spread])
      generator.line(
        tip.x,
        tip.y,
        tip.x - length * math.cos(angle + side),
        tip.y - length * math.sin(angle + side),
      ),
  ];

  return Drawable(
    options: shaft.options,
    sets: [...shaft.sets, for (final barb in barbs) ...barb.sets],
  );
}
