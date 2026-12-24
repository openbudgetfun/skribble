import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'canvas/wired_waver.dart';
import 'rough/skribble_rough.dart';
import 'wired_svg_icon_data.dart';

/// Fill strategy used by `WiredSvgIcon` and `WiredIcon`.
///
/// Applies to silhouettes drawn in the ambient icon colour. Artwork with its
/// own colours, and icons drawn as strokes, keep their authored paint.
enum WiredIconFillStyle {
  /// The silhouette's outline only, inked with the theme pen.
  none,

  /// A solid silhouette.
  solid,

  /// Parallel pen strokes inside the silhouette, plus its outline.
  hachure,

  /// Two crossing sets of pen strokes inside the silhouette, plus its outline.
  crossHatch,

  /// Coloured in with broad, overlapping marker strokes, then outlined with
  /// the theme pen, the way a filled shape is drawn by hand. The strokes
  /// darken where they overlap, so the fill keeps a visible grain.
  marker,
}

/// Converts a Flutter icon weight (100–700, normal 400) into a pen multiplier.
///
/// Normal is 1. Thin (100) halves the pen and bold (700) draws it 1.75 times
/// as wide, so the extremes stay legible at 24 logical pixels.
double wiredIconWeightFactor(double weight) {
  final w = weight.clamp(100.0, 900.0);
  return w <= 400 ? 0.5 + 0.5 * (w - 100) / 300 : 1 + 0.75 * (w - 400) / 300;
}

/// The side of the grid that pens for silhouettes are measured on. Most icon
/// sets are drawn on it, and one with a larger viewBox, such as Material
/// Symbols' 960 units, takes the same pen at the same rendered size.
const double _penGrid = 24;

/// Pen width of an ambient silhouette's outline and weight adjustments, in
/// units of [_penGrid]. Silhouette icons are drawn as if their strokes were
/// this wide, which is what most icon sets use.
const double _silhouettePen = 2;

/// How far a filled shape's edges waver, relative to [waverPath]'s default.
/// Filled shapes have no pen stroke to carry the hand, so their outline has
/// to wander visibly for the icon to read as drawn.
const double _silhouetteWaver = 0.2;

/// Maximum sub-pixel Ramer–Douglas–Peucker tolerance for icon pen outlines.
const double _maxIconOutlineTolerance = 0.15;

/// Icon geometry scaled into a square of the rendered size.
final class PreparedIconPrimitive {
  PreparedIconPrimitive._({
    required this.source,
    required this.scaleX,
    required this.scaleY,
    required this.dx,
    required this.dy,
    required this.transform,
    required this.fillColor,
    required this.strokeColor,
    required this.fillIsAmbient,
    required this.strokeIsAmbient,
    required this.strokeWidth,
    required this.scale,
    required this.penScale,
  });

  /// Original SVG primitive in source viewBox coordinates.
  final WiredSvgPrimitive source;

  /// Horizontal scale applied from viewBox to rendered pixels (negative when
  /// horizontally mirrored).
  final double scaleX;

  /// Vertical scale applied from viewBox to rendered pixels.
  final double scaleY;

  /// Horizontal translation in rendered pixels.
  final double dx;

  /// Vertical translation in rendered pixels.
  final double dy;

  /// Affine 4×4 matrix matching [scaleX], [scaleY], [dx], [dy].
  final Float64List transform;

  /// The closed shape, in rendered coordinates. Built lazily so pure-Dart
  /// SVG wavering avoids unnecessary Skia `Path.transform` FFI calls.
  late final Path path = source.buildPath().transform(transform);

  /// The stroke centreline, with dashes expanded, in rendered coordinates.
  /// Shares [path] when no dash pattern is set instead of transforming twice.
  late final Path strokePath = source.strokeDashArray.isEmpty
      ? path
      : source.buildStrokePath().transform(transform);

  /// Clip shapes, in rendered coordinates.
  late final List<Path> clips = source.clipPaths.isEmpty
      ? const []
      : [
          for (final clip in source.clipPaths)
            WiredSvgPrimitive.path(clip).buildPath().transform(transform),
        ];

  /// Resolved fill colour, or null when the source specified no plain colour.
  final Color? fillColor;

