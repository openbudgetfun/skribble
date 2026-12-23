import 'dart:math' as math;

import '../wired_doodle_kind.dart';

/// A point in the drawing's 100 by 100 coordinate space.
typedef DoodlePoint = ({double x, double y});

/// A cubic segment, including its two handles and endpoint.
typedef DoodleCurve = ({
  DoodlePoint first,
  DoodlePoint second,
  DoodlePoint end,
});

/// One continuous stroke. Closed strokes may also receive a wash of color.
class DoodleStroke {
  /// Creates immutable cubic geometry shared by Flutter and vector exports.
  const DoodleStroke(this.start, this.curves, {this.closed = false});

  /// The first point on this stroke.
  final DoodlePoint start;

  /// The ordered cubic segments.
  final List<DoodleCurve> curves;

  /// Whether the final segment returns to the first point.
  final bool closed;

  /// SVG geometry using the same coordinates as the Flutter painter.
  String get svgPath {
    String point(DoodlePoint p) =>
        '${p.x.toStringAsFixed(3)} ${p.y.toStringAsFixed(3)}';

    return 'M ${point(start)} ${curves.map((c) => 'C ${point(c.first)} ${point(c.second)} ${point(c.end)}').join(' ')}${closed ? ' Z' : ''}';
  }
}

