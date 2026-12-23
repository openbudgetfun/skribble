import 'dart:math' as math;

/// A point on the meadow's sheet.
typedef MeadowPoint = ({double x, double y});

/// A flower standing on a hill: where its root is, how much its drawing is
/// scaled, which of [MeadowScene.plants] it is, and which of the five petal
/// colours it wears.
typedef MeadowFlower = ({
  double x,
  double y,
  double scale,
  int plant,
  int petal,
});

/// A flower 100 units tall, from its root at the origin to the middle of its
/// head. A tulip has no heart.
typedef MeadowPlant = ({
  String stem,
  String leaf,
  String petals,
  String? heart,
});

/// A blossom tree, from its root at the origin.
typedef MeadowTree = ({
  double x,
  double y,
  String trunk,
  String crown,
  String blossoms,
});

/// The rainbow's bands, from the outside in, and the pen lines round them.
typedef MeadowRainbow = ({
  double x,
  double y,
  double band,
  List<String> bands,
  String lines,
});

/// The parts of the rabbit, from its feet at the origin.
typedef MeadowRabbit = ({
  double x,
  double y,
  double scale,
  String tail,
  String ears,
  String insides,
  String body,
  String head,
  String nose,
  String mouth,
});

/// One meadow's geometry on a sheet [width] units wide and [height] tall, as
/// SVG path data without any colour.
///
/// The same seed always grows the same meadow. Every random step is taken in
/// one fixed order. The rabbit, the trees, and the rainbow draw from a hand of
/// their own, so all they move is the flowers that would stand in their way.
class MeadowScene {
  /// Grows the meadow of [seed].
  MeadowScene(
    int seed, {
    this.sun = false,
    this.rabbit = false,
    this.rainbow = false,
    this.trees = 0,
    this.clearing,
  }) : _hand = MeadowHand(seed),
       _extras = MeadowHand(seed + 7919) {
    _grow();
  }

  /// The width of the sheet.
  static const double width = 1600;

  /// The height of the sheet, from the foot of the hills to the top of the
  /// sun.
  static const double height = 210;

  /// How tall the hills are.
  static const double ground = 128;

  /// The middle of the sun, and of the moon.
  static const MeadowPoint light = (x: 930, y: height - ground * .98);

  /// The radius of the sun.
  static const double _sunRadius = 46;

  /// Where the rabbit sits.
  static const double _rabbitX = 700;

  /// The middle of the rainbow.
  static const double _rainbowX = 520;

  /// Where the trees grow, the first ones first.
  static const _treePlaces = [1095.0, 300.0, 1420.0];

  /// How many petal colours the flowers take turns to wear.
  static const petalCount = 5;

  /// Whether the sun comes up behind the hills, or the moon at night.
  final bool sun;

  /// Whether a rabbit sits among the flowers.
  final bool rabbit;

  /// Whether a rainbow stands behind the hills by day.
  final bool rainbow;

  /// How many blossom trees grow on the middle hill, up to three.
  final int trees;

  /// Where no flowers grow, from and to as fractions of the width.
  final (double, double)? clearing;

  final MeadowHand _hand;
  final MeadowHand _extras;

  /// The sun's glow, from the outside in, about [light].
  late final List<String> sunGlow;

  /// The sun's rays, about [light].
  late final String sunRays;

  /// The sun, about [light].
  late final String sunDisc;

  /// The moon's glow, from the outside in, 30 units above [light].
  late final List<String> moonGlow;

  /// The crescent moon, 30 units above [light].
  late final String moonDisc;

  /// Six flowers, planted over and over.
  late final List<MeadowPlant> plants;

  /// The crests of the far, middle, and near hill.
  late final List<String> ridges;

  /// The small flowers on the middle hill.
  late final List<MeadowFlower> middleFlowers;

  /// The flowers on the near hill.
  late final List<MeadowFlower> nearFlowers;

  /// Tufts of grass on the near hill.
  late final String grass;

  /// Tiny lawn daisies, too small for the pen to outline.
  final List<MeadowPoint> daisies = [];

