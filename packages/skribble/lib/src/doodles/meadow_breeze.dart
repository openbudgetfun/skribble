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
  Duration _last = Duration.zero;
  double _rest = 0;
  double _spin = 0;
  double _turn = 0;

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
    _spin += 2.4;
    _blow();
  }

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
    for (var i = 0; i < _columns; i++) {
      _speed[i] += (-_pull * _lean[i] - _drag * _speed[i]) * _step;
      _lean[i] = (_lean[i] + _speed[i] * _step).clamp(-_most, _most);
    }
    _spin -= _spin * .9 * _step + math.min(_spin, .25 * _step);
    _turn = (_turn + _spin * _step) % (math.pi * 2);
  }

  /// Whether everything has come to rest, to the eye.
  bool get _quiet {
    if (_gusts.isNotEmpty || _spin > .02) return false;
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
