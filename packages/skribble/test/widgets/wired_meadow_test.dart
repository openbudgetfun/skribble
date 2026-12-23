import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';
import '../helpers/semantics.dart';

const Duration _still = Duration.zero;
const _size = Size(320, 240);

Finder get _meadow => find.byType(WiredMeadow);

/// The sunny colourway's night theme.
final WiredThemeData _night = WiredThemeData.colorway(
  WiredColorway.sunny,
  brightness: Brightness.dark,
);

void main() {
  group('WiredMeadow', () {
    testWidgets('fills its width at least as tall as asked', (tester) async {
      await pumpWired(tester, const WiredMeadow(), surfaceSize: _size);
      await tester.pumpAndSettle();
      expect(tester.getSize(_meadow), const Size(320, 180));

      await pumpWired(
        tester,
        const WiredMeadow(height: 120, groundHeight: 40),
        surfaceSize: _size,
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(_meadow), const Size(320, 120));
      expect(tester.takeException(), isNull);
    });

    testWidgets('grows to keep its child in the sky, above the hills', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const WiredMeadow(child: SizedBox(key: Key('tall'), height: 200)),
        surfaceSize: const Size(320, 500),
      );
      await tester.pumpAndSettle();
      final meadow = tester.getRect(_meadow);
      final child = tester.getRect(find.byKey(const Key('tall')));
      expect(meadow.height, greaterThan(200 + 84));
      expect(child.bottom, lessThan(meadow.bottom - 84));
      expect(child.top, meadow.top + 16);
    });

    testWidgets('has a blue sky by day and a deep one at night', (
      tester,
    ) async {
      Future<Color> skyAt(WiredThemeData theme) async {
        final pixels = await paintWired(
          tester,
          const WiredMeadow(
            clouds: false,
            visitors: false,
            duration: _still,
          ),
          theme: theme,
          surfaceSize: _size,
        );
        return pixels.at(tester.getTopLeft(_meadow) + const Offset(40, 30));
      }

      final day = await skyAt(WiredThemeData());
      expect(day.computeLuminance(), greaterThan(.5));
      expect(day.b, greaterThan(day.r));

      final night = await skyAt(_night);
      expect(night.computeLuminance(), lessThan(.1));
    });

    testWidgets('has a yellow sun and green grass in every colourway', (
      tester,
    ) async {
      for (final way in WiredColorway.values) {
        if (way == WiredColorway.quiet) continue;
        final pixels = await paintWired(
          tester,
          const WiredMeadow(
            clouds: false,
            visitors: false,
            flowerDensity: 0,
            duration: _still,
          ),
          theme: WiredThemeData.colorway(way),
          surfaceSize: _size,
        );
        final box = tester.getRect(_meadow);
        expect(
          pixels.boundsOf(WiredPalette.sunshine, within: box),
          isNotNull,
          reason: way.name,
        );
        // Olive is as red as it is green.
        final grass = pixels.at(box.bottomLeft + const Offset(60, -8));
        expect(grass.g - grass.r, greaterThan(.25), reason: way.name);
      }
    });

    testWidgets('has greener leaves than its grass in the quiet colourway', (
      tester,
    ) async {
      final theme = WiredThemeData.colorway(WiredColorway.quiet);
      final pixels = await paintWired(
        tester,
        const WiredMeadow(
          landmark: WiredMeadowLandmark.pines,
          landmarkPosition: .5,
          clouds: false,
          visitors: false,
          flowerDensity: 0,
          duration: _still,
        ),
        theme: theme,
        surfaceSize: _size,
      );
      final pines = tester.getRect(_meadow);
      final greens = [
        for (var y = pines.top; y < pines.bottom - 84; y += 4)
          for (var x = pines.left + 20; x < pines.right - 20; x += 4)
            HSVColor.fromColor(pixels.at(Offset(x, y))),
      ].where((color) => (color.hue - 115).abs() < 20 && color.value < .75);
      expect(greens, isNotEmpty);
      expect(
        greens.map((color) => color.saturation).reduce(math.max),
        greaterThan(HSVColor.fromColor(theme.activeColor).saturation),
      );
    });

    testWidgets('has a bluer sky in the ocean than among the berries', (
      tester,
    ) async {
      Future<double> hueAt(WiredColorway way, Brightness brightness) async {
        final pixels = await paintWired(
          tester,
          const WiredMeadow(clouds: false, visitors: false, duration: _still),
          theme: WiredThemeData.colorway(way, brightness: brightness),
          surfaceSize: _size,
        );
        return HSVColor.fromColor(
          pixels.at(tester.getTopLeft(_meadow) + const Offset(40, 30)),
        ).hue;
      }

      expect(
        await hueAt(WiredColorway.ocean, Brightness.light),
        inInclusiveRange(205, 230),
      );
      expect(
        await hueAt(WiredColorway.berry, Brightness.light),
        inInclusiveRange(170, 200),
      );
      // Midnight blue, and a violet night.
      expect(await hueAt(WiredColorway.ocean, Brightness.dark), lessThan(250));
      expect(
        await hueAt(WiredColorway.berry, Brightness.dark),
        greaterThan(255),
      );
    });

    testWidgets('mirrors the sun in a right-to-left layout', (tester) async {
      Future<Rect> sunIn(TextDirection direction) async {
        final pixels = await paintWired(
          tester,
          const WiredMeadow(
            clouds: false,
            visitors: false,
            flowerDensity: 0,
            duration: _still,
          ),
          textDirection: direction,
          surfaceSize: _size,
        );
        final box = tester.getRect(_meadow);
        return pixels.boundsOf(
          WiredThemeData().markerColor,
          within: Rect.fromLTRB(
            box.left,
            box.top,
            box.right,
            box.bottom - 84,
          ),
        )!;
      }

      final middle =
          tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;
      final ltr = await sunIn(TextDirection.ltr);
      expect(ltr.center.dx, greaterThan(middle));
      final rtl = await sunIn(TextDirection.rtl);
      expect(rtl.center.dx, lessThan(middle));
    });

    testWidgets('without a sky the paper shows at the top', (
      tester,
    ) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        const WiredMeadow(
          height: 240,
          groundHeight: 40,
          sky: false,
          clouds: false,
          visitors: false,
          duration: _still,
        ),
        surfaceSize: _size,
      );
      final box = tester.getRect(_meadow);
      expect(pixels.at(box.topLeft + const Offset(40, 20)), theme.fillColor);
      expect(
        pixels.at(box.bottomLeft + const Offset(40, -6)),
        isNot(theme.fillColor),
      );
    });

    testWidgets('fills deep air to the top, and shallow air not at all', (
      tester,
    ) async {
      Future<int> drawn(
        WiredThemeData theme, {
        double height = 480,
        bool clouds = true,
      }) async {
        final size = Size(360, height);
        final pixels = await paintWired(
          tester,
          WiredMeadow(
            height: height,
            groundHeight: 54,
            sky: false,
            clouds: clouds,
            visitors: false,
            flowerDensity: 0,
            duration: _still,
          ),
          theme: theme,
          surfaceSize: size,
        );
        final box = tester.getRect(_meadow);
        // Well over the hills, how many pixels stand out from the one beside
        // them, as a star or a cloud's outline does and a wash does not.
        final top = math.min(height * .5, height - 54 * 1.4);
        var edges = 0;
        for (var y = box.top + 4; y < box.top + top; y += 2) {
          for (var x = box.left + 4; x < box.right - 8; x += 2) {
            final (a, b) = (
              pixels.at(Offset(x, y)),
              pixels.at(Offset(x + 2, y)),
            );
            if ((a.computeLuminance() - b.computeLuminance()).abs() > .1) {
              edges++;
            }
          }
        }
        return edges;
      }

      expect(await drawn(WiredThemeData()), greaterThan(20));
      expect(await drawn(_night), greaterThan(8));
      expect(await drawn(WiredThemeData(), clouds: false), 0);
      expect(await drawn(WiredThemeData(), height: 96), 0);
    });

    testWidgets('inks its child to read on the sky', (tester) async {
      for (final theme in [WiredThemeData(), _night]) {
        late WiredThemeData inside;
        await pumpWired(
          tester,
          WiredMeadow(
            child: Builder(
              builder: (context) {
                inside = WiredTheme.of(context);
                return Text('Hello', style: TextStyle(color: inside.textColor));
              },
            ),
          ),
          theme: theme,
          surfaceSize: _size,
        );
        await tester.pumpAndSettle();
        final light = theme.fillColor.computeLuminance() > .5;
        expect(
          inside.textColor.computeLuminance(),
          light ? lessThan(.1) : greaterThan(.7),
        );
      }
    });

    testWidgets('grows once, then rests', (tester) async {
      await pumpWired(tester, const WiredMeadow(), surfaceSize: _size);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);

      // A new theme repaints the scene without a second sunrise.
      await pumpWired(
        tester,
        const WiredMeadow(),
        theme: _night,
        surfaceSize: _size,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('is simply there with motion off or no duration', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const WiredMotion(enabled: false, child: WiredMeadow()),
        surfaceSize: _size,
      );
      expect(tester.hasRunningAnimations, isFalse);

      await pumpWired(
        tester,
        const WiredMeadow(key: Key('still'), duration: _still),
        surfaceSize: _size,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('its scenery never takes a tap, its child does', (
      tester,
    ) async {
      var behind = 0;
      var inside = 0;
      await pumpWired(
        tester,
        Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => behind++,
              ),
            ),
            WiredMeadow(
              child: GestureDetector(
                onTap: () => inside++,
                child: const Text('Tap'),
              ),
            ),
          ],
        ),
        surfaceSize: _size,
      );
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getBottomLeft(_meadow) + const Offset(9, -9));
      expect((behind, inside), (1, 0));
      await tester.tap(find.text('Tap'));
      expect((behind, inside), (1, 1));
    });

    testWidgets('is silent unless it has a label', (tester) async {
      await pumpWired(tester, const WiredMeadow(), surfaceSize: _size);
      expect(
        find.descendant(of: _meadow, matching: find.byType(ExcludeSemantics)),
        findsOneWidget,
      );

      await pumpWired(
        tester,
        const WiredMeadow(semanticLabel: 'A meadow at dawn'),
        surfaceSize: _size,
      );
      final label = find.bySemanticsLabel('A meadow at dawn');
      expect(label, findsOneWidget);
      expectSemantics(tester, label, label: 'A meadow at dawn');
    });

    testWidgets('stands a guest on the grass where it is asked to', (
      tester,
    ) async {
      const guest = SizedBox.square(key: Key('guest'), dimension: 40);
      Future<Rect> guestAt(double position, TextDirection direction) async {
        await pumpWired(
          tester,
          WiredMeadow(
            guest: guest,
            guestPosition: position,
            duration: _still,
          ),
          textDirection: direction,
          surfaceSize: _size,
        );
        await tester.pumpAndSettle();
        return tester.getRect(find.byKey(const Key('guest')));
      }

      final box = await guestAt(.1, TextDirection.ltr);
      final meadow = tester.getRect(_meadow);
      expect(box.center.dx, lessThan(meadow.center.dx));
      expect(box.bottom, lessThan(meadow.bottom));
      expect(box.bottom, greaterThan(meadow.bottom - 84));

      final mirrored = await guestAt(.1, TextDirection.rtl);
      expect(mirrored.center.dx, greaterThan(meadow.center.dx));
    });

    testWidgets('trees, hills, rainbow, and a sky wash each change the scene', (
      tester,
    ) async {
      Future<PaintedPixels> scene({
        int trees = 0,
        bool rainbow = false,
        bool hills = true,
        Color? skyWash,
        Size size = _size,
      }) => paintWired(
        tester,
        WiredMeadow(
          clouds: false,
          visitors: false,
          flowerDensity: 0,
          trees: trees,
          rainbow: rainbow,
          hills: hills,
          skyWash: skyWash,
          duration: _still,
        ),
        surfaceSize: size,
      );
      int changed(PaintedPixels a, PaintedPixels b) => [
        for (var i = 0; i < a.bytes.length; i += 4)
          if (a.bytes[i] != b.bytes[i] ||
              a.bytes[i + 1] != b.bytes[i + 1] ||
              a.bytes[i + 2] != b.bytes[i + 2])
            i,
      ].length;

      final bare = await scene();
      expect(changed(bare, await scene()), 0, reason: 'The same seed');
      expect(changed(bare, await scene(trees: 3)), greaterThan(200));
      expect(changed(bare, await scene(hills: false)), greaterThan(200));

      // A rainbow needs open sky, so a small scene goes without.
      expect(changed(bare, await scene(rainbow: true)), 0);
      const wide = Size(760, 260);
      expect(
        changed(
          await scene(size: wide),
          await scene(size: wide, rainbow: true),
        ),
        greaterThan(200),
      );
      final dawn = await scene(skyWash: WiredPalette.bubblegum);
      final corner = tester.getTopLeft(_meadow) + const Offset(40, 30);
      expect(dawn.at(corner).r, greaterThan(dawn.at(corner).b));
    });

    group('landmark', () {
      const wide = Size(760, 220);

      /// A meadow with nothing but its hills and the landmark, if any.
      Future<PaintedPixels> scene(
        WidgetTester tester,
        WiredMeadowLandmark? landmark, {
        double position = .5,
        bool hills = true,
        bool sky = true,
        double height = 180,
        Widget? child,
        TextDirection direction = TextDirection.ltr,
        WiredThemeData? theme,
        Size size = wide,
      }) => paintWired(
        tester,
        WiredMeadow(
          landmark: landmark,
          landmarkPosition: position,
          clouds: false,
          visitors: false,
          flowerDensity: 0,
          hills: hills,
          sky: sky,
          height: height,
          duration: _still,
          child: child,
        ),
        theme: theme,
        textDirection: direction,
        surfaceSize: size,
      );

      /// The middle and the size of what differs between two scenes.
      ({double x, int count}) difference(PaintedPixels a, PaintedPixels b) {
        var (sum, count) = (0.0, 0);
        bool same(int i) => (a.bytes[i] - b.bytes[i]).abs() < 4;
        for (var i = 0; i < a.bytes.length; i += 4) {
          if (same(i) && same(i + 1) && same(i + 2)) continue;
          sum += (i ~/ 4) % a.width;
          count++;
        }
        return (x: count == 0 ? 0 : sum / count / a.width, count: count);
      }

      testWidgets('every kind draws something of its own where it is asked', (
        tester,
      ) async {
        final bare = await scene(tester, null);
        final seen = <int>{};
        for (final kind in WiredMeadowLandmark.values) {
          final early = difference(
            bare,
            await scene(tester, kind, position: .3),
          );
          final late = difference(
            bare,
            await scene(tester, kind, position: .7),
          );
          expect(early.count, greaterThan(200), reason: '$kind');
          expect(early.x, closeTo(.3, .1), reason: '$kind');
          expect(late.x, closeTo(.7, .1), reason: '$kind');
          seen.add(early.count);
        }
        expect(seen, hasLength(WiredMeadowLandmark.values.length));
      });

      testWidgets('is the same drawing every time, by day and by night', (
        tester,
      ) async {
        for (final theme in [null, _night]) {
          final one = await scene(
            tester,
            WiredMeadowLandmark.cottage,
            theme: theme,
          );
          final two = await scene(
            tester,
            WiredMeadowLandmark.cottage,
            theme: theme,
          );
          expect(difference(one, two).count, 0);
          final bare = await scene(tester, null, theme: theme);
          expect(difference(one, bare).count, greaterThan(200));
        }
      });

      testWidgets('mirrors its place in a right-to-left layout', (
        tester,
      ) async {
        const kind = WiredMeadowLandmark.windmill;
        const direction = TextDirection.rtl;
        final bare = await scene(tester, null, direction: direction);
        final mill = await scene(
          tester,
          kind,
          position: .2,
          direction: direction,
        );
        expect(difference(bare, mill).x, closeTo(.8, .1));
      });

      testWidgets('without hills only what lies on the lawn is drawn', (
        tester,
      ) async {
        final bare = await scene(tester, null, hills: false, sky: false);
        for (final kind in WiredMeadowLandmark.values) {
          final drawn = difference(
            bare,
            await scene(tester, kind, hills: false, sky: false),
          );
          final lies =
              kind == WiredMeadowLandmark.pond ||
              kind == WiredMeadowLandmark.path;
          expect(drawn.count, lies ? greaterThan(200) : 0, reason: '$kind');
        }
      });

      testWidgets('stays inside a low scene, and under words on a phone', (
        tester,
      ) async {
        const phone = Size(360, 260);
        const words = Text('Room for everything to grow, all spring long');
        for (final kind in WiredMeadowLandmark.values) {
          for (final size in const [Size(1, 1), Size(60, 40), phone]) {
            await pumpWired(
              tester,
              WiredMeadow(
                landmark: kind,
                height: 0,
                duration: _still,
                child: size == phone ? words : null,
              ),
              surfaceSize: size,
            );
            expect(tester.takeException(), isNull, reason: '$kind at $size');
          }

          final bare = await scene(tester, null, child: words, size: phone);
          final line = tester.getRect(find.byType(Text));
          final drawn = await scene(tester, kind, child: words, size: phone);
          for (var x = line.left; x < line.right; x += 2) {
            for (var y = line.top; y < line.bottom; y += 2) {
              final at = Offset(x, y);
              expect(drawn.at(at), bare.at(at), reason: '$kind at $at');
            }
          }
        }
      });

      testWidgets('trees and flowers leave it room', (tester) async {
        Future<PaintedPixels> grove(int trees, double flowers) => paintWired(
          tester,
          WiredMeadow(
            landmark: WiredMeadowLandmark.cottage,
            landmarkPosition: .71,
            clouds: false,
            visitors: false,
            trees: trees,
            flowerDensity: flowers,
            duration: _still,
          ),
          surfaceSize: wide,
        );
        final alone = await grove(0, 0);
        final among = await grove(5, 2);
        final meadow = tester.getRect(_meadow);
        // The wall over the door, where a tree or a flower would show.
        final wall = Offset(
          meadow.left + meadow.width * .71,
          meadow.bottom - 84 * .98,
        );
        for (final dx in const [-14.0, -7.0, 0.0, 7.0, 14.0]) {
          final at = wall + Offset(dx, 0);
          expect(among.at(at), alone.at(at), reason: '$at');
        }
      });

      testWidgets('a fence keeps its pickets clear of flowers and trees', (
        tester,
      ) async {
        Future<PaintedPixels> field(int trees, double flowers) => paintWired(
          tester,
          WiredMeadow(
            landmark: WiredMeadowLandmark.fence,
            landmarkPosition: .5,
            clouds: false,
            visitors: false,
            trees: trees,
            flowerDensity: flowers,
            duration: _still,
          ),
          surfaceSize: wide,
        );
        final alone = await field(0, 0);
        final among = await field(6, 1.5);
        final meadow = tester.getRect(_meadow);
        // The middle of the fence, from its top rail to the sky over it.
        for (var dx = -60.0; dx <= 60; dx += 4) {
          for (var up = .9; up < 1.5; up += .1) {
            final at = Offset(meadow.center.dx + dx, meadow.bottom - 84 * up);
            expect(among.at(at), alone.at(at), reason: '$at');
          }
        }
      });
    });

    group('breeze', () {
      const field = Size(640, 200);
      final painted = find
          .ancestor(of: _meadow, matching: find.byType(RepaintBoundary))
          .first;

      Widget meadow({
        bool breeze = true,
        bool motion = true,
        WiredMeadowLandmark? landmark,
        Widget? guest,
        Widget? child,
      }) => WiredMotion(
        enabled: motion,
        child: WiredMeadow(
          breeze: breeze,
          landmark: landmark,
          landmarkPosition: .7,
          guest: guest,
          duration: _still,
          child: child,
        ),
      );

      /// A mouse resting in the grass at the left of the scene.
      Future<TestGesture> mouseIn(WidgetTester tester) async {
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(
          location: tester.getBottomLeft(_meadow) + const Offset(60, -30),
        );
        return mouse;
      }

      /// How many pixels differ between [a] and [b] within [from] and [to],
      /// as fractions of the width.
      int moved(
        PaintedPixels a,
        PaintedPixels b, {
        double from = 0,
        double to = 1,
      }) {
        var count = 0;
        for (var i = 0; i < a.bytes.length; i += 4) {
          final x = (i ~/ 4) % a.width / a.width;
          if (x < from || x >= to) continue;
          if ([
            0,
            1,
            2,
          ].any((c) => (a.bytes[i + c] - b.bytes[i + c]).abs() > 9)) {
            count++;
          }
        }
        return count;
      }

      testWidgets('flowers sway behind a pointer, then stand as they were', (
        tester,
      ) async {
        final before = await paintWired(tester, meadow(), surfaceSize: field);
        final mouse = await mouseIn(tester);
        await tester.pump();
        expect(tester.hasRunningAnimations, isFalse);

        await mouse.moveBy(const Offset(50, 0));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 120));
        final during = await repaintedPixels(tester, painted);
        expect(moved(before, during, to: .4), greaterThan(200));
        // Only where the pointer went.
        expect(moved(before, during, from: .8), 0);

        await tester.pumpAndSettle();
        final after = await repaintedPixels(tester, painted);
        expect(moved(before, after), 0);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('a tap sends a gust all the way across', (tester) async {
        final before = await paintWired(tester, meadow(), surfaceSize: field);
        await tester.tapAt(
          tester.getBottomLeft(_meadow) + const Offset(20, -20),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        final early = await repaintedPixels(tester, painted);
        expect(moved(before, early, to: .3), greaterThan(50));
        // Not yet at the far flowers, which stop short of the sun.
        expect(moved(before, early, from: .7), 0);

        for (var i = 0; i < 14; i++) {
          await tester.pump(const Duration(milliseconds: 60));
        }
        final late = await repaintedPixels(tester, painted);
        expect(moved(before, late, from: .7), greaterThan(100));

        await tester.pumpAndSettle();
        expect(moved(before, await repaintedPixels(tester, painted)), 0);
      });

      testWidgets('rocks a guest on its feet', (tester) async {
        await paintWired(
          tester,
          meadow(guest: const SizedBox.square(key: Key('guest'), dimension: 9)),
          surfaceSize: field,
        );
        final guest = find.byKey(const Key('guest'));
        final top = tester.getTopLeft(guest);
        await tester.tapAt(
          Offset(top.dx - 60, tester.getRect(_meadow).bottom - 10),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 60));
        await tester.pump(const Duration(milliseconds: 60));
        expect(tester.getTopLeft(guest).dx, greaterThan(top.dx + 1));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(guest), top);
      });

      testWidgets('a guest jumps at a tap and lands where it stood', (
        tester,
      ) async {
        await paintWired(
          tester,
          meadow(guest: const SizedBox.square(key: Key('guest'), dimension: 9)),
          surfaceSize: field,
        );
        final guest = find.byKey(const Key('guest'));
        final start = tester.getRect(guest);
        await tester.tapAt(
          Offset(start.center.dx, tester.getRect(_meadow).bottom - 10),
        );
        await tester.pump();
        var top = start.top;
        while (tester.hasRunningAnimations) {
          await tester.pump(const Duration(milliseconds: 16));
          top = math.min(top, tester.getRect(guest).top);
        }
        expect(top, lessThan(start.top - 8));
        expect(tester.getRect(guest), start);
      });

      testWidgets('petals fly up from a tap, behind the guest', (tester) async {
        final before = await paintWired(
          tester,
          meadow(
            guest: const ColoredBox(
              key: Key('guest'),
              color: Color(0xFF123456),
              child: SizedBox.square(dimension: 84),
            ),
          ),
          surfaceSize: field,
        );
        final guest = tester.getRect(find.byKey(const Key('guest')));
        await tester.tapAt(
          Offset(guest.center.dx, tester.getRect(_meadow).bottom - 40),
        );
        await tester.pump();
        for (var i = 0; i < 26; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        final during = await repaintedPixels(tester, painted);
        // Beside it, over the hills, where nothing else moves.
        var loose = 0;
        for (var y = guest.top - 30; y < guest.bottom - 40; y++) {
          for (final x in [
            for (var dx = 12.0; dx < 90; dx++) ...[
              guest.left - dx,
              guest.right + dx,
            ],
          ]) {
            final at = Offset(x, y);
            if (during.at(at) != before.at(at)) loose++;
          }
        }
        expect(loose, greaterThan(40));
        final now = tester.getRect(find.byKey(const Key('guest'))).deflate(12);
        for (var x = now.left; x < now.right; x += 3) {
          for (var y = now.top; y < now.bottom - 20; y += 3) {
            expect(during.at(Offset(x, y)), const Color(0xFF123456));
          }
        }
        await tester.pumpAndSettle();
        expect(moved(before, await repaintedPixels(tester, painted)), 0);
      });

      testWidgets('turns the sails of a windmill, and not its tower', (
        tester,
      ) async {
        final before = await paintWired(
          tester,
          meadow(landmark: WiredMeadowLandmark.windmill),
          surfaceSize: field,
        );
        await tester.tapAt(
          tester.getBottomLeft(_meadow) + const Offset(20, -20),
        );
        await tester.pumpAndSettle();
        // The sails rest where the wind leaves them.
        final after = await repaintedPixels(tester, painted);
        expect(moved(before, after, from: .6, to: .8), greaterThan(100));
        expect(moved(before, after, to: .55), 0);
        final tower = Offset(
          tester.getRect(_meadow).left + 640 * .7,
          tester.getRect(_meadow).bottom - 84 * .72,
        );
        expect(after.at(tower), before.at(tower));
      });

      testWidgets('is still when asked, and with motion off', (tester) async {
        for (final (breeze, motion) in const [(false, true), (true, false)]) {
          await pumpWired(
            tester,
            meadow(breeze: breeze, motion: motion),
            surfaceSize: field,
          );
          final corner = tester.getBottomLeft(_meadow);
          await tester.dragFrom(
            corner + const Offset(40, -20),
            const Offset(80, 0),
          );
          expect(tester.hasRunningAnimations, isFalse);
        }
      });

      testWidgets('drops at once when motion is turned off', (tester) async {
        await pumpWired(tester, meadow(), surfaceSize: field);
        await tester.tapAt(
          tester.getBottomLeft(_meadow) + const Offset(20, -20),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isTrue);
        await pumpWired(tester, meadow(motion: false), surfaceSize: field);
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.takeException(), isNull);
      });

      testWidgets('leaves the sky to its content', (tester) async {
        var taps = 0;
        await pumpWired(
          tester,
          meadow(
            child: GestureDetector(
              onTap: () => taps++,
              child: const Text('Tap'),
            ),
          ),
          surfaceSize: field,
        );
        await tester.tap(find.text('Tap'));
        expect(taps, 1);
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('can be taken away mid-gust', (tester) async {
        await pumpWired(tester, meadow(), surfaceSize: field);
        for (var i = 0; i < 9; i++) {
          await tester.tapAt(
            tester.getBottomLeft(_meadow) + Offset(20 + i * 60, -20),
          );
          await tester.pump(const Duration(milliseconds: 16));
        }
        await pumpWired(tester, const SizedBox(), surfaceSize: field);
        expect(tester.takeException(), isNull);
        expect(tester.hasRunningAnimations, isFalse);
      });
    });

    testWidgets('the sun shows at least half its face over the far hill', (
      tester,
    ) async {
      final theme = WiredThemeData.colorway(WiredColorway.sunny);
      for (var seed = 1; seed <= 8; seed++) {
        final pixels = await paintWired(
          tester,
          WiredMeadow(
            seed: seed,
            sunPosition: .5,
            clouds: false,
            visitors: false,
            flowerDensity: 0,
            duration: _still,
          ),
          theme: theme,
          surfaceSize: const Size(760, 220),
        );
        final tall = pixels.count(
          theme.markerColor,
          within: Rect.fromCenter(
            center: tester.getCenter(_meadow),
            width: 1.5,
            height: 220,
          ),
        );
        // The sun's radius is 38% of the ground's 84 pixels, and a ray stands
        // over it.
        expect(tall, greaterThan(84 * .38 - 3), reason: 'Seed $seed');
      }
    });

    testWidgets('fits very small, very wide, and scaled layouts', (
      tester,
    ) async {
      for (final size in const [
        Size(1, 1),
        Size(40, 30),
        Size(2400, 200),
      ]) {
        await pumpWired(
          tester,
          const WiredMeadow(
            height: 0,
            groundHeight: 20,
            trees: 6,
            rainbow: true,
            duration: _still,
          ),
          surfaceSize: size,
        );
        expect(tester.takeException(), isNull, reason: '$size');
      }

      await pumpWiredScaled(
        tester,
        const WiredMeadow(child: Text('Good morning, everyone')),
        surfaceSize: const Size(200, 500),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(find.byType(Text)).dy,
        lessThan(tester.getBottomLeft(_meadow).dy - 84),
      );
    });

    test('rejects scenes that cannot be drawn', () {
      expect(() => WiredMeadow(height: -1), throwsAssertionError);
      expect(() => WiredMeadow(groundHeight: 0), throwsAssertionError);
      expect(() => WiredMeadow(sunPosition: 2), throwsAssertionError);
      expect(() => WiredMeadow(flowerDensity: -1), throwsAssertionError);
      expect(() => WiredMeadow(trees: 13), throwsAssertionError);
      expect(() => WiredMeadow(guestPosition: 1.1), throwsAssertionError);
      expect(() => WiredMeadow(landmarkPosition: -.1), throwsAssertionError);
    });
  });
}