  /// Where the fireflies hover by night.
  final List<MeadowPoint> fireflies = [];

  /// Where the butterfly is by day.
  late final MeadowPoint butterfly;

  /// The trees on the middle hill.
  late final List<MeadowTree> blossomTrees;

  /// The rainbow, when there is one.
  late final MeadowRainbow? bow;

  /// The rabbit, when there is one.
  late final MeadowRabbit? guest;

  void _grow() {
    if (sun) _rise();

    plants = [for (var i = 0; i < 6; i++) _plant(i)];

    final (farRidge, far) = _hill(crest: .96, sway: .13, span: 4.6);
    final (middleRidge, middle) = _hill(crest: .7, sway: .12, span: 5.8);
    final clumps = _clumps();
    // Small flowers on the middle hill show in the gaps between the clumps.
    middleFlowers = _flowers(
      middle,
      height: (.24, .36),
      [
        for (final (i, clump) in clumps.indexed)
          if (i > 0)
            for (final step in i.isEven ? const [.5] : const [.36, .66])
              if (clumps[i - 1].last.x * (1 - step) + clump.first.x * step
                  case final x when _open(x) && !_shaded(x))
                (x: x, tall: _hand.between(0, 1)),
      ],
    );
    final (nearRidge, near) = _hill(crest: .4, sway: .1, span: 7.4);
    ridges = [farRidge, middleRidge, nearRidge];
    grass = _tufts(near);
    _sowDaisies(near);
    nearFlowers = _flowers(
      near,
      height: (.4, .74),
      [
        for (final clump in clumps) ...clump,
      ],
    );
    _visit(far);

    bow = rainbow ? _bow() : null;
    blossomTrees = [
      for (final x in _treePlaces.take(trees)) _tree(x, middle(x)),
    ];
    guest = rabbit ? _sit(near(_rabbitX)) : null;
  }

  void _rise() {
    const radius = _sunRadius;
    sunGlow = _glow(0, radius * 1.56);
    sunRays = [
      for (var i = 0; i < 14; i++)
        // A petal of light: round where it leaves the sun, fine at its tip.
        _hand.smooth(
          [
            meadowPolar(i * math.pi / 7, radius * 1.26),
            meadowPolar(i * math.pi / 7 - .055, radius * 1.4),
            meadowPolar(i * math.pi / 7, radius * (i.isEven ? 1.76 : 1.56)),
            meadowPolar(i * math.pi / 7 + .055, radius * 1.4),
          ],
          closed: true,
          wobble: .4,
        ),
    ].join();
    sunDisc = _hand.circle((x: 0, y: 0), radius);
    moonGlow = _glow(-radius * .3, radius * 1.24);
    // A crescent: a round outer edge and a shallower inner one.
    moonDisc = _hand.smooth(
      [
        for (var i = 0; i <= 8; i++)
          meadowPolar(math.pi * (.28 + i * 1.24 / 8), radius * .86),
        for (var i = 1; i < 6; i++)
          meadowPolar(
            math.pi * (1.42 - i * .86 / 6),
            radius * .74,
            (x: radius * .36, y: -radius * .14),
          ),
      ],
      closed: true,
      wobble: .5,
    );
  }

  /// Two soft rings of light, the outer one [reach] and a half across.
  List<String> _glow(double x, double reach) => [
    _hand.circle((x: x, y: 0), reach * 1.5),
    _hand.circle((x: x, y: 0), reach),
  ];

  /// Draws a hill's crest, and returns it with the height of the hill at any
  /// point.
  (String, double Function(double x)) _hill({
    required double crest,
    required double sway,
    required double span,
  }) {
    final phase = _hand.between(0, math.pi * 2);
    double at(double x) {
      final u = x / (ground * span) * math.pi * 2 + phase;
      return height -
          ground *
              (crest +
                  math.sin(u) * sway +
                  math.sin(u * 2.3 + phase) * sway * .3);
    }

    return (
      _hand.smooth([
        for (var x = -40.0; x <= width + 80; x += 72) (x: x, y: at(x)),
      ]),
      at,
    );
  }

