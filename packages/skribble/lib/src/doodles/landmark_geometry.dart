import 'dart:math' as math;

import '../wired_meadow_landmark.dart';

/// A point in a landmark's own space: `x` runs right from its middle, `y` runs
/// up from its foot, and 1 is as tall as a tree on the same hill.
typedef LandmarkPoint = (double x, double y);

/// What a landmark's shapes are coloured with. The meadow picks the wash for
/// each from its own scene.
enum LandmarkPaint {
  /// Walls, sails, and smoke.
  paper,

  /// Posts, trunks, and baskets.
  wood,

  /// A path of pale sand.
  sand,

  /// Lit windows and other yellow things.
  light,

  /// Water, and other blue things.
  water,

  /// Leaves.
  leaf,

  /// Roofs and blooms.
  pink,

  /// Doors, and other violet things.
  violet,

  /// Fruit, and other orange things.
  orange,

  /// The pen's own ink.
  ink,
}

/// One shape of a landmark: a filled and outlined contour, or an open stroke
/// of the pen.
class LandmarkShape {
  /// Creates a closed contour filled with [paint] and outlined in ink.
  const LandmarkShape(
    this.points,
    this.paint, {
    this.smooth = false,
    this.outlined = true,
  }) : closed = true,
       width = .75;

  /// Creates an open stroke drawn in [paint], [width] pens wide.
  const LandmarkShape.stroke(
    this.points, {
    this.paint = LandmarkPaint.ink,
    this.smooth = false,
    this.width = .75,
  }) : closed = false,
       outlined = true;

  /// The corners of the shape, or the points a [smooth] one runs through.
  final List<LandmarkPoint> points;

  /// The wash inside a contour, or the colour of a stroke.
  final LandmarkPaint paint;

  /// Whether the line runs through [points] in one curve instead of turning a
  /// corner at each.
  final bool smooth;

  /// Whether a contour is outlined.
  final bool outlined;

  /// Whether the last point runs back to the first.
  final bool closed;

  /// The pen's width, in the scene's own pens.
  final double width;
}

/// Where a landmark stands in the scene.
enum LandmarkGround {
  /// On the middle hill, behind the front lawn.
  hill,

  /// On the front lawn, before its flowers.
  lawn,

  /// Along the middle hill, bending with its crest.
  crest,

  /// In the sky over the far hill.
  sky,
}

/// A landmark's drawing and the room it takes.
class LandmarkGeometry {
  /// Creates a landmark from its [shapes], back to front.
  const LandmarkGeometry({
    required this.shapes,
    required this.ground,
    required this.half,
    required this.top,
    required this.clear,
    this.sails = const [],
    this.hub = (0, 0),
  });

  /// What to draw, back to front.
  final List<LandmarkShape> shapes;

  /// What it stands on.
  final LandmarkGround ground;

  /// Half its width.
  final double half;

  /// Its height.
  final double top;

  /// How far flowers and trees keep from its middle. Zero lets them grow in
  /// front.
  final double clear;

  /// What turns in the wind in front of [shapes], drawn around its own middle.
  final List<LandmarkShape> sails;

  /// Where the middle of the [sails] is fixed.
  final LandmarkPoint hub;
}

List<LandmarkPoint> _box(double l, double b, double r, double t) => [
  (l, b),
  (l, t),
  (r, t),
  (r, b),
];

List<LandmarkPoint> _round(double x, double y, double rx, [double? ry]) => [
  for (var i = 0; i < 8; i++)
    (
      x + math.cos(i * math.pi / 4) * rx,
      y + math.sin(i * math.pi / 4) * (ry ?? rx),
    ),
];

/// The drawing of [kind].
LandmarkGeometry landmarkGeometry(WiredMeadowLandmark kind) => switch (kind) {
  WiredMeadowLandmark.cottage => _cottage(),
  WiredMeadowLandmark.windmill => _windmill(),
  WiredMeadowLandmark.pond => _pond(),
  WiredMeadowLandmark.fence => _fence(),
  WiredMeadowLandmark.path => _path(),
  WiredMeadowLandmark.balloon => _balloon(),
  WiredMeadowLandmark.stall => _stall(),
  WiredMeadowLandmark.pines => _pines(),
};

