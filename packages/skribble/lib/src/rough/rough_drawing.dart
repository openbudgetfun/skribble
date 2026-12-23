import 'dart:ui';

import 'package:skribble_rough/skribble_rough.dart';

/// A snapshot of generated ink, reusable across animation frames.
///
/// Geometry, pen outlines, and contour lengths are retained locally. Recreate
/// this object when the shape, size, seed, pen, or paints change. It never
/// modifies its inputs.
///
/// Outlines are laid down with the drawable's `RoughPen` (from
/// [Drawable.options]), simplified within a sub-pixel tolerance so curves stay
/// fast to tessellate; a drawable without options uses the classic
/// constant-width stroke. Sketched fills (`OpSetType.fillSketch`) stroke their
/// rough centrelines by default for speed — pass `inkSketch: true` to ink
/// every fill stroke with the variable-width pen instead. Use
/// [DrawableInk.svgPaths] on the same drawable to export pen ink as SVG.
class RoughDrawing {
  /// Copies the generated operations and paints into a stable drawing.
  ///
  /// Set [inkSketch] to `true` to also generate variable-width pen outlines
  /// for every sketched fill stroke (`OpSetType.fillSketch`). Defaults to
  /// `false`, stroking the rough fill centrelines directly.
  RoughDrawing(
    Drawable drawable,
    Paint borderPaint,
    Paint fillPaint, {
    bool inkSketch = false,
  }) : _borderPaint = Paint.from(borderPaint),
       _fillPaint = Paint.from(fillPaint),
       _sets = [
         for (final set in DrawableInk(
           drawable,
           outlineWidth: borderPaint.strokeWidth,
           sketchWidth: fillPaint.strokeWidth,
           inkOutline: borderPaint.style == PaintingStyle.stroke,
           inkSketch: inkSketch && fillPaint.style == PaintingStyle.stroke,
         ).sets)
           _InkSet(set),
       ],
       _children = null;

  /// Composes several prepared [layers] into one drawing, painted in order.
  ///
  /// Multi-layer custom painters can return this from
  /// `WiredPainterBase.prepare` so `WiredPainter` caches every layer together
  /// instead of regenerating them on each paint.
  RoughDrawing.layers(Iterable<RoughDrawing> layers)
    : _borderPaint = Paint(),
      _fillPaint = Paint(),
      _sets = const [],
      _children = List<RoughDrawing>.unmodifiable(layers);

  final Paint _borderPaint;
  final Paint _fillPaint;
  final List<_InkSet> _sets;
  final List<RoughDrawing>? _children;

  /// The sets in paint order (solid fill, patterned fill, outline), grouped
  /// once so painting every frame of an animation filters nothing.
  late final List<(OpSetType, List<_InkSet>)> _layers = [
    for (final type in const [
      OpSetType.fillPath,
      OpSetType.fillSketch,
      OpSetType.path,
    ])
      (type, _sets.where((set) => set.type == type).toList(growable: false)),
  ];

  /// The fill paints as fill-style versions of the stroke paints, prepared
  /// once so animating progress does not allocate per frame.
  late final Paint _borderInk = Paint.from(_borderPaint)
    ..style = PaintingStyle.fill;
  late final Paint _fillInk = Paint.from(_fillPaint)
    ..style = PaintingStyle.fill;

  /// Draws an outline, followed by overlapping strokes of patterned fill.
  ///
  /// [progress] is clamped to 0–1. Solid backgrounds remain opaque to preserve
  /// label contrast. [pressure] reinforces the existing pen up to 25 percent,
  /// without moving the outline or changing its seed. Non-finite progress
  /// settles the drawing; non-finite pressure uses the resting pen.
  ///
  /// [outlineColor], when given, inks the outline in that color for this
  /// paint only. One prepared drawing can then follow a color animation,
  /// such as a focus fade, without regenerating its geometry.
  ///
  /// [washColor] moves the fill towards that colour by [wash], from zero to
  /// one, in the same way: hovering and pressing a control recolours its fill
  /// without drawing it again.
  void paint(
    Canvas canvas, {
    double progress = 1,
    double pressure = 0,
    Color? outlineColor,
    Color? washColor,
    double wash = 0,
  }) {
    if (_children case final children?) {
      for (final layer in children) {
        layer.paint(
          canvas,
          progress: progress,
          pressure: pressure,
          outlineColor: outlineColor,
          washColor: washColor,
          wash: wash,
        );
      }
      return;
    }
    if (washColor != null && wash > 0) {
      final resting = _fillPaint.color;
      final washed = Color.lerp(resting, washColor, wash.clamp(0.0, 1.0))!;
      _fillPaint.color = washed;
      _fillInk.color = washed;
      try {
        paint(
          canvas,
          progress: progress,
          pressure: pressure,
          outlineColor: outlineColor,
        );
      } finally {
        _fillPaint.color = resting;
        _fillInk.color = resting;
      }
      return;
    }
    if (outlineColor == null || outlineColor == _borderPaint.color) {
      _paint(canvas, progress, pressure);
      return;
    }
    final resting = _borderPaint.color;
    _borderPaint.color = outlineColor;
    _borderInk.color = outlineColor;
    try {
      _paint(canvas, progress, pressure);
    } finally {
      _borderPaint.color = resting;
      _borderInk.color = resting;
    }
  }

