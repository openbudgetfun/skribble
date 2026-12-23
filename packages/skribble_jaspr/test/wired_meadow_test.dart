import 'package:html/dom.dart' as html;
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_test/server_test.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';
import 'package:skribble_jaspr/src/meadow_scene.dart';

import 'helpers/css.dart';
import 'helpers/render.dart';

/// Where [element] is moved to by its `transform`.
MeadowPoint _placeOf(html.Element element) {
  final match = RegExp(
    r'translate\((-?[\d.]+) (-?[\d.]+)\)',
  ).firstMatch(element.attributes['transform']!)!;
  return (x: double.parse(match[1]!), y: double.parse(match[2]!));
}

void main() {
  group('WiredMeadow', () {
    testServer('stands its words in the sky, over hidden scenery', (
      tester,
    ) async {
      final body = await renderBody(
        tester,
        const WiredMeadow(
          classes: 'hero',
          child: Component.element(
            tag: 'h1',
            children: [Component.text('Good morning')],
          ),
        ),
      );
      final meadow = single(body, '.skribble-meadow');

      expect(meadow.classes, contains('hero'));
      expect(single(meadow, '.skribble-meadow__sky > h1').text, 'Good morning');
      expect(meadow.text.trim(), 'Good morning');
      expect(
        single(meadow, '.skribble-meadow__scene').attributes['aria-hidden'],
        'true',
      );
      // Its frame keeps round corners at any width.
      expectInkFrame(inkOf(meadow).single);
      // The hills start under the last line of the words, never behind it.
      expect(
        ruleFor(skribbleCss, '.skribble-meadow__sky')['padding'],
        endsWith('var(--_hills)'),
      );
      expect(
        ruleFor(skribbleCss, '.skribble-hills')['height'],
        'var(--_hills)',
      );
    });

    testServer('draws bare hills for the foot of a page', (tester) async {
      final body = await renderBody(
        tester,
        const WiredMeadow.hills(seed: 4, classes: 'foot'),
      );
      final hills = single(body, 'svg');

      expect(hills.classes, containsAll(['skribble-hills', 'foot']));
      expect(hills.attributes['aria-hidden'], 'true');
      expect(hills.attributes['focusable'], 'false');
      expect(hills.attributes['viewBox'], '0 0 1600 210');
      // A narrow page crops the sides, so nothing on the hills is squashed.
      expect(hills.attributes['preserveAspectRatio'], 'xMidYMax slice');
      expect(body.querySelectorAll('.skribble-meadow'), isEmpty);
      expect(body.querySelectorAll('.skribble-hill'), hasLength(3));
      expect(body.querySelectorAll('.skribble-sun'), isEmpty);
    });

    testServer('grows the same meadow from the same seed', (tester) async {
      Future<String> meadow(int seed) => renderMarkup(
        tester,
        WiredMeadow(
          seed: seed,
          rabbit: true,
          rainbow: true,
          trees: 3,
          child: const Component.text('Hello'),
        ),
      );

      expect(await meadow(7), await meadow(7));
      expect(await meadow(7), isNot(await meadow(8)));
    });

    testServer('draws a sun and a moon, one for each time of day', (
      tester,
    ) async {
      final body = await renderBody(
        tester,
        const WiredMeadow(child: Component.text('Hello')),
      );

      expect(
        body.querySelectorAll('.skribble-by-day .skribble-sun'),
        hasLength(1),
      );
      expect(
        body.querySelectorAll('.skribble-by-night .skribble-sun'),
        hasLength(1),
      );
      expect(
        body.querySelectorAll('.skribble-by-night .skribble-firefly'),
        hasLength(14),
      );
      expect(
        body.querySelectorAll('.skribble-by-day .skribble-feelers'),
        hasLength(1),
      );

      final overcast = await renderBody(
        tester,
        const WiredMeadow(sun: false, child: Component.text('Hello')),
      );
      expect(overcast.querySelectorAll('.skribble-sun'), isEmpty);
    });

    testServer('adds a rabbit, a rainbow, and trees when asked', (
      tester,
    ) async {
      final plain = await renderBody(
        tester,
        const WiredMeadow.hills(seed: 3),
      );
      final full = await renderBody(
        tester,
        const WiredMeadow.hills(seed: 3, rabbit: true, rainbow: true, trees: 2),
      );

      for (final (selector, count) in [
        ('.skribble-rabbit', 1),
        ('.skribble-bow', 3),
        ('.skribble-tree', 2),
      ]) {
        expect(plain.querySelectorAll(selector), isEmpty, reason: selector);
        expect(
          full.querySelectorAll(selector),
          hasLength(count),
          reason: selector,
        );
      }
      // The rainbow stands behind the same hills and flowers.
      final behind = MeadowScene(3, rainbow: true);
      final without = MeadowScene(3);
      expect(behind.ridges, without.ridges);
      expect(behind.nearFlowers, without.nearFlowers);
    });

    testServer('takes its colours from the page alone', (tester) async {
      final markup = await renderMarkup(
        tester,
        const WiredMeadow(
          rabbit: true,
          rainbow: true,
          trees: 3,
          child: Component.text('Hello'),
        ),
      );

      expect(markup, isNot(contains(RegExp('#[0-9a-fA-F]{3,8}'))));
      final colours = ruleFor(
        skribbleCss,
        '.skribble-meadow,\n.skribble-hills',
      );
      for (final (name, wash) in [
        ('blue', 2),
        ('grass', 4),
        ('violet', 5),
        ('sun', 3),
      ]) {
        expect(
          colours.values,
          contains('var(--skribble-meadow-$name, var(--skribble-wash-$wash))'),
        );
      }
    });

    testServer('stays light enough for every page', (tester) async {
      for (var seed = 1; seed <= 12; seed++) {
        final markup = await renderMarkup(
          tester,
          WiredMeadow.hills(
            seed: seed,
            sun: true,
            rabbit: true,
            rainbow: true,
            trees: 3,
          ),
        );
        expect(markup.length, lessThan(64 * 1024), reason: 'seed $seed');
      }
    });

    testServer('leaves a small panel and long words alone', (tester) async {
      final body = await renderBody(
        tester,
        WiredMeadow(child: Component.text('Long ' * 200)),
      );

      expect(body.querySelectorAll('.skribble-meadow'), hasLength(1));
      expect(body.querySelectorAll('[style*="height"]'), isEmpty);
    });
  });

  group('MeadowScene', () {
    test('keeps flowers off the sun, the rabbit, and the clearing', () {
      for (var seed = 1; seed <= 60; seed++) {
        final scene = MeadowScene(
          seed,
          sun: true,
          rabbit: true,
          clearing: (.1, .3),
        );
        for (final flower in [...scene.middleFlowers, ...scene.nearFlowers]) {
          expect((flower.x - 930).abs(), greaterThan(70), reason: '$seed');
          expect((flower.x - 700).abs(), greaterThan(78), reason: '$seed');
          expect(
            flower.x < 160 || flower.x > 480,
            isTrue,
            reason: 'seed $seed grows a flower at ${flower.x}',
          );
        }
      }
    });

    test('stands its flowers inside the sheet and rooted in the hills', () {
      for (var seed = 1; seed <= 60; seed++) {
        final scene = MeadowScene(seed);
        expect(scene.nearFlowers.length, greaterThan(6), reason: '$seed');
        for (final flower in scene.nearFlowers) {
          expect(flower.x, inInclusiveRange(0, MeadowScene.width));
          expect(flower.y, lessThan(MeadowScene.height));
          expect(
            flower.y - 100 * flower.scale,
            greaterThan(0),
            reason: 'seed $seed cuts a flower off at the top',
          );
        }
        for (final daisy in scene.daisies) {
          expect(daisy.y, lessThanOrEqualTo(MeadowScene.height - 10));
        }
      }
    });

    test('flies the butterfly clear of the rainbow and the sun', () {
      for (var seed = 1; seed <= 60; seed++) {
        final scene = MeadowScene(seed, sun: true, rainbow: true);
        final bow = scene.bow!;
        // The rainbow is 133 wide either side of its middle.
        expect(
          scene.butterfly.x,
          greaterThan(bow.x + 133 + 16),
          reason: 'seed $seed',
        );
        expect(
          scene.butterfly.x,
          lessThan(MeadowScene.light.x - 81),
          reason: 'seed $seed',
        );
      }
    });

    test('grows up to three trees, each on its own spot', () {
      expect(MeadowScene(2).blossomTrees, isEmpty);
      final trees = MeadowScene(2, trees: 3).blossomTrees;
      expect(trees.map((tree) => tree.x), [1095, 300, 1420]);
      expect(MeadowScene(2, trees: 9).blossomTrees, hasLength(3));
    });

    testServer('seats the rabbit on the near hill', (tester) async {
      final body = await renderBody(
        tester,
        const WiredMeadow.hills(seed: 6, rabbit: true),
      );
      final rabbit = _placeOf(single(body, '.skribble-rabbit'));

      expect(rabbit.x, 700);
      expect(rabbit.y, inInclusiveRange(150, MeadowScene.height));
    });
  });
}
