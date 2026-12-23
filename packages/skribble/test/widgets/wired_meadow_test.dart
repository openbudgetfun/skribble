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
    });
  });
}
