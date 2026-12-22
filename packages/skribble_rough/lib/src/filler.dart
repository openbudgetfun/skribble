import 'dart:math';

import 'config.dart';
import 'core.dart';
import 'entities.dart';
import 'geometry.dart';
import 'renderer.dart';

/// Result of a line-segment intersection test, holding the
/// intersection [point] and [distance] from the line start.
class IntersectionInfo {
  /// Where the segments cross, or null when unknown.
  PointD? point;

  /// Distance from the start of the tested segment to [point], or null when
  /// unknown.
  double? distance;

  /// Creates an intersection result at [point], [distance] along the line.
  IntersectionInfo({this.point, this.distance});
}

/// Whether a filler produces a solid fill path or a sketchy pattern.
enum FillStyle {
  /// A solid fill path.
  fill,

  /// A pattern of stroked fill lines.
  sketch,
}

/// Configuration for polygon fill algorithms — controls hachure angle,
/// gap, dash offsets, and other fill-specific parameters.
class FillerConfig {
  /// How fill strokes wander and how their ink is laid down.
  final DrawConfig drawConfig;

  /// Diameter of dots and displacement of solid fill corners.
  final double fillWeight;

  /// Angle of hachure lines, in degrees.
  final double hachureAngle;

  /// Distance between neighbouring hachure lines.
  final double hachureGap;

  /// Length of each dash in a dashed fill.
  final double dashOffset;

  /// Gap between dashes in a dashed fill. When [dashOffset] plus [dashGap]
  /// is under 0.1 the lines are drawn undashed.
  final double dashGap;

  /// Offset of zig-zag turns from the hachure line.
  final double zigzagOffset;

  const FillerConfig._({
    required this.drawConfig,
    required this.fillWeight,
    required this.hachureAngle,
    required this.hachureGap,
    required this.dashOffset,
    required this.dashGap,
    required this.zigzagOffset,
  });

  /// Creates a fill configuration. [drawConfig] defaults to a fresh
  /// [DrawConfig.build] so its random stream is not shared.
  static FillerConfig build({
    DrawConfig? drawConfig,
    double fillWeight = 1,
    double hachureAngle = 320,
    double hachureGap = 15,
    double dashOffset = 15,
    double dashGap = 2,
    double zigzagOffset = 5,
  }) => FillerConfig._(
    drawConfig: drawConfig ?? DrawConfig.build(),
    fillWeight: fillWeight,
    hachureAngle: hachureAngle,
    hachureGap: hachureGap,
    dashOffset: dashOffset,
    dashGap: dashGap,
    zigzagOffset: zigzagOffset,
  );

  /// A fresh configuration a filler built without one draws with.
  ///
  /// The `Filler` base constructs its own [FillerConfig.build] rather than
  /// using this instance, so no two fillers ever advance one shared random
  /// stream.
  static final FillerConfig defaultConfig = FillerConfig.build();

  /// Returns a copy with the given values replaced.
  FillerConfig copyWith({
    DrawConfig? drawConfig,
    double? fillWeight,
    double? hachureAngle,
    double? hachureGap,
    double? dashOffset,
    double? dashGap,
    double? zigzagOffset,
  }) => FillerConfig._(
    drawConfig: drawConfig ?? this.drawConfig,
    fillWeight: fillWeight ?? this.fillWeight,
    hachureAngle: hachureAngle ?? this.hachureAngle,
    hachureGap: hachureGap ?? this.hachureGap,
    dashOffset: dashOffset ?? this.dashOffset,
    dashGap: dashGap ?? this.dashGap,
    zigzagOffset: zigzagOffset ?? this.zigzagOffset,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FillerConfig &&
          drawConfig == other.drawConfig &&
          fillWeight == other.fillWeight &&
          hachureAngle == other.hachureAngle &&
          hachureGap == other.hachureGap &&
          dashOffset == other.dashOffset &&
          dashGap == other.dashGap &&
          zigzagOffset == other.zigzagOffset;

  @override
  int get hashCode => Object.hash(
    drawConfig,
    fillWeight,
    hachureAngle,
    hachureGap,
    dashOffset,
    dashGap,
    zigzagOffset,
  );
}

/// Base class for polygon fill strategies.
///
/// Subclasses implement [fill] to produce an `OpSet` of drawing
/// operations that fill the given polygon points.
abstract class Filler {
  /// Creates a filler drawing with [config], or a fresh
  /// [FillerConfig.build] whose random stream no other filler shares.
  Filler(FillerConfig? config) : config = config ?? FillerConfig.build();

  /// Configuration this filler draws with.
  final FillerConfig config;