/// Generates smooth, repeatable curves without adding short jagged segments.
///
/// A continuous displacement field preserves shared endpoints and closed
/// contours. Amplitude is measured in the drawing's 100-unit coordinate space.
List<DoodleStroke> doodleGeometry(
  WiredDoodleKind kind, {
  int seed = 1,
  double amplitude = 1,
}) {
  final phase = (seed % 65521) * 0.61803398875;

  DoodlePoint point(double x, double y) => (
    x: x + amplitude * math.sin(x * .055 + y * .035 + phase),
    y: y + amplitude * math.sin(y * .045 - x * .025 + phase + 2),
  );

  DoodleStroke stroke(List<double> data, {bool closed = false}) {
    final start = point(data[0], data[1]);
    if ((data.length - 2) % 6 == 0) {
      return DoodleStroke(
        start,
        List.unmodifiable([
          for (var i = 2; i < data.length; i += 6)
            (
              first: point(data[i], data[i + 1]),
              second: point(data[i + 2], data[i + 3]),
              end: point(data[i + 4], data[i + 5]),
            ),
        ]),
        closed: closed,
      );
    }

    // A point sequence is convenient for playful silhouettes with many
    // bends. Convert it to a smooth Catmull–Rom-like cubic path so the
    // public geometry stays continuous even when a shape is authored as
    // hand-drawn points rather than explicit handles.
    var points = [
      for (var i = 0; i + 1 < data.length; i += 2) (x: data[i], y: data[i + 1]),
    ];
    final repeatsStart = points.length > 1 && points.last == points.first;
    if (closed && repeatsStart) points = points.sublist(0, points.length - 1);
    final curves = <DoodleCurve>[];
    final segmentCount = closed ? points.length : points.length - 1;
    for (var i = 0; i < segmentCount; i++) {
      final current = points[i];
      final next = points[(i + 1) % points.length];
      final previous = closed
          ? points[(i - 1 + points.length) % points.length]
          : (i == 0 ? current : points[i - 1]);
      final following = closed
          ? points[(i + 2) % points.length]
          : (i + 2 < points.length ? points[i + 2] : next);
      curves.add((
        first: point(
          current.x + (next.x - previous.x) / 6,
          current.y + (next.y - previous.y) / 6,
        ),
        second: point(
          next.x - (following.x - current.x) / 6,
          next.y - (following.y - current.y) / 6,
        ),
        end: point(next.x, next.y),
      ));
    }
    return DoodleStroke(start, List.unmodifiable(curves), closed: closed);
  }

  DoodleStroke scribbleVariation() {
    final variant = (seed % 100000).abs();
    final turns = 2 + variant % 3;
    final segments = turns * 6 + 2;
    final angle = (variant % 16) * math.pi / 16;
    DoodlePoint raw(double t) {
      final radius = 8 + 38 * t;
      final theta = angle + turns * math.pi * 2 * t;
      return point(
        50 + radius * math.cos(theta),
        50 + radius * math.sin(theta) * .68,
      );
    }

    final points = [for (var i = 0; i <= segments; i++) raw(i / segments)];
    return DoodleStroke(
      points.first,
      List.unmodifiable([
        for (var i = 0; i < segments; i++)
          (
            first: (
              x: points[i].x + (points[i + 1].x - points[i].x) / 3,
              y: points[i].y + (points[i + 1].y - points[i].y) / 3,
            ),
            second: (
              x: points[i].x + (points[i + 1].x - points[i].x) * 2 / 3,
              y: points[i].y + (points[i + 1].y - points[i].y) * 2 / 3,
            ),
            end: points[i + 1],
          ),
      ]),
    );
  }

  return switch (kind) {
    WiredDoodleKind.butterfly => [
      stroke([
        48,
        52,
        27,
        6,
        8,
        16,
        15,
        39,
        18,
        53,
        36,
        56,
        48,
        52,
      ], closed: true),
      stroke([
        52,
        52,
        71,
        6,
        94,
        18,
        84,
        41,
        78,
        55,
        65,
        58,
        52,
        52,
      ], closed: true),
      stroke([
        48,
        53,
        15,
        48,
        22,
        87,
        39,
        77,
        46,
        73,
        48,
        61,
        48,
        53,
      ], closed: true),
      stroke([
        52,
        53,
        87,
        48,
        77,
        87,
        61,
        76,
        56,
        72,
        53,
        61,
        52,
        53,
      ], closed: true),
      stroke([50, 40, 47, 48, 49, 66, 51, 70]),
      stroke([49, 41, 48, 28, 38, 27, 39, 33]),
      stroke([51, 41, 55, 27, 65, 28, 61, 34]),
    ],
    WiredDoodleKind.heart => [
      stroke([
        50,
        82,
        40,
        73,
        12,
        54,
        14,
        34,
        16,
        13,
        41,
        12,
        50,
        33,
        64,
        9,
        88,
        19,
        87,
        38,
        86,
        58,
        61,
        76,
        50,
        82,
      ], closed: true),
    ],
    WiredDoodleKind.smile => [
      stroke([
        51,
        14,
        74,
        12,
        88,
        31,
        86,
        52,
        85,
        74,
        69,
        88,
        48,
        86,
        25,
        85,
        12,
        70,
        14,
        48,
        15,
        27,
        29,
        13,
        51,
        14,
      ], closed: true),
      stroke([37, 39, 36, 41, 36, 44, 37, 46]),
      stroke([62, 38, 63, 40, 63, 43, 62, 46]),
      stroke([33, 59, 42, 73, 59, 75, 69, 58]),
    ],
    WiredDoodleKind.flower => [
      stroke([
        39,
        37,
        19,
        0,
        81,
        0,
        60,
        37,
        89,
        10,
        105,
        66,
        68,
        57,
        107,
        73,
        57,
        112,
        50,
        68,
        44,
        109,
        -4,
        73,
        32,
        56,
        -8,
        67,
        9,
        7,
        39,
        37,
      ], closed: true),
      stroke([
        49,
        39,
        66,
        36,
        66,
        61,
        50,
        61,
        35,
        61,
        34,
        40,
        49,
        39,
      ], closed: true),
    ],
    WiredDoodleKind.sparkle => [
      stroke([
        49,
        13,
        49,
        38,
        61,
        46,
        86,
        49,
        61,
        51,
        53,
        63,
        51,
        87,
        48,
        62,
        38,
        54,
        14,
        51,
        38,
        48,
        47,
        37,
        49,
        13,
      ], closed: true),
    ],
    WiredDoodleKind.scribble => [scribbleVariation()],
    WiredDoodleKind.leaf => [
      stroke([
        28,
        76,
        8,
        47,
        36,
        18,
        82,
        17,
        86,
        60,
        60,
        89,
        28,
        76,
      ], closed: true),
      stroke([18, 87, 34, 68, 47, 54, 66, 34]),
      stroke([40, 62, 40, 52, 37, 42, 36, 39]),
    ],
    WiredDoodleKind.cloud => [
      stroke([
        21,
        75,
        12,
        73,
        7,
        65,
        7,
        56,
        12,
        48,
        21,
        45,
        26,
        35,
        35,
        29,
        46,
        30,
        55,
        38,
        63,
        36,
        71,
        38,
        77,
        43,
        79,
        50,
        87,
        52,
        92,
        58,
        93,
        66,
        89,
        73,
        81,
        75,
        50,
        74,
      ], closed: true),
    ],
    WiredDoodleKind.sun => [
      stroke([
        50,
        19,
        57,
        31,
        70,
        24,
        67,
        39,
        84,
        38,
        72,
        49,
        87,
        58,
        69,
        59,
        72,
        77,
        57,
        68,
        50,
        84,
        43,
        68,
        27,
        78,
        31,
        60,
        13,
        61,
        28,
        50,
        14,
        38,
        32,
        39,
        30,
        23,
        43,
        34,
        50,
        19,
      ], closed: true),
      stroke([
        50,
        34,
        62,
        34,
        68,
        45,
        66,
        56,
        65,
        68,
        55,
        74,
        45,
        67,
        34,
        62,
        32,
        51,
        35,
        41,
        38,
        34,
        45,
        33,
        50,
        34,
      ], closed: true),
    ],
    WiredDoodleKind.moon => [
      stroke([
        69,
        16,
        56,
        24,
        48,
        38,
        50,
        53,
        53,
        71,
        69,
        83,
        84,
        79,
        68,
        93,
        43,
        88,
        30,
        73,
        15,
        57,
        20,
        31,
        38,
        20,
        48,
        14,
        60,
        14,
        69,
        16,
      ], closed: true),
      stroke([33, 40, 28, 48, 29, 58, 34, 66]),
    ],
    WiredDoodleKind.rainbow => [
      stroke([10, 76, 20, 38, 46, 19, 72, 28, 87, 47, 91, 76]),
      stroke([17, 76, 26, 45, 46, 29, 66, 36, 80, 51, 84, 76]),
      stroke([25, 76, 32, 52, 47, 39, 61, 45, 73, 57, 76, 76]),
      stroke([35, 76, 40, 59, 48, 51, 57, 56, 65, 64, 67, 76]),
    ],
    WiredDoodleKind.comet => [
      stroke([12, 73, 30, 68, 43, 56, 57, 40, 68, 25, 84, 15]),
      stroke([11, 82, 28, 76, 44, 65, 58, 50]),
      stroke([67, 16, 72, 21, 76, 29, 76, 38, 83, 33, 89, 28, 92, 28]),
      stroke([84, 22, 87, 25, 90, 31, 90, 36]),
    ],
    WiredDoodleKind.balloon => [
      stroke([
        50,
        13,
        69,
        11,
        83,
        25,
        81,
        44,
        80,
        62,
        63,
        73,
        50,
        74,
        36,
        73,
        20,
        61,
        19,
        44,
        17,
        26,
        31,
        12,
        50,
        13,
      ], closed: true),
      stroke([45, 72, 50, 79, 48, 87, 52, 91]),
      stroke([52, 91, 56, 86, 56, 82, 52, 79]),
    ],
    WiredDoodleKind.mushroom => [
      stroke([
        11,
        48,
        18,
        26,
        34,
        14,
        50,
        15,
        68,
        13,
        84,
        27,
        90,
        48,
        77,
        54,
        63,
        55,
        50,
        53,
        36,
        55,
        21,
        54,
        11,
        48,
      ], closed: true),
      stroke([
        38,
        48,
        39,
        62,
        36,
        77,
        39,
        87,
        49,
        91,
        62,
        88,
        61,
        77,
        59,
        64,
        62,
        53,
        62,
        49,
        58,
        46,
        48,
        45,
        38,
        48,
      ], closed: true),
      stroke([29, 32, 33, 29, 37, 29, 40, 32]),
      stroke([60, 27, 64, 25, 68, 27, 69, 31]),
    ],
    WiredDoodleKind.cupcake => [
      // The pleated case, then a swirl of icing over it and the cherry on top.
      stroke([
        ...[24, 56, 37, 59, 50, 60, 63, 59, 76, 56],
        // Back to the start, which makes this a list of points and not curves.
        ...[73, 70, 69, 87, 50, 89, 31, 87, 27, 70, 24, 56],
      ], closed: true),
      stroke([
        ...[16, 52, 17, 42, 26, 38, 27, 29, 38, 26, 50, 22, 62, 26],
        ...[73, 29, 74, 38, 83, 42, 84, 52, 74, 60, 50, 62, 26, 60],
      ], closed: true),
      stroke([43, 15, 46, 9, 54, 9, 57, 16, 53, 23, 46, 22], closed: true),
      stroke([28, 41, 40, 47, 56, 46, 68, 40]),
      stroke([40, 65, 41, 74, 42, 84]),
      stroke([59, 65, 59, 74, 57, 84]),
    ],
    WiredDoodleKind.bird => [
      // The tail, then the body over it, the wing, the beak, the eye, and the
      // legs.
      stroke([
        34,
        58,
        22,
        48,
        8,
        42,
        5,
        50,
        13,
        56,
        6,
        63,
        16,
        68,
        34,
        68,
      ], closed: true),
      stroke([
        30,
        62,
        38,
        49,
        50,
        43,
        56,
        30,
        68,
        20,
        82,
        25,
        87,
        38,
        83,
        52,
        77,
        66,
        63,
        76,
        47,
        77,
        34,
        71,
      ], closed: true),
      stroke([41, 57, 53, 50, 66, 55, 61, 66, 48, 69, 41, 64], closed: true),
      stroke([85, 30, 97, 36, 86, 43]),
      stroke([73, 33, 75.5, 32, 77, 34, 76, 36, 73.5, 35.5], closed: true),
      stroke([52, 77, 51, 88, 44, 90]),
      stroke([63, 75, 63, 88, 56, 90]),
    ],
    WiredDoodleKind.sprout => [
      stroke([50, 89, 48, 71, 51, 50, 55, 30]),
      stroke([
        53,
        58,
        34,
        57,
        21,
        45,
        19,
        29,
        36,
        28,
        51,
        39,
        53,
        58,
      ], closed: true),
      stroke([
        53,
        54,
        66,
        37,
        78,
        31,
        86,
        34,
        84,
        50,
        72,
        60,
        53,
        54,
      ], closed: true),
    ],
    WiredDoodleKind.wave => [
      stroke([8, 57, 19, 40, 34, 40, 45, 56, 56, 72, 72, 72, 91, 53]),
      stroke([8, 73, 18, 61, 31, 61, 43, 72, 55, 84, 72, 84, 91, 69]),
      stroke([8, 88, 24, 79, 36, 82, 47, 91]),
    ],
    WiredDoodleKind.confetti => [
      stroke([18, 31, 23, 23, 28, 20, 32, 13]),
      stroke([44, 21, 44, 14, 48, 10, 52, 5]),
      stroke([72, 31, 77, 23, 83, 22, 88, 16]),
      stroke([25, 64, 19, 66, 14, 71, 10, 77]),
      stroke([53, 61, 53, 69, 57, 75, 61, 82]),
      stroke([78, 62, 84, 66, 89, 71, 94, 76]),
      stroke([39, 86, 43, 89, 47, 93, 51, 96]),
    ],
  };
}

