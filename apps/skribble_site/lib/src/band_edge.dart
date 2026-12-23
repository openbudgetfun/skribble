import 'dart:math' as math;

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// How tall an edge stands past its band, in pixels.
const double _height = 44;

/// How wide an edge is drawn. The stylesheet stretches it across the window.
const double _width = 1600;

/// The top or the bottom of a coloured band: a line of hills in the band's own
/// colour, inked along the ridge, with a tuft of grass on a crest here and
/// there and flowers in the dips, which stand taller than the edge does.
///
/// Every edge rolls differently, seeded by [seed] as every other sketch on the
/// page is, so no two sections are cut with the same scissors.
Component bandEdge(int seed, {bool foot = false}) {
  final ridge = _Ridge(math.Random(seed * 97 + (foot ? 41 : 0)));
  final base = foot ? -1 : _height.round() + 1;
  final box = 'viewBox="0 0 ${_width.round()} ${_height.round()}"';
  return RawText(
    [
      '<div class="band-edge${foot ? ' band-edge--foot' : ''}" ',
      'aria-hidden="true">',
      '<svg $box preserveAspectRatio="none">',
      '<path class="band-fill" d="${ridge.line}V${base}H0Z"/>',
      '<path class="band-ink" d="${ridge.ink}"/>',
      '<path class="band-grass" d="${ridge.grass}"/>',
      ridge.flowers,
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
  _Ridge(this._random) {
    var up = _random.nextBool();
    _tops.add((0, _between(14, 30), _between(1.2, 2.4)));
    while (_tops.last.$1 < _width) {
      var x = _tops.last.$1 + _between(150, 330);
      // A last hill too narrow to roll joins the one before it.
      if (_width - x < 130) x = _width;
      _tops.add((
        x,
        up ? _between(6, 16) : _between(28, 38),
        _between(.9, 2.7),
      ));
      up = !up;
    }
  }

  final math.Random _random;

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

  /// The flowers in the dips, a clump in most and one alone in the others.
  late final String flowers = [
    for (final i in _sown) ..._clump(i),
  ].join();

  static const _petals = ['pink', 'sun', 'lilac', 'tangerine', 'sky'];

  /// A tall flower in the dip at [i] with a shorter one or two beside it, no
  /// two of a colour.
  List<String> _clump(int i) {
    final beside = _random.nextDouble() < .8 ? 1 + _random.nextInt(2) : 0;
    final side = _random.nextBool() ? 1 : -1;
    var petal = _random.nextInt(_petals.length);
    final middle = _tops[i].$1 + _between(-16, 16);
    final places = [
      (middle, beside == 0 ? _between(1.3, 1.7) : _between(1.9, 2.3)),
      if (beside > 0) (middle + side * _between(25, 31), _between(1.1, 1.4)),
      if (beside > 1) (middle - side * _between(29, 36), _between(1.4, 1.7)),
    ];
    return [
      for (final (at, tall) in places)
        // Never on the sides of a phone's window, which shows the middle of
        // the edge and would cut one in half.
        if ((at - _width / 2).abs() < 158 || (at - _width / 2).abs() > 232)
          _flower(
            at,
            _heightAt(at) + 2,
            tall,
            _petals[petal++ % _petals.length],
            tulip: _random.nextInt(3) == 0,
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

  /// A daisy or a [tulip] with its foot at ([x], [y]), about 24 pixels high
  /// times [tall].
  String _flower(
    double x,
    double y,
    double tall,
    String petal, {
    required bool tulip,
  }) {
    final (atX, atY) = (_between(-2, 2), -_between(18, 20));
    final side = _random.nextBool() ? 1 : -1;
    final stem =
        'M0 0Q0 -10 ${_n(atX)} ${_n(atY)}'
        'M0 -3q${3 * side} -5 ${8 * side} -5';
    final head = StringBuffer();
    if (tulip) {
      head.write(
        '<path fill="var(--$petal)" stroke="var(--rim)" stroke-width="1.1" '
        'stroke-linejoin="round" d="M${_n(atX - 5.6)} ${_n(atY - 7)}'
        'c-1.6 7 1 11 5.6 11s7.2-4 5.6-11l-3 3.4-2.6-4.6-2.6 4.6z"/>',
      );
    } else {
      final heart = petal == 'sun' ? 'pink' : 'sun';
      final turn = _random.nextDouble() * math.pi;
      final petals = StringBuffer();
      for (var i = 0; i < 5; i++) {
        final angle = turn + i * math.pi * 2 / 5;
        petals.write(
          'M${_n(atX + 4.4 * math.cos(angle))} '
          '${_n(atY + 4.4 * math.sin(angle))}h0',
        );
      }
      final heartAt = 'M${_n(atX)} ${_n(atY)}h0';
      head
        ..write('<path stroke="var(--rim)" stroke-width="7.8" d="$petals"/>')
        ..write('<path stroke="var(--$petal)" stroke-width="5.8" d="$petals"/>')
        ..write('<path stroke="var(--rim)" stroke-width="5.4" d="$heartAt"/>')
        ..write(
          '<path stroke="var(--$heart)" stroke-width="3.8" d="$heartAt"/>',
        );
    }
    return '<g class="band-flower" transform="translate(${_n(x)} ${_n(y)}) '
        'scale(${tall.toStringAsFixed(2)})"><path d="$stem"/>$head</g>';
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
