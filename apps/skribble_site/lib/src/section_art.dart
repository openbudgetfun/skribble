// The strings here are SVG path data, split only to fit the line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:math' as math;

import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';

import 'package:skribble_site/src/hand_ink.dart';

/// The spring drawing beside each section's heading.
///
/// Every colour is a custom property, so a drawing follows the page's
/// theme, and all of them are decorative.
enum SectionArt {
  /// A rainbow between two clouds and a pencil, for the rough engine.
  rainbow,

  /// A jar of pens and flowers, for the three pens.
  jar,

  /// A watering can over a sprout, for the live widgets.
  wateringCan,

  /// A row of tulips growing like a bar chart, for charts and maps.
  tulipChart,

  /// Bunting lettered by hand, with a bird on the string, for the fonts.
  bunting,

  /// A palette and brush, for icons and emoji.
  palette,

  /// A hot-air balloon, for the first app.
  balloon,

  /// A kite on a long string, for skribble beyond Flutter.
  kite;

  /// The drawing.
  Component get component => RawText(
    '<svg class="section-art section-art--$name" viewBox="0 0 240 200" '
    'aria-hidden="true" focusable="false">${handInked(_shapes)}</svg>',
  );

  String get _shapes => switch (this) {
    rainbow => _rainbow,
    jar => _jar,
    wateringCan => _wateringCan,
    tulipChart => _tulipChart,
    bunting => _bunting,
    palette => _palette,
    balloon => _balloon,
    kite => _kite,
  };
}

/// The small drawing in the corner of each card about life beyond Flutter.
enum CardArt {
  /// A butterfly, for this page.
  butterfly,

  /// A pencil, for the rough engine.
  pencil,

  /// A daisy, for the design kit.
  daisy;

  /// The drawing.
  Component get component => RawText(
    '<svg class="card-art" viewBox="0 0 64 64" aria-hidden="true" '
    'focusable="false">${handInked(_shapes, width: 1.8)}</svg>',
  );

  String get _shapes => switch (this) {
    butterfly =>
      '<g transform="translate(32 32) rotate(14) scale(1.15)">$_butterfly</g>',
    pencil =>
      '<path d="M10 45q5-4 9 0t8-1" class="fine"/>'
          '<g transform="translate(29 43) rotate(34) scale(.4)">$_pencil</g>',
    daisy => _daisy(32, 32, 19, 'cloud', turn: .3),
  };
}

String _n(double value) => value.toStringAsFixed(1);

/// A daisy with [petals] petals, drawn in one looping line.
String _daisy(
  double x,
  double y,
  double radius,
  String color, {
  int petals = 6,
  double turn = 0,
  String heart = 'sun',
}) {
  String at(double angle, double reach) =>
      '${_n(x + math.cos(angle) * reach)} ${_n(y + math.sin(angle) * reach)}';
  final step = math.pi * 2 / petals;
  final path = StringBuffer('M${at(turn, radius * .5)}');
  for (var i = 0; i < petals; i++) {
    final from = turn + i * step;
    // Each petal is a loop out and back, no two quite the same length.
    final reach = radius * (i.isEven ? 1.42 : 1.32);
    path
      ..write('C${at(from + step * .02, reach)} ')
      ..write('${at(from + step * .98, reach)} ')
      ..write(at(from + step, radius * .5));
  }
  return '<path fill="var(--$color)" d="${path}Z"/>'
      '<circle fill="var(--$heart)" cx="${_n(x)}" cy="${_n(y)}" '
      'r="${_n(radius * .4)}"/>';
}

/// A tulip whose head is centred on ([x], [y]).
String _tulip(double x, double y, double size, String color) {
  String p(double dx, double dy) => '${_n(x + dx * size)} ${_n(y + dy * size)}';
  return '<path fill="var(--$color)" d="M${p(-.78, -.8)}'
      'C${p(-1.02, .1)} ${p(-.7, .86)} ${p(0, .9)}'
      'C${p(.7, .86)} ${p(1.02, .1)} ${p(.78, -.8)}'
      'C${p(.62, -.62)} ${p(.5, -.4)} ${p(.4, -.24)}'
      'C${p(.28, -.6)} ${p(.12, -.86)} ${p(0, -1.08)}'
      'C${p(-.12, -.86)} ${p(-.28, -.6)} ${p(-.4, -.24)}'
      'C${p(-.5, -.4)} ${p(-.62, -.62)} ${p(-.78, -.8)}Z"/>';
}

