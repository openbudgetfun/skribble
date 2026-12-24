import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/pixels.dart';

void main() {
  testWidgets('small solid icons have stable, seed-dependent contours', (
    tester,
  ) async {
    final key = GlobalKey();
    Future<Uint8List> pixels(int seed, double roughness) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: WiredSvgIcon(
                data: WiredBrandIcon.figma.data,
                size: 28,
                fillStyle: WiredIconFillStyle.solid,
                drawConfig: DrawConfig.build(seed: seed, roughness: roughness),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return (await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = (await image.toByteData())!.buffer.asUint8List();
        image.dispose();
        return bytes;
      }))!;
    }

    final first = await pixels(1, 1.5);
    expect(await pixels(1, 1.5), first);
    expect(await pixels(2, 1.5), isNot(first));
    expect(await pixels(1, 0), await pixels(2, 0));
    expect(first, isNot(await pixels(1, 0)));
  });

  for (final brand in WiredBrandIcon.values) {
    testWidgets('brand ${brand.name} wraps and exposes its semantic label', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 100,
                child: Wrap(
                  children: [
                    for (final size in [16.0, 24.0, 48.0])
                      WiredSvgIcon(
                        data: brand.data,
                        size: size,
                        semanticLabel: brand.name,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        expect(find.bySemanticsLabel(brand.name), findsNWidgets(3));
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  }

  for (final rule in WiredSvgFillRule.values) {
    testWidgets('$rule keeps the counter open at small and large sizes', (
      tester,
    ) async {
      for (final size in [24.0, 48.0, 96.0]) {
        final key = GlobalKey();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(
                key: key,
                child: WiredSvgIcon(
                  size: size,
                  data: WiredSvgIconData(
                    width: 24,
                    height: 24,
                    primitives: [
                      WiredSvgPrimitive.path(
                        'M2 2H22V22H2Z M8 8V16H16V8Z',
                        fillRule: rule,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        final bytes = (await tester.runAsync<Uint8List>(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final data = (await image.toByteData())!.buffer.asUint8List();
          image.dispose();
          return data;
        }))!;
        final width = size.toInt();
        int alpha(double x, double y) =>
            bytes[((y * size).toInt() * width + (x * size).toInt()) * 4 + 3];
        expect(alpha(0.5, 0.5), 0, reason: 'the counter must stay transparent');
        // The default marker fill is translucent where its strokes do not
        // overlap, so the surrounding shape is coloured in but not flat.
        expect(
          alpha(0.2, 0.5),
          greaterThan(150),
          reason: 'the surrounding shape is coloured in',
        );
      }
    });
  }

  testWidgets('hachure ink does not depend on what else shared its config', (
    tester,
  ) async {
    // An app can hand one DrawConfig to many icons. Each painter must draw
    // its hachure from its own copy of the stream, or an icon's strokes
    // change with whichever icon happened to paint first.
    final shared = DrawConfig.build(seed: 6);
    final key = GlobalKey();
    Future<Uint8List> pixels(Color color) async {
      debugResetIconPainterCacheStats();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: WiredSvgIcon(
                data: WiredBrandIcon.github.data,
                size: 48,
                color: color,
                fillStyle: WiredIconFillStyle.crossHatch,
                drawConfig: shared,
              ),
            ),
          ),
        ),
      );
      return (await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final bytes = (await image.toByteData())!.buffer.asUint8List();
        image.dispose();
        return bytes;
      }))!;
    }

    final first = await pixels(const Color(0xFF223344));
    await pixels(const Color(0xFF884422));
    expect(await pixels(const Color(0xFF223344)), first);
  });

  testWidgets('a zero or negative hachure gap still paints', (tester) async {
    for (final gap in [0.0, -2.0]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: WiredSvgIcon(
              data: WiredBrandIcon.github.data,
              fillStyle: WiredIconFillStyle.hachure,
              hachureGap: gap,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'gap $gap');
    }
  });

  testWidgets('a set with a larger viewBox takes the same pen', (tester) async {
    // The same key, on a 24-unit grid and on one 40 times as fine.
    const small = WiredSvgIconData(
      width: 24,
      height: 24,
      primitives: [WiredSvgPrimitive.path('M4 4h16v16h-16z')],
    );
    const large = WiredSvgIconData(
      width: 960,
      height: 960,
      primitives: [WiredSvgPrimitive.path('M160 160h640v640h-640z')],
    );
    for (final style in WiredIconFillStyle.values) {
      Future<PaintedPixels> draw(WiredSvgIconData data) => paintWired(
        tester,
        WiredSvgIcon(
          data: data,
          size: 48,
          color: const Color(0xFF000000),
          markerColor: const Color(0xFFFFDD00),
          fillStyle: style,
        ),
      );
      final pixels = await draw(small);
      expect(pixels.count(const Color(0xFF000000)), greaterThan(60));
      expect((await draw(large)).bytes, pixels.bytes, reason: style.name);
    }
  });

  testWidgets('a dot in a line icon is drawn as round as the pen', (
    tester,
  ) async {
    // Lucide's way to write a dot: a line that goes nowhere, one that goes
    // next to nowhere, and a ring no wider than the pen.
    for (final dot in ['M12 12l0 0', 'M12 12l.1 0']) {
      final painted = await paintWired(
        tester,
        WiredSvgIcon(
          data: WiredSvgIconData(
            width: 24,
            height: 24,
            primitives: [
              WiredSvgPrimitive.path(
                dot,
                strokeColor: 'currentColor',
                strokeWidth: 2,
              ),
            ],
          ),
          size: 96,
          color: const Color(0xff000000),
        ),
      );
      final bounds = painted.boundsOf(const Color(0xff000000))!;
      expect(bounds.width, inInclusiveRange(6, 11), reason: dot);
      expect(bounds.height, closeTo(bounds.width, 2), reason: dot);
      expect(
        (bounds.center - tester.getCenter(find.byType(WiredSvgIcon))).distance,
        lessThan(1.5),
        reason: dot,
      );
    }
  });

  testWidgets('a ring no wider than the pen is a dot without a hole', (
    tester,
  ) async {
    const ink = Color(0xff000000);
    final painted = await paintWired(
      tester,
      const WiredSvgIcon(
        data: WiredSvgIconData(
          width: 24,
          height: 24,
          primitives: [
            WiredSvgPrimitive.circle(
              cx: 12,
              cy: 12,
              radius: 1,
              strokeColor: 'currentColor',
              strokeWidth: 2,
            ),
          ],
        ),
        size: 96,
        color: ink,
      ),
    );

    expect(painted.at(tester.getCenter(find.byType(WiredSvgIcon))), ink);
  });
}