/// The bracketed smile, refined from Ifiok Jr.'s original skribble mark.
List<DoodleStroke> logoGeometry() {
  DoodlePoint p(double x, double y) => (x: x, y: y);
  DoodleStroke s(List<double> data) => DoodleStroke(p(data[0], data[1]), [
    for (var i = 2; i < data.length; i += 6)
      (
        first: p(data[i], data[i + 1]),
        second: p(data[i + 2], data[i + 3]),
        end: p(data[i + 4], data[i + 5]),
      ),
  ]);

  return [
    s([
      21,
      16,
      17,
      16,
      12,
      17,
      10,
      17,
      9,
      34,
      9,
      65,
      10,
      83,
      13,
      84,
      17,
      84,
      21,
      84,
    ]),
    s([
      79,
      16,
      83,
      16,
      88,
      17,
      90,
      17,
      91,
      34,
      91,
      65,
      90,
      83,
      87,
      84,
      83,
      84,
      79,
      84,
    ]),
    s([
      50,
      25,
      66,
      24,
      77,
      35,
      76,
      51,
      77,
      67,
      65,
      77,
      50,
      77,
      34,
      78,
      23,
      66,
      24,
      51,
      23,
      36,
      34,
      25,
      50,
      25,
    ]),
    s([41, 43, 40, 45, 40, 47, 41, 49]),
    s([59, 43, 60, 45, 60, 47, 59, 49]),
    s([38, 58, 44, 67, 56, 68, 63, 57]),
  ];
}