/// A leaf from its foot at ([x], [y]), reaching [dx] by [dy].
String _leaf(double x, double y, double dx, double dy) =>
    '<path fill="var(--mint)" d="M${_n(x)} ${_n(y)}'
    'q${_n(dx * .1)} ${_n(dy)} ${_n(dx)} ${_n(dy)}'
    'q${_n(-dx * .1)} ${_n(-dy * .9)} ${_n(-dx)} ${_n(-dy)}Z"/>';

/// A pencil 118 units long, its point at the origin and its rubber up.
const _pencil =
    '<path fill="var(--art-paper)" d="M0 0L-12-28 12-29Z"/>'
    '<path fill="var(--ink)" d="M0 0L-4-10 4-10Z"/>'
    '<path fill="var(--sun)" d="M-12-28q5 5 8 0 4 5 8 0 4 4 8-1L13-96-13-95Z"/>'
    '<path d="M-4-29L-4-95M5-29L5-95" class="fine"/>'
    '<path fill="var(--sky)" d="M-13-95L13-96 13-106-13-106Z"/>'
    '<path fill="var(--pink)" d="M-13-106q-1-15 13-15 14 0 13 15Z"/>';

const _butterfly =
    '<path fill="var(--pink)" d="M0-1C-7-15-25-17-24-6C-23 2-10 4 0 1C-9 4'
    '-17 9-12 15C-7 20-1 10 0 3C1 10 7 20 12 15C17 9 9 4 0 1C10 4 23 2 24-6'
    'C25-17 7-15 0-1Z"/><path d="M0 5V-6M0-6Q-2-13-7-15M0-6Q2-13 7-15" '
    'class="fine"/>';

const _cloudPath =
    'M-50 16C-56 6-50-4-40-4C-40-20-24-28-10-24C-4-34 18-32 22-18C34-22 46-12 '
    '42 0C54 0 56 16 44 18C10 22-24 21-50 16Z';

const _rainbow =
    '<path stroke="var(--ink)" style="stroke-width:calc(29px + 2 * var(--pen))" '
    'd="M22 176C20 60 148 58 152 158" stroke-linecap="butt"/>'
    '<path stroke="var(--pink)" stroke-width="29" '
    'd="M22 176C20 60 148 58 152 158" stroke-linecap="butt"/>'
    '<path stroke="var(--sun)" stroke-width="13" '
    'd="M24 176C24 68 144 66 148 158" stroke-linecap="butt"/>'
    '<path stroke="var(--sky)" stroke-width="9" '
    'd="M33 176C34 84 136 80 140 158" stroke-linecap="butt"/>'
    '<g transform="translate(24 178) scale(.62)">'
    '<path fill="var(--cloud)" d="$_cloudPath"/></g>'
    '<g transform="translate(146 170) scale(-.7 .7)">'
    '<path fill="var(--cloud)" d="$_cloudPath"/></g>'
    // The pencil has moved on to a squiggle.
    '<path d="M136 194q12-7 22 0t22-1 18-6" class="fine"/>'
    '<g transform="translate(198 187) rotate(22) scale(.9)">$_pencil</g>'
    '<path fill="var(--sun)" d="M96 20q2 13 15 15-13 3-15 16-3-13-15-16 '
    '12-2 15-15Z"/>';

