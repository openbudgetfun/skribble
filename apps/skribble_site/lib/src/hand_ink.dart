import 'dart:math' as math;

import 'package:skribble_rough/skribble_rough.dart';

/// Redraws the tidy paths in [markup] by hand.
///
/// The page's spring drawings are written as plain SVG paths, circles and
/// ellipses. Drawn as they are, every line would be a perfect curve of one
/// width beside widgets whose ink swells and tapers. This walks each shape and
/// lets it waver as a hand does:
///
/// - a closed shape is drawn once all the way round and, unless it is tiny,
///   gone over a second time for part of it, in the class `again`. Where the
///   two passes part, the line swells;
/// - an open line, which has ends to show, is laid down with [RoughPen.ink] as
///   filled path data in the class `nib`, [width] units at its widest;
/// - a shape that names its own `stroke` (a rainbow's bands, a stem, rain)
///   keeps its line and only wavers.
///
/// The hand moves with the paper, so two shapes that share an edge still
/// share it. The same markup is always drawn the same way.
String handInked(String markup, {double width = 2}) {
  final plain = markup.replaceAllMapped(
    RegExp('<(circle|ellipse) ([^>]*)/>'),
    (match) => _ovalPath(match[2]!),
  );
  return plain.replaceAllMapped(RegExp('<path ([^>]*?)/>'), (match) {
    final attributes = match[1]!;
    final data = RegExp(r'\bd="([^"]*)"').firstMatch(attributes);
    if (data == null) return match[0]!;

    final contours = _contours(data[1]!);
    final hand = _Hand(_hash(data[1]!));
    final wavered = [for (final contour in contours) hand.waver(contour)];
    final shape = compactSvgPath(wavered.map((c) => c.path).join());
    final redrawn =
        '<path ${attributes.replaceFirst(data[0]!, 'd="$shape"')}/>';
    if (RegExp(r'\bstroke="').hasMatch(attributes)) return redrawn;

    final fine = attributes.contains('class="fine"');
    if (contours.any((contour) => !contour.closed)) {
      return '<path class="nib" d="${[
        for (final line in wavered) hand.ink(line, fine ? width * .8 : width),
      ].join()}"/>';
    }
    final tiny = contours.every((contour) => contour.length < 60);
    if (fine || tiny) return redrawn;
    final again = [
      for (final contour in contours) hand.waver(contour, again: true).path,
    ];
    return '$redrawn<path class="again" d="${compactSvgPath(again.join())}"/>';
  });
}

/// An SVG `circle` or `ellipse`, from its [attributes], as a path.
String _ovalPath(String attributes) {
  double? read(String name) => double.tryParse(
    RegExp('\\b$name="([^"]*)"').firstMatch(attributes)?[1] ?? '',
  );
  final x = read('cx') ?? 0;
  final y = read('cy') ?? 0;
  final rx = read('rx') ?? read('r') ?? 0;
  final ry = read('ry') ?? read('r') ?? 0;
  final fill = RegExp('fill="[^"]*"').firstMatch(attributes)?[0] ?? '';
  // How far a cubic's handles reach to follow a quarter turn.
  const k = .5523;
  return '<path $fill d="M${x - rx} ${y}C${x - rx} ${y - ry * k} '
      '${x - rx * k} ${y - ry} $x ${y - ry}C${x + rx * k} ${y - ry} '
      '${x + rx} ${y - ry * k} ${x + rx} ${y}C${x + rx} ${y + ry * k} '
      '${x + rx * k} ${y + ry} $x ${y + ry}C${x - rx * k} ${y + ry} '
      '${x - rx} ${y + ry * k} ${x - rx} ${y}Z"/>';
}

int _hash(String text) =>
    text.codeUnits.fold(17, (hash, unit) => (hash * 31 + unit) & 0x3fffffff);

double _distance(PointD a, PointD b) => math.sqrt(
  (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y),
);

PointD _between(PointD a, PointD b, double t) =>
    PointD(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t);

/// One line of a drawing: smooth runs that meet at corners.
class _Contour {
  _Contour(this.runs, {required this.closed})
    : length = runs.fold(
        0,
        (sum, run) => sum + _lengthOf(run),
      );

  /// Points along each smooth run. A run starts where the last one ended.
  final List<List<PointD>> runs;
  final bool closed;
  final double length;