  void _paint(Canvas canvas, double progress, double pressure) {
    final t = progress.isFinite ? progress.clamp(0.0, 1.0) : 1.0;
    final emphasis = pressure.isFinite ? pressure.clamp(0.0, 1.0) : 0.0;
    final outlineProgress = (t / 0.65).clamp(0.0, 1.0);
    final fillProgress = ((t - 0.3) / 0.7).clamp(0.0, 1.0);
    for (final (type, sets) in _layers) {
      if (sets.isEmpty) continue;
      final isOutline = type == OpSetType.path;
      final fraction = isOutline ? outlineProgress : fillProgress;
      final paint = isOutline ? _borderPaint : _fillPaint;
      final ink = isOutline ? _borderInk : _fillInk;
      // Metrics are lazy, so ordinary static painting never measures paths.
      var remaining =
          fraction == 1 || fraction == 0 || type == OpSetType.fillPath
          ? 0.0
          : sets.fold(0.0, (sum, set) => sum + set.length) * fraction;
      for (final set in sets) {
        if (type == OpSetType.fillPath) {
          canvas.drawPath(set.centreline, _fillInk);
          continue;
        }
        if (fraction == 0) continue;
        set.paint(
          canvas,
          paint,
          ink,
          distance: fraction == 1 ? double.infinity : remaining,
          emphasis: isOutline ? emphasis : 0,
        );
        if (fraction != 1) remaining -= set.length;
      }
    }
  }
}

/// One prepared op set with its Flutter paths cached.
class _InkSet {
  _InkSet(DrawableInkSet ink)
    : type = ink.type,
      centreline = _roughPath(ink.ops),
      _strokes = ink.strokes?.map(_PathStroke.new).toList(growable: false) {
    if (type == OpSetType.fillPath) centreline.close();
  }

  final OpSetType type;

  /// The rough centreline, or the closed polygon of a solid fill.
  final Path centreline;

  /// Pen strokes, one per contour, or null when the set is stroked uniformly.
  final List<_PathStroke>? _strokes;

  late final List<PathMetric> _metrics = centreline.computeMetrics().toList();
  late final List<Path> _contours = [
    for (final metric in _metrics) metric.extractPath(0, metric.length),
  ];

  /// Distance the pen travels to draw this set completely.
  late final double length = switch (_strokes) {
    final strokes? => strokes.fold(0, (sum, stroke) => sum + stroke.length),
    null => _metrics.fold(0, (sum, metric) => sum + metric.length),
  };

  void paint(
    Canvas canvas,
    Paint paint,
    Paint inkPaint, {
    required double distance,
    required double emphasis,
  }) {
    final strokes = _strokes;
    if (strokes == null) {
      final path = distance >= length ? centreline : _prefix(distance);
      canvas.drawPath(
        path,
        emphasis == 0
            ? paint
            : (Paint.from(paint)
                ..strokeWidth = paint.strokeWidth * (1 + emphasis * 0.25)),
      );
      return;
    }

    // Stroking an outline grows it evenly on both sides, which reinforces
    // the pen without rebuilding the tapered geometry.
    final reinforce = emphasis == 0
        ? null
        : (Paint.from(paint)
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = paint.strokeWidth * emphasis * 0.25);
    var remaining = distance;
    for (final stroke in strokes) {
      if (remaining <= 0) break;
      final outline = stroke.prefix(remaining);
      canvas.drawPath(outline, inkPaint);
      if (reinforce != null) canvas.drawPath(outline, reinforce);
      remaining -= stroke.length;
    }
  }

  Path _prefix(double distance) {
    var remaining = distance;
    final result = Path();
    for (var i = 0; i < _metrics.length && remaining > 0; i++) {
      final metric = _metrics[i];
      result.addPath(
        remaining >= metric.length
            ? _contours[i]
            : metric.extractPath(0, remaining),
        Offset.zero,
      );
      remaining -= metric.length;
    }
    return result;
  }
}

/// An [InkStroke] with its complete outline cached as a Flutter [Path].
class _PathStroke {
  _PathStroke(this.ink);

  /// Sub-pixel Ramer–Douglas–Peucker tolerance for pen outlines. Invisible at
  /// screen scale while removing ~90% of redundant collinear quadratic curves.
  static const double _outlineTolerance = 0.2;

  final InkStroke ink;

  late final Path outline = _write(double.infinity);

  double get length => ink.length;

  Path prefix(double distance) =>
      distance >= ink.length ? outline : _write(distance);

  Path _write(double distance) {
    final sink = PathInkOutline();
    ink.writeOutline(sink, distance: distance, tolerance: _outlineTolerance);
    return sink.path;
  }
}

/// Writes an [InkStroke] outline into a Flutter [Path].
final class PathInkOutline implements InkOutlineSink {
  /// The path receiving the outline.
  final Path path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void quadraticTo(double cx, double cy, double x, double y) =>
      path.quadraticBezierTo(cx, cy, x, y);

  @override
  void close() => path.close();
}

/// Converts rough engine operations to a Flutter path without changing them.
Path _roughPath(List<Op> ops) {
  final path = Path();
  for (final op in ops) {
    final data = op.data;
    switch (op.op) {
      case OpType.move:
        path.moveTo(data[0].x, data[0].y);
      case OpType.curveTo:
        path.cubicTo(
          data[0].x,
          data[0].y,
          data[1].x,
          data[1].y,
          data[2].x,
          data[2].y,
        );
      case OpType.lineTo:
        path.lineTo(data[0].x, data[0].y);
    }
  }
  return path;
}