  /// Returns the fill operations for the polygon through [points].
  OpSet fill(List<PointD> points);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other.runtimeType == runtimeType &&
          other is Filler &&
          config == other.config;

  @override
  int get hashCode => Object.hash(runtimeType, config);

  /// Clips parallel lines at [FillerConfig.hachureAngle] to the polygon.
  List<Line> buildFillLines(List<PointD> points, FillerConfig config) {
    final PointD rotationCenter = PointD(0, 0);
    final double angle = (config.hachureAngle + 90).roundToDouble();
    if (angle != 0) {
      // ignore: parameter_assignments
      points = rotatePoints(points, rotationCenter, angle);
    }
    List<Line> lines = _straightenLines(points);
    if (angle != 0) {
      lines = rotateLines(lines, rotationCenter, -angle);
    }
    return lines;
  }

  List<Line> _straightenLines(List<PointD> points) {
    // Closing the ring appends the first point, so the caller's list must not
    // be the one that gets extended.
    final List<PointD> vertices = List<PointD>.of(points);
    final List<Line> lines = [];
    if (vertices[0] != vertices[vertices.length - 1]) {
      vertices.add(vertices[0]);
    }
    if (vertices.length > 2) {
      // A scan line never reaches an infinite edge's end. NaN coordinates
      // already end the scan, so only infinities need turning away.
      if (vertices.any((p) => p.x.isInfinite || p.y.isInfinite)) {
        return lines;
      }
      final double gap = max(config.hachureGap, 0.1);

      final List<Edge> edges = createdSortedEdges(vertices);
      if (edges.isEmpty) {
        return lines;
      }
      final List<_ScanEdge> activeEdges = [];
      int edgeIndex = 0;
      final int edgeCount = edges.length;
      double y = edges[0].yMin;
      while (activeEdges.isNotEmpty || edgeIndex < edgeCount) {
        while (edgeIndex < edgeCount && edges[edgeIndex].yMin <= y) {
          final Edge edge = edges[edgeIndex++];
          // An edge that starts between scanlines joins at this one, so
          // its intercept moves along the edge to y. Starting it at yMin
          // pushed lines past short, shallow edges such as rounded corners.
          activeEdges.add(
            _ScanEdge(
              edge.yMax,
              edge.x + (y - edge.yMin) * edge.slope,
              edge.slope,
            ),
          );
        }

        // Compact active edges in place instead of reallocating per scanline.
        int write = 0;
        for (int i = 0; i < activeEdges.length; i++) {
          final _ScanEdge ae = activeEdges[i];
          if (ae.yMax > y) {
            activeEdges[write++] = ae;
          }
        }
        activeEdges.length = write;

        if (activeEdges.length > 1) {
          if (activeEdges.length <= 16) {
            for (int i = 1; i < activeEdges.length; i++) {
              final _ScanEdge key = activeEdges[i];
              int j = i - 1;
              while (j >= 0 && activeEdges[j].x.compareTo(key.x) > 0) {
                activeEdges[j + 1] = activeEdges[j];
                j--;
              }
              activeEdges[j + 1] = key;
            }
          } else {
            activeEdges.sort((ae1, ae2) => ae1.x.compareTo(ae2.x));
          }

          for (int i = 0; i + 1 < activeEdges.length; i += 2) {
            lines.add(
              Line(
                PointD(activeEdges[i].x.roundToDouble(), y),
                PointD(activeEdges[i + 1].x.roundToDouble(), y),
              ),
            );
          }
        }

        y += gap;
        for (int i = 0; i < activeEdges.length; i++) {
          final _ScanEdge ae = activeEdges[i];
          ae.x += gap * ae.slope;
        }
      }
    }
    return lines;
  }

  /// Builds the non-horizontal edges of the closed ring [vertices], sorted by
  /// [edgeSorter] for the scanline fill.
  ///
  /// Horizontal edges are dropped because no scanline crosses them.
  List<Edge> createdSortedEdges(List<PointD> vertices) {
    final List<Edge> edges = [];
    for (int i = 0; i < vertices.length - 1; i++) {
      final PointD p1 = vertices[i];
      final PointD p2 = vertices[i + 1];
      if (p1.y != p2.y) {
        final double yMin = min(p1.y, p2.y);
        edges.add(
          Edge(
            yMin: yMin,
            yMax: max(p1.y, p2.y),
            x: yMin == p1.y ? p1.x : p2.x,
            slope: (p2.x - p1.x) / (p2.y - p1.y),
          ),
        );
      }
    }
    edges.sort(edgeSorter);
    return edges;
  }