  static double _lengthOf(List<PointD> run) {
    var length = 0.0;
    for (var i = 1; i < run.length; i++) {
      length += _distance(run[i - 1], run[i]);
    }
    return length;
  }
}

/// A line as the hand drew it.
class _Wavered {
  _Wavered(this.ops, {required this.closed});

  final List<Op> ops;
  final bool closed;

  String get path {
    final data = StringBuffer();
    for (final op in ops) {
      data
        ..write(switch (op.op) {
          OpType.move => 'M',
          OpType.lineTo => 'L',
          OpType.curveTo => 'C',
        })
        ..write(op.data.map((p) => '${p.x} ${p.y}').join(' '));
    }
    if (closed) data.write('Z');
    return data.toString();
  }
}

class _Hand {
  _Hand(this.seed);

  final int seed;
  int _strokes = 0;

  /// How far the paper has pushed a point at ([p]) aside.
  static PointD _drift(PointD p, double reach) => PointD(
    reach *
        (.6 * math.sin(p.y / 13 + p.x / 31 + .7) +
            .4 * math.sin(p.x / 7.3 - p.y / 17 + 2.1)),
    reach *
        (.6 * math.sin(p.x / 14 - p.y / 37 + 1.9) +
            .4 * math.sin(p.y / 6.7 + p.x / 19 + 4.2)),
  );

  _Wavered waver(_Contour contour, {bool again = false}) {
    // A small shape has little room to wander before it stops being itself.
    final reach = math.min(.85, contour.length * .012);
    final random = math.Random(again ? seed + 1 : seed);
    final phase = random.nextDouble() * 7;
    final own = reach * (again ? .8 : .25);
    // The second pass sets off from any corner and gives up on the way round.
    final runs = again
        ? _some(contour.runs, random, contour.length * .7)
        : contour.runs;
    final closed = contour.closed && !again;
    var travelled = 0.0;
    PointD? last;
    PointD draw(PointD p) {
      if (last != null) travelled += _distance(last!, p);
      last = p;
      final d = _drift(p, reach);
      return PointD(
        p.x + d.x + own * math.sin(travelled / 19 + phase),
        p.y + d.y + own * math.sin(travelled / 23 + phase * 1.7),
      );
    }

    final ops = <Op>[];
    PointD? start;
    for (final run in runs) {
      final points = _evenly(run).map(draw).toList();
      // The next run leaves from the corner the last one reached.
      if (ops.isEmpty) {
        start = points.first;
        ops.add(Op.move(points.first));
      } else {
        points.first = ops.last.data.last;
      }
      if (closed && identical(run, runs.last)) {
        points.last = start!;
      }
      for (var i = 0; i + 1 < points.length; i++) {
        final before = points[math.max(0, i - 1)];
        final a = points[i];
        final b = points[i + 1];
        final after = points[math.min(points.length - 1, i + 2)];
        ops.add(
          Op.curveTo(
            PointD(a.x + (b.x - before.x) / 6, a.y + (b.y - before.y) / 6),
            PointD(b.x - (after.x - a.x) / 6, b.y - (after.y - a.y) / 6),
            b,
          ),
        );
      }
    }
    return _Wavered(ops, closed: closed);
  }

  /// [line] as inked path data, [width] at its fullest.
  String ink(_Wavered line, double width) {
    final drawable = Drawable(
      sets: [OpSet(type: OpSetType.path, ops: line.ops)],
      options: DrawConfig.build(seed: seed + _strokes++, pen: RoughPen.ink),
    );
    return [
      for (final path in DrawableInk(
        drawable,
        outlineWidth: width,
        sketchWidth: 0,
      ).svgPaths())
        compactSvgPath(path.data),
    ].join();
  }

  /// About [reach] of [runs], from one picked by [random] onwards.
  static List<List<PointD>> _some(
    List<List<PointD>> runs,
    math.Random random,
    double reach,
  ) {
    final first = random.nextInt(runs.length);
    final some = <List<PointD>>[];
    var left = reach;
    for (var i = 0; i < runs.length && left > 0; i++) {
      final run = runs[(first + i) % runs.length];
      var end = 1;
      while (end < run.length && left > 0) {
        left -= _distance(run[end - 1], run[end]);
        end++;
      }
      some.add(run.sublist(0, end));
    }
    return some;
  }

