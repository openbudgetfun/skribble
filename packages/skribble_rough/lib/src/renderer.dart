import 'dart:math';

import 'config.dart';
import 'core.dart';
import 'entities.dart';
import 'geometry.dart';

List<Op> _line(
  double x1,
  double y1,
  double x2,
  double y2,
  DrawConfig config,
  bool move,
  bool overlay,
) {
  final lengthSq = pow(x1 - x2, 2) + pow(y1 - y2, 2);
  final length = sqrt(lengthSq);

  // An infinite edge has no segments to wander over: drawn piecewise, it
  // would never finish.
  if (length >= 48 &&
      length.isFinite &&
      config.roughness > 0 &&
      config.lineWobble > 0) {
    return _wanderingLine(x1, y1, x2, y2, config, overlay);
  }

  final roughnessGain = length < 200
      ? 1.0
      : length > 500
      ? 0.4
      : (-0.0016668) * length + 1.233334;
  double offset = config.maxRandomnessOffset;
  if ((offset * offset * 100) > lengthSq) {
    offset = length / 10;
  }

  final halfOffset = offset / 2;
  final divergePoint = 0.2 + config.randomizer.next() * 0.2;

  // Bowing grows with length, but never past the displacement painters
  // reserve as bleed: a very long edge would otherwise leave its card.
  final bowLimit = config.bowing.abs() * config.maxRandomnessOffset;
  double offsetX =
      (config.bowing * config.maxRandomnessOffset * (y2 - y1) / 200).clamp(
        -bowLimit,
        bowLimit,
      );
  double offsetY =
      (config.bowing * config.maxRandomnessOffset * (x1 - x2) / 200).clamp(
        -bowLimit,
        bowLimit,
      );
  offsetX = config.offsetSymmetric(offsetX, roughnessGain);
  offsetY = config.offsetSymmetric(offsetY, roughnessGain);

  final ops = <Op>[];
  randomHalf() => config.offsetSymmetric(halfOffset, roughnessGain);
  randomFull() => config.offsetSymmetric(offset, roughnessGain);

  if (move) {
    if (overlay) {
      ops.add(Op.move(PointD(x1 + randomHalf(), y1 + randomHalf()), pass: 1));
    } else {
      ops.add(
        Op.move(
          PointD(
            x1 + config.offsetSymmetric(offset, roughnessGain),
            y1 + config.offsetSymmetric(offset, roughnessGain),
          ),
        ),
      );
    }
  }
  if (overlay) {
    ops.add(
      Op.curveTo(
        PointD(
          offsetX + x1 + (x2 - x1) * divergePoint + randomHalf(),
          offsetY + y1 + (y2 - y1) * divergePoint + randomHalf(),
        ),
        PointD(
          offsetX + x1 + 2 * (x2 - x1) * divergePoint + randomHalf(),
          offsetY + y1 + 2 * (y2 - y1) * divergePoint + randomHalf(),
        ),
        PointD(x2 + randomHalf(), y2 + randomHalf()),
      ),
    );
  } else {
    ops.add(
      Op.curveTo(
        PointD(
          offsetX + x1 + (x2 - x1) * divergePoint + randomFull(),
          offsetY + y1 + (y2 - y1) * divergePoint + randomFull(),
        ),
        PointD(
          offsetX + x1 + 2 * (x2 - x1) * divergePoint + randomFull(),
          offsetY + y1 + 2 * (y2 - y1) * divergePoint + randomFull(),
        ),
        PointD(x2 + randomFull(), y2 + randomFull()),
      ),
    );
  }
  return ops;
}

// Long edges need local changes of direction: one cubic looks like a ruler
// even with displaced endpoints. Keep every control point within the pen's
// reserved jitter band so larger cards do not need larger painting insets.
List<Op> _wanderingLine(
  double x1,
  double y1,
  double x2,
  double y2,
  DrawConfig config,
  bool overlay,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = sqrt(dx * dx + dy * dy);
  final segments = (length / 48).ceil();
  final limit = config.maxRandomnessOffset * config.roughness;
  final offset = config.maxRandomnessOffset * (overlay ? 0.85 : 1);
  final bow = config.offsetSymmetric(offset) * config.bowing * 0.3;
  final displacements = List.generate(segments + 1, (i) {
    final t = i / segments;
    final endGain = i == 0 || i == segments ? 0.45 : 1.0;

    return ((config.offsetSymmetric(offset) * 0.7 * endGain +
                bow * sin(t * pi)) *
            config.lineWobble)
        .clamp(-limit, limit);
  });
  PointD point(double t, double displacement) => PointD(
    x1 + dx * t - dy / length * displacement,
    y1 + dy * t + dx / length * displacement,
  );
  final ops = <Op>[
    Op.move(point(0, displacements.first), pass: overlay ? 1 : 0),
  ];

  for (var i = 0; i < segments; i++) {
    final before = displacements[max(0, i - 1)];
    final start = displacements[i];
    final end = displacements[i + 1];
    final after = displacements[min(segments, i + 2)];
    final control1 = (start + (end - before) / 6).clamp(-limit, limit);
    final control2 = (end - (after - start) / 6).clamp(-limit, limit);
    ops.add(
      Op.curveTo(
        point((i + 1 / 3) / segments, control1),
        point((i + 2 / 3) / segments, control2),
        point((i + 1) / segments, end),
      ),
    );
  }

  return ops;
}