  String _tufts(double Function(double x) crest) {
    final blades = StringBuffer();
    for (
      var x = _hand.between(20, 60);
      x < width;
      x += _hand.between(64, 140)
    ) {
      final blade = _hand.between(9, 14);
      final y = crest(x) + _hand.between(14, 36);
      for (final lean in const [-.7, 0.0, .7]) {
        blades.write(
          _hand.smooth([
            (x: x + lean * blade * .4, y: y),
            (x: x + lean * blade * .6, y: y - blade * .6),
            (
              x: x + lean * blade * 1.3,
              y: y - blade * (1.2 - lean.abs() * .3),
            ),
          ], wobble: .3),
        );
      }
    }
    return blades.toString();
  }

  MeadowPlant _plant(int kind) {
    final bend = _hand.between(-9, 9);
    final head = (x: bend, y: -100.0);
    final radius = _hand.between(29, 35);
    final side = kind.isEven ? 1.0 : -1.0;
    final leaf = (x: bend * .3, y: -32.0);
    final stem = _hand.smooth([
      (x: 0, y: 0),
      (x: bend * .3, y: -50),
      head,
    ]);
    final blade = _hand.smooth([
      leaf,
      (x: leaf.x + side * 15, y: leaf.y - 17),
      (x: leaf.x + side * 34, y: leaf.y - 21),
      (x: leaf.x + side * 20, y: leaf.y - 3),
    ], closed: true);
    if (kind == 1 || kind == 4) {
      return (
        stem: stem,
        leaf: blade,
        petals: _tulip(head, radius),
        heart: null,
      );
    }
    return (
      stem: stem,
      leaf: blade,
      petals: _petals(kind == 2 ? 5 : 6, radius, head),
      heart: _hand.circle(head, radius * .34),
    );
  }

  static String _tulip(MeadowPoint head, double radius) {
    String p(double x, double y) =>
        meadowPair((x: head.x + x * radius, y: head.y + y * radius));
    return 'M${p(-.78, -.8)}'
        'C${p(-1.02, .1)} ${p(-.7, .86)} ${p(0, .9)}'
        'C${p(.7, .86)} ${p(1.02, .1)} ${p(.78, -.8)}'
        'C${p(.62, -.62)} ${p(.5, -.4)} ${p(.4, -.24)}'
        'C${p(.28, -.6)} ${p(.12, -.86)} ${p(0, -1.08)}'
        'C${p(-.12, -.86)} ${p(-.28, -.6)} ${p(-.4, -.24)}'
        'C${p(-.5, -.4)} ${p(-.62, -.62)} ${p(-.78, -.8)}Z';
  }

  /// [count] round petals about [head], plump at the tip and pinched where
  /// they meet, no two quite the same size.
  String _petals(int count, double radius, MeadowPoint head) {
    final turn = _hand.between(0, math.pi);
    final half = math.pi / count;
    String at(double angle, double reach) =>
        meadowPair(meadowPolar(angle, radius * reach, head));
    final pinches = [
      for (var i = 0; i < count; i++)
        at(
          turn + (i * 2 - 1) * half + _hand.between(-.05, .05),
          _hand.between(.44, .5),
        ),
    ];
    final path = StringBuffer('M${pinches.first}');
    for (var i = 0; i < count; i++) {
      final angle = turn + i * 2 * half + _hand.between(-.04, .04);
      final reach = _hand.between(1.38, 1.54);
      path.write(
        'C${at(angle - half * .96, reach)} ${at(angle + half * .96, reach)} '
        '${pinches[(i + 1) % count]}',
      );
    }
    path.write('Z');
    return path.toString();
  }