  /// Points about as far apart as a hand corrects itself, along [run].
  static List<PointD> _evenly(List<PointD> run) {
    final length = _Contour._lengthOf(run);
    // A tight bend takes more of them than a long straight.
    var turning = 0.0;
    for (var i = 2; i < run.length; i++) {
      final (a, b, c) = (run[i - 2], run[i - 1], run[i]);
      final (ux, uy, vx, vy) = (b.x - a.x, b.y - a.y, c.x - b.x, c.y - b.y);
      turning += math.atan2(ux * vy - uy * vx, ux * vx + uy * vy).abs();
    }
    final count = math.max(
      math.max(1, (turning / .62).ceil()),
      (length / 14).round(),
    );
    final points = [run.first];
    var target = length / count;
    var walked = 0.0;
    for (var i = 1; i < run.length; i++) {
      final step = _distance(run[i - 1], run[i]);
      while (step > 0 && walked + step >= target && points.length < count) {
        points.add(_between(run[i - 1], run[i], (target - walked) / step));
        target += length / count;
      }
      walked += step;
    }
    return points..add(run.last);
  }
}

/// Reads SVG path data into the lines it draws, broken at their corners.
List<_Contour> _contours(String data) {
  final tokens = RegExp(
    r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?',
  ).allMatches(data).map((m) => m[0]!).toList();
  final contours = <_Contour>[];
  var pieces = <List<PointD>>[];
  var at = PointD(0, 0);
  var start = at;
  PointD? handle;
  var index = 0;
  var command = '';

  void finish({bool closed = false}) {
    if (closed && _distance(at, start) > .5) pieces.add([at, start]);
    if (pieces.isNotEmpty) {
      contours.add(_Contour(_runs(pieces), closed: closed));
    }
    pieces = [];
  }

  void curve(PointD a, PointD b, PointD to) {
    final from = at;
    pieces.add([
      for (var i = 0; i <= 16; i++)
        () {
          final t = i / 16;
          final s = 1 - t;
          double mix(double p0, double p1, double p2, double p3) =>
              s * s * s * p0 +
              3 * s * s * t * p1 +
              3 * s * t * t * p2 +
              t * t * t * p3;
          return PointD(
            mix(from.x, a.x, b.x, to.x),
            mix(from.y, a.y, b.y, to.y),
          );
        }(),
    ]);
    at = to;
  }

  while (index < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[index])) command = tokens[index++];
    final kind = command.toUpperCase();
    final relative = kind != command;
    double number() => double.parse(tokens[index++]);
    PointD point() {
      final (x, y) = (number(), number());
      return relative ? PointD(at.x + x, at.y + y) : PointD(x, y);
    }

    void quadratic(PointD control, PointD to) {
      curve(_between(at, control, 2 / 3), _between(to, control, 2 / 3), to);
      handle = control;
    }

    switch (kind) {
      case 'M':
        finish();
        at = start = point();
        // More pairs after a move are lines.
        command = relative ? 'l' : 'L';
      case 'L':
        final to = point();
        pieces.add([at, to]);
        at = to;
      case 'H':
        final to = PointD(number() + (relative ? at.x : 0), at.y);
        pieces.add([at, to]);
        at = to;
      case 'V':
        final to = PointD(at.x, number() + (relative ? at.y : 0));
        pieces.add([at, to]);
        at = to;
      case 'C':
        curve(point(), point(), point());
      case 'Q':
        quadratic(point(), point());
      case 'T':
        final last = handle ?? at;
        quadratic(PointD(at.x * 2 - last.x, at.y * 2 - last.y), point());
      case 'Z':
        finish(closed: true);
        at = start;
      default:
        throw FormatException('Unsupported path command $command', data);
    }
    if (kind != 'Q' && kind != 'T') handle = null;
  }
  finish();
  return contours;
}

/// Joins [pieces] that flow into each other, and keeps the corners between
/// those that do not.
List<List<PointD>> _runs(List<List<PointD>> pieces) {
  final runs = <List<PointD>>[
    [...pieces.first],
  ];
  for (final piece in pieces.skip(1)) {
    final run = runs.last;
    final into = math.atan2(
      run.last.y - run[run.length - 2].y,
      run.last.x - run[run.length - 2].x,
    );
    final out = math.atan2(
      piece[1].y - piece.first.y,
      piece[1].x - piece.first.x,
    );
    final turn = (out - into).abs() % (2 * math.pi);
    if (math.min(turn, 2 * math.pi - turn) < .45) {
      run.addAll(piece.skip(1));
    } else {
      runs.add([...piece]);
    }
  }
  return runs;
}