  /// Resolved stroke colour, or null when the source specified no plain colour.
  final Color? strokeColor;

  /// Whether the source asked for `currentColor` on the fill.
  final bool fillIsAmbient;

  /// Whether the source asked for `currentColor` on the stroke.
  final bool strokeIsAmbient;

  /// Authored stroke width, in rendered coordinates.
  final double strokeWidth;

  /// Rendered pixels per source unit.
  final double scale;

  /// Rendered pixels per unit of the 24-unit grid that a silhouette's outline
  /// and fill strokes are measured on, whatever the source's own viewBox is.
  final double penScale;

  /// Fill type matching [source]'s fill rule.
  PathFillType get fillType => switch (source.fillRule) {
    WiredSvgFillRule.nonZero => PathFillType.nonZero,
    WiredSvgFillRule.evenOdd => PathFillType.evenOdd,
  };

  /// Whether the source draws a stroke at all.
  bool get strokes => strokeColor != null || strokeIsAmbient;

  /// Whether the source fills the shape with its own paint.
  bool get fills => fillColor != null || fillIsAmbient;

  /// Whether this primitive carries any paint of its own. Primitives without
  /// paint are silhouettes drawn in the ambient colour with a fill style.
  bool get hasOwnPaint => strokes || fills;
}

/// Scales [data] into a [size]-pixel square, mirroring it when [flip] is set.
List<PreparedIconPrimitive> prepareIconPrimitives(
  WiredSvgIconData data,
  double size, {
  bool flip = false,
}) {
  final scale = math.min(size / data.width, size / data.height);
  final width = data.width * scale;
  final padX = (size - width) / 2;
  final padY = (size - data.height * scale) / 2;
  final scaleX = flip ? -scale : scale;
  final tx = flip ? padX + width : padX;
  final transform = Float64List(16)
    ..[0] = scaleX
    ..[5] = scale
    ..[10] = 1
    ..[12] = tx
    ..[13] = padY
    ..[15] = 1;

  return [
    for (final primitive in data.primitives)
      PreparedIconPrimitive._(
        source: primitive,
        scaleX: scaleX,
        scaleY: scale,
        dx: tx,
        dy: padY,
        transform: transform,
        fillColor: _parseSvgColor(primitive.fillColor),
        strokeColor: _parseSvgColor(primitive.strokeColor),
        fillIsAmbient: primitive.fillColor == 'currentColor',
        strokeIsAmbient: primitive.strokeColor == 'currentColor',
        strokeWidth: primitive.strokeWidth * scale,
        scale: scale,
        penScale: size / _penGrid,
      ),
  ];
}

/// Parses an SVG paint colour (`#RGB`, `#RRGGBB`, `#RRGGBBAA`) into a [Color].
///
/// Returns null for anything that is not a plain colour, including `none`,
/// `currentColor`, and `url(...)` references.
Color? _parseSvgColor(String? value) {
  if (value == null) return null;
  var hex = value.trim();
  if (!hex.startsWith('#')) return null;
  hex = hex.substring(1);
  if (hex.length == 3) hex = hex.split('').map((c) => c + c).join();
  if (hex.length == 8) {
    final rgba = int.tryParse(hex, radix: 16);
    return rgba == null ? null : Color(((rgba & 255) << 24) | (rgba >> 8));
  }
  if (hex.length != 6) return null;
  final rgb = int.tryParse(hex, radix: 16);
  return rgb == null ? null : Color(0xFF000000 | rgb);
}

/// Colour-independent prepared geometry for one icon configuration.
///
/// Shared across [WiredSvgIconPainter] instances that differ only in ambient
/// `color` or `markerColor`, so colour animations and multi-coloured grids
/// reuse every wavered contour and pen outline without regenerating geometry.
final class WiredSvgIconGeometry {
  /// Prepares geometry for [primitives] with the given layout and pen inputs.
  WiredSvgIconGeometry({
    required this.primitives,
    required this.fillStyle,
    required this.weight,
    required this.drawConfig,
    required this.hachureGap,
    required this.hachureAngle,
  });

  /// Scaled primitives from [prepareIconPrimitives].
  final List<PreparedIconPrimitive> primitives;

