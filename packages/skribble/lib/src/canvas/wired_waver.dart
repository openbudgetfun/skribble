import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:path_parsing/path_parsing.dart';

import '../rough/skribble_rough.dart';

/// One contour of a path after [waverPath]: a polyline, open or closed.
final class WaveredContour {
  /// Creates a contour from its points.
  const WaveredContour(this.points, {required this.closed});

  /// The displaced points, about a logical pixel apart.
  final List<Offset> points;

  /// Whether the source contour was closed.
  final bool closed;

  /// The contour as rough engine operations, ready for an `InkStroke`.
  List<Op> toOps() => [
    Op.move(PointD(points.first.dx, points.first.dy)),
    for (final point in points.skip(1)) Op.lineTo(PointD(point.dx, point.dy)),
    if (closed) Op.lineTo(PointD(points.first.dx, points.first.dy)),
  ];

  /// Samples this contour directly into an [InkStroke] without allocating
  /// intermediate [Op] or [PointD] objects.
  InkStroke toInkStroke({
    required double width,
    required RoughPen pen,
    int seed = 1,
    double weight = 1,
    double coverage = 1,
  }) {
    final n = points.length;
    if (n < 2) {
      return InkStroke.fromPoints(const [], const [], width: width, pen: pen);
    }
    final xs = Float64List(n);
    final ys = Float64List(n);
    for (var i = 0; i < n; i++) {
      final p = points[i];
      xs[i] = p.dx;
      ys[i] = p.dy;
    }
    return InkStroke.fromPoints(
      xs,
      ys,
      width: width,
      pen: pen,
      closed: closed,
      seed: seed,
      weight: weight,
      coverage: coverage,
    );
  }
}

/// Redraws [path] as if by hand, keeping its shape readable.
///
/// Every contour is sampled about once per logical pixel and displaced by one
/// smooth field, so both sides of a stroke move together and narrow counters
/// stay open; independent jitter on tiny segments would look like raster
/// fuzz instead. The field's linear trend is removed across [bounds]
/// (defaulting to the path's own), sampled corners and the ends of open
/// contours stay put, and gentle opposing bends between corners keep short
/// straight edges visibly drawn without making the shape lean.
///
/// Amplitude is `roughness × maxRandomnessOffset × amplitude` from [config];
/// [config]'s seed sets the phase. Fill the contours with
/// [waveredPolygons], or ink them with `contour.toInkStroke(...)` or
/// `InkStroke(contour.toOps(), ...)`.
List<WaveredContour> waverPath(
  Path path,
  DrawConfig config, {
  Rect? bounds,
  double amplitude = 0.12,
}) {
  final area = bounds ?? path.getBounds();
  final field = _WaverField(config, area, amplitude);
  final contours = <WaveredContour>[];
  for (final metric in path.computeMetrics()) {
    final points = _sampleMetric(metric);
    if (points.length < 2) continue;
    contours.add(field.apply(points, closed: metric.isClosed));
  }
  return contours;
}

/// Redraws SVG path [data] directly in pure Dart, bypassing Skia `Path`
/// metric FFI round-trips.
///
/// Transforms source coordinates by `(x * scaleX + dx, y * scaleY + dy)`,
/// samples every contour about once per logical pixel, and applies the same
/// smooth wavering field as [waverPath]. Parsed unit-space geometry is cached
/// in a bounded LRU map so revisiting an icon or emoji at a new size or seed
/// skips SVG parsing and cubic flattening.
List<WaveredContour> waverSvgPath(
  String data,
  DrawConfig config, {
  double scaleX = 1,
  double scaleY = 1,
  double dx = 0,
  double dy = 0,
  Rect? bounds,
  double amplitude = 0.12,
}) {
  final flat = _flattenSvgCached(data);
  if (flat.isEmpty) return const [];
  final area = bounds ?? _transformedBounds(flat, scaleX, scaleY, dx, dy);
  final field = _WaverField(config, area, amplitude);
  final contours = <WaveredContour>[];
  for (final raw in flat) {
    final points = _sampleRawContour(raw, scaleX, scaleY, dx, dy);
    if (points.length < 2) continue;
    contours.add(field.apply(points, closed: raw.closed));
  }
  return contours;
}

