import 'dart:math' as math;

import 'package:html/dom.dart' as html;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';

/// Server-renders [component] and returns the parsed `<body>`.
///
/// Uses the same static rendering path as `jaspr build`, so assertions see
/// exactly the markup a zero-JavaScript site ships.
Future<html.Element> renderBody(
  ServerTester tester,
  Component component,
) async {
  tester.pumpComponent(component);
  final response = await tester.request('/');

  expect(response.statusCode, 200);

  return response.document!.body!;
}

/// Asserts that rendering [component] fails its build.
///
/// Jaspr catches the error, logs it to stderr, and answers with status 500,
/// so a static build reports it instead of shipping the bad markup.
Future<void> expectBuildError(ServerTester tester, Component component) async {
  tester.pumpComponent(component);
  final response = await tester.request('/');

  expect(response.statusCode, 500);
}

/// Server-renders [component] and returns the `<body>` markup.
Future<String> renderMarkup(ServerTester tester, Component component) async {
  final body = await renderBody(tester, component);

  return body.innerHtml;
}

/// The single element in [root] matching [selector].
html.Element single(html.Element root, String selector) {
  final matches = root.querySelectorAll(selector);

  expect(matches, hasLength(1), reason: selector);

  return matches.single;
}

/// Asserts that [svg] is a stretched, decorative ink overlay.
void expectInkOverlay(html.Element svg) {
  expect(svg.localName, 'svg');
  expect(svg.classes, contains('skribble-ink'));
  expect(svg.attributes['aria-hidden'], 'true');
  expect(svg.attributes['focusable'], 'false');
  expect(svg.attributes['preserveAspectRatio'], 'none');
  expect(svg.attributes['viewBox'], matches(RegExp(r'^\d+ \d+ \d+ \d+$')));

  for (final path in svg.querySelectorAll('path')) {
    expect(path.attributes['d'], matches(RegExp(r'^M[-\d. MLCZmlcz]+$')));

    if (path.attributes['stroke'] != 'none') {
      expect(path.attributes['vector-effect'], 'non-scaling-stroke');
    }
  }
}

/// The ink [element] draws behind its content, in painting order.
List<html.Element> inkOf(html.Element element) => [
  for (final child in element.children)
    if (child.classes.contains('skribble-ink')) child,
];

/// The heavier pass of a frame's line, without the ink's nested elements.
html.Element outlineOf(html.Element ink) =>
    single(ink, '.skribble-ink-outline:not(.skribble-ink-repeat)');

/// Every stroke of the heavier pass of [ink], in drawing order.
List<String> strokesOf(html.Element ink) => [
  for (final stroke in outlineOf(ink).querySelectorAll('path, line'))
    stroke.outerHtml,
];

/// Asserts that [svg] is a decorative frame that measures its corners in
/// pixels, so it has no canvas to stretch.
void expectInkFrame(html.Element svg) {
  expect(svg.localName, 'svg');
  expect(svg.classes, contains('skribble-ink'));
  expect(svg.attributes['aria-hidden'], 'true');
  expect(svg.attributes['focusable'], 'false');
  expect(svg.attributes, isNot(contains('viewBox')));
  expect(svg.attributes, isNot(contains('preserveAspectRatio')));
  expect(svg.querySelectorAll('.skribble-ink-outline'), hasLength(2));

  final heavy = outlineOf(svg);
  expect(heavy.querySelectorAll('path'), hasLength(4), reason: 'corners');
  expect(heavy.querySelectorAll('line'), hasLength(10), reason: 'edges');
  for (final stroke in svg.querySelectorAll('path, line')) {
    expect(stroke.attributes['pathLength'], '1', reason: 'draws on');
  }
}

/// How far the line of a frame reaches in from the edges of its element, in
/// pixels at any size, as `(x, y)`.
///
/// Every number is an end or control point, and a cubic stays inside its
/// control points, so this bounds the drawn line.
(double, double) frameReach(html.Element svg) {
  var x = 0.0;
  var y = 0.0;
  double pixels(html.Element stroke, String name) =>
      double.parse(stroke.attributes[name]!).abs();

  for (final line in svg.querySelectorAll('line')) {
    // Only the direction a stroke runs in has a percentage.
    final upright = [
      line.attributes['y1']!,
      line.attributes['y2']!,
    ].any((value) => value.endsWith('%'));
    if (upright) {
      x = [x, pixels(line, 'x1'), pixels(line, 'x2')].reduce(math.max);
    } else {
      y = [y, pixels(line, 'y1'), pixels(line, 'y2')].reduce(math.max);
    }
  }
  for (final corner in svg.querySelectorAll('path')) {
    final numbers = RegExp(r'-?\d+(?:\.\d+)?')
        .allMatches(corner.attributes['d']!)
        .map((match) => double.parse(match[0]!).abs())
        .toList();
    for (var i = 0; i + 1 < numbers.length; i += 2) {
      final [fromSide, fromEdge] = numbers.sublist(i, i + 2);
      if (fromSide < fromEdge) {
        x = math.max(x, fromSide);
      } else {
        y = math.max(y, fromEdge);
      }
    }
  }

  return (x, y);
}

/// Expands the compact path data the components write (relative commands,
/// implicit repeats, see `compactSvgPath`) into absolute `M`, `L`, `C`, and
/// `Z` commands with explicit separators, so tests can read coordinates.
String absolutePath(String data) {
  final tokens = RegExp(r'[MmLlCcZz]|-?(?:\d+\.?\d*|\.\d+)')
      .allMatches(data)
      .map((match) => match[0]!)
      .toList();
  const arity = {'M': 2, 'L': 2, 'C': 6, 'Z': 0};
  final out = StringBuffer();
  var x = 0.0;
  var y = 0.0;
  var startX = 0.0;
  var startY = 0.0;
  String? command;
  var i = 0;
  String n(double value) {
    final text = value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    return text == '-0' ? '0' : text;
  }

  while (i < tokens.length) {
    if (RegExp('[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    final kind = command!.toUpperCase();
    final relative = command != kind;
    if (kind == 'Z') {
      out.write('Z');
      x = startX;
      y = startY;
      continue;
    }
    final args = [
      for (var k = 0; k < arity[kind]!; k++) double.parse(tokens[i + k]),
    ];
    i += arity[kind]!;
    final points = <String>[];
    for (var k = 0; k < args.length; k += 2) {
      final px = relative ? x + args[k] : args[k];
      final py = relative ? y + args[k + 1] : args[k + 1];
      points.add('${n(px)} ${n(py)}');
      if (k == args.length - 2) {
        x = px;
        y = py;
      }
    }
    out.write('$kind${points.join(' ')}');
    if (kind == 'M') {
      startX = x;
      startY = y;
      command = relative ? 'l' : 'L';
    }
  }
  return out.toString();
}