/// The most points one arc pass samples.
///
/// An ordinary arc takes a few dozen; the cap only binds for a sweep so
/// small, or a step count so large, that the sampler would otherwise run for
/// minutes or run out of memory. Matches `maxArcSamples` in the JavaScript
/// engine and `MAX_ARC_SAMPLES` in the Rust one.
const int _maxArcSamples = 4096;

/// Moves an arc's sweep into `[0, ∞)` and caps it at one full turn.
///
/// Returns null when there is no arc to draw: a sweep that is empty,
/// reversed, or not finite. The arc samplers step by half the sweep, so a
/// zero sweep would never advance and a reversed one would walk away from
/// its stop forever.
(double, double)? _arcSweep(double start, double stop) {
  if (!start.isFinite || !stop.isFinite || !(stop > start)) return null;
  var from = start;
  var to = stop;
  if ((to - from) > (pi * 2)) return (0, pi * 2);
  if (from < -pi * 2 * 1024) {
    // Stepping a turn at a time is exact for ordinary angles but would take
    // forever for a far-off start.
    final turns = (-from / (pi * 2)).ceilToDouble() * pi * 2;
    return (from + turns, to + turns);
  }
  while (from < 0) {
    from += pi * 2;
    to += pi * 2;
  }
  return (from, to);
}

/// Builds `OpSet` instances for rough shapes — lines, rectangles,
/// ellipses, arcs, and curves.
class OpSetBuilder {
  /// Builds a rough line from ([x1], [y1]) to ([x2], [y2]), drawn twice.
  static OpSet buildLine(
    double x1,
    double y1,
    double x2,
    double y2,
    DrawConfig config,
  ) {
    return OpSet(
      type: OpSetType.path,
      ops: OpsGenerator.doubleLine(x1, y1, x2, y2, config),
    );
  }

  /// Builds a rough ellipse centred on ([x], [y]), [width] across and
  /// [height] tall.
  static OpSet ellipse(
    double x,
    double y,
    double width,
    double height,
    DrawConfig config,
  ) {
    final EllipseParams params = generateEllipseParams(width, height, config);
    return ellipseSet(x, y, config, params);
  }

  /// Builds a rough closed polygon through [points].
  static OpSet buildPolygon(List<PointD> points, DrawConfig config) {
    return linearPath(points, true, config);
  }

  /// Builds rough straight segments through [points], joining the last
  /// point back to the first when [close] is true.
  ///
  /// Two points draw a single line, and fewer draw nothing.
  static OpSet linearPath(List<PointD> points, bool close, DrawConfig config) {
    final int len = points.length;
    if (len > 2) {
      // `ops += ...` copies the accumulated list on every edge, which turns a
      // polygon into quadratic work as the vertex count grows.
      final List<Op> ops = [];
      for (int i = 0; i < len - 1; i++) {
        ops.addAll(
          OpsGenerator.doubleLine(
            points[i].x,
            points[i].y,
            points[i + 1].x,
            points[i + 1].y,
            config,
          ),
        );
      }
      if (close) {
        ops.addAll(
          OpsGenerator.doubleLine(
            points[len - 1].x,
            points[len - 1].y,
            points[0].x,
            points[0].y,
            config,
          ),
        );
      }
      return OpSet(type: OpSetType.path, ops: ops);
    } else if (len == 2) {
      return buildLine(
        points[0].x,
        points[0].y,
        points[1].x,
        points[1].y,
        config,
      );
    } else {
      return OpSet(type: OpSetType.path, ops: []);
    }
  }

