import 'dart:math' as math;

import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';
import 'package:skribble_site/src/html.dart';

/// A hand-drawn spring meadow across the whole window, as skribble's Flutter
/// `WiredMeadow` draws it: three hills, flowers, and grass, with fireflies
/// once it is night.
///
/// Every colour is a custom property from `site.css`, so the same drawing
/// serves day and night. A few flowers are drawn once and planted many
/// times, which keeps the markup small once it is compressed.
class Meadow extends StatelessComponent {
  /// Creates a meadow grown from [seed].
  const Meadow({
    required this.seed,
    this.sun = false,
    this.clearing,
    super.key,
  });

  /// Which meadow grows here.
  final int seed;

  /// Whether the sun comes up behind the hills, or the moon at night.
  final bool sun;

  /// Where no flowers grow, from and to as fractions of the width, so an
  /// animal can stand there.
  final (double, double)? clearing;

  @override
  Component build(BuildContext context) =>
      RawText(_Scene(seed, clearing, sun: sun).render());
}

/// Clouds drifting over a meadow by day, and stars by night.
class SkyScenery extends StatelessComponent {
  /// Creates the clouds and stars, placed by [classes] in `site.css`.
  const SkyScenery({required this.classes, super.key});

  /// Classes on the box that holds them.
  final String classes;

  @override
  Component build(BuildContext context) {
    final hand = _Hand(11);
    return el(
      'div',
      [
        for (var i = 0; i < 3; i++)
          RawText(
            _shape(
              'cloud cloud--${i + 1}',
              '-54 -34 108 60',
              hand.smooth(_cloud, closed: true, wobble: .6),
            ),
          ),
        for (var i = 0; i < 7; i++)
          RawText(
            _shape(
              'star star--${i + 1}',
              '-12 -12 24 24',
              hand.smooth(_star, closed: true, wobble: .5),
            ),
          ),
      ],
      classes,
      {'aria-hidden': 'true'},
    );
  }

  static String _shape(String classes, String viewBox, String path) =>
      '<svg class="$classes" viewBox="$viewBox"><path d="$path"/></svg>';

  static final _cloud = <_Point>[
    for (final (x, y) in const [
      (-33, 22),
      (-43, 19),
      (-50, 11),
      (-50, 0),
      (-43, -10),
      (-34, -13),
      (-28, -24),
      (-17, -31),
      (-4, -30),
      (5, -21),
      (15, -23),
      (24, -21),
      (31, -15),
      (34, -6),
      (42, -4),
      (49, 2),
      (50, 12),
      (45, 19),
      (36, 22),
      (0, 21),
    ])
      (x.toDouble(), y.toDouble()),
  ];

  static final _star = <_Point>[
    for (var i = 0; i < 8; i++)
      _polar(i * math.pi / 4 - math.pi / 2, i.isEven ? 10 : 2.6),
  ];
}

/// How many flowers [MeadowBlooms] draws.
const int bloomKinds = 6;

/// The id of the flower at [kind], for a `use` element to plant.
String bloomId(int kind) => 'bloom-$kind';

/// The meadow's flowers, drawn once and out of sight, for the edges of the
/// page's bands to plant with `use`. Each is 100 units tall with its foot at
/// the origin, its petals filled with `--p` and its heart with `--heart`.
class MeadowBlooms extends StatelessComponent {
  /// Creates the drawings.
  const MeadowBlooms({super.key});

  @override
  Component build(BuildContext context) {
    final scene = _Scene(19, null, sun: false);
    return RawText(
      [
        '<svg class="blooms" width="0" height="0" aria-hidden="true" ',
        'focusable="false"><defs>',
        for (var i = 0; i < bloomKinds; i++)
          '<g class="bloom" id="${bloomId(i)}">${scene._flower(i)}</g>',
        '</defs></svg>',
      ].join(),
    );
  }
}

typedef _Point = (double, double);

/// Where a flower stands along the hills, and how tall from 0 to 1.
typedef _Place = ({double x, double tall});

_Point _polar(double angle, double radius, [_Point at = (0, 0)]) =>
    (at.$1 + math.cos(angle) * radius, at.$2 + math.sin(angle) * radius);

/// An unsteady hand that draws the same way every time from one seed.
class _Hand {
  _Hand(int seed) : _random = math.Random(seed);

  final math.Random _random;

  double between(double low, double high) =>
      low + _random.nextDouble() * (high - low);

  int pick(int count) => _random.nextInt(count);