final _jar =
    '<path d="M104 110Q92 66 86 46M146 108Q150 80 160 62" '
    'stroke="var(--art-stem)"/>'
    '${_leaf(98, 88, -24, -14)}${_leaf(152, 88, 22, -12)}'
    '<g transform="translate(130 -8) rotate(184)">'
    '<path fill="var(--tangerine)" d="M-7-112L8-112 9-34-8-34Z"/>'
    '<path fill="var(--sky)" d="M-10-34L11-34 9-22-8-22Z"/>'
    '<path fill="var(--coral)" d="M-8-22Q-16-6 0 4Q17-6 9-22Z"/></g>'
    '<g transform="translate(118 176) rotate(-16) scale(.98)">$_pencil</g>'
    '${_daisy(84, 38, 23, 'pink', turn: .3)}'
    '${_tulip(164, 48, 21, 'lilac')}'
    '<path fill="var(--art-glass)" d="M76 104Q75 98 82 98L166 97Q173 97 172 '
    '104Q168 110 172 120L170 176Q168 188 156 188L92 189Q80 188 79 177L76 '
    '121Q80 111 76 104Z"/>'
    '<path d="M79 113Q124 118 170 112" class="fine"/>'
    '<path fill="var(--sun)" d="M100 134q12 10 24-1 12 10 24-1l-1 30q-12 '
    '9-23 1-12 8-23 0Z"/>'
    '<path d="M116 147v3m17-4v3m-14 5q6 6 12-1" class="fine"/>'
    '<g transform="translate(206 92) rotate(16) scale(.86)">$_butterfly</g>';

final _wateringCan =
    '<path fill="none" d="M186 74Q226 66 222 104Q219 132 188 134"/>'
    '<path fill="var(--sky)" d="M112 122L60 66 70 57 114 92Z"/>'
    '<path fill="var(--tangerine)" d="M50 78L78 46Q66 34 52 48 38 62 50 78Z"/>'
    '<path fill="var(--sky)" d="M108 72Q150 78 190 70L194 146Q150 156 108 '
    '148Z"/>'
    '<path fill="var(--art-glass)" d="M108 72Q148 60 190 70 150 82 108 72Z"/>'
    '${_daisy(150, 113, 19, 'art-paper', petals: 7, turn: .2)}'
    '<path stroke="var(--sky)" d="M40 86l-6 13M54 92l-5 15M28 74l-9 10M36 '
    '118l-5 12M20 102l-5 11" stroke-width="5"/>'
    '<path stroke="var(--art-stem)" d="M42 186Q44 168 41 152"/>'
    '${_leaf(42, 158, -24, -16)}${_leaf(42, 156, 24, -18)}'
    '<path d="M10 187Q60 182 118 187T232 185"/>'
    '<path d="M72 184l-3-9m9 9l2-11m148 12l-3-9m9 9l1-10" class="fine"/>';

final String _tulipChart = () {
  final flowers = StringBuffer();
  const heads = [
    (36.0, 138.0, 'pink'),
    (84.0, 112.0, 'sun'),
    (132.0, 118.0, 'lilac'),
    (180.0, 74.0, 'coral'),
  ];
  for (final (i, (x, y, color)) in heads.indexed) {
    flowers
      ..write('<path stroke="var(--art-stem)" d="M${_n(x)} 184')
      ..write('Q${_n(x + (i.isEven ? 4 : -4))} ${_n((y + 184) / 2)} ')
      ..write('${_n(x)} ${_n(y + 10)}"/>')
      ..write(_leaf(x, 172, i.isEven ? 20 : -20, -20))
      ..write(_tulip(x, y, 19, color));
  }
  return '<path d="M18 96Q58 58 98 76Q142 92 196 26M174 28L198 22 200 47" '
      'stroke-width="5" stroke="var(--coral)"/>'
      '$flowers'
      '<path d="M8 185Q70 181 128 185T232 184"/>'
      '<g transform="translate(222 92) rotate(-14) scale(.7)">$_butterfly</g>';
}();