  /// Where the near flowers grow: in clumps with open grass between them, the
  /// way seeds fall. Each has a height from 0, low, to 1, tall, and the
  /// flowers of a clump take turns to stand up.
  List<List<({double x, double tall})>> _clumps() {
    const gap = ground * .84;
    final clumps = <List<({double x, double tall})>>[];
    var x = ground * _hand.between(.3, .5);
    while (x < width - ground * .3) {
      final count = 2 + _hand.pick(3);
      final first = _hand.pick(2);
      final clump = <({double x, double tall})>[];
      // A flower at the very end would be cut in half by the frame.
      for (var i = 0; i < count && x < width - ground * .3; i++) {
        final tall = (i + first).isOdd
            ? _hand.between(.6, 1)
            : _hand.between(0, .4);
        if (_open(x)) clump.add((x: x, tall: tall));
        x += gap * _hand.between(.6, .78);
      }
      if (clump.isNotEmpty) clumps.add(clump);
      x += gap * _hand.between(.8, 1.8);
    }
    return clumps;
  }

  /// Whether a flower at [x] stands outside the clearing, and leaves the sun
  /// its face and the rabbit its seat.
  bool _open(double x) {
    if (sun && (x - light.x).abs() < ground * .56) return false;
    if (rabbit && (x - _rabbitX).abs() < ground * .62) return false;
    return switch (clearing) {
      (final from, final to) => x < from * width || x > to * width,
      null => true,
    };
  }

  /// Whether a tree on the middle hill stands over [x].
  bool _shaded(double x) =>
      _treePlaces.take(trees).any((tree) => (x - tree).abs() < ground * .5);

  void _sowDaisies(double Function(double x) crest) {
    for (
      var x = _hand.between(12, 60);
      x < width;
      x += ground * _hand.between(.34, .95)
    ) {
      daisies.add((
        x: x,
        // Clear of the foot of the sheet, which would slice one in half.
        y: math.min(
          crest(x) + ground * _hand.between(.14, .34),
          height - 10,
        ),
      ));
    }
  }

  List<MeadowFlower> _flowers(
    double Function(double x) crest,
    List<({double x, double tall})> places, {
    required (double, double) height,
  }) {
    var petal = _hand.pick(petalCount);
    var plant = _hand.pick(plants.length);
    return [
      for (final (:x, :tall) in places)
        (
          x: x,
          y: crest(x) + ground * _hand.between(.05, .16),
          scale: ground * (height.$1 + (height.$2 - height.$1) * tall) / 100,
          plant: plant++ % plants.length,
          petal: petal++ % petalCount,
        ),
    ];
  }

  /// Fireflies by night, and a butterfly by day.
  void _visit(double Function(double x) crest) {
    for (var i = 0; i < 14; i++) {
      fireflies.add((
        x: width * (i + _hand.between(.1, .9)) / 14,
        y: height - ground * _hand.between(.45, 1),
      ));
    }
    // In the clearest air near the middle, well over any flower and short of
    // the sun's rays.
    final blooms = [
      if (rabbit) (x: _rabbitX, y: height - ground * 1.36),
      for (final flower in middleFlowers.followedBy(nearFlowers))
        (x: flower.x, y: flower.y - 100 * flower.scale),
    ];
    double room(double x) => blooms
        .map((bloom) => (bloom.x - x).abs())
        .fold(double.infinity, math.min);
    final last = sun ? light.x - ground * 1.2 : 860.0;
    // Not in front of the rainbow, which would hide it.
    final first = rainbow ? _rainbowX + ground * 1.2 : 560.0;
    var x = rainbow ? last : 700.0;
    for (var place = first; place <= last; place += 10) {
      if (room(place) > room(x)) x = place;
    }
    butterfly = (
      x: x,
      y: blooms
          .where((bloom) => (bloom.x - x).abs() < 72)
          .map((bloom) => bloom.y - 56)
          .fold(crest(x) - 30, math.min),
    );
  }

  MeadowRainbow _bow() {
    const band = ground * .16;
    const outer = ground * 1.04;
    String arc(double radius) => _extras.smooth([
      for (var step = 0; step <= 12; step++)
        meadowPolar(math.pi + math.pi * step / 12, radius),
    ], wobble: .5);
    return (
      x: _rainbowX,
      y: height - ground * .74,
      band: band,
      bands: [for (var i = 0; i < 3; i++) arc(outer - band * (i + .5))],
      lines: [for (var i = 0; i <= 3; i++) arc(outer - band * i)].join(),
    );
  }

