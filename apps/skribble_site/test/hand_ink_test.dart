import 'dart:convert';
import 'dart:io';

import 'package:html/parser.dart' as parser;
import 'package:jaspr/server.dart';
import 'package:skribble_site/src/band_edge.dart';
import 'package:skribble_site/src/band_visitor.dart';
import 'package:skribble_site/src/build.dart';
import 'package:skribble_site/src/hand_ink.dart';
import 'package:skribble_site/src/meadow.dart';
import 'package:test/test.dart';

/// The page's own drawings, redrawn by hand, and the edges of its bands.
Iterable<double> _numbers(String path) => RegExp(
  r'-?(?:\d+\.?\d*|\.\d+)',
).allMatches(path).map((match) => double.parse(match[0]!));

void main() {
  setUpAll(Jaspr.initializeApp);

  group('handInked', () {
    const square = '<path fill="red" d="M10 10H90V90H10Z"/>';

    test('draws the same markup the same way', () {
      expect(handInked(square), handInked(square));
      expect(
        handInked(square),
        isNot(handInked(square.replaceFirst('M10 10', 'M12 10'))),
      );
    });

    test('goes over a closed shape twice, and keeps its colour', () {
      final paths = parser
          .parseFragment(handInked(square))
          .querySelectorAll(
            'path',
          );
      expect(paths, hasLength(2));
      expect(paths.first.attributes['fill'], 'red');
      expect(paths.first.attributes['d'], endsWith('z'));
      expect(paths.last.className, 'again');
      expect(paths.last.attributes['d'], isNot(endsWith('z')));
    });

    test('goes round a tiny or fine shape once', () {
      for (final markup in [
        '<circle cx="5" cy="5" r="3"/>',
        '<path class="fine" d="M10 10H90V90H10Z"/>',
      ]) {
        final redrawn = handInked(markup);
        expect('<path'.allMatches(redrawn), hasLength(1), reason: markup);
        expect(redrawn, isNot(contains('again')));
      }
    });

    test('lays an open line down with a nib that swells', () {
      final nib = parser
          .parseFragment(handInked('<path d="M0 20L120 20"/>'))
          .querySelector('path')!;
      expect(nib.className, 'nib');
      // The outline of a stroke, and not its centre line.
      expect(nib.attributes['d'], endsWith('z'));
      final wide = handInked('<path d="M0 20L120 20"/>', width: 6);
      expect(wide, isNot(handInked('<path d="M0 20L120 20"/>')));
    });

    test('leaves a shape its own stroke', () {
      const band =
          '<path stroke="pink" stroke-width="4" d="M0 40Q60 0 120 40"/>';
      final redrawn = handInked(band);
      expect(redrawn, contains('stroke="pink"'));
      expect(redrawn, contains('stroke-width="4"'));
      expect('<path'.allMatches(redrawn), hasLength(1));
    });

    test('turns circles and ellipses into paths, near where they were', () {
      final redrawn = handInked(
        '<ellipse fill="sun" cx="50" cy="40" rx="30" ry="20"/>',
      );
      expect(redrawn, isNot(contains('<ellipse')));
      expect(redrawn, contains('fill="sun"'));
      final start = _numbers(
        RegExp('d="([^"]*)"').firstMatch(redrawn)![1]!,
      ).take(2).toList();
      expect(start.first, closeTo(20, 2.5));
      expect(start.last, closeTo(40, 2.5));
    });

    test('refuses a command it cannot read', () {
      expect(
        () => handInked('<path d="M0 0A5 5 0 0 1 10 10"/>'),
        throwsFormatException,
      );
    });
  });

  group('bandEdge', () {
    Future<String> edge(int seed, {bool foot = false}) async {
      final page = await renderComponent(bandEdge(seed, foot: foot));
      return parser.parse(utf8.decode(page.body)).body!.innerHtml;
    }

    test('cuts every section with its own hills', () async {
      expect(await edge(1), await edge(1));
      expect(await edge(1), isNot(await edge(2)));
      expect(await edge(1), isNot(await edge(1, foot: true)));
    });

    test('is scenery: silent, and stretched across the window', () async {
      final markup = parser.parseFragment(await edge(3, foot: true));
      final band = markup.querySelector('.band-edge')!;
      expect(band.attributes['aria-hidden'], 'true');
      expect(band.classes, contains('band-edge--foot'));
      expect(
        band.querySelector('svg')!.attributes['preserveAspectRatio'],
        'none',
      );
    });

    test('grows clumps of flowers in its dips, big beside small', () async {
      final place = RegExp(r'^translate\((\S+) (\S+)\) scale\((\S+)\)$');
      var clumps = 0;
      for (var seed = 0; seed < 12; seed++) {
        final markup = parser.parseFragment(await edge(seed));
        final flowers = [
          for (final flower in markup.querySelectorAll(
            '.band-flower:not(.band-flower--far)',
          ))
            place.firstMatch(flower.attributes['transform']!)!,
        ];
        for (final (i, flower) in flowers.indexed) {
          final [x, y, tall] = [
            for (final n in [1, 2, 3]) double.parse(flower.group(n)!),
          ];
          expect(x, inInclusiveRange(0, 1600), reason: 'seed $seed');
          // Rooted on the edge itself, which is 44 pixels high.
          expect(y, inInclusiveRange(-4, 40), reason: 'seed $seed');
          // The meadow's flowers are 100 units tall.
          expect(tall * 100, inInclusiveRange(26, 56), reason: 'seed $seed');
          if (i == 0) continue;
          final before = flowers[i - 1];
          final apart = (x - double.parse(before.group(1)!)).abs();
          if (apart > 80) continue;
          clumps++;
          expect(tall, isNot(double.parse(before.group(3)!)));
          expect(apart, greaterThan(18), reason: 'seed $seed');
        }
      }
      expect(clumps, greaterThan(12));
    });

    test('has fireflies, for the stylesheet to light at night', () async {
      for (var seed = 0; seed < 12; seed++) {
        final markup = parser.parseFragment(await edge(seed));
        final places = [
          for (final fly in markup.querySelectorAll('.band-fly'))
            double.parse(fly.attributes['cx']!),
        ];
        expect(places.length, greaterThan(7), reason: 'seed $seed');
        for (final (i, x) in places.indexed.skip(1)) {
          expect(x - places[i - 1], lessThanOrEqualTo(190));
        }
      }
    });

    test('always plants a clump where a phone can see it', () async {
      final place = RegExp(r'^translate\((\S+) ');
      for (var seed = 0; seed < 12; seed++) {
        for (final foot in [false, true]) {
          final markup = parser.parseFragment(await edge(seed, foot: foot));
          final places = [
            for (final flower in markup.querySelectorAll('.band-flower'))
              double.parse(
                place.firstMatch(flower.attributes['transform']!)!.group(1)!,
              ),
          ];
          // The middle 360 pixels, and never a flower cut in half by its side.
          expect(
            places.where((x) => (x - 800).abs() < 158),
            isNotEmpty,
            reason: 'seed $seed, foot $foot',
          );
          expect(
            places.where(
              (x) => (x - 800).abs() >= 158 && (x - 800).abs() <= 232,
            ),
            isEmpty,
            reason: 'seed $seed, foot $foot',
          );
        }
      }
    });

    test('lays a lawn behind the ridge, with small flowers on it', () async {
      final place = RegExp(r'^translate\(\S+ (\S+)\) scale\((\S+)\)$');
      for (var seed = 0; seed < 12; seed++) {
        final markup = parser.parseFragment(await edge(seed));
        final paths = [
          for (final path in markup.querySelectorAll('svg > *'))
            path.classes.join(),
        ];
        expect(paths.indexOf('band-lawn'), lessThan(paths.indexOf('band-ink')));
        expect(
          paths.indexOf('band-hill'),
          lessThan(paths.indexOf('band-lawn')),
        );
        // Neither reaches down to the ridge it rises behind.
        for (final name in ['hill', 'lawn']) {
          final land = markup.querySelector('.band-$name')!.attributes['d']!;
          final start = RegExp(r'^M0 (\S+?)C').firstMatch(land)!.group(1)!;
          expect(double.parse(start), lessThan(0), reason: name);
        }
        final far = markup.querySelectorAll('.band-flower--far');
        expect(far.length, greaterThan(4), reason: 'seed $seed');
        for (final flower in far) {
          final at = place.firstMatch(flower.attributes['transform']!)!;
          expect(double.parse(at.group(1)!), inInclusiveRange(-20, 6));
          expect(double.parse(at.group(2)!), inInclusiveRange(.16, .24));
        }
      }
    });

    test("plants the hero's own flowers, drawn once for the page", () async {
      final blooms = parser.parseFragment(
        utf8.decode((await renderComponent(const MeadowBlooms())).body),
      );
      final drawn = {
        for (final bloom in blooms.querySelectorAll('defs > .bloom'))
          '#${bloom.id}',
      };
      expect(drawn, hasLength(bloomKinds));
      for (final bloom in blooms.querySelectorAll('.bloom')) {
        expect(bloom.querySelector('.stem'), isNotNull);
        expect(bloom.querySelector('.leaf'), isNotNull);
        expect(bloom.querySelector('.petals'), isNotNull);
      }
      final markup = parser.parseFragment(await edge(4));
      final planted = markup.querySelectorAll('use.band-flower');
      expect(planted, isNotEmpty);
      for (final flower in planted) {
        expect(drawn, contains(flower.attributes['href']));
        expect(flower.attributes['style'], startsWith('--p:var(--'));
      }
    });

    test('roots its flowers in the lawn, not in the next section', () async {
      final place = RegExp(r'^translate\((\S+) (\S+)\)');
      for (var seed = 0; seed < 12; seed++) {
        final markup = parser.parseFragment(await edge(seed));
        final ridge = markup.querySelector('.band-fill')!.attributes['d']!;
        for (final flower in markup.querySelectorAll(
          '.band-flower:not(.band-flower--far)',
        )) {
          final at = place.firstMatch(flower.attributes['transform']!)!;
          final [x, y] = [
            for (final n in [1, 2]) double.parse(at.group(n)!),
          ];
          expect(y, lessThan(_ridgeAt(ridge, x)), reason: 'seed $seed');
        }
      }
    });

    test('makes room for whoever is out on its lawn', () async {
      final place = RegExp(r'^translate\((\S+) ');
      for (final visitor in BandVisitor.values) {
        final (from, to) = visitor.room;
        expect(from, greaterThan(0));
        expect(to, lessThan(1600));
        for (var seed = 0; seed < 12; seed++) {
          final page = await renderComponent(bandEdge(seed, visitor: visitor));
          final markup = parser.parse(utf8.decode(page.body));
          expect(markup.querySelectorAll('.band-visitor'), hasLength(1));
          for (final flower in markup.querySelectorAll('.band-flower')) {
            final x = double.parse(
              place.firstMatch(flower.attributes['transform']!)!.group(1)!,
            );
            expect(x > from && x < to, isFalse, reason: '$visitor, $seed');
          }
        }
      }
      // A phone shows the middle 360 pixels.
      for (final visitor in BandVisitor.values) {
        if (visitor == BandVisitor.fence) continue;
        expect(visitor.room.$1, greaterThan(620), reason: '$visitor');
        expect(visitor.room.$2, lessThan(980), reason: '$visitor');
      }
    });

    test('inks the ridge it fills, from one side to the other', () async {
      for (var seed = 0; seed < 12; seed++) {
        final markup = parser.parseFragment(await edge(seed));
        final fill = markup.querySelector('.band-fill')!.attributes['d']!;
        final ink = markup.querySelector('.band-ink')!.attributes['d']!;
        final ridge = fill.substring(0, fill.indexOf('V'));
        expect(ink, startsWith(ridge), reason: 'seed $seed');
        expect(ridge, startsWith('M0 '));
        expect(ridge, contains(' 1600 '));
      }
    });
  });

  group('resolveEmoji', () {
    test('thins its line with the nib it is given', () {
      final root = Directory.current.parent.parent;
      final full = resolveEmoji(root, 'fox');
      final fine = resolveEmoji(root, 'fox', nib: .5);
      expect(fine, isNot(full));
    });
  });
}

/// How far down [ridge], a path of level-ended cubics, is at [x].
double _ridgeAt(String ridge, double x) {
  final start = RegExp(r'^M0 ([-.\d]+)').firstMatch(ridge)!;
  var (fromX, from) = (0.0, double.parse(start.group(1)!));
  for (final roll in RegExp(
    r'C[-.\d]+ [-.\d]+ [-.\d]+ [-.\d]+ ([-.\d]+) ([-.\d]+)',
  ).allMatches(ridge)) {
    final (toX, to) = (
      double.parse(roll.group(1)!),
      double.parse(roll.group(2)!),
    );
    if (x <= toX) {
      final u = (x - fromX) / (toX - fromX);
      return from + (to - from) * u * u * (3 - 2 * u);
    }
    (fromX, from) = (toX, to);
  }
  return from;
}