/// Redraws an axis-aligned oval centred at ([cx], [cy]) with radii
/// ([rx], [ry]) directly in pure Dart without Skia `Path` metric calls.
List<WaveredContour> waverOval(
  double cx,
  double cy,
  double rx,
  double ry,
  DrawConfig config, {
  Rect? bounds,
  double amplitude = 0.12,
}) {
  final arx = rx.abs();
  final ary = ry.abs();
  if (arx <= 0 || ary <= 0) return const [];
  // Ramanujan perimeter approximation for ~1.2px sampling spacing.
  final h = math.pow((arx - ary) / (arx + ary), 2);
  final perimeter =
      math.pi * (arx + ary) * (1 + (3 * h) / (10 + math.sqrt(4 - 3 * h)));
  final count = math.max(8, (perimeter / 1.2).ceil());
  final points = List<Offset>.generate(count, (i) {
    final angle = 2 * math.pi * i / count;
    return Offset(cx + arx * math.cos(angle), cy + ary * math.sin(angle));
  }, growable: false);
  final area = bounds ?? Rect.fromLTRB(cx - arx, cy - ary, cx + arx, cy + ary);
  final field = _WaverField(config, area, amplitude);
  return [field.apply(points, closed: true)];
}

/// The wavered [contours] as one fillable path with [fillType].
Path waveredPolygons(
  Iterable<WaveredContour> contours, {
  PathFillType fillType = PathFillType.nonZero,
}) {
  final path = Path()..fillType = fillType;
  for (final contour in contours) {
    path.addPolygon(contour.points, contour.closed);
  }
  return path;
}

/// Precomputed constants of the smooth displacement field for one shape.
///
/// Hoisting the boundary `sin` values and inverse extents removes four
/// `math.sin` calls per sample point compared to evaluating them inline.
final class _WaverField {
  factory _WaverField(DrawConfig config, Rect area, double amplitude) {
    final strength = config.roughness * config.maxRandomnessOffset * amplitude;
    final phase = config.seed * 0.61803398875;
    final wavelengthScale = math.max(1.0, area.longestSide / 24);
    final invWaveY = 1.0 / (5.5 * wavelengthScale);
    final invWaveX = 1.0 / (7.0 * wavelengthScale);
    final top = area.top;
    final height = area.height;
    final left = area.left;
    final width = area.width;
    final firstY = height == 0 ? 0.0 : math.sin(top * invWaveY + phase);
    final lastY = height == 0
        ? 0.0
        : math.sin((top + height) * invWaveY + phase);
    final phaseX = phase + 1.7;
    final firstX = width == 0 ? 0.0 : math.sin(left * invWaveX + phaseX);
    final lastX = width == 0
        ? 0.0
        : math.sin((left + width) * invWaveX + phaseX);
    return _WaverField._(
      strength: strength,
      phaseY: phase,
      phaseX: phaseX,
      top: top,
      invHeight: height == 0 ? 0.0 : 1.0 / height,
      invWaveY: invWaveY,
      firstY: firstY,
      spanY: lastY - firstY,
      left: left,
      invWidth: width == 0 ? 0.0 : 1.0 / width,
      invWaveX: invWaveX,
      firstX: firstX,
      spanX: lastX - firstX,
    );
  }

  const _WaverField._({
    required this.strength,
    required this.phaseY,
    required this.phaseX,
    required this.top,
    required this.invHeight,
    required this.invWaveY,
    required this.firstY,
    required this.spanY,
    required this.left,
    required this.invWidth,
    required this.invWaveX,
    required this.firstX,
    required this.spanX,
  });