  /// How ambient silhouettes are filled.
  final WiredIconFillStyle fillStyle;

  /// Pen multiplier from [wiredIconWeightFactor] and the theme's ink weight.
  final double weight;

  /// Wavering amplitude, seed, and pen.
  final DrawConfig drawConfig;

  /// Distance between hachure strokes, in logical pixels.
  final double hachureGap;

  /// Angle of hachure strokes, in degrees.
  final double hachureAngle;

  /// A private copy of [drawConfig]'s random stream for hachure lines so an
  /// icon's strokes never depend on what else shared the caller's config.
  late final DrawConfig _hachureConfig = drawConfig.copyWith();

  late final List<_PrimitiveGeometry> _items = [
    for (final (index, primitive) in primitives.indexed)
      _PrimitiveGeometry(primitive, this, index),
  ];
}

/// Paints prepared icon geometry with a smooth wavering field and the pen.
///
/// Every derived shape is built once in [geometry] and shared across painters
/// that differ only in [color] or [markerColor].
final class WiredSvgIconPainter extends CustomPainter {
  /// Creates a painter for [primitives] in [color] at pen [weight].
  ///
  /// When [geometry] is supplied, it is reused directly instead of preparing
  /// new contours and pen outlines.
  WiredSvgIconPainter({
    required this.primitives,
    required this.color,
    required this.fillStyle,
    required this.weight,
    required this.drawConfig,
    required this.hachureGap,
    required this.hachureAngle,
    this.markerColor,
    WiredSvgIconGeometry? geometry,
  }) : geometry =
           geometry ??
           WiredSvgIconGeometry(
             primitives: primitives,
             fillStyle: fillStyle,
             weight: weight,
             drawConfig: drawConfig,
             hachureGap: hachureGap,
             hachureAngle: hachureAngle,
           );

  /// Geometry from [prepareIconPrimitives].
  final List<PreparedIconPrimitive> primitives;

  /// Shared colour-independent wavered geometry and pen outlines.
  final WiredSvgIconGeometry geometry;

  /// The ambient icon colour.
  final Color color;

  /// How ambient silhouettes are filled.
  final WiredIconFillStyle fillStyle;

  /// The colour of [WiredIconFillStyle.marker] strokes. Null uses [color]
  /// at 72% opacity.
  final Color? markerColor;

  /// Pen multiplier from [wiredIconWeightFactor] and the theme's ink weight.
  final double weight;

  /// Wavering amplitude, seed, and pen.
  final DrawConfig drawConfig;

  /// <!-- {=dartHachureGap|trim|linePrefix:"  /// "} -->
  /// Distance between hachure strokes, in logical pixels.
  /// <!-- {/dartHachureGap} -->
  ///
  /// Gaps below half a pixel draw at half a pixel.
  final double hachureGap;

  /// <!-- {=dartHachureAngle|trim|linePrefix:"  /// "} -->
  /// Angle of hachure strokes, in degrees.
  /// <!-- {/dartHachureAngle} -->
  final double hachureAngle;

  late final Paint _ambientSolid = _solid(color);
  late final Paint _layerPaint = Paint();
  late final List<_PrimitivePaints> _paints = [
    for (final item in geometry._items) _PrimitivePaints(item, this),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final items = geometry._items;
    final paints = _paints;
    for (var i = 0; i < items.length; i++) {
      _paintItem(canvas, items[i], paints[i]);
    }
  }

  void _paintItem(
    Canvas canvas,
    _PrimitiveGeometry item,
    _PrimitivePaints paints,
  ) {
    final primitive = item.primitive;
    final hasClips = primitive.clips.isNotEmpty;
    if (hasClips) {
      canvas.save();
      primitive.clips.forEach(canvas.clipPath);
    }

    if (primitive.hasOwnPaint) {
      if (primitive.fills) {
        if (primitive.fillIsAmbient && !primitive.strokes) {
          _paintSilhouette(canvas, item, paints);
        } else {
          canvas.drawPath(item._fill, paints._ownFillSolid);
        }
      }
      if (primitive.strokes) {
        canvas.drawPath(item._strokeInk, paints._ownStrokeSolid);
      }
    } else {
      _paintSilhouette(canvas, item, paints);
    }

    if (hasClips) {
      canvas.restore();
    }
  }