  /// Orders edges by [Edge.yMin], then [Edge.x], then [Edge.yMax], for use
  /// with [List.sort].
  int edgeSorter(Edge e1, Edge e2) {
    if (e1.yMin < e2.yMin) {
      return -1;
    }
    if (e1.yMin > e2.yMin) {
      return 1;
    }
    if (e1.x < e2.x) {
      return -1;
    }
    if (e1.x > e2.x) {
      return 1;
    }
    return e1.yMax.compareTo(e2.yMax);
  }

  /// Fills the polygon through [points] with rough hachure lines drawn with
  /// [config].
  ///
  /// When [connectEnds] is true, neighbouring lines are joined end to end
  /// inside the polygon, giving a zig-zag.
  OpSet fillPolygon(
    List<PointD> points,
    FillerConfig config,
    bool connectEnds,
  ) {
    List<Line> lines = buildFillLines(points, config);
    if (connectEnds) {
      final List<Line> connectingLines = connectLines(points, lines);
      lines += connectingLines;
    }
    final List<Op> ops = renderLines(lines, config);
    return OpSet(type: OpSetType.fillSketch, ops: ops);
  }

  /// Returns the segments that join each line in [lines] to the one before
  /// it, clipped to [polygon].
  ///
  /// Lines shorter than 3 units are skipped.
  List<Line> connectLines(List<PointD> polygon, List<Line> lines) {
    final List<Line> result = [];
    if (lines.length > 1) {
      for (int i = 1; i < lines.length; i++) {
        final Line prev = lines[i - 1];
        if (prev.length < 3) {
          continue;
        }
        final Line current = lines[i];
        final Line segment = Line(current.source, prev.target);
        if (segment.length > 3) {
          final List<Line> segSplits = splitOnIntersections(polygon, segment);
          result.addAll(segSplits);
        }
      }
    }
    return result;
  }

  /// Clips [segment] to [polygon], returning the pieces that lie inside it.
  ///
  /// Crossings within 5 units, or a tenth of the segment's length if that is
  /// more, of either end are ignored.
  List<Line> splitOnIntersections(List<PointD> polygon, Line segment) {
    final double error = max(5, segment.length * 0.1);
    final List<IntersectionInfo> intersections = [];
    for (int i = 0; i < polygon.length; i++) {
      final PointD p1 = polygon[i];
      final PointD p2 = polygon[(i + 1) % polygon.length];
      final Line polygonSegment = Line(p1, p2);
      if (segment.intersects(polygonSegment)) {
        final PointD? ip = segment.intersectionWith(polygonSegment);
        if (ip != null) {
          final double d0 = Line(ip, segment.source).length;
          final double d1 = Line(ip, segment.target).length;
          if (d0 > error && d1 > error) {
            intersections.add(IntersectionInfo(point: ip, distance: d0));
          }
        }
      }
    }
    if (intersections.length > 1) {
      intersections.sort((a, b) => (a.distance! - b.distance!).ceil());
      final List<PointD> intersectionPoints = intersections
          .map((d) => d.point!)
          .toList();
      if (segment.source.isInPolygon(polygon)) {
        intersectionPoints.removeAt(0);
      }
      if (segment.target.isInPolygon(polygon)) {
        intersectionPoints.removeLast();
      }
      if (intersectionPoints.length <= 1) {
        if (segment.isMidPointInPolygon(polygon)) {
          return [segment];
        } else {
          return [];
        }
      }
      final List<PointD> splitPoints =
          [segment.source] + intersectionPoints + [segment.target];
      final List<Line> splitLines = [];
      for (int i = 0; i < (splitPoints.length - 1); i += 2) {
        final Line subSegment = Line(splitPoints[i], splitPoints[i + 1]);
        if (subSegment.isMidPointInPolygon(polygon)) {
          splitLines.add(subSegment);
        }
      }
      return splitLines;
    } else if (segment.isMidPointInPolygon(polygon)) {
      return [segment];
    } else {
      return [];
    }
  }

  /// Draws each of [lines] as a rough stroke with [config]'s draw settings.
  List<Op> renderLines(List<Line> lines, FillerConfig config) {
    final List<Op> ops = [];
    for (final Line line in lines) {
      ops.addAll(
        OpSetBuilder.buildLine(
          line.source.x,
          line.source.y,
          line.target.x,
          line.target.y,
          config.drawConfig,
        ).ops,
      );
    }
    return ops;
  }
}

/// A no-op filler that produces no fill operations.
class NoFiller extends Filler {
  /// Creates a filler that draws nothing.
  NoFiller([super.config]);

