import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// The air over a meadow: how far its flowers lean, from one side of the scene
/// to the other, as a pointer brushes past or a tap sends out a gust.
///
/// The scene is split into columns of grass, each a spring that is pushed over
/// and swings back until it is still. A frame is asked for only while
/// something moves, so a meadow nobody touches costs nothing.
class MeadowBreeze extends ChangeNotifier {
  /// Creates still air that moves on frames from [vsync].
  MeadowBreeze(TickerProvider vsync) {
    _ticker = vsync.createTicker(_tick);
  }

  static const int _columns = 64;

  /// How strongly a column is pulled upright, and how fast it tires. Together
  /// they give a swing of a little under a second that is gone in three.
  static const double _pull = 58;
  static const double _drag = 3.6;

  /// The furthest a flower leans, in radians.
  static const double _most = .5;

  static const double _step = 1 / 120;

  late final Ticker _ticker;
  final _lean = Float64List(_columns);
  final _speed = Float64List(_columns);
  final _gusts = <_Gust>[];
  final _hops = <_Hop>[];
  final _petals = <LoosePetal>[];
  final _random = math.Random(7);
  Duration _last = Duration.zero;
  double _rest = 0;
  double _spin = 0;
  double _turn = 0;

  /// The petals in the air, each where it has got to.
  List<LoosePetal> get petals => _petals;

  /// How far a windmill's sails have turned, in radians.
  double get turn => _turn;

  /// Whether nothing in the meadow moves.
  bool get still => !_ticker.isActive;

  /// How far the grass leans at [x], from 0 at the left to 1 at the right.
  /// Positive leans to the right.
  double leanAt(double x) {
    if (still) return 0;
    final at = x.clamp(0.0, 1.0) * (_columns - 1);
    final left = at.floor();
    final right = math.min(left + 1, _columns - 1);
    return _lean[left] + (_lean[right] - _lean[left]) * (at - left);
  }

  /// Pushes the grass around [x] along with a pointer that moved by [push],
  /// in ground heights. [reach] is a ground height as a part of the width.
  void brush(double x, double push, {required double reach}) {
    if (push == 0 || reach <= 0) return;
    for (var i = 0; i < _columns; i++) {
      final away = (i / (_columns - 1) - x) / reach;
      _speed[i] += push * 9 * math.exp(-away * away * 3);
    }
    _spin += push.abs() * .5;
    _blow();
  }

  /// Sends a gust out from [x] in both directions, pushing the grass over as
  /// it passes and fading as it goes. [reach] is as for [brush].
  void gust(double x, {required double reach}) {
    if (reach <= 0) return;
    // A handful at once is plenty, however fast someone taps.
    if (_gusts.length > 3) _gusts.removeAt(0);
    _gusts.add(_Gust(x, reach));
    // Whatever is still in the air lands before it jumps again.
    if (_hops.every((hop) => hop.age > _Hop.time)) _hops.add(_Hop(x, reach));
    _spin += 2.4;
    _blow();
  }

  /// Knocks petals loose at [x], [up] ground heights over the foot of the
  /// scene.
  void scatter(double x, double up) {
    if (_petals.length > 60) return;
    for (var i = 0; i < 9; i++) {
      // Fanned out evenly, then nudged, so no side is left bare.
      final angle = math.pi * (.14 + .72 * (i + _random.nextDouble()) / 9);
      final speed = 2.6 + _random.nextDouble() * 1.8;
      _petals.add(
        LoosePetal._(
          x: x,
          up: up,
          // Wider than they are high, clear of whatever stands there.
          across: math.cos(angle) * speed * 1.7,
          rise: math.sin(angle) * speed * .85,
          angle: _random.nextDouble() * math.pi * 2,
          spin: (_random.nextDouble() - .5) * 9,
          life: 1.1 + _random.nextDouble() * .5,
          wash: i,
        ),
      );
    }
    _blow();
  }

  /// How high something standing at [x] has jumped, in ground heights. It
  /// jumps when a gust comes by, higher the closer the gust began.
  double hopAt(double x) {
    var height = 0.0;
    for (final hop in _hops) {
      final away = (x - hop.x).abs() / hop.reach;
      final t = (hop.age - away / _Gust.pace) / _Hop.time;
      if (t <= 0 || t >= 1) continue;
      // One good jump and a little one after it.
      final arc = t < .66 ? _arc(t / .66) : _arc((t - .66) / .34) * .28;
      height = math.max(height, arc * .17 * math.exp(-away / 6));
    }
    return height;
  }

