import 'dart:convert';

import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' as parser;
import 'package:jaspr/server.dart';
import 'package:skribble_site/skribble_site.dart';
import 'package:skribble_site/src/controls.dart';
import 'package:skribble_site/src/ink.dart';
import 'package:skribble_site/src/install_command.dart';
import 'package:skribble_site/src/meadow.dart';
import 'package:skribble_site/src/section_art.dart';
import 'package:test/test.dart';

/// The spring scenery and the hand-drawn pieces that go with it.
Future<html.Document> _render(Component page) async {
  final response = await renderComponent(page);

  return parser.parse(utf8.decode(response.body));
}

void main() {
  setUpAll(Jaspr.initializeApp);

  group('scenery', () {
    test('grows the same meadow from the same seed', () async {
      Future<String> grow(int seed) async =>
          (await _render(Meadow(seed: seed))).body!.innerHtml;

      expect(await grow(3), await grow(3));
      expect(await grow(3), isNot(await grow(4)));
    });

    test('raises a sun only where it is asked for', () async {
      final plain = await _render(const Meadow(seed: 3));
      final sunny = await _render(const Meadow(seed: 3, sun: true));

      expect(plain.querySelectorAll('path.sun'), isEmpty);
      expect(sunny.querySelectorAll('path.sun'), isNotEmpty);
    });

    test('takes every colour from the theme', () async {
      final meadow = await _render(const Meadow(seed: 3, sun: true));

      expect(meadow.body!.innerHtml, isNot(contains(RegExp('#[0-9a-f]{6}'))));
    });

    test('is hidden from assistive technology', () async {
      final page = await _render(
        const Component.fragment([
          Meadow(seed: 3, sun: true),
          SkyScenery(classes: 'sky-scenery'),
        ]),
      );

      for (final svg in page.querySelectorAll('svg')) {
        html.Element? node = svg;
        while (node != null && node.attributes['aria-hidden'] != 'true') {
          node = node.parent;
        }
        expect(node, isNotNull, reason: svg.className);
      }
    });

    test('hangs clouds for the day and stars for the night', () async {
      final sky = await _render(const SkyScenery(classes: 'sky-scenery'));

      expect(sky.querySelectorAll('.cloud'), hasLength(3));
      expect(sky.querySelectorAll('.star'), hasLength(7));
    });
  });

  group('landing page', () {
    late html.Document page;

    setUpAll(() async {
      page = await _render(
        LandingPage(
          config: const SiteConfig(),
          assets: loadSiteAssets(findWorkspaceRoot()),
        ),
      );
    });

    test('draws each section picture once', () {
      final drawn = page
          .querySelectorAll('svg.section-art')
          .map((svg) => svg.classes.last)
          .toList();

      expect(drawn, unorderedEquals(drawn.toSet()));
      expect(
        drawn,
        everyElement(
          isIn([
            for (final art in SectionArt.values) 'section-art--${art.name}',
          ]),
        ),
      );
      expect(page.querySelectorAll('svg.card-art'), hasLength(3));
    });

    test('opens on a meadow and ends on one', () {
      expect(page.querySelector('.spring--hero svg'), isNotNull);
      final footer = page.querySelector('.site-footer')!;
      expect(footer.children.first.localName, isNot('h2'));
      expect(footer.querySelectorAll('.footer-ground a'), isNotEmpty);
    });

    test('names each tab once and marks the open one', () {
      final tabs = page.querySelectorAll('.tab');

      expect(tabs.map((tab) => tab.text.trim()), ['Sketch', 'Ink', 'Colour']);
      expect(page.querySelectorAll('.tab-marker'), hasLength(tabs.length));
      expect(page.querySelectorAll('.tab input[checked]'), hasLength(1));
    });

    test('magnifies each pen’s own line', () {
      expect(page.querySelectorAll('.pen-lens'), hasLength(3));
    });
  });

  group('InstallCommand', () {
    test('offers its command to copy', () async {
      final strip = await _render(
        const InstallCommand(command: 'flutter pub add skribble_charts'),
      );

      expect(
        strip.querySelector('.install-code')!.text,
        'flutter pub add skribble_charts',
      );
      expect(
        strip.querySelector('button')!.attributes['data-copy'],
        'flutter pub add skribble_charts',
      );
      expect(
        strip.querySelector('.install-prompt')!.attributes['aria-hidden'],
        'true',
      );
    });

    test('follows the type tester only when asked', () async {
      final plain = await _render(const InstallCommand());
      final follower = await _render(const InstallCommand(followsFont: true));

      expect(plain.querySelector('[data-font-install]'), isNull);
      expect(
        follower.querySelector('[data-font-install]')!.attributes['aria-live'],
        'polite',
      );
    });
  });

  group('controls', () {
    test('ticks with two strokes that meet', () {
      final ops = roughTick(size: 100).sets.single.ops;

      expect(ops, hasLength(3));
      // Down to the elbow, then up past where it began.
      expect(ops[1].data.last.y, greaterThan(ops[0].data.last.y));
      expect(ops[2].data.last.y, lessThan(ops[0].data.last.y));
    });

    test('gives night paper a slider knob and a card edge of its own', () {
      for (final draw in [sliderThumbDataUri, sheetFrameDataUri]) {
        final (day, night) = (draw(), draw(night: true));
        expect(day, startsWith('url("data:image/svg+xml,'));
        expect(night, isNot(day));
      }
      expect(
        Uri.decodeComponent(sliderThumbDataUri(night: true)),
        contains('fill="#181232"'),
      );
    });
  });
}