  void _paintSilhouette(
    Canvas canvas,
    _PrimitiveGeometry item,
    _PrimitivePaints paints,
  ) {
    switch (fillStyle) {
      case WiredIconFillStyle.none:
        canvas.drawPath(item._outlineInk, _ambientSolid);
      case WiredIconFillStyle.solid:
        _paintWeightedFill(canvas, item, paints);
      case WiredIconFillStyle.hachure:
        canvas
          ..save()
          ..clipPath(item._fill)
          ..drawPath(item._hachure, paints._hachureStroke)
          ..restore()
          ..drawPath(item._outlineInk, _ambientSolid);
      case WiredIconFillStyle.marker:
        canvas
          ..save()
          ..clipPath(item._fill)
          ..drawPath(item._markerEven, paints._markerPaint)
          ..drawPath(item._markerOdd, paints._markerPaint)
          ..restore()
          ..drawPath(item._outlineInk, _ambientSolid);
      case WiredIconFillStyle.crossHatch:
        canvas
          ..save()
          ..clipPath(item._fill)
          ..drawPath(item._hachure, paints._hachureStroke)
          ..drawPath(item._crossHatch, paints._hachureStroke)
          ..restore()
          ..drawPath(item._outlineInk, _ambientSolid);
    }
  }

  void _paintWeightedFill(
    Canvas canvas,
    _PrimitiveGeometry item,
    _PrimitivePaints paints,
  ) {
    final change = item._weightChange;
    if (change.abs() < 0.05) {
      canvas.drawPath(item._fill, _ambientSolid);
      return;
    }
    if (change > 0) {
      canvas
        ..drawPath(item._fill, _ambientSolid)
        ..drawPath(item._fill, paints._growEdge!);
      return;
    }
    canvas
      ..saveLayer(item._fill.getBounds().inflate(2), _layerPaint)
      ..drawPath(item._fill, _ambientSolid)
      ..drawPath(item._fill, paints._shrinkEdge!)
      ..restore();
  }

  static Paint _solid(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  @override
  bool shouldRepaint(WiredSvgIconPainter oldDelegate) =>
      !identical(oldDelegate.geometry, geometry) &&
          (oldDelegate.primitives != primitives ||
              oldDelegate.fillStyle != fillStyle ||
              oldDelegate.weight != weight ||
              oldDelegate.drawConfig != drawConfig ||
              oldDelegate.hachureGap != hachureGap ||
              oldDelegate.hachureAngle != hachureAngle) ||
      oldDelegate.color != color ||
      oldDelegate.markerColor != markerColor;
}

/// Colour-bound paints cached per primitive on a [WiredSvgIconPainter].
final class _PrimitivePaints {
  _PrimitivePaints(this.item, this.painter);

  final _PrimitiveGeometry item;
  final WiredSvgIconPainter painter;

  late final Paint _ownFillSolid = WiredSvgIconPainter._solid(
    item.primitive.fillColor ?? painter.color,
  );
  late final Paint _ownStrokeSolid = WiredSvgIconPainter._solid(
    item.primitive.strokeColor ?? painter.color,
  );

  late final Paint _markerPaint = Paint()
    ..color =
        painter.markerColor ??
        painter.color.withValues(alpha: painter.color.a * 0.72)
    ..style = PaintingStyle.stroke
    ..strokeWidth = item._markerWidth
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  late final Paint _hachureStroke = Paint()
    ..color = painter.color
    ..style = PaintingStyle.stroke
    ..strokeWidth = item._hachureWidth
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  late final Paint? _growEdge = item._weightChange >= 0.05
      ? _edge(painter.color, item._weightChange)
      : null;

  late final Paint? _shrinkEdge = item._weightChange <= -0.05
      ? (_edge(const Color(0xff000000), -item._weightChange)
          ..blendMode = BlendMode.dstOut)
      : null;

  static Paint _edge(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true;
}

/// The cached colour-independent geometry for one primitive.
final class _PrimitiveGeometry {
  _PrimitiveGeometry(this.primitive, this.owner, this.index);

  final PreparedIconPrimitive primitive;
  final WiredSvgIconGeometry owner;
  final int index;