  static double _arc(double t) => 4 * t * (1 - t);

  /// Stills the air at once.
  void calm() {
    if (still) return;
    _settle();
    notifyListeners();
  }

  void _blow() {
    _spin = math.min(_spin, 9);
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _settle() {
    _ticker.stop();
    _gusts.clear();
    _hops.clear();
    _petals.clear();
    _lean.fillRange(0, _columns, 0);
    _speed.fillRange(0, _columns, 0);
    _spin = 0;
    _rest = 0;
  }

  void _tick(Duration elapsed) {
    // A long frame, or a tab left in the background, does not jump ahead.
    _rest += math.min(
      (elapsed - _last).inMicroseconds / Duration.microsecondsPerSecond,
      1 / 15,
    );
    _last = elapsed;
    while (_rest >= _step) {
      _rest -= _step;
      _advance();
    }
    if (_quiet) _settle();
    notifyListeners();
  }

  void _advance() {
    for (final gust in _gusts) {
      final from = gust.front;
      gust.front += _Gust.pace * gust.reach * _step;
      for (var i = 0; i < _columns; i++) {
        final away = i / (_columns - 1) - gust.x;
        if (away.abs() < from || away.abs() >= gust.front) continue;
        _speed[i] +=
            (away < 0 ? -1 : 1) *
            3.4 *
            math.exp(-away.abs() / (gust.reach * 4));
      }
    }
    _gusts.removeWhere((gust) => gust.front > 1);
    for (final hop in _hops) {
      hop.age += _step;
    }
    _hops.removeWhere(
      (hop) => hop.age > _Hop.time + 1 / (_Gust.pace * hop.reach),
    );
    for (final petal in _petals) {
      petal._drift(_step);
    }
    _petals.removeWhere((petal) => petal.size == 0);
    for (var i = 0; i < _columns; i++) {
      _speed[i] += (-_pull * _lean[i] - _drag * _speed[i]) * _step;
      _lean[i] = (_lean[i] + _speed[i] * _step).clamp(-_most, _most);
    }
    _spin -= _spin * .9 * _step + math.min(_spin, .25 * _step);
    _turn = (_turn + _spin * _step) % (math.pi * 2);
  }

  /// Whether everything has come to rest, to the eye.
  bool get _quiet {
    if (_gusts.isNotEmpty || _hops.isNotEmpty || _petals.isNotEmpty) {
      return false;
    }
    if (_spin > .02) return false;
    for (var i = 0; i < _columns; i++) {
      if (_lean[i].abs() > .003 || _speed[i].abs() > .03) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

/// A push that travels outwards from [x].
class _Gust {
  _Gust(this.x, this.reach);

  /// How many ground heights it covers in a second.
  static const double pace = 9;

  final double x;
  final double reach;

  /// How far it has come, as a part of the width.
  double front = 0;
}

/// A jump that a gust from [x] sets off in whatever it comes to.
class _Hop {
  _Hop(this.x, this.reach);

  /// How long the jump and the little one after it take, in seconds.
  static const double time = .62;

  final double x;
  final double reach;

  /// How long ago the gust set off, in seconds.
  double age = 0;
}

/// A petal knocked loose by a tap: up it goes, and it flutters down until it
/// is gone. Distances are in ground heights from where it was knocked loose.
class LoosePetal {
  LoosePetal._({
    required this.x,
    required this.wash,
    required this._up,
    required this._across,
    required this._rise,
    required this._angle,
    required this._spin,
    required this._life,
  });

  /// Where it came loose, from 0 at the left of the scene to 1 at the right.
  final double x;

  /// Which of the flowers' colours it is.
  final int wash;

  final double _spin;
  final double _life;
  double _across;
  double _rise;
  double _angle;
  double _aside = 0;
  double _up;
  double _age = 0;

  /// How far it is to the right of [x].
  double get aside => _aside + math.sin(_age * 7 + wash) * .05 * _age;

  /// How high it is over the foot of the scene.
  double get up => _up;

  /// Its turn, in radians.
  double get angle => _angle;

  /// Its size, from 1 when it comes loose to 0 when it is gone.
  double get size => (4 * (1 - _age / _life)).clamp(0.0, 1.0);

  void _drift(double step) {
    _age += step;
    // Air holds a petal up: it slows at once and then sinks slowly.
    final slow = math.exp(-3.2 * step);
    _across *= slow;
    _rise = (_rise + .42) * slow - .42;
    _aside += _across * step;
    _up += _rise * step;
    _angle += _spin * step;
  }
}
