import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/skribble_test_support.dart';

/// Performance regression gates for the rough geometry cache.
///
/// Every test counts how often the rough pipeline actually runs, through
/// [RoughGenerationCounter]. A rebuild that re-runs geometry generation for
/// unchanged, equal-valued inputs is a caching regression that turns every
/// parent rebuild into generator + filler + ink-sampling work.
void main() {
  group('WiredCanvas geometry caching', () {
    testWidgets(
      'an ancestor rebuild with an equal inline painter reuses geometry',
      (tester) async {
        RoughGenerationCounter.reset();
        await pumpWired(
          tester,
          Center(
            child: SizedBox(
              width: 200,
              height: 100,
              child: WiredCanvas(
                painter: WiredRectangleBase(fillColor: Colors.amber),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
        );
        expect(RoughGenerationCounter.generations, 1);

        // A parent rebuilding with a fresh but equal-valued painter instance is
        // the common case: widgets construct painters inline in build.
        await pumpWired(
          tester,
          Center(
            child: SizedBox(
              width: 200,
              height: 100,
              child: WiredCanvas(
                painter: WiredRectangleBase(fillColor: Colors.amber),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
        );
        expect(
          RoughGenerationCounter.generations,
          1,
          reason: 'an equal-valued painter must not regenerate geometry',
        );

        // A changed value really does redraw.
        await pumpWired(
          tester,
          Center(
            child: SizedBox(
              width: 200,
              height: 100,
              child: WiredCanvas(
                painter: WiredRectangleBase(fillColor: Colors.blue),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
        );
        expect(RoughGenerationCounter.generations, 2);
      },
    );

    testWidgets('equal painters compare equal across every shape kind', (
      tester,
    ) async {
      const rectangle = WiredRectangleBase(leftIndent: 2, strokeWidth: 3);
      const rectangleAgain = WiredRectangleBase(leftIndent: 2, strokeWidth: 3);
      const line = WiredLineBase(x1: 0, y1: 0, x2: 10, y2: 10);
      const circle = WiredCircleBase(diameterRatio: 0.7);
      const rounded = WiredRoundedRectangleBase();
      const triangle = WiredInvertedTriangleBase();
      const roundedOther = WiredRoundedRectangleBase(
        borderRadius: BorderRadius.zero,
      );

      expect(rectangle, rectangleAgain);
      expect(rectangle.hashCode, rectangleAgain.hashCode);
      expect(rectangle, isNot(const WiredRectangleBase(leftIndent: 3)));

      expect(line, const WiredLineBase(x1: 0, y1: 0, x2: 10, y2: 10));
      expect(
        line.hashCode,
        const WiredLineBase(x1: 0, y1: 0, x2: 10, y2: 10).hashCode,
      );
      expect(line, isNot(const WiredLineBase(x1: 0, y1: 0, x2: 11, y2: 10)));

      expect(circle, const WiredCircleBase(diameterRatio: 0.7));
      expect(
        circle.hashCode,
        const WiredCircleBase(diameterRatio: 0.7).hashCode,
      );
      expect(circle, isNot(const WiredCircleBase(diameterRatio: 0.6)));

      expect(rounded, const WiredRoundedRectangleBase());
      expect(rounded.hashCode, const WiredRoundedRectangleBase().hashCode);
      expect(rounded, isNot(roundedOther));

      expect(triangle, const WiredInvertedTriangleBase());
      expect(triangle.hashCode, const WiredInvertedTriangleBase().hashCode);
      expect(triangle, isNot(const WiredInvertedTriangleBase(strokeWidth: 4)));

      // Different kinds never compare equal, whatever their fields.
      expect(rounded, isNot(const WiredRectangleBase()));
      expect(circle, isNot(rectangle));
    });

    testWidgets(
      'a stable seed redraws nothing on rebuild, and different seeds vary the hand',
      (tester) async {
        RoughGenerationCounter.reset();
        Widget card(int? seed) => Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: WiredCard(seed: seed, child: const SizedBox()),
          ),
        );

        await pumpWired(tester, card(7));
        final firstGeneration = RoughGenerationCounter.generations;
        expect(firstGeneration, greaterThan(0));

        await pumpWired(tester, card(7));
        expect(
          RoughGenerationCounter.generations,
          firstGeneration,
          reason: 'the same seed must keep its prepared geometry',
        );

        await pumpWired(tester, card(9));
        expect(
          RoughGenerationCounter.generations,
          greaterThan(firstGeneration),
          reason: 'a new seed must redraw the shape',
        );
      },
    );
  });

  group('doodles and the logo', () {
    testWidgets('an ancestor rebuild redraws no doodle or logo geometry', (
      tester,
    ) async {
      // Fresh, equal-valued widgets each pump, as a parent's build makes.
      Widget page() => Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          // A const list would hand back the same widgets and skip the
          // rebuild under test.
          // ignore: prefer_const_literals_to_create_immutables
          children: [
            WiredDoodle(kind: WiredDoodleKind.butterfly, seed: 3),
            WiredDoodle(
              kind: WiredDoodleKind.heart,
              fillColor: const Color(0xFFF6DFD5),
            ),
            WiredLogo(),
          ],
        ),
      );
      RoughGenerationCounter.reset();
      await pumpWired(tester, page());
      final settled = RoughGenerationCounter.generations;
      expect(settled, greaterThan(0));

      await pumpWired(tester, page());
      await pumpWired(tester, page());
      expect(
        RoughGenerationCounter.generations,
        settled,
        reason: 'an unchanged doodle must keep its prepared ink',
      );

      await pumpWired(
        tester,
        const Center(
          child: WiredDoodle(kind: WiredDoodleKind.butterfly, seed: 4),
        ),
      );
      expect(
        RoughGenerationCounter.generations,
        greaterThan(settled),
        reason: 'a new seed must redraw the doodle',
      );
    });
  });

  group('WiredToggle animation', () {
    testWidgets('the thumb travel regenerates no rough geometry', (
      tester,
    ) async {
      RoughGenerationCounter.reset();
      await pumpWired(tester, WiredToggle(value: false, onChanged: (v) {}));

      // Track and thumb are each prepared once.
      final settled = RoughGenerationCounter.generations;
      expect(settled, 2);

      await tapWired(tester, findWired<WiredToggle>());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      await tester.pumpAndSettle();

      expect(
        RoughGenerationCounter.generations,
        settled,
        reason:
            'the 250 ms thumb travel must reposition painted geometry, '
            'not regenerate it every frame',
      );
    });
  });

  group('RoughBoxDecoration caching', () {
    testWidgets(
      'rebuilding buttons and controls with inline fillers generates no new rough shapes',
      (tester) async {
        Widget controls() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WiredFilledButton(
              seed: 5101,
              onPressed: () {},
              child: const Text('Save'),
            ),
            WiredElevatedButton(
              seed: 5102,
              onPressed: () {},
              child: const Text('Elevated'),
            ),
            WiredFloatingActionButton(
              icon: Icons.add,
              onPressed: () {},
            ),
            WiredSegmentedButton<int>(
              segments: const [
                WiredButtonSegment(value: 0, label: Text('One')),
                WiredButtonSegment(value: 1, label: Text('Two')),
              ],
              selected: const {0},
              onSelectionChanged: (_) {},
            ),
            const WiredSnackBarContent(child: Text('Saved')),
          ],
        );

        await pumpWired(tester, controls());
        await tester.pumpAndSettle();

        RoughGenerationCounter.reset();
        await pumpWired(tester, controls());
        await pumpWired(tester, controls());
        expect(
          RoughGenerationCounter.generations,
          0,
          reason:
              'inline SolidFiller/HachureFiller allocations must compare equal '
              'and reuse prepared decoration drawings across rebuilds',
        );
      },
    );

    testWidgets(
      'repeated equal decorations share one prepared drawing through the cache',
      (tester) async {
        RoughGenerationCounter.reset();
        await pumpWired(
          tester,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 6; i++)
                SizedBox(
                  width: 147,
                  height: 43,
                  child: WiredFilledButton(
                    seed: 5201,
                    onPressed: () {},
                    child: const Text('Go'),
                  ),
                ),
            ],
          ),
        );
        expect(
          RoughGenerationCounter.generations,
          1,
          reason: 'six identical buttons must share one cached RoughDrawing',
        );
      },
    );
  });

  group('WiredBoil caching', () {
    testWidgets('cycling through boil drawings prepares each drawing once', (
      tester,
    ) async {
      RoughGenerationCounter.reset();
      await pumpWired(
        tester,
        const Center(
          child: WiredBoil(
            framesPerSecond: 10,
            drawings: 3,
            child: SizedBox(
              width: 180,
              height: 80,
              child: WiredCanvas(
                seed: 5301,
                painter: WiredRectangleBase(),
                fillerType: RoughFilter.noFiller,
              ),
            ),
          ),
        ),
      );

      // Cycle across 15 boil ticks (5 full loops of the 3 drawings).
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(
        RoughGenerationCounter.generations,
        3,
        reason:
            'a 3-drawing WiredBoil must prepare 3 drawings total and recycle '
            'them instead of regenerating every frame',
      );
    });
  });

  group('WiredGlass and search magnifier caching', () {
    testWidgets(
      'rebuilding WiredGlass and WiredCupertinoSearchTextField reuses prepared drawings',
      (tester) async {
        Widget tree() => const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 240,
              height: 60,
              child: WiredGlass(
                variant: WiredGlassVariant.tinted,
                tint: Color(0x337FD4FF),
                child: Text('Glass'),
              ),
            ),
            SizedBox(
              width: 240,
              child: WiredCupertinoSearchTextField(),
            ),
          ],
        );

        await pumpWired(tester, tree());
        await tester.pumpAndSettle();

        RoughGenerationCounter.reset();
        await pumpWired(tester, tree());
        await pumpWired(tester, tree());
        expect(
          RoughGenerationCounter.generations,
          0,
          reason:
              'WiredGlassInkBase and the ink and magnifier of the field are '
              'prepared once and must not regenerate on rebuild or repaint',
        );
      },
    );
  });
}