  /// Builds a rough elliptical arc around [center], [width] across and
  /// [height] tall, from angle [start] to [stop] in radians.
  ///
  /// Angles are moved to be non-negative, and a sweep over a full turn
  /// draws the whole ellipse. When [closed] is true, both ends join the
  /// centre: with rough lines when [roughClosure] is true, otherwise with
  /// plain ones.
  static OpSet arc(
    PointD center,
    double width,
    double height,
    double start,
    double stop,
    bool closed,
    bool roughClosure,
    DrawConfig config,
  ) {
    final List<Op> ops = [];
    final sweep = _arcSweep(start, stop);
    if (sweep == null) return OpSet(type: OpSetType.path, ops: ops);
    final double cx = center.x;
    final double cy = center.y;
    double rx = (width / 2).abs();
    double ry = (height / 2).abs();
    rx += config.offsetSymmetric(rx * 0.01);
    ry += config.offsetSymmetric(ry * 0.01);
    final (strt, stp) = sweep;
    final double ellipseInc = pi * 2 / config.curveStepCount;
    final double arcIn = min(ellipseInc / 2, (stp - strt) / 2);
    ops
      ..addAll(OpsGenerator.arc(arcIn, cx, cy, rx, ry, strt, stp, 1, config))
      ..addAll(
        OpsGenerator.arc(
          arcIn,
          cx,
          cy,
          rx,
          ry,
          strt,
          stp,
          1.5,
          config,
          pass: 1,
        ),
      );
    if (closed) {
      if (roughClosure) {
        ops
          ..addAll(
            OpsGenerator.doubleLine(
              cx,
              cy,
              cx + rx * cos(strt),
              cy + ry * sin(strt),
              config,
            ),
          )
          ..addAll(
            OpsGenerator.doubleLine(
              cx,
              cy,
              cx + rx * cos(stp),
              cy + ry * sin(stp),
              config,
            ),
          );
      } else {
        ops
          ..add(Op.lineTo(PointD(cx, cy)))
          ..add(Op.lineTo(PointD(cx + rx * cos(strt), cy + ry * sin(strt))));
      }
    }
    return OpSet(type: OpSetType.path, ops: ops);
  }

  /// Returns the outline of the arc pie slice for filling: points along the
  /// arc from [startAngle] to [stopAngle] in radians, then [center].
  static List<PointD> arcPolygon(
    PointD center,
    double width,
    double height,
    double startAngle,
    double stopAngle,
    DrawConfig config,
  ) {
    final sweep = _arcSweep(startAngle, stopAngle);
    if (sweep == null) return [center];
    double radiusX = (width / 2).abs();
    double radiusY = (height / 2).abs();
    radiusX += config.offsetSymmetric(radiusX * 0.01);
    radiusY += config.offsetSymmetric(radiusY * 0.01);
    final (start, stop) = sweep;
    final double ellipseInc = pi * 2 / config.curveStepCount;
    final double increment = min(ellipseInc / 2, (stop - start) / 2);
    final List<PointD> points = [];
    // A step count of zero or less gives no forward step, so the samples
    // stop at the cap instead of never reaching the stop angle.
    for (
      var angle = start, n = 0;
      increment > 0 && angle <= stop && n < _maxArcSamples;
      angle = angle + increment, n++
    ) {
      points.add(
        PointD(
          center.x + radiusX * cos(angle),
          center.y + radiusY * sin(angle),
        ),
      );
    }
    points
      ..add(
        PointD(center.x + radiusX * cos(stop), center.y + radiusY * sin(stop)),
      )
      ..add(center);
    return points;
  }

  /// Builds a rough smooth curve through [points], drawn twice with
  /// different jitter.
  static OpSet curve(List<PointD> points, DrawConfig config) {
    final List<Op> op1 = OpsGenerator.curveWithOffset(
      points,
      1 * (1 + config.roughness * 0.2),
      config,
    );
    final List<Op> op2 = OpsGenerator.curveWithOffset(
      points,
      1.5 * (1 + config.roughness * 0.2),
      config,
      pass: 1,
    );
    return OpSet(type: OpSetType.path, ops: op1 + op2);
  }
}

/// Low-level generator of `Op` lists for individual line strokes
/// with hand-drawn jitter applied via `DrawConfig`.
class OpsGenerator {
  /// Draws a rough line from ([x1], [y1]) to ([x2], [y2]) twice, as two pen
  /// passes.
  static List<Op> doubleLine(
    double x1,
    double y1,
    double x2,
    double y2,
    DrawConfig config,
  ) {
    final List<Op> o1 = _line(x1, y1, x2, y2, config, true, false);
    final List<Op> o2 = _line(x1, y1, x2, y2, config, true, true);
    return o1 + o2;
  }