LandmarkGeometry _cottage() => LandmarkGeometry(
  ground: LandmarkGround.hill,
  half: .62,
  top: 1.24,
  clear: .72,
  shapes: [
    const LandmarkShape.stroke(
      [(.3, .96), (.25, 1.03), (.35, 1.1), (.27, 1.17), (.36, 1.24)],
      paint: LandmarkPaint.paper,
      smooth: true,
      width: 2.4,
    ),
    LandmarkShape(_box(.22, .56, .36, .9), LandmarkPaint.orange),
    LandmarkShape(_box(-.42, -.06, .42, .5), LandmarkPaint.paper),
    const LandmarkShape(
      [(-.56, .44), (-.34, .8), (.34, .8), (.56, .44)],
      LandmarkPaint.pink,
    ),
    const LandmarkShape.stroke([(-.42, .62), (.42, .62)]),
    const LandmarkShape(
      [(.06, -.05), (.06, .23), (.1, .32), (.2, .32), (.24, .23), (.24, -.05)],
      LandmarkPaint.violet,
    ),
    LandmarkShape(_box(-.3, .14, -.08, .34), LandmarkPaint.light),
    const LandmarkShape.stroke([(-.19, .34), (-.19, .14)]),
    const LandmarkShape.stroke([(-.3, .24), (-.08, .24)]),
    LandmarkShape(
      _round(-.46, .04, .13, .12),
      LandmarkPaint.leaf,
      smooth: true,
    ),
    LandmarkShape(_round(.46, .02, .11, .1), LandmarkPaint.leaf, smooth: true),
  ],
);

LandmarkGeometry _windmill() {
  LandmarkPoint turned(double angle, double along, double across) => (
    math.cos(angle) * along - math.sin(angle) * across,
    math.sin(angle) * along + math.cos(angle) * across,
  );
  return LandmarkGeometry(
    ground: LandmarkGround.hill,
    half: .5,
    top: 1.2,
    clear: .46,
    shapes: [
      const LandmarkShape(
        [(-.21, -.06), (-.13, .68), (.13, .68), (.21, -.06)],
        LandmarkPaint.paper,
      ),
      const LandmarkShape(
        [(-.165, .67), (-.13, .82), (0, .9), (.13, .82), (.165, .67)],
        LandmarkPaint.pink,
      ),
      const LandmarkShape(
        [(-.07, -.05), (-.07, .15), (0, .22), (.07, .15), (.07, -.05)],
        LandmarkPaint.violet,
      ),
      LandmarkShape(_round(0, .42, .055), LandmarkPaint.light, smooth: true),
    ],
    hub: (0, .72),
    sails: [
      for (var i = 0; i < 4; i++) ...[
        LandmarkShape(
          [
            turned(.42 + i * math.pi / 2, .12, .015),
            turned(.42 + i * math.pi / 2, .12, .15),
            turned(.42 + i * math.pi / 2, .48, .17),
            turned(.42 + i * math.pi / 2, .48, .015),
          ],
          LandmarkPaint.light,
        ),
        LandmarkShape.stroke([
          turned(.42 + i * math.pi / 2, .3, .015),
          turned(.42 + i * math.pi / 2, .3, .16),
        ]),
        LandmarkShape.stroke([
          turned(.42 + i * math.pi / 2, 0, 0),
          turned(.42 + i * math.pi / 2, .5, 0),
        ], width: 1.1),
      ],
      LandmarkShape(_round(0, 0, .045), LandmarkPaint.orange, smooth: true),
    ],
  );
}