  @override
  OpSet fill(List<PointD> points) {
    return OpSet(type: OpSetType.fillSketch, ops: []);
  }
}

/// Fills a polygon with parallel hachure lines at a configurable angle.
class HachureFiller extends Filler {
  /// Creates a hachure filler drawing with [config].
  HachureFiller([super.config]);

  @override
  OpSet fill(List<PointD> points) {
    return fillPolygon(points, config, false);
  }
}

/// Fills a polygon with connected zig-zag lines.
class ZigZagFiller extends Filler {
  /// Creates a zig-zag filler drawing with [config].
  ZigZagFiller([super.config]);

  @override
  OpSet fill(List<PointD> points) {
    return fillPolygon(points, config, true);
  }
}

/// Fills a polygon with cross-hatching (two perpendicular hachure passes).
class HatchFiller extends Filler {
  /// Creates a cross-hatch filler drawing with [config].
  HatchFiller([super.config]);

  @override
  OpSet fill(List<PointD> points) {
    final OpSet set1 = fillPolygon(points, config, false);
    final FillerConfig rotated = config.copyWith(
      hachureAngle: config.hachureAngle + 90,
    );
    final OpSet set2 = fillPolygon(points, rotated, false);
    return OpSet(type: OpSetType.fillSketch, ops: set1.ops + set2.ops);
  }
}

/// The shortest dash pattern ([FillerConfig.dashOffset] plus
/// [FillerConfig.dashGap]) that is dashed.
///
/// Shorter patterns, including zero, negative, and non-finite ones, draw
/// undashed hachure lines. Matches `minDashPeriod` in the JavaScript engine
/// and `MIN_DASH_PERIOD` in the Rust one.
const double _minDashPeriod = 0.1;

/// Fills a polygon with dashed line segments.
class DashedFiller extends Filler {
  /// Creates a dashed filler drawing with [config].
  DashedFiller([super.config]);

  @override
  OpSet fill(List<PointD> points) {
    final List<Line> lines = buildFillLines(points, config);
    return OpSet(type: OpSetType.fillSketch, ops: dashedLines(lines, config));
  }

  /// Breaks each of [lines] into dashes [FillerConfig.dashOffset] long with
  /// [FillerConfig.dashGap] between them, centred on the line, and draws
  /// each dash as a rough double stroke.
  List<Op> dashedLines(List<Line> lines, FillerConfig config) {
    final double offset = config.dashOffset;
    final double gap = config.dashGap;
    final List<Op> ops = [];
    final double period = offset + gap;
    for (final Line line in lines) {
      // A pattern too short to see, or with no length at all, would split
      // the line into countless dashes. Draw the line whole instead.
      if (!(period >= _minDashPeriod) || !period.isFinite) {
        ops.addAll(
          OpsGenerator.doubleLine(
            line.source.x,
            line.source.y,
            line.target.x,
            line.target.y,
            config.drawConfig,
          ),
        );
        continue;
      }
      final double length = line.length;
      final int count = (length / (offset + gap)).floor();
      final double lineOffset = (length + gap - (count * (offset + gap))) / 2;
      PointD lineStart = line.source;
      PointD lineEnd = line.target;
      if (lineStart.x > lineEnd.x) {
        lineStart = line.target;
        lineEnd = line.source;
      }
      final double alpha = atan(
        (lineEnd.y - lineStart.y) / (lineEnd.x - lineStart.x),
      );
      final double cosAlpha = cos(alpha);
      final double sinAlpha = sin(alpha);
      for (int i = 0; i < count; i++) {
        final double segmentStartOffset = i * (offset + gap);

        final double segmentStartX =
            lineStart.x +
            (segmentStartOffset * cosAlpha) +
            (lineOffset * cosAlpha);
        final double segmentStartY =
            lineStart.y +
            segmentStartOffset * sinAlpha +
            (lineOffset * sinAlpha);
        final PointD gapStart = PointD(segmentStartX, segmentStartY);

        final double segmentEndOffset = segmentStartOffset + offset;

        final double segmentEndX =
            lineStart.x +
            (segmentEndOffset * cosAlpha) +
            (lineOffset * cosAlpha);
        final double segmentEndY =
            lineStart.y +
            (segmentEndOffset * sinAlpha) +
            (lineOffset * sinAlpha);
        final PointD gapEnd = PointD(segmentEndX, segmentEndY);

        ops.addAll(
          OpsGenerator.doubleLine(
            gapStart.x,
            gapStart.y,
            gapEnd.x,
            gapEnd.y,
            config.drawConfig,
          ),
        );
      }
    }
    return ops;
  }
}

/// Fills a polygon with scattered dots (small ellipses).
class DotFiller extends Filler {
  /// Creates a dot filler drawing with [config].
  DotFiller([super.config]);