  /// Fits a Catmull-Rom curve through [points], drawn as pen [pass].
  static List<Op> curve(
    List<PointD> points,
    DrawConfig config, {
    int pass = 0,
  }) {
    final int len = points.length;
    if (len > 3) {
      final List<Op> ops = [];
      final double s = 1 - config.curveTightness;
      ops.add(Op.move(points[1], pass: pass));
      for (int i = 1; (i + 2) < len; i++) {
        final point = points[i];
        final next = points[i + 1];
        final afterNext = points[i + 2];
        final PointD previous = points[i - 1];
        final control1 = PointD(
          point.x + (s * next.x - s * previous.x) / 6,
          point.y + (s * next.y - s * previous.y) / 6,
        );
        final control2 = PointD(
          next.x + (s * point.x - s * afterNext.x) / 6,
          next.y + (s * point.y - s * afterNext.y) / 6,
        );
        final end = PointD(next.x, next.y);
        ops.add(Op.curveTo(control1, control2, end));
      }
      return ops;
    } else if (len == 3) {
      return [
        Op.move(points[1], pass: pass),
        Op.curveTo(points[1], points[2], points[2]),
      ];
    } else if (len == 2) {
      return doubleLine(
        points[0].x,
        points[0].y,
        points[1].x,
        points[1].y,
        config,
      );
    }
    return [];
  }

  /// Jitters each of [points] by up to [offset] in x and y, then fits a
  /// curve through them as pen [pass].
  ///
  /// The first and last points are repeated so the curve runs end to end.
  static List<Op> curveWithOffset(
    List<PointD> points,
    double offset,
    DrawConfig config, {
    int pass = 0,
  }) {
    if (points.isEmpty) return [];
    final List<PointD> result = [
      PointD(
        points.first.x + config.offsetSymmetric(offset),
        points.first.y + config.offsetSymmetric(offset),
      ),
      ...points.map(
        (point) => PointD(
          point.x + config.offsetSymmetric(offset),
          point.y + config.offsetSymmetric(offset),
        ),
      ),
      PointD(
        points.last.x + config.offsetSymmetric(offset),
        points.last.y + config.offsetSymmetric(offset),
      ),
    ];
    return curve(result, config, pass: pass);
  }

  /// Draws one rough pass of an elliptical arc centred on ([cx], [cy]) with
  /// radii [rx] and [ry], from [strt] to [stp] in radians.
  ///
  /// Points are spaced [increment] radians apart and jittered by up to
  /// [offset]; the curve is drawn as pen [pass].
  static List<Op> arc(
    double increment,
    double cx,
    double cy,
    double rx,
    double ry,
    double strt,
    double stp,
    double offset,
    DrawConfig config, {
    int pass = 0,
  }) {
    final List<PointD> points = [];
    final double radOffset = strt + config.offsetSymmetric(0.1);
    points.add(
      PointD(
        config.offsetSymmetric(offset) +
            cx +
            0.9 * rx * cos(radOffset - increment),
        config.offsetSymmetric(offset) +
            cy +
            0.9 * ry * sin(radOffset - increment),
      ),
    );
    for (
      var angle = radOffset, n = 0;
      increment > 0 && angle <= stp && n < _maxArcSamples;
      angle += increment, n++
    ) {
      points.add(
        PointD(
          config.offsetSymmetric(offset) + cx + rx * cos(angle),
          config.offsetSymmetric(offset) + cy + ry * sin(angle),
        ),
      );
    }
    points
      ..add(PointD(cx + rx * cos(stp), cy + ry * sin(stp)))
      ..add(PointD(cx + rx * cos(stp), cy + ry * sin(stp)));
    return curve(points, config, pass: pass);
  }
}

/// Works out the jittered radii and point spacing for a rough ellipse
/// [width] across and [height] tall.
///
/// Larger ellipses get more points, never fewer than
/// [DrawConfig.curveStepCount].
EllipseParams generateEllipseParams(
  double width,
  double height,
  DrawConfig config,
) {
  final double psq = sqrt(
    pi * 2 * sqrt((pow(width / 2, 2) + pow(height / 2, 2)) / 2),
  );
  final double stepCount = max(
    config.curveStepCount,
    (config.curveStepCount / sqrt(200)) * psq,
  );
  final double increment = (pi * 2) / stepCount;
  final double curveFitRandomness = 1 - config.curveFitting;

  double rx = (width / 2).abs();
  double ry = (height / 2).abs();
  rx += config.offsetSymmetric(rx * curveFitRandomness);
  ry += config.offsetSymmetric(ry * curveFitRandomness);

  return EllipseParams(increment: increment, rx: rx, ry: ry);
}