  final double strength;
  final double phaseY;
  final double phaseX;
  final double top;
  final double invHeight;
  final double invWaveY;
  final double firstY;
  final double spanY;
  final double left;
  final double invWidth;
  final double invWaveX;
  final double firstX;
  final double spanX;

  WaveredContour apply(List<Offset> points, {required bool closed}) {
    final n = points.length;
    if (strength == 0) {
      return WaveredContour(points, closed: closed);
    }

    final offX = Float64List(n);
    final offY = Float64List(n);
    for (var i = 0; i < n; i++) {
      final p = points[i];
      if (invHeight != 0) {
        final t = (p.dy - top) * invHeight;
        offX[i] =
            strength *
            (math.sin(p.dy * invWaveY + phaseY) - (firstY + spanY * t));
      }
      if (invWidth != 0) {
        final t = (p.dx - left) * invWidth;
        offY[i] =
            strength *
            (math.sin(p.dx * invWaveX + phaseX) - (firstX + spanX * t));
      }
    }

    // Anchor corners as well as the ends of open strokes. Removing only the
    // whole shape's trend can still lean interior stems, such as a door.
    final anchors = <int>[0];
    for (var i = 1; i < n - 1; i++) {
      if (_isCorner(points[i - 1], points[i], points[i + 1])) {
        anchors.add(i);
      }
    }
    anchors.add(n - 1);

    final anchorCorners = !closed || anchors.length > 2;
    final result = List<Offset>.filled(n, Offset.zero);

    if (!anchorCorners) {
      for (var i = 0; i < n; i++) {
        final p = points[i];
        result[i] = Offset(p.dx + offX[i], p.dy + offY[i]);
      }
      return WaveredContour(result, closed: closed);
    }

    var segment = 0;
    var first = anchors[0];
    var last = anchors[1];
    var invSpan = 1.0 / (last - first);
    var firstOffX = offX[first];
    var firstOffY = offY[first];
    var deltaOffX = offX[last] - firstOffX;
    var deltaOffY = offY[last] - firstOffY;
    var chordDx = points[last].dx - points[first].dx;
    var chordDy = points[last].dy - points[first].dy;
    var chordLen = math.sqrt(chordDx * chordDx + chordDy * chordDy);
    var bendNx = 0.0;
    var bendNy = 0.0;
    if (chordLen > 0) {
      final amp = strength * 0.2 * math.min(1.0, chordLen / 8) / chordLen;
      bendNx = -chordDy * amp;
      bendNy = chordDx * amp;
    }

    for (var i = 0; i < n; i++) {
      if (!closed && (i == 0 || i == n - 1)) {
        result[i] = points[i];
        continue;
      }
      while (segment < anchors.length - 2 && i > last) {
        segment++;
        first = anchors[segment];
        last = anchors[segment + 1];
        invSpan = 1.0 / (last - first);
        firstOffX = offX[first];
        firstOffY = offY[first];
        deltaOffX = offX[last] - firstOffX;
        deltaOffY = offY[last] - firstOffY;
        chordDx = points[last].dx - points[first].dx;
        chordDy = points[last].dy - points[first].dy;
        chordLen = math.sqrt(chordDx * chordDx + chordDy * chordDy);
        if (chordLen > 0) {
          final amp = strength * 0.2 * math.min(1.0, chordLen / 8) / chordLen;
          bendNx = -chordDy * amp;
          bendNy = chordDx * amp;
        } else {
          bendNx = 0;
          bendNy = 0;
        }
      }
      final t = (i - first) * invSpan;
      var ox = offX[i] - (firstOffX + deltaOffX * t);
      var oy = offY[i] - (firstOffY + deltaOffY * t);
      if (chordLen > 0) {
        final s = math.sin(t * math.pi * 2);
        ox += bendNx * s;
        oy += bendNy * s;
      }
      final p = points[i];
      result[i] = Offset(p.dx + ox, p.dy + oy);
    }

    return WaveredContour(result, closed: closed);
  }
}

