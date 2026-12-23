import 'dart:convert';
import 'dart:io';

import 'package:html/parser.dart' as parser;
import 'package:jaspr/server.dart';
import 'package:skribble_site/src/band_edge.dart';
import 'package:skribble_site/src/build.dart';
import 'package:skribble_site/src/hand_ink.dart';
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
          for (final flower in markup.querySelectorAll('.band-flower'))
            place.firstMatch(flower.attributes['transform']!)!,
        ];
        for (final (i, flower) in flowers.indexed) {
          final [x, y, tall] = [
            for (final n in [1, 2, 3]) double.parse(flower.group(n)!),
          ];
          expect(x, inInclusiveRange(0, 1600), reason: 'seed $seed');
          // Rooted on the edge itself, which is 44 pixels high.
          expect(y, inInclusiveRange(4, 44), reason: 'seed $seed');
          expect(tall, inInclusiveRange(1, 2.4), reason: 'seed $seed');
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
