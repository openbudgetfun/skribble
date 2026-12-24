import 'dart:math' as math;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:skribble_site/src/band_visitor.dart';
import 'package:skribble_site/src/meadow.dart';

/// How tall an edge stands past its band, in pixels.
const double _height = 44;

/// How wide an edge is drawn. The stylesheet stretches it across the window.
const double _width = 1600;

/// The top or the bottom of a coloured band: a line of hills in the band's own
/// colour, inked along the ridge, with a strip of lawn behind it and a paler
/// hill behind that. A tuft of grass grows on a crest here and there, tall
/// flowers stand in the dips, and small ones far off along the top of the lawn.
/// They are the hero's own flowers, which [MeadowBlooms] puts on the page. By
/// night there are fireflies over it.
///
/// Every edge rolls differently, seeded by [seed] as every other sketch on the
/// page is, so no two sections are cut with the same scissors. A [visitor] on
/// the lawn makes one edge a place of its own.
Component bandEdge(int seed, {bool foot = false, BandVisitor? visitor}) {
  final ridge = _Ridge(
    math.Random(seed * 97 + (foot ? 41 : 0)),
    clearing: visitor?.room,
  );
  final lawn = _Ridge(
    math.Random(seed * 89 + (foot ? 53 : 7)),
    crests: (-20, -11),
    dips: (-7, 0),
    ends: (-14, -5),
    clearing: visitor?.room,
  );
  final hill = _Ridge(
    math.Random(seed * 83 + (foot ? 61 : 3)),
    crests: (-46, -34),
    dips: (-19, -8),
    ends: (-34, -14),
  );
  // Sown first, so the small ones behind can keep out of their way.
  final flowers = ridge.flowers;
  final base = foot ? -1 : _height.round() + 1;
  final box = 'viewBox="0 0 ${_width.round()} ${_height.round()}"';
  return RawText(
    [
      '<div class="band-edge${foot ? ' band-edge--foot' : ''}" ',
      'aria-hidden="true">',
      '<svg $box preserveAspectRatio="none">',
      '<path class="band-fill" d="${ridge.line}V${base}H0Z"/>',
      '<path class="band-hill" d="${hill.line}${ridge.back}Z"/>',
      '<path class="band-crest" d="${hill.ink}"/>',
      '<path class="band-lawn" d="${lawn.line}${ridge.back}Z"/>',
      '<path class="band-crest" d="${lawn.ink}"/>',
      lawn.farFlowers(clearOf: ridge._planted),
      '<path class="band-ink" d="${ridge.ink}"/>',
      '<path class="band-grass" d="${ridge.grass}"/>',
      flowers,
      ?visitor?.on(ridge._heightAt),
      lawn.fireflies,
      '</svg></div>',
    ].join(),
  );
}