bool _isCorner(Offset before, Offset point, Offset after) {
  final inDx = point.dx - before.dx;
  final inDy = point.dy - before.dy;
  final outDx = after.dx - point.dx;
  final outDy = after.dy - point.dy;
  final lengthSq =
      (inDx * inDx + inDy * inDy) * (outDx * outDx + outDy * outDy);
  if (lengthSq <= 0) return false;
  final dot = inDx * outDx + inDy * outDy;
  return dot <= 0 || (dot * dot) < 0.81 * lengthSq;
}

/// Samples [metric] about every 1.2 logical pixels.
List<Offset> _sampleMetric(PathMetric metric) {
  final length = metric.length;
  if (length == 0) {
    final tangent = metric.getTangentForOffset(0);
    return tangent == null ? const [] : [tangent.position, tangent.position];
  }
  final count = math.max(2, (length / 1.2).ceil());
  final points = <Offset>[];
  for (var index = 0; index <= count; index++) {
    final tangent = metric.getTangentForOffset(length * index / count);
    if (tangent == null) continue;
    final position = tangent.position;
    if (points.isEmpty || (points.last - position).distanceSquared > 0.0225) {
      points.add(position);
    }
  }
  if (metric.isClosed && points.length > 1) {
    if ((points.first - points.last).distanceSquared < 0.0225) {
      points.removeLast();
    }
  }
  return points;
}

// ---------------------------------------------------------------------------
// Pure-Dart SVG flattening cache (zero Skia Path / PathMetric FFI calls)
// ---------------------------------------------------------------------------

const int _kFlatCacheCapacity = 512;
final LinkedHashMap<String, List<_RawContour>> _flatSvgCache =
    LinkedHashMap<String, List<_RawContour>>();

List<_RawContour> _flattenSvgCached(String data) {
  final cached = _flatSvgCache.remove(data);
  if (cached != null) {
    _flatSvgCache[data] = cached;
    return cached;
  }
  final flattener = _SvgPolylineFlattener();
  writeSvgPathDataToPath(data, flattener);
  final contours = flattener.finishAll();
  _flatSvgCache[data] = contours;
  if (_flatSvgCache.length > _kFlatCacheCapacity) {
    _flatSvgCache.remove(_flatSvgCache.keys.first);
  }
  return contours;
}

final class _RawContour {
  const _RawContour(this.xs, this.ys, {required this.closed});

  final Float64List xs;
  final Float64List ys;
  final bool closed;
}

final class _SvgPolylineFlattener extends PathProxy {
  final List<_RawContour> _contours = [];
  List<double>? _xs;
  List<double>? _ys;
  double _startX = 0;
  double _startY = 0;
  double _curX = 0;
  double _curY = 0;

  void _finish({required bool closed}) {
    final xs = _xs;
    final ys = _ys;
    if (xs != null && ys != null && xs.isNotEmpty) {
      _contours.add(
        _RawContour(
          Float64List.fromList(xs),
          Float64List.fromList(ys),
          closed: closed,
        ),
      );
    }
    _xs = null;
    _ys = null;
  }

  void _ensureStarted() {
    if (_xs == null) {
      _xs = [_curX];
      _ys = [_curY];
      _startX = _curX;
      _startY = _curY;
    }
  }

  @override
  void moveTo(double x, double y) {
    _finish(closed: false);
    _startX = _curX = x;
    _startY = _curY = y;
    _xs = [x];
    _ys = [y];
  }

