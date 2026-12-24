import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_maps/skribble_maps.dart';

import 'helpers/pump_map.dart' show buildTestMapView;

void main() {
  const boundary = Key('boundary');

  Future<void> pumpMap(
    WidgetTester tester, {
    WiredThemeData? theme,
    double zoom = 5,
    List<Widget> children = const [],
  }) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    tester.view
      ..physicalSize = const Size(400, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFFFFFFFF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: WiredTheme(
          data: theme ?? WiredThemeData(),
          child: RepaintBoundary(
            key: boundary,
            child: WiredMap(
              initialZoom: zoom,
              mapViewBuilder: buildTestMapView,
              children: children,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Fine enough to tell the colour of a band from the ink beside it.
  const scale = 4.0;

  /// The colour the map shows at [position].
  Future<Color> colorAt(WidgetTester tester, Offset position) async {
    final render = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundary),
    );
    late ByteData pixels;
    late int width;
    await tester.runAsync(() async {
      final image = await render.toImage(pixelRatio: scale);
      width = image.width;
      pixels = (await image.toByteData())!;
      image.dispose();
    });
    final at =
        ((position.dy * scale).round() * width +
            (position.dx * scale).round()) *
        4;
    return Color.fromARGB(
      pixels.getUint8(at + 3),
      pixels.getUint8(at),
      pixels.getUint8(at + 1),
      pixels.getUint8(at + 2),
    );
  }

  /// Where the zoom-in button stands: 12 pixels in from the corner.
  const button = Rect.fromLTWH(400 - 12 - 44, 12, 44, 44);

  /// A spot on its paper, clear of its sign and its line.
  final paper = button.topLeft + const Offset(10, 10);

  /// The colours from its paper out to the map, across its line and the band
  /// that focus draws round it.
  Future<List<Color>> bandOf(WidgetTester tester) async => [
    for (var step = 0; step < 24; step++)
      await colorAt(
        tester,
        button.centerLeft + Offset(8 - step / 2, 0),
      ),
  ];

  Future<TestGesture> hoverZoomIn(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.bySemanticsLabel('Zoom in')));
    await tester.pumpAndSettle();
    return mouse;
  }

  group('a map control', () {
    testWidgets('is plain paper while nothing touches it', (tester) async {
      await pumpMap(tester);
      expect(
        await colorAt(tester, paper),
        WiredThemeData().fillColor,
      );
    });

    for (final brightness in Brightness.values) {
      testWidgets('soaks up the active colour under a mouse, '
          '${brightness.name}', (tester) async {
        final theme = WiredThemeData.colorway(
          WiredColorway.sunny,
          brightness: brightness,
        );
        await pumpMap(tester, theme: theme);
        await hoverZoomIn(tester);
        expect(
          await colorAt(tester, paper),
          isSameColorAs(
            WiredPalette.mix(theme.pressedColor(), theme.fillColor, .5),
            threshold: .01,
          ),
        );
      });
    }

    testWidgets('soaks up more of it while it is held down', (tester) async {
      final theme = WiredThemeData();
      await pumpMap(tester, theme: theme);
      final mouse = await hoverZoomIn(tester);
      await mouse.down(tester.getCenter(find.bySemanticsLabel('Zoom in')));
      await tester.pump(kPressTimeout);
      await tester.pumpAndSettle();
      expect(
        await colorAt(tester, paper),
        isSameColorAs(theme.pressedColor(), threshold: .01),
      );
      await mouse.up();
      await tester.pumpAndSettle();
      expect(
        await colorAt(tester, paper),
        isNot(isSameColorAs(theme.pressedColor(), threshold: .01)),
      );
    });

    testWidgets('wears a band of the active colour with keyboard focus', (
      tester,
    ) async {
      final theme = WiredThemeData();
      await pumpMap(tester, theme: theme);
      final band = isSameColorAs(theme.activeColor, threshold: .1);
      expect(await bandOf(tester), everyElement(isNot(band)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(await bandOf(tester), contains(band));
    });

    testWidgets('does not answer once it can zoom no further', (tester) async {
      final theme = WiredThemeData();
      await pumpMap(tester, theme: theme, zoom: 20);
      await hoverZoomIn(tester);
      expect(await colorAt(tester, paper), theme.fillColor);
    });
  });

  testWidgets('a marked area is never brown at night', (tester) async {
    const square = [LatLng(-2, -3), LatLng(-2, 3), LatLng(2, 3), LatLng(2, -3)];
    for (final colorway in WiredColorway.values) {
      final theme = WiredThemeData.colorway(
        colorway,
        brightness: Brightness.dark,
      );
      await pumpMap(
        tester,
        theme: theme,
        children: const [
          WiredMapFeatureLayer(
            // One stroke of hatching, far from the middle.
            features: [WiredMapPolygon(points: square, hachureGap: 400)],
          ),
        ],
      );
      final wash = await colorAt(tester, const Offset(200, 150));
      expect(wash.b, greaterThan(wash.g), reason: '$colorway: $wash');
    }
  });
}