final String _bunting = () {
  final flags = StringBuffer();
  const pennants = [
    (22.0, 72.0, 9.0, 'pink', 'A'),
    (72.0, 86.0, 3.0, 'sun', 'b'),
    (122.0, 87.0, -3.0, 'sky', 'C'),
    (172.0, 76.0, -11.0, 'mint', 'd'),
  ];
  for (final (x, y, lean, color, letter) in pennants) {
    flags.write(
      '<g transform="translate(${_n(x)} ${_n(y)}) rotate(${_n(lean)})">'
      '<path fill="var(--$color)" d="M0 0Q22 3 45 0Q36 32 23 62Q9 32 0 0Z"/>'
      '<text x="22.5" y="29" text-anchor="middle">$letter</text></g>',
    );
  }
  return '<path d="M6 62Q120 118 236 58"/>'
      '$flags'
      // A bird rests on the string.
      '<g transform="translate(0 -11)">'
      '<path d="M143 90v9m-4 0h8M156 90v8m-4 0h8" class="fine"/>'
      '<path fill="var(--lilac)" d="M130 66L103 54Q100 70 124 82Z"/>'
      '<path fill="var(--lilac)" d="M122 72Q120 92 148 92 177 92 181 60 '
      '183 30 157 28 135 28 133 50 131 62 122 72Z"/>'
      '<path fill="var(--pink)" d="M128 64Q146 58 161 67 155 84 140 83 '
      '129 80 128 64Z"/>'
      '<ellipse fill="var(--ink)" cx="164" cy="46" rx="2.2" ry="3"/>'
      '<ellipse stroke="none" fill="var(--pink)" cx="169" cy="57" rx="5" '
      'ry="3.4"/>'
      '<path fill="var(--sun)" d="M180 46l14 6-14 6Z"/></g>'
      '<path fill="var(--sun)" d="M40 14q2 12 14 14-12 3-14 15-3-12-14-15 '
      '12-2 14-14Z"/>';
}();

final _palette =
    '<path fill="var(--art-wood)" d="M30 118C20 70 70 34 124 38C178 42 214 76 '
    '208 116C204 140 182 138 164 136C146 134 144 146 150 158C156 172 144 184 '
    '122 184C74 184 38 160 30 118Z"/>'
    '<ellipse fill="var(--band-tint)" cx="116" cy="156" rx="13" ry="10"/>'
    '<path fill="var(--pink)" d="M52 116q0-15 15-15 15 1 14 15-1 14-15 13-14 '
    '0-14-13Z"/>'
    '<path fill="var(--sun)" d="M76 76q1-14 15-13 15 1 13 15-1 13-15 12-13 '
    '0-13-14Z"/>'
    '<path fill="var(--mint)" d="M122 64q2-14 16-12 14 2 12 15-2 13-15 11-14 '
    '0-13-14Z"/>'
    '<path fill="var(--sky)" d="M164 90q1-14 15-13 14 1 13 14-1 14-15 13-13 '
    '0-13-14Z"/>'
    '<g transform="translate(104 118) rotate(48)">'
    '<path fill="var(--coral)" d="M-7-34L8-35 7-136Q0-146-6-136Z"/>'
    '<path fill="var(--art-paper)" d="M-8-34L9-35 8-20-7-19Z"/>'
    '<path fill="var(--lilac)" d="M-8-19Q-14 0 2 12 16-2 8-20Z"/></g>'
    '${_daisy(40, 48, 17, 'lilac', turn: .5)}'
    '<path fill="var(--pink)" d="M214 170q-15-11-14-20 1-9 9-7 4 1 5 6 2-6 '
    '7-6 8-1 8 7 0 10-15 20Z"/>';

const _balloon =
    '<g transform="translate(48 60) scale(.7)">'
    '<path fill="var(--cloud)" d="$_cloudPath"/></g>'
    '<g transform="translate(196 138) scale(.62)">'
    '<path fill="var(--cloud)" d="$_cloudPath"/></g>'
    '<path d="M104 124L112 158M146 124L138 158" class="fine"/>'
    '<path fill="var(--pink)" d="M125 8C166 8 186 36 182 66C178 94 156 108 '
    '146 126L104 126C94 108 72 94 68 66C64 36 84 8 125 8Z"/>'
    '<path fill="var(--sun)" d="M125 8C148 22 154 88 137 126L113 126C96 88 '
    '102 22 125 8Z"/>'
    '<path fill="none" d="M69 72Q82 84 96 73T125 74 153 74 181 71" '
    'class="fine"/>'
    '<path fill="var(--tangerine)" d="M108 158L142 157 139 183Q125 188 111 '
    '184Z"/>'
    '<path d="M109 168Q124 172 141 167" class="fine"/>'
    '<path d="M206 40q7-9 13 0 6-9 13-1M24 122q6-8 11 0 6-8 11-1" '
    'class="fine"/>';