  @override
  void lineTo(double x, double y) {
    _ensureStarted();
    _xs!.add(x);
    _ys!.add(y);
    _curX = x;
    _curY = y;
  }

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) {
    _ensureStarted();
    final x0 = _curX;
    final y0 = _curY;
    final hull =
        _dist(x0, y0, x1, y1) + _dist(x1, y1, x2, y2) + _dist(x2, y2, x3, y3);
    // Fine unit-space subdivision keeps curves smooth up to large icon sizes.
    final segments = (hull / 0.35).ceil().clamp(2, 48);
    final xs = _xs!;
    final ys = _ys!;
    for (var i = 1; i <= segments; i++) {
      final t = i / segments;
      final u = 1 - t;
      final a = u * u * u;
      final b = 3 * u * u * t;
      final c = 3 * u * t * t;
      final d = t * t * t;
      xs.add(a * x0 + b * x1 + c * x2 + d * x3);
      ys.add(a * y0 + b * y1 + c * y2 + d * y3);
    }
    _curX = x3;
    _curY = y3;
  }

  @override
  void close() {
    if (_xs != null) {
      if (_dist(_curX, _curY, _startX, _startY) > 1e-6) {
        _xs!.add(_startX);
        _ys!.add(_startY);
      }
      _finish(closed: true);
      _curX = _startX;
      _curY = _startY;
    }
  }

  List<_RawContour> finishAll() {
    _finish(closed: false);
    return _contours;
  }

  static double _dist(double x0, double y0, double x1, double y1) {
    final dx = x1 - x0;
    final dy = y1 - y0;
    return math.sqrt(dx * dx + dy * dy);
  }
}

Rect _transformedBounds(
  List<_RawContour> contours,
  double scaleX,
  double scaleY,
  double dx,
  double dy,
) {
  var minX = double.infinity;
  var minY = double.infinity;
  var maxX = double.negativeInfinity;
  var maxY = double.negativeInfinity;
  for (final c in contours) {
    final xs = c.xs;
    final ys = c.ys;
    for (var i = 0; i < xs.length; i++) {
      final x = xs[i] * scaleX + dx;
      final y = ys[i] * scaleY + dy;
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }
  }
  if (!minX.isFinite) return Rect.zero;
  return Rect.fromLTRB(minX, minY, maxX, maxY);
}

List<Offset> _sampleRawContour(
  _RawContour contour,
  double scaleX,
  double scaleY,
  double dx,
  double dy,
) {
  final rawXs = contour.xs;
  final rawYs = contour.ys;
  final m = rawXs.length;
  if (m == 0) return const [];

  final txs = Float64List(m);
  final tys = Float64List(m);
  final dists = Float64List(m);
  txs[0] = rawXs[0] * scaleX + dx;
  tys[0] = rawYs[0] * scaleY + dy;
  var total = 0.0;
  for (var i = 1; i < m; i++) {
    final x = rawXs[i] * scaleX + dx;
    final y = rawYs[i] * scaleY + dy;
    txs[i] = x;
    tys[i] = y;
    final segDx = x - txs[i - 1];
    final segDy = y - tys[i - 1];
    total += math.sqrt(segDx * segDx + segDy * segDy);
    dists[i] = total;
  }

  if (total == 0) {
    final p = Offset(txs[0], tys[0]);
    return [p, p];
  }

  final count = math.max(2, (total / 1.2).ceil());
  final points = <Offset>[];
  var seg = 0;
  final lastSeg = m - 2;
  for (var index = 0; index <= count; index++) {
    final target = total * index / count;
    while (seg < lastSeg && dists[seg + 1] < target) {
      seg++;
    }
    final from = dists[seg];
    final span = dists[seg + 1] - from;
    final t = span == 0 ? 0.0 : (target - from) / span;
    final x = txs[seg] + (txs[seg + 1] - txs[seg]) * t;
    final y = tys[seg] + (tys[seg + 1] - tys[seg]) * t;
    if (points.isEmpty) {
      points.add(Offset(x, y));
    } else {
      final prev = points.last;
      final ddx = x - prev.dx;
      final ddy = y - prev.dy;
      if (ddx * ddx + ddy * ddy > 0.0225) {
        points.add(Offset(x, y));
      }
    }
  }
  if (contour.closed && points.length > 1) {
    final ddx = points.first.dx - points.last.dx;
    final ddy = points.first.dy - points.last.dy;
    if (ddx * ddx + ddy * ddy < 0.0225) {
      points.removeLast();
    }
  }
  return points;
}