  MeadowTree _tree(double x, double crest) {
    final tall = ground * _extras.between(.98, 1.12);
    MeadowPoint p((double, double) at) => (x: at.$1 * tall, y: -at.$2 * tall);
    return (
      x: x,
      y: crest + ground * .06,
      trunk: _extras.smooth(
        _trunk.map(p).toList(),
        closed: true,
        wobble: .3,
      ),
      crown: _extras.smooth(_crown.map(p).toList(), closed: true),
      blossoms: [
        for (final at in _blossoms)
          _extras.circle(p(at), tall * (at.$2 > .2 ? .05 : .03)),
      ].join(),
    );
  }

  static const _trunk = [
    (-.09, 0.0),
    (-.045, .2),
    (-.05, .5),
    (.05, .5),
    (.04, .2),
    (.09, 0.0),
  ];

  static const _crown = [
    (-.36, .42),
    (-.45, .56),
    (-.38, .7),
    (-.28, .74),
    (-.24, .9),
    (-.06, 1.0),
    (.1, .93),
    (.27, .92),
    (.36, .77),
    (.46, .68),
    (.43, .5),
    (.28, .42),
    (.1, .4),
    (-.1, .36),
  ];

  /// Loose blossoms on a tree's crown, and a few on the grass.
  static const _blossoms = [
    (-.24, .58),
    (-.1, .82),
    (.06, .62),
    (.24, .76),
    (.28, .54),
    (-.2, .06),
    (.2, -.02),
    (.3, .1),
  ];

  MeadowRabbit _sit(double crest) {
    String loop(List<(double, double)> points, {bool closed = true}) =>
        _extras.smooth(
          [for (final (x, y) in points) (x: x, y: y)],
          closed: closed,
          wobble: .4,
        );
    return (
      x: _rabbitX,
      y: crest + ground * .2,
      scale: ground * .86 / 100,
      tail: _extras.circle((x: 27, y: -12), 8),
      ears: _ears.map(loop).join(),
      insides: _insides.map(loop).join(),
      body: loop(_body),
      head: loop(_head),
      nose: loop(_nose),
      mouth: _mouth.map((line) => loop(line, closed: false)).join(),
    );
  }

  static const _ears = [
    [
      (-13.0, -72.0),
      (-21.0, -91.0),
      (-22.0, -109.0),
      (-14.0, -117.0),
      (-6.0, -108.0),
      (-3.0, -90.0),
      (-3.0, -73.0),
    ],
    [
      (3.0, -73.0),
      (5.0, -91.0),
      (11.0, -107.0),
      (20.0, -113.0),
      (25.0, -104.0),
      (22.0, -88.0),
      (13.0, -72.0),
    ],
  ];

  static const _insides = [
    [
      (-11.0, -78.0),
      (-16.0, -92.0),
      (-16.0, -106.0),
      (-12.0, -108.0),
      (-8.0, -94.0),
      (-7.0, -79.0),
    ],
    [
      (8.0, -79.0),
      (11.0, -93.0),
      (16.0, -104.0),
      (20.0, -103.0),
      (18.0, -91.0),
      (12.0, -78.0),
    ],
  ];

  static const _body = [
    (-19.0, -1.0),
    (-27.0, -14.0),
    (-24.0, -31.0),
    (-13.0, -44.0),
    (0.0, -48.0),
    (13.0, -44.0),
    (24.0, -31.0),
    (27.0, -14.0),
    (19.0, -1.0),
    (0.0, 1.0),
  ];

  static const _head = [
    (-24.0, -59.0),
    (-19.0, -73.0),
    (0.0, -80.0),
    (19.0, -73.0),
    (24.0, -59.0),
    (16.0, -45.0),
    (0.0, -41.0),
    (-16.0, -45.0),
  ];