  DrawConfig get _config => owner.drawConfig;

  /// The pen width a silhouette is drawn as if it had, at this weight.
  double get _silhouetteWidth =>
      _silhouettePen * primitive.penScale * owner.weight;

  /// How much the weight grows (positive) or shrinks (negative) the
  /// silhouette, in rendered pixels.
  late final double _weightChange =
      _silhouettePen * primitive.penScale * (owner.weight - 1);

  late final double _markerWidth = 2.2 * primitive.penScale;
  late final double _hachureWidth = math.max(0.6, _silhouetteWidth * 0.4);

  List<WaveredContour> _waverSource({
    required double amplitude,
    required bool forStroke,
  }) {
    final source = primitive.source;
    if (forStroke && source.strokeDashArray.isNotEmpty) {
      return waverPath(
        primitive.strokePath,
        _config,
        bounds: primitive.path.getBounds(),
        amplitude: amplitude,
      );
    }
    return switch (source) {
      WiredSvgPathPrimitive(:final data) => waverSvgPath(
        data,
        _config,
        scaleX: primitive.scaleX,
        scaleY: primitive.scaleY,
        dx: primitive.dx,
        dy: primitive.dy,
        amplitude: amplitude,
      ),
      WiredSvgCirclePrimitive(:final cx, :final cy, :final radius) => waverOval(
        cx * primitive.scaleX + primitive.dx,
        cy * primitive.scaleY + primitive.dy,
        radius * primitive.scale,
        radius * primitive.scale,
        _config,
        amplitude: amplitude,
      ),
      WiredSvgEllipsePrimitive(
        :final cx,
        :final cy,
        :final radiusX,
        :final radiusY,
      ) =>
        waverOval(
          cx * primitive.scaleX + primitive.dx,
          cy * primitive.scaleY + primitive.dy,
          radiusX * primitive.scale,
          radiusY * primitive.scale,
          _config,
          amplitude: amplitude,
        ),
    };
  }

  late final List<WaveredContour> _fillContours = _waverSource(
    amplitude: _silhouetteWaver,
    forStroke: false,
  );

  late final Path _fill = waveredPolygons(
    _fillContours,
    fillType: primitive.fillType,
  );

  late final List<WaveredContour> _strokeContours = _waverSource(
    amplitude: 0.12,
    forStroke: true,
  );

  /// Pen ink along the authored stroke.
  late final Path _strokeInk = _ink(
    _strokeContours,
    primitive.strokeWidth * owner.weight,
  );

  /// Pen ink along the silhouette's outline.
  late final Path _outlineInk = _ink(
    _fillContours,
    _silhouetteWidth * (owner.fillStyle == WiredIconFillStyle.none ? 0.8 : 0.5),
  );

  late final Path _hachure = _hachureCentrelines(owner.hachureAngle);
  late final Path _crossHatch = _hachureCentrelines(owner.hachureAngle + 90);

  /// Marker strokes are a little wider than their spacing, so neighbours
  /// overlap. Alternate strokes go in separate paths: each path paints once
  /// with a translucent marker, and the overlaps between the two darken.
  late final (Path, Path) _marker = _markerInk(owner.hachureAngle);
  Path get _markerEven => _marker.$1;
  Path get _markerOdd => _marker.$2;

  Path _ink(List<WaveredContour> contours, double width) {
    final sink = PathInkOutline();
    final tolerance = math.min(_maxIconOutlineTolerance, width * 0.03);
    for (final (contourIndex, contour) in contours.indexed) {
      if (contour.points.length < 2) continue;
      if (_dot(contour, width) case final dot?) {
        sink.path.addOval(dot);
        continue;
      }
      contour
          .toInkStroke(
            width: width,
            pen: _penFor(contour, width),
            seed: _config.seed * 7919 + index * 131 + contourIndex,
          )
          .writeOutline(sink, tolerance: tolerance);
    }
    return sink.path;
  }