LandmarkGeometry _pond() => LandmarkGeometry(
  ground: LandmarkGround.lawn,
  half: 1.1,
  top: .7,
  clear: 1.12,
  shapes: [
    const LandmarkShape(
      [
        (-1.05, .02),
        (-.8, .13),
        (-.3, .17),
        (.35, .16),
        (.86, .12),
        (1.06, 0),
        (.8, -.12),
        (.3, -.17),
        (-.35, -.16),
        (-.84, -.11),
      ],
      LandmarkPaint.water,
      smooth: true,
    ),
    for (final (x, y, long) in const [
      (-.7, .03, .22),
      (.02, .09, .26),
      (.46, -.06, .24),
    ])
      LandmarkShape.stroke(
        [(x, y), (x + long / 2, y + .014), (x + long, y)],
        paint: LandmarkPaint.paper,
        smooth: true,
        width: 1.2,
      ),
    // Lily pads, each with a slice out of it, and one in flower.
    for (final (x, y, r) in const [(-.36, -.03, .17), (.2, -.02, .13)])
      LandmarkShape(
        [
          (x, y),
          (x + r * .9, y + r * .1),
          (x + r * .8, y + r * .3),
          (x, y + r * .42),
          (x - r * .86, y + r * .26),
          (x - r, y - r * .06),
          (x - r * .6, y - r * .36),
          (x + r * .3, y - r * .42),
          (x + r * .84, y - r * .22),
        ],
        LandmarkPaint.leaf,
      ),
    const LandmarkShape(
      [
        (-.45, .02),
        (-.47, .13),
        (-.4, .1),
        (-.36, .18),
        (-.32, .1),
        (-.25, .13),
        (-.27, .02),
      ],
      LandmarkPaint.pink,
    ),
    // Bulrushes on the far bank.
    for (final (x, tall, lean) in const [
      (.72, .52, -.03),
      (.84, .68, .01),
      (.97, .46, .05),
    ]) ...[
      LandmarkShape.stroke(
        [(x, .04), (x + lean * .4, tall * .5), (x + lean, tall)],
        smooth: true,
        width: 1,
      ),
      LandmarkShape(
        _round(x + lean, tall - .07, .035, .1),
        LandmarkPaint.orange,
        smooth: true,
      ),
    ],
  ],
);

LandmarkGeometry _fence() => LandmarkGeometry(
  ground: LandmarkGround.crest,
  half: 1.62,
  top: .56,
  clear: 1.06,
  shapes: [
    for (final y in const [.15, .33])
      LandmarkShape(
        [
          for (var x = -1.62; x <= 1.63; x += .54) (x, y + .06),
          for (var x = 1.62; x >= -1.63; x -= .54) (x, y - .02),
        ],
        LandmarkPaint.paper,
      ),
    for (var i = 0; i < 10; i++) ..._picket(-1.44 + i * .337),
  ],
);

/// One picket of a fence about [x]. Each side of it is a stroke of its own: a
/// single line round a shape this narrow clots in its corners.
List<LandmarkShape> _picket(double x) => [
  LandmarkShape(
    [
      (x - .08, -.1),
      (x - .08, .42),
      (x, .54),
      (x + .08, .42),
      (x + .08, -.1),
    ],
    LandmarkPaint.paper,
    outlined: false,
  ),
  LandmarkShape.stroke([(x - .09, -.1), (x + .09, -.1)]),
  LandmarkShape.stroke([(x - .08, -.11), (x - .08, .42), (x + .004, .545)]),
  LandmarkShape.stroke([(x + .08, -.11), (x + .08, .42), (x - .004, .545)]),
];

LandmarkGeometry _path() => LandmarkGeometry(
  ground: LandmarkGround.lawn,
  half: .7,
  top: 1.12,
  clear: .62,
  shapes: [
    const LandmarkShape(
      [
        (-.62, -.4),
        (-.42, -.12),
        (-.02, .04),
        (.22, .16),
        (.16, .3),
        (-.06, .4),
        (-.13, .5),
        (-.05, .51),
        (.06, .43),
        (.36, .32),
        (.5, .15),
        (.32, -.04),
        (.1, -.2),
        (.06, -.4),
      ],
      LandmarkPaint.sand,
      smooth: true,
    ),
    LandmarkShape(_box(-.4, .12, -.31, 1.1), LandmarkPaint.wood),
    const LandmarkShape(
      [(-.56, .84), (-.56, 1.02), (.06, 1.02), (.18, .93), (.06, .84)],
      LandmarkPaint.light,
    ),
    const LandmarkShape(
      [(-.14, .56), (-.14, .74), (-.74, .74), (-.86, .65), (-.74, .56)],
      LandmarkPaint.pink,
    ),
    const LandmarkShape.stroke([(-.42, .93), (0, .93)]),
    const LandmarkShape.stroke([(-.68, .65), (-.28, .65)]),
  ],
);