String _n(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

/// A line of low hills from one side to the other, no two the same width.
class _Ridge {
  _Ridge(
    this._random, {
    (double, double) crests = (6, 16),
    (double, double) dips = (28, 38),
    (double, double) ends = (14, 30),
    this.clearing,
  }) {
    var up = _random.nextBool();
    _tops.add((0, _between(ends.$1, ends.$2), _between(1.2, 2.4)));
    while (_tops.last.$1 < _width) {
      var x = _tops.last.$1 + _between(150, 330);
      // A last hill too narrow to roll joins the one before it.
      if (_width - x < 130) x = _width;
      _tops.add((
        x,
        up ? _between(crests.$1, crests.$2) : _between(dips.$1, dips.$2),
        _between(.9, 2.7),
      ));
      up = !up;
    }
  }

  final math.Random _random;

  /// Where nothing grows, so whoever stands there has room.
  final (double, double)? clearing;

  /// Where each hill crests or dips, and how hard the pen leans there.
  final _tops = <(double, double, double)>[];

  double _between(double low, double high) =>
      low + _random.nextDouble() * (high - low);

  /// The cubic from one crest to the next, level at both ends.
  String _roll(double x, double y, double toX, double toY) {
    final reach = (toX - x) * .46;
    return 'C${_n(x + reach)} ${_n(y)} ${_n(toX - reach)} ${_n(toY)} '
        '${_n(toX)} ${_n(toY)}';
  }

  /// The ridge alone, open at both ends.
  late final String line = [
    'M0 ${_n(_tops.first.$2)}',
    for (var i = 1; i < _tops.length; i++)
      _roll(_tops[i - 1].$1, _tops[i - 1].$2, _tops[i].$1, _tops[i].$2),
  ].join();

  /// The ridge from its far end to its start, joined on by an upright.
  late final String back = [
    'V${_n(_tops.last.$2)}',
    for (var i = _tops.length - 1; i > 0; i--)
      _roll(
        _tops[i].$1,
        _tops[i].$2,
        _tops[i - 1].$1,
        _tops[i - 1].$2,
      ),
  ].join();

  /// The pen's line along the ridge: out along its upper side and back along
  /// its lower one, so it swells and thins as a nib does.
  late final String ink = [
    line,
    'V${_n(_tops.last.$2 + _tops.last.$3)}',
    for (var i = _tops.length - 1; i > 0; i--)
      _roll(
        _tops[i].$1,
        _tops[i].$2 + _tops[i].$3,
        _tops[i - 1].$1,
        _tops[i - 1].$2 + _tops[i - 1].$3,
      ),
    'Z',
  ].join();

  /// The dips with flowers in them. The rest of the ridge is grass.
  late final Set<int> _sown = {
    for (var i = 1; i < _tops.length - 1; i++)
      if (_tops[i].$2 >= 28 && _random.nextDouble() < .85) i,
  };

  /// Three blades to a tuft, growing where the hill is about level.
  late final String grass = [
    for (var i = 1; i < _tops.length - 1; i++)
      if (!_sown.contains(i) && _random.nextDouble() < .7) _tuft(i),
  ].join();

  /// Small flowers far off, one or two together, with their feet in the lawn.
  /// None hides behind one that stands in front, at [clearOf].
  String farFlowers({List<double> clearOf = const []}) {
    final flowers = StringBuffer();
    var petal = _random.nextInt(_petals.length);
    var x = _between(30, 130);
    while (x < _width - 20) {
      if (!_cut(x) && clearOf.every((near) => (near - x).abs() > 26)) {
        flowers.write(
          _flower(
            x,
            _heightAt(x) + _between(2, 5),
            _between(.7, 1),
            _petals[petal++ % _petals.length],
            far: true,
          ),
        );
      }
      x += _random.nextInt(3) == 0 ? _between(17, 24) : _between(90, 210);
    }
    return flowers.toString();
  }

  /// Whether a flower at [x] would stand in the [clearing], or on the sides of
  /// a phone's window, which shows the middle of the edge and would cut it in
  /// half.
  bool _cut(double x) {
    if (clearing case (final from, final to) when x > from && x < to) {
      return true;
    }
    final away = (x - _width / 2).abs();
    return away >= 158 && away <= 232;
  }

  /// The flowers in the dips, a clump in most and one alone in the others.
  /// Where none is near the middle, which is all that a phone shows, one more
  /// grows there, on whatever slope it finds.
  late final String flowers = () {
    const middle = _width / 2;
    final near = [
      for (final i in _sown)
        if ((_tops[i].$1 - middle).abs() < 110) i,
    ];
    return [
      for (final i in _sown)
        if (near.isNotEmpty || (_tops[i].$1 - middle).abs() > 270)
          ..._clump(_tops[i].$1),
      if (near.isEmpty)
        ..._clump(
          middle + (_random.nextBool() ? 1 : -1) * _between(40, 104),
          full: true,
        ),
    ].join();
  }();

  /// Lights over the grass, no more than a phone's width apart. The stylesheet
  /// puts them out by day.
  late final String fireflies = () {
    final flies = StringBuffer();
    var x = _between(40, 120);
    while (x < _width) {
      final y = _heightAt(x) - _between(-6, 28);
      flies.write(
        '<circle class="band-fly" cx="${_n(x)}" cy="${_n(y)}" '
        'r="${_n(_between(1.4, 2.3))}"/>',
      );
      x += _between(60, 190);
    }
    return flies.toString();
  }();

  static const _petals = ['pink', 'sun', 'lilac', 'tangerine', 'petal'];

  /// Where the [flowers] are.
  final _planted = <double>[];

  /// A tall flower about [x] with a shorter one or two beside it, no two of a
  /// colour. A [full] clump always has both.
  List<String> _clump(double x, {bool full = false}) {
    final beside = full
        ? 2
        : _random.nextDouble() < .8
        ? 1 + _random.nextInt(2)
        : 0;
    final side = _random.nextBool() ? 1 : -1;
    var petal = _random.nextInt(_petals.length);
    final middle = x + _between(-16, 16);
    final places = [
      (middle, beside == 0 ? _between(1.3, 1.7) : _between(1.9, 2.3)),
      if (beside > 0) (middle + side * _between(31, 37), _between(1.1, 1.4)),
      if (beside > 1) (middle - side * _between(34, 41), _between(1.4, 1.7)),
    ];
    final planted = places.where((place) => !_cut(place.$1)).toList();
    _planted.addAll(planted.map((place) => place.$1));
    return [
      for (final (at, tall) in planted)
        _flower(
          at,
          // In the lawn, never past it into the next section.
          _heightAt(at) - _between(4, 8),
          tall,
          _petals[petal++ % _petals.length],
        ),
    ];
  }

  /// How far down the ridge is at [x].
  double _heightAt(double x) {
    final next = _tops.indexWhere((top) => top.$1 > x);
    if (next < 1) return _tops.last.$2;
    final (fromX, from, _) = _tops[next - 1];
    final (toX, to, _) = _tops[next];
    final u = (x - fromX) / (toX - fromX);
    return from + (to - from) * u * u * (3 - 2 * u);
  }

  /// One of the meadow's own flowers with its foot at ([x], [y]), about 24
  /// pixels high times [tall]. One [far] off stands behind the ridge and the
  /// tall ones.
  String _flower(
    double x,
    double y,
    double tall,
    String petal, {
    bool far = false,
  }) {
    final kind = far ? 'band-flower band-flower--far' : 'band-flower';
    // Sunny flowers get a pink heart, so it shows.
    final heart = petal == 'sun' ? ';--heart:var(--pink)' : '';
    return '<use class="$kind" href="#${bloomId(_random.nextInt(bloomKinds))}" '
        'transform="translate(${_n(x)} ${_n(y)}) '
        'scale(${(tall * .24).toStringAsFixed(3)})" '
        'style="--p:var(--$petal)$heart"/>';
  }

  String _tuft(int i) {
    final (x, y, _) = _tops[i];
    final at = x + _between(-22, 22);
    final lean = _between(-1.5, 1.5);
    String blade(double from, double dx, double height) =>
        'M${_n(at + from)} ${_n(y + 1)}'
        'q${_n(dx * .2)} ${_n(-height * .6)} ${_n(dx)} ${_n(-height)}';
    final tall = math.min(y - 1, _between(9, 13));
    return blade(-3, -5 + lean, tall * .7) +
        blade(0, lean, tall) +
        blade(3, 5 + lean, tall * .75);
  }
}

/// Daisies scattered over the last strip of lawn, where no two patches of
/// grass are sown alike: petals in one path, their hearts in another.
Component lawnDaisies(int seed) {
  final random = math.Random(seed);
  final petals = StringBuffer();
  final hearts = StringBuffer();
  var x = 18.0;
  while (x < _width - 12) {
    final y = 14 + random.nextDouble() * 32;
    final turn = random.nextDouble() * math.pi;
    hearts.write('M${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)}h0');
    for (var i = 0; i < 5; i++) {
      final angle = turn + i * math.pi * 2 / 5;
      petals.write(
        'M${(x + 4.7 * math.cos(angle)).toStringAsFixed(1)} '
        '${(y + 4.7 * math.sin(angle)).toStringAsFixed(1)}h0',
      );
    }
    // Two together now and then, and a bare stretch after.
    x += random.nextInt(4) == 0
        ? 18 + random.nextDouble() * 8
        : 44 + random.nextDouble() * 76;
  }
  final box = 'viewBox="0 0 ${_width.round()} 56"';
  return RawText(
    [
      '<svg class="lawn-daisies" aria-hidden="true" ',
      '$box preserveAspectRatio="xMidYMax slice">',
      '<path stroke="var(--daisy)" stroke-width="5.4" d="$petals"/>',
      '<path stroke="var(--sun)" stroke-width="4" d="$hearts"/></svg>',
    ].join(),
  );
}