  /// The mark of a pen that lands and lifts in one place, or null when
  /// [contour] goes somewhere.
  ///
  /// Line icons write a dot, such as the one on an "i" or the pips of a die,
  /// as a line with next to no length, or as a ring no wider than the pen. Ink
  /// along the first would have no width, and round the second would leave a
  /// hole in the middle.
  static Rect? _dot(WaveredContour contour, double width) {
    final first = contour.points.first;
    var bounds = Rect.fromPoints(first, first);
    for (final point in contour.points) {
      bounds = bounds.expandToInclude(Rect.fromPoints(point, point));
    }
    final ring =
        contour.closed ||
        contour.points.length > 3 &&
            (contour.points.last - first).distance < width * .4;
    return bounds.longestSide > width * (ring ? 1.4 : .6)
        ? null
        : bounds.inflate(width * .58);
  }

  /// The theme's pen, held steadier for a short line.
  ///
  /// A pen thins as it lands and lifts. On a line only a few pen widths long,
  /// such as an arm of a plus, that leaves a spindle, so the ends keep more of
  /// their width the shorter the line is. Points are about a pixel apart.
  RoughPen _penFor(WaveredContour contour, double width) {
    final pen = _config.pen;
    final length = contour.points.length / math.max(width, .1);
    if (contour.closed || length >= 16) return pen;
    final steady = ((16 - length) / 8).clamp(0.0, 1.0);
    double hold(double end, double least) =>
        end >= least ? end : end + (least - end) * steady;
    return pen.copyWith(
      startWidth: hold(pen.startWidth, .9),
      endWidth: hold(pen.endWidth, .82),
    );
  }

  (Path, Path) _markerInk(double angleDegrees) {
    final bounds = _fill.getBounds();
    if (bounds.isEmpty) return (Path(), Path());
    final gap = _markerWidth * 0.7;
    final radians = angleDegrees * (math.pi / 180);
    final direction = Offset(math.cos(radians), math.sin(radians));
    final normal = Offset(-direction.dy, direction.dx);
    final reach = bounds.longestSide;
    final span =
        bounds.width * normal.dx.abs() + bounds.height * normal.dy.abs();
    final count = (span / gap / 2).ceil() + 1;
    final bow = 0.35 * primitive.penScale * _config.roughness;
    final even = Path();
    final odd = Path();
    for (var i = -count; i <= count; i++) {
      final base = bounds.center + normal * (gap * i);
      final start = base - direction * reach;
      final end = base + direction * reach;
      // Each stroke bows a little, by a seeded amount, like a quick pass of
      // a hand-held marker.
      final control =
          base + normal * (bow * math.sin(i * 1.7 + _config.seed + index));
      (i.isEven ? even : odd)
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    }
    return (even, odd);
  }

  /// Generates rough double-line hachure centrelines directly as a stroked
  /// `Path`, avoiding building a filled pen polygon for every hatch stroke.
  Path _hachureCentrelines(double angleDegrees) {
    final bounds = _fill.getBounds();
    if (bounds.isEmpty) return Path();
    // A zero or negative gap would ask for infinitely many strokes.
    final gap = math.max(owner.hachureGap, 0.5);
    final radians = angleDegrees * (math.pi / 180);
    final direction = Offset(math.cos(radians), math.sin(radians));
    final normal = Offset(-direction.dy, direction.dx);
    final reach = bounds.longestSide;
    final span =
        bounds.width * normal.dx.abs() + bounds.height * normal.dy.abs();
    final count = (span / gap / 2).ceil() + 1;
    final path = Path();
    final generator = Generator(owner._hachureConfig, NoFiller());
    for (var i = -count; i <= count; i++) {
      final base = bounds.center + normal * (gap * i);
      final start = base - direction * reach;
      final end = base + direction * reach;
      final line = generator.line(start.dx, start.dy, end.dx, end.dy);
      for (final set in line.sets) {
        for (final op in set.ops) {
          final pts = op.data;
          switch (op.op) {
            case OpType.move:
              path.moveTo(pts[0].x, pts[0].y);
            case OpType.lineTo:
              path.lineTo(pts[0].x, pts[0].y);
            case OpType.curveTo:
              path.cubicTo(
                pts[0].x,
                pts[0].y,
                pts[1].x,
                pts[1].y,
                pts[2].x,
                pts[2].y,
              );
          }
        }
      }
    }
    // Painting clips this to the silhouette.
    return path;
  }
}