/// Builds the two pen passes of a rough ellipse centred on ([x], [y]) from
/// [ellipseParams].
OpSet ellipseSet(
  double x,
  double y,
  DrawConfig config,
  EllipseParams ellipseParams,
) {
  final List<PointD> ellipsePoints1 = computeEllipseAllPoints(
    increment: ellipseParams.increment,
    cx: x,
    cy: y,
    rx: ellipseParams.rx,
    ry: ellipseParams.ry,
    offset: 1,
    overlap:
        ellipseParams.increment * config.offset(0.1, config.offset(0.4, 1)),
    config: config,
  );
  final List<PointD> ellipsePoints2 = computeEllipseAllPoints(
    increment: ellipseParams.increment,
    cx: x,
    cy: y,
    rx: ellipseParams.rx,
    ry: ellipseParams.ry,
    offset: 1.5,
    overlap: 0,
    config: config,
  );
  final List<Op> o1 = OpsGenerator.curve(ellipsePoints1, config);
  final List<Op> o2 = OpsGenerator.curve(ellipsePoints2, config, pass: 1);
  return OpSet(type: OpSetType.path, ops: o1 + o2);
}

/// Returns points around an ellipse centred on ([cx], [cy]) with radii [rx]
/// and [ry] for a filler to work on.
///
/// They sit close enough together that no straight edge between two of them
/// strays more than a tenth of a pixel inside the curve, so a fill reaches
/// the outline all the way round. An ellipse without a finite size has none.
List<PointD> ellipsePolygon(double cx, double cy, double rx, double ry) {
  final double radius = max(rx.abs(), ry.abs());
  if (!radius.isFinite || radius == 0) return const [];
  final int steps = (pi * sqrt(radius * 5)).ceil().clamp(12, 360);
  return [
    for (var i = 0; i < steps; i++)
      PointD(
        cx + rx * cos(pi * 2 * i / steps),
        cy + ry * sin(pi * 2 * i / steps),
      ),
  ];
}

/// Returns jittered points around an ellipse centred on ([cx], [cy]) with
/// radii [rx] and [ry], spaced [increment] radians apart.
///
/// Each point moves by up to [offset] in x and y. The closing points run
/// [overlap] radians past the start so the stroke overlaps itself, as a
/// hand-drawn loop does.
List<PointD> computeEllipseAllPoints({
  required double increment,
  required double cx,
  required double cy,
  required double rx,
  required double ry,
  required double offset,
  required double overlap,
  required DrawConfig config,
}) {
  final List<PointD> allPoints = [];
  final double radOffset = config.offsetSymmetric(0.5) - pi / 2;
  allPoints.add(
    PointD(
      config.offsetSymmetric(offset) +
          cx +
          0.9 * rx * cos(radOffset - increment),
      config.offsetSymmetric(offset) +
          cy +
          0.9 * ry * sin(radOffset - increment),
    ),
  );
  // A step that is not positive, or too small to move the angle (an
  // infinite size or a huge step count), would never finish the turn.
  for (
    double angle = radOffset;
    increment > 0 && angle < (pi * 2 + radOffset - 0.01);
    angle = angle + increment
  ) {
    if (angle + increment == angle) break;
    allPoints.add(
      PointD(
        config.offsetSymmetric(offset) + cx + rx * cos(angle),
        config.offsetSymmetric(offset) + cy + ry * sin(angle),
      ),
    );
  }
  allPoints
    ..add(
      PointD(
        config.offsetSymmetric(offset) +
            cx +
            rx * cos(radOffset + pi * 2 + overlap * 0.5),
        config.offsetSymmetric(offset) +
            cy +
            ry * sin(radOffset + pi * 2 + overlap * 0.5),
      ),
    )
    ..add(
      PointD(
        config.offsetSymmetric(offset) +
            cx +
            0.98 * rx * cos(radOffset + overlap),
        config.offsetSymmetric(offset) +
            cy +
            0.98 * ry * sin(radOffset + overlap),
      ),
    )
    ..add(
      PointD(
        config.offsetSymmetric(offset) +
            cx +
            0.9 * rx * cos(radOffset + overlap * 0.5),
        config.offsetSymmetric(offset) +
            cy +
            0.9 * ry * sin(radOffset + overlap * 0.5),
      ),
    );
  return allPoints;
}