  static const _nose = [
    (-3.2, -57.0),
    (3.2, -57.0),
    (0.0, -53.0),
  ];

  /// The mouth, then the line down each front paw.
  static const _mouth = [
    [(-5.0, -51.0), (-2.4, -49.0), (0.0, -52.5)],
    [(0.0, -52.5), (2.4, -49.0), (5.0, -51.0)],
    [(-8.0, -20.0), (-9.5, -10.0), (-7.0, -1.0)],
    [(8.0, -20.0), (9.5, -10.0), (7.0, -1.0)],
  ];

  /// The middle of each of the rabbit's eyes.
  static const List<MeadowPoint> rabbitEyes = [
    (x: -9, y: -62),
    (x: 9, y: -62),
  ];

  /// The middle of each of the rabbit's cheeks.
  static const List<MeadowPoint> rabbitCheeks = [
    (x: -15.5, y: -54),
    (x: 15.5, y: -54),
  ];

  /// A butterfly's wings, about its body.
  static const butterflyWings =
      'M0-1C-7-15-25-17-24-6C-23 2-10 4 0 1C-9 4-17 9-12 15 '
      'C-7 20-1 10 0 3C1 10 7 20 12 15 '
      'C17 9 9 4 0 1C10 4 23 2 24-6C25-17 7-15 0-1Z';

  /// A butterfly's body and feelers.
  static const butterflyFeelers = 'M0 5V-6M0-6Q-2-13-7-15M0-6Q2-13 7-15';
}

/// The point [radius] from [at] in the direction of [angle].
MeadowPoint meadowPolar(
  double angle,
  double radius, [
  MeadowPoint at = (x: 0, y: 0),
]) => (
  x: at.x + math.cos(angle) * radius,
  y: at.y + math.sin(angle) * radius,
);

/// [point] as SVG path data.
String meadowPair(MeadowPoint point) =>
    '${meadowNumber(point.x)} ${meadowNumber(point.y)}';

/// [value] with at most one decimal.
String meadowNumber(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// An unsteady hand that draws the same way every time from one seed.
class MeadowHand {
  /// Creates the hand of [seed].
  MeadowHand(int seed) : _random = math.Random(seed);

  final math.Random _random;

  /// A number from [low] up to [high].
  double between(double low, double high) =>
      low + _random.nextDouble() * (high - low);

  /// A whole number from zero up to [count].
  int pick(int count) => _random.nextInt(count);

  /// A round loop of [radius] about [at].
  String circle(MeadowPoint at, double radius) => smooth(
    [for (var i = 0; i < 8; i++) meadowPolar(i * math.pi / 4, radius, at)],
    closed: true,
    wobble: radius * .02,
  );

  /// SVG path data for a smooth line through [points], each nudged by up to
  /// [wobble].
  String smooth(
    List<MeadowPoint> points, {
    bool closed = false,
    double wobble = 1,
  }) {
    final hand = [
      for (final (:x, :y) in points)
        (x: x + between(-wobble, wobble), y: y + between(-wobble, wobble)),
    ];
    final count = hand.length;
    MeadowPoint at(int i) =>
        closed ? hand[(i + count) % count] : hand[i.clamp(0, count - 1)];
    final path = StringBuffer('M${meadowPair(hand.first)}');
    for (var i = 0; i < count - (closed ? 0 : 1); i++) {
      final (from, to) = (at(i), at(i + 1));
      final (before, after) = (at(i - 1), at(i + 2));
      path
        ..write('C')
        ..write(
          meadowPair((
            x: from.x + (to.x - before.x) / 6,
            y: from.y + (to.y - before.y) / 6,
          )),
        )
        ..write(' ')
        ..write(
          meadowPair((
            x: to.x - (after.x - from.x) / 6,
            y: to.y - (after.y - from.y) / 6,
          )),
        )
        ..write(' ')
        ..write(meadowPair(to));
    }
    if (closed) path.write('Z');
    return path.toString();
  }
}