LandmarkGeometry _balloon() => LandmarkGeometry(
  ground: LandmarkGround.sky,
  half: .44,
  top: 1.2,
  clear: 0,
  shapes: [
    const LandmarkShape.stroke([(-.2, .42), (-.1, .16)]),
    const LandmarkShape.stroke([(.2, .42), (.1, .16)]),
    const LandmarkShape(
      [(-.12, .17), (-.09, 0), (.09, 0), (.12, .17)],
      LandmarkPaint.orange,
    ),
    const LandmarkShape(
      [
        (0, .36),
        (-.2, .42),
        (-.36, .62),
        (-.42, .84),
        (-.32, 1.07),
        (0, 1.2),
        (.32, 1.07),
        (.42, .84),
        (.36, .62),
        (.2, .42),
      ],
      LandmarkPaint.pink,
      smooth: true,
    ),
    const LandmarkShape(
      [
        (0, .36),
        (-.13, .42),
        (-.21, .62),
        (-.24, .84),
        (-.18, 1.07),
        (0, 1.2),
        (.18, 1.07),
        (.24, .84),
        (.21, .62),
        (.13, .42),
      ],
      LandmarkPaint.light,
      smooth: true,
    ),
    const LandmarkShape(
      [
        (0, .36),
        (-.05, .44),
        (-.075, .84),
        (-.05, 1.12),
        (0, 1.2),
        (.05, 1.12),
        (.075, .84),
        (.05, .44),
      ],
      LandmarkPaint.water,
      smooth: true,
    ),
  ],
);

LandmarkGeometry _stall() {
  // The awning's six stripes, from its back edge down to the wider front.
  double back(num i) => -.5 + i / 6;
  double front(num i) => -.68 + i * 1.36 / 6;
  return LandmarkGeometry(
    ground: LandmarkGround.hill,
    half: .68,
    top: 1.06,
    clear: .74,
    shapes: [
      LandmarkShape(_box(-.53, -.06, -.46, .8), LandmarkPaint.wood),
      LandmarkShape(_box(.46, -.06, .53, .8), LandmarkPaint.wood),
      // Three crates of fruit, heaped.
      for (final (x, paint) in const [
        (-.32, LandmarkPaint.orange),
        (0.0, LandmarkPaint.pink),
        (.32, LandmarkPaint.light),
      ])
        for (final (dx, dy) in const [(-.08, 0.0), (.08, 0.0), (0.0, .08)])
          LandmarkShape(
            _round(x + dx, .42 + dy, .072),
            paint,
            smooth: true,
          ),
      LandmarkShape(_box(-.6, -.06, .6, .38), LandmarkPaint.water),
      const LandmarkShape.stroke([(-.6, .28), (.6, .28)]),
      for (var i = 0; i < 6; i++)
        LandmarkShape(
          [
            (back(i), 1.06),
            (back(i + 1), 1.06),
            (front(i + 1), .76),
            (front(i + .5), .67),
            (front(i), .76),
          ],
          i.isEven ? LandmarkPaint.pink : LandmarkPaint.paper,
        ),
    ],
  );
}

LandmarkGeometry _pines() => LandmarkGeometry(
  ground: LandmarkGround.hill,
  half: .86,
  top: 1.2,
  clear: .8,
  shapes: [
    for (final (x, tall) in const [(-.56, .86), (.54, .74), (-.02, 1.2)]) ...[
      LandmarkShape(
        _box(x - tall * .05, -.05, x + tall * .05, tall * .22),
        LandmarkPaint.wood,
      ),
      LandmarkShape(
        [
          for (final (dx, y) in const [
            (0.0, 1.0),
            (-.16, .72),
            (-.09, .72),
            (-.24, .45),
            (-.14, .45),
            (-.31, .15),
            (.31, .15),
            (.14, .45),
            (.24, .45),
            (.09, .72),
            (.16, .72),
          ])
            (x + dx * tall, y * tall),
        ],
        LandmarkPaint.leaf,
      ),
    ],
  ],
);