  /// SVG path data for a smooth line through [points], each nudged by up to
  /// [wobble].
  String smooth(List<_Point> points, {bool closed = false, double wobble = 1}) {
    final hand = [
      for (final (x, y) in points)
        (x + between(-wobble, wobble), y + between(-wobble, wobble)),
    ];
    final count = hand.length;
    _Point at(int i) =>
        closed ? hand[(i + count) % count] : hand[i.clamp(0, count - 1)];
    final path = StringBuffer('M${_pair(hand.first)}');
    for (var i = 0; i < count - (closed ? 0 : 1); i++) {
      final (from, to) = (at(i), at(i + 1));
      final (before, after) = (at(i - 1), at(i + 2));
      path
        ..write('C')
        ..write(
          _pair((
            from.$1 + (to.$1 - before.$1) / 6,
            from.$2 + (to.$2 - before.$2) / 6,
          )),
        )
        ..write(' ')
        ..write(
          _pair((
            to.$1 - (after.$1 - from.$1) / 6,
            to.$2 - (after.$2 - from.$2) / 6,
          )),
        )
        ..write(' ')
        ..write(_pair(to));
    }
    if (closed) path.write('Z');
    return path.toString();
  }
}

String _pair(_Point point) => '${_n(point.$1)} ${_n(point.$2)}';