const _kite =
    '<g transform="translate(52 132) scale(.76)">'
    '<path fill="var(--cloud)" d="$_cloudPath"/></g>'
    '<path d="M150 116Q124 136 146 150T132 192" class="fine"/>'
    '<g transform="translate(140 141) rotate(30)">'
    '<path fill="var(--sun)" d="M0 0L-14-9-13 9ZM0 0L14-9 13 9Z" '
    'class="fine"/></g>'
    '<g transform="translate(140 170) rotate(-24)">'
    '<path fill="var(--mint)" d="M0 0L-14-9-13 9ZM0 0L14-9 13 9Z" '
    'class="fine"/></g>'
    '<path fill="var(--sky)" d="M186 10L128 38 150 116Z"/>'
    '<path fill="var(--pink)" d="M186 10L212 66 150 116Z"/>'
    '<path d="M186 10L150 116M128 38L212 66" class="fine"/>'
    '<path d="M40 44q8-11 15 0 7-10 15-1M88 78q6-8 11 0 6-8 11-1" '
    'class="fine"/>';

/// The body of a fox in mid-leap, its tail streaming behind. The face is the
/// fox emoji, set over the front of it.
const leapingFoxBody =
    '<svg viewBox="0 0 280 170" aria-hidden="true" focusable="false">'
    '<g fill="none" stroke-linecap="round" stroke-linejoin="round">'
    '<path d="M84 116C70 130 52 138 34 144M100 124C90 140 76 150 58 158'
    'M196 118C216 130 234 132 252 126M180 126C196 142 214 146 232 144" '
    'stroke="#2a1a40" stroke-width="16"/>'
    '<path d="M84 116C70 130 52 138 34 144M196 118C216 130 234 132 252 126" '
    'stroke="#d9702b" stroke-width="10"/>'
    '<path d="M74 104C34 116 6 92 8 52C44 46 82 66 96 92Z" fill="#ff9146" '
    'stroke="#2a1a40" stroke-width="3.2"/>'
    '<path d="M8 52C5 74 12 92 25 102C34 88 38 70 34 54C25 51 16 50 8 52Z" '
    'fill="#fff" stroke="#2a1a40" stroke-width="3.2"/>'
    '<path d="M76 98C100 62 172 52 214 78C232 94 222 118 196 126'
    'C150 140 92 138 76 98Z" fill="#ff9146" stroke="#2a1a40" '
    'stroke-width="3.2"/>'
    '<path d="M100 124C90 140 76 150 58 158M180 126C196 142 214 146 232 144" '
    'stroke="#ff9146" stroke-width="10"/>'
    '<path d="M104 126C134 134 170 132 196 122C180 112 128 112 104 126Z" '
    'fill="#ffd9b8"/></g></svg>';

/// The near hill's grass, for an animal to stand in: a green hummock over
/// its feet, with a few soft blades on it.
const grassTuft =
    '<svg class="tuft" viewBox="0 0 132 26" aria-hidden="true" '
    'focusable="false"><path d="M0 26C22 6 110 6 132 26Z"/>'
    '<path class="blade" d="M18 22Q16 17 12 14M20 22Q20 15 20 10M22 22Q24 17 '
    '28 14M44 20Q42 15 38 11M46 20Q46 13 47 8M48 20Q50 15 54 12M72 20Q70 15 '
    '66 12M74 20Q74 13 74 8M76 20Q78 15 82 11M104 22Q102 17 98 14M106 22Q106 '
    '15 106 10M108 22Q110 17 114 14"/></svg>';