/// The face of [logoGeometry] as one closed contour, for its marker fill.
DoodleStroke logoFaceGeometry() {
  final face = logoGeometry()[2];
  return DoodleStroke(face.start, face.curves, closed: true);
}

/// The logo's rosy cheeks: two closed ellipses beside the smile.
List<DoodleStroke> logoCheekGeometry() => [
  _ellipse(33.5, 55, 3.6, 2.2),
  _ellipse(66.5, 55, 3.6, 2.2),
];

/// A closed ellipse as four cubic arcs.
DoodleStroke _ellipse(double cx, double cy, double rx, double ry) {
  // Handle length for a quarter circle drawn with one cubic.
  const k = .5523;
  final kx = rx * k;
  final ky = ry * k;
  return DoodleStroke(
    (x: cx + rx, y: cy),
    [
      (
        first: (x: cx + rx, y: cy + ky),
        second: (x: cx + kx, y: cy + ry),
        end: (x: cx, y: cy + ry),
      ),
      (
        first: (x: cx - kx, y: cy + ry),
        second: (x: cx - rx, y: cy + ky),
        end: (x: cx - rx, y: cy),
      ),
      (
        first: (x: cx - rx, y: cy - ky),
        second: (x: cx - kx, y: cy - ry),
        end: (x: cx, y: cy - ry),
      ),
      (
        first: (x: cx + kx, y: cy - ry),
        second: (x: cx + rx, y: cy - ky),
        end: (x: cx + rx, y: cy),
      ),
    ],
    closed: true,
  );
}