String _n(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// One meadow's ink, on a sheet [_width] units wide and [_height] tall.
class _Scene {
  _Scene(int seed, this._clearing, {required this.sun}) : _hand = _Hand(seed);

  /// Whether the sun or the moon stands behind the hills.
  final bool sun;

  /// The middle of the sun.
  static const _sunX = 930.0;

  /// Where no flowers grow, as fractions of the width.
  final (double, double)? _clearing;

  static const _width = 1600.0;
  static const _height = 210.0;
  static const _ground = 128.0;

  /// The petals, as custom properties. The white daisy turns blue at night.
  static const _petals = [
    '--pink',
    '--petal',
    '--sun',
    '--lilac',
    '--tangerine',
  ];

  final _Hand _hand;
  final _svg = StringBuffer();

  /// Where every flower's head is, for the butterfly to keep clear of.
  final _blooms = <({double x, double top})>[];
  var _index = 0;

  String render() {
    _svg.write(
      '<svg class="meadow" viewBox="0 0 ${_n(_width)} ${_n(_height)}" '
      'preserveAspectRatio="xMidYMax slice" aria-hidden="true" '
      'focusable="false">',
    );
    if (sun) _sunAndMoon(_sunX, _height - _ground * .98);

    // A few flowers, planted over and over.
    final plants = [for (var i = 0; i < bloomKinds; i++) _flower(i)];

    final far = _hill('far', crest: .96, sway: .13, span: 4.6);
    final middle = _hill('mid', crest: .7, sway: .12, span: 5.8);
    final clumps = _clumps();
    // Small flowers on the middle hill show in the gaps between the clumps.
    _plant(
      plants,
      middle,
      height: (.24, .36),
      [
        for (final (i, clump) in clumps.indexed)
          if (i > 0)
            for (final step in i.isEven ? const [.5] : const [.36, .66])
              if (clumps[i - 1].last.x * (1 - step) + clump.first.x * step
                  case final x when _open(x))
                (x: x, tall: _hand.between(0, 1)),
      ],
    );
    final near = _hill('near', crest: .4, sway: .1, span: 7.4);
    _grass(near);
    _daisies(near);
    _plant(
      plants,
      near,
      height: (.4, .74),
      [
        for (final clump in clumps) ...clump,
      ],
    );
    _visitors(far);
    _svg.write('</svg>');
    return _svg.toString();
  }

  void _sunAndMoon(double x, double y) {
    const radius = 46.0;
    _svg
      ..write('<g transform="translate(${_n(x)} ${_n(y)})">')
      ..write('<g class="by-day">')
      ..write(_glow((0, 0), radius * 1.56))
      ..write('<path class="rays" d="');
    for (var i = 0; i < 14; i++) {
      final angle = i * math.pi / 7;
      _svg.write(
        // A petal of light: round where it leaves the sun, fine at its tip.
        _hand.smooth(
          [
            _polar(angle, radius * 1.26),
            _polar(angle - .055, radius * 1.4),
            _polar(angle, radius * (i.isEven ? 1.76 : 1.56)),
            _polar(angle + .055, radius * 1.4),
          ],
          closed: true,
          wobble: .4,
        ),
      );
    }
    _svg.write('"/><path class="sun" d="${_circle((0, 0), radius)}"/></g>');
    // A crescent: a round outer edge and a shallower inner one.
    final moon = [
      for (var i = 0; i <= 8; i++)
        _polar(math.pi * (.28 + i * 1.24 / 8), radius * .86),
      for (var i = 1; i < 6; i++)
        _polar(
          math.pi * (1.42 - i * .86 / 6),
          radius * .74,
          (radius * .36, -radius * .14),
        ),
    ];
    _svg
      ..write('<g class="by-night" transform="translate(0 -30)">')
      ..write(_glow((-radius * .3, 0), radius * 1.24))
      ..write('<path class="sun" d="')
      ..write(_hand.smooth(moon, closed: true, wobble: .5))
      ..write('"/></g></g>');
  }

  /// Two soft rings of light, the outer one [reach] and a half across.
  String _glow(_Point at, double reach) =>
      '<path class="glow" d="${_circle(at, reach * 1.5)}"/> '
      '<path class="glow glow--near" d="${_circle(at, reach)}"/>';

  String _circle(_Point at, double radius) => _hand.smooth(
    [
      for (var i = 0; i < 8; i++) _polar(i * math.pi / 4, radius, at),
    ],
    closed: true,
    wobble: radius * .02,
  );

  /// Draws a hill and returns the height of its crest.
  double Function(double x) _hill(
    String name, {
    required double crest,
    required double sway,
    required double span,
  }) {
    final phase = _hand.between(0, math.pi * 2);
    double height(double x) {
      final u = x / (_ground * span) * math.pi * 2 + phase;
      return _height -
          _ground *
              (crest +
                  math.sin(u) * sway +
                  math.sin(u * 2.3 + phase) * sway * .3);
    }

    final ridge = _hand.smooth([
      for (var x = -40.0; x <= _width + 80; x += 72) (x, height(x)),
    ]);
    _svg
      ..write('<path class="hill hill--$name" ')
      ..write('d="${ridge}V${_n(_height + 4)}H-40Z"/>')
      ..write('<path class="ridge" d="$ridge"/>');
    return height;
  }

  void _grass(double Function(double x) crest) {
    _svg.write('<path class="grass" d="');
    for (
      var x = _hand.between(20, 60);
      x < _width;
      x += _hand.between(64, 140)
    ) {
      final blade = _hand.between(9, 14);
      final y = crest(x) + _hand.between(14, 36);
      for (final lean in const [-.7, 0.0, .7]) {
        _svg.write(
          _hand.smooth([
            (x + lean * blade * .4, y),
            (x + lean * blade * .6, y - blade * .6),
            (x + lean * blade * 1.3, y - blade * (1.2 - lean.abs() * .3)),
          ], wobble: .3),
        );
      }
    }
    _svg.write('"/>');
  }

  /// A flower 100 units tall, from its root at the origin to the middle of
  /// its head.
  String _flower(int kind) {
    final bend = _hand.between(-9, 9);
    final head = (bend, -100.0);
    final radius = _hand.between(29, 35);
    final side = kind.isEven ? 1.0 : -1.0;
    final leaf = (bend * .3, -32.0);
    final parts = StringBuffer()
      ..write('<path class="stem" d="')
      ..write(_hand.smooth([(0, 0), (bend * .3, -50), head]))
      ..write('"/><path class="leaf" d="')
      ..write(
        _hand.smooth([
          leaf,
          (leaf.$1 + side * 15, leaf.$2 - 17),
          (leaf.$1 + side * 34, leaf.$2 - 21),
          (leaf.$1 + side * 20, leaf.$2 - 3),
        ], closed: true),
      )
      ..write('"/><path class="petals" d="');
    if (kind == 1 || kind == 4) {
      String p(double x, double y) =>
          _pair((head.$1 + x * radius, head.$2 + y * radius));
      parts
        ..write('M${p(-.78, -.8)}')
        ..write('C${p(-1.02, .1)} ${p(-.7, .86)} ${p(0, .9)}')
        ..write('C${p(.7, .86)} ${p(1.02, .1)} ${p(.78, -.8)}')
        ..write('C${p(.62, -.62)} ${p(.5, -.4)} ${p(.4, -.24)}')
        ..write('C${p(.28, -.6)} ${p(.12, -.86)} ${p(0, -1.08)}')
        ..write('C${p(-.12, -.86)} ${p(-.28, -.6)} ${p(-.4, -.24)}')
        ..write('C${p(-.5, -.4)} ${p(-.62, -.62)} ${p(-.78, -.8)}Z"/>');
    } else {
      parts
        ..write(_petalsOf(kind == 2 ? 5 : 6, radius, head))
        ..write('"/><path class="heart" d="${_circle(head, radius * .34)}"/>');
    }
    return parts.toString();
  }

  /// [count] round petals about [head], plump at the tip and pinched where
  /// they meet, no two quite the same size.
  String _petalsOf(int count, double radius, _Point head) {
    final turn = _hand.between(0, math.pi);
    final half = math.pi / count;
    String at(double angle, double reach) =>
        _pair(_polar(angle, radius * reach, head));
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
  List<List<_Place>> _clumps() {
    const gap = _ground * .84;
    final clumps = <List<_Place>>[];
    var x = _ground * _hand.between(.3, .5);
    while (x < _width - _ground * .3) {
      final count = 2 + _hand.pick(3);
      final first = _hand.pick(2);
      final clump = <_Place>[];
      // A flower at the very end would be cut in half by the frame.
      for (var i = 0; i < count && x < _width - _ground * .3; i++) {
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

  /// Whether a flower at [x] stands outside the clearing and leaves the sun
  /// its face.
  bool _open(double x) {
    if (sun && (x - _sunX).abs() < _ground * .56) return false;
    return switch (_clearing) {
      (final from, final to) => x < from * _width || x > to * _width,
      null => true,
    };
  }

  /// Tiny lawn daisies, too small for the pen to outline.
  void _daisies(double Function(double x) crest) {
    for (
      var x = _hand.between(12, 60);
      x < _width;
      x += _ground * _hand.between(.34, .95)
    ) {
      // Clear of the foot of the sheet, which would slice one in half.
      final y = math.min(
        crest(x) + _ground * _hand.between(.14, .34),
        _height - 10,
      );
      final at = '${_n(x)} ${_n(y)}';
      // A round cap on a dot of a line, which is the shortest circle.
      _svg
        ..write('<path class="daisy" d="M${at}h0"/>')
        ..write('<path class="daisy daisy-heart" d="M${at}h0"/>');
    }
  }

  void _plant(
    List<String> plants,
    double Function(double x) crest,
    List<_Place> places, {
    required (double, double) height,
  }) {
    var turn = _hand.pick(_petals.length);
    var kind = _hand.pick(plants.length);
    for (final (x: at, :tall) in places) {
      final petal = _petals[turn++ % _petals.length];
      final scale =
          _ground * (height.$1 + (height.$2 - height.$1) * tall) / 100;
      final y = crest(at) + _ground * _hand.between(.05, .16);
      _blooms.add((x: at, top: y - 100 * scale));
      // Sunny flowers get a pink heart, so it shows.
      final heart = petal == '--sun' ? ';--heart:var(--pink)' : '';
      _svg.write(
        '<g transform="translate(${_n(at)} ${_n(y)}) '
        'scale(${scale.toStringAsFixed(2)})">'
        '<g class="flower" style="--i:${_index++};--p:var($petal)$heart">'
        '${plants[kind++ % plants.length]}</g></g>',
      );
    }
  }

  /// A butterfly by day, fireflies by night.
  void _visitors(double Function(double x) crest) {
    _svg.write('<g class="by-night">');
    for (var i = 0; i < 14; i++) {
      final x = _width * (i + _hand.between(.1, .9)) / 14;
      final y = _height - _ground * _hand.between(.45, 1);
      _svg.write(
        '<circle class="firefly" style="--i:$i" cx="${_n(x)}" '
        'cy="${_n(y)}" r="4"/>',
      );
    }
    _svg.write('</g>');
    // In the clearest air near the middle, well over any flower and short of
    // the sun's rays.
    double room(double x) => _blooms
        .map((bloom) => (bloom.x - x).abs())
        .fold(double.infinity, math.min);
    final last = sun ? _sunX - _ground * 1.2 : 860.0;
    var x = 700.0;
    for (var place = 560.0; place <= last; place += 10) {
      if (room(place) > room(x)) x = place;
    }
    final y = _blooms
        .where((bloom) => (bloom.x - x).abs() < 72)
        .map((bloom) => bloom.top - 44)
        .fold(crest(x) - 30, math.min);
    _svg
      ..write('<g class="by-day" transform="translate(${_n(x)} ')
      ..write(_n(y))
      ..write(') rotate(18)"><path class="petals" style="--p:var(--pink)" d="')
      ..write('M0-1C-7-15-25-17-24-6C-23 2-10 4 0 1C-9 4-17 9-12 15C-7 20')
      ..write('-1 10 0 3C1 10 7 20 12 15C17 9 9 4 0 1C10 4 23 2 24-6C25-17')
      ..write(' 7-15 0-1Z"/>')
      ..write('<path class="stem feelers" d="M0 5V-6M0-6Q-2-13-7-15M0-6')
      ..write('Q2-13 7-15"/></g>');
  }
}