  @override
  OpSet fill(List<PointD> points) {
    final FillerConfig dotConfig = config.copyWith(
      drawConfig: config.drawConfig.copyWith(
        curveStepCount: 4,
        roughness: 1,
      ),
      hachureAngle: 1,
    );
    final List<Line> lines = buildFillLines(points, dotConfig);
    return dotsOnLines(lines, dotConfig);
  }

  /// Places rough dots [FillerConfig.hachureGap] apart along each of
  /// [lines], each [FillerConfig.fillWeight] across and jittered by up to a
  /// quarter of the gap.
  OpSet dotsOnLines(List<Line> lines, FillerConfig config) {
    final List<Op> ops = [];
    final double gap = max(config.hachureGap, 0.1);
    final double fWeight = max(config.fillWeight, 0.1);
    final double ro = gap / 4;
    for (final Line line in lines) {
      final double length = line.length;
      final double dl = length / gap;
      final int count = dl.ceil() - 1;
      final double off = length - (count * gap);
      final double x = ((line.source.x + line.target.x) / 2) - (gap / 4);
      final double minY = min(line.source.y, line.target.y);
      for (int i = 0; i < count; i++) {
        final double y = minY + off + (i * gap);
        final double cx = config.drawConfig.offset(x - ro, x + ro);
        final double cy = config.drawConfig.offset(y - ro, y + ro);
        final OpSet el = OpSetBuilder.ellipse(
          cx,
          cy,
          fWeight,
          fWeight,
          config.drawConfig,
        );
        ops.addAll(el.ops);
      }
    }
    return OpSet(type: OpSetType.fillSketch, ops: ops);
  }
}

/// Fills a polygon with a solid path (no hatching pattern).
class SolidFiller extends Filler {
  /// Creates a solid filler drawing with [config].
  SolidFiller([super.config]);

  @override
  OpSet fill(List<PointD> points) {
    final result = points.length > 2 ? _loosen(points) : const <PointD>[];
    return OpSet(
      type: OpSetType.fillPath,
      // Smoothing a polygon as a spline rounds its corners and overshoots long
      // edges. Preserve the perturbed polygon so solid ink stays in its shape.
      ops: result.isEmpty
          ? []
          : [
              Op.move(result.first),
              for (final point in result.skip(1)) Op.lineTo(point),
              Op.lineTo(result.first),
            ],
    );
  }

  /// How far the pen travels around a shape before the hand drifts again.
  static const double _drift = 24;

  /// Nudges [points] off the outline the way one loose coat of ink would lie.
  ///
  /// The hand drifts somewhere new every [_drift] pixels and glides there in
  /// between, so the closely spaced points of a curve move together and it
  /// stays round. Corners further apart than that each get their own nudge.
  List<PointD> _loosen(List<PointD> points) {
    PointD nudge() => PointD(
      config.drawConfig.offsetSymmetric(config.fillWeight),
      config.drawConfig.offsetSymmetric(config.fillWeight),
    );
    double between(PointD a, PointD b) {
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      return sqrt(dx * dx + dy * dy);
    }

    final along = [0.0];
    for (var i = 1; i < points.length; i++) {
      along.add(along.last + between(points[i - 1], points[i]));
    }
    final stops = [(at: 0.0, by: nudge())];
    for (final at in along.skip(1)) {
      if (at - stops.last.at >= _drift) stops.add((at: at, by: nudge()));
    }
    // Back to where it began, so the coat closes without a step.
    stops.add((
      at: along.last + between(points.last, points.first),
      by: stops.first.by,
    ));

    final loose = <PointD>[];
    var stop = 0;
    for (final (i, point) in points.indexed) {
      while (stop < stops.length - 2 && along[i] >= stops[stop + 1].at) {
        stop++;
      }
      final from = stops[stop];
      final to = stops[stop + 1];
      final span = to.at - from.at;
      final t = span > 0 ? (along[i] - from.at) / span : 0.0;
      loose.add(
        PointD(
          point.x + from.by.x + (to.by.x - from.by.x) * t,
          point.y + from.by.y + (to.by.y - from.by.y) * t,
        ),
      );
    }
    return loose;
  }
}

/// Mutable scanline edge used internally by `Filler._straightenLines` to
/// advance `x` in place without allocating per scanline.
final class _ScanEdge {
  _ScanEdge(this.yMax, this.x, this.slope);

  final double yMax;
  double x;
  final double slope;
}
