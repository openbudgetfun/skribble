import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_maps/skribble_maps.dart';
import 'package:skribble_storybook/pages/maps_page.dart';
import 'package:skribble_storybook/testing/map_keys.dart';

/// Replaces only the native renderer; projection and overlays remain real.
Widget _basemap(BuildContext context) =>
    const ColoredBox(color: Color(0xfff3f0e8));

/// The paper the map is drawn on, which its streets and buttons follow.
Color _mapPaper(WidgetTester tester) =>
    WiredTheme.of(tester.element(find.byType(WiredMap))).fillColor;

/// The stop the page says comes next.
String? _nextStop(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(MapDemoKeys.status)).data;

Future<void> _pumpMap(
  WidgetTester tester, {
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  await tester.pumpWidget(
    WiredMaterialApp(
      wiredTheme: WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: brightness,
      ),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const MapsPage(mapViewBuilder: _basemap),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('holding a map pin names the selected stop', (tester) async {
    await _pumpMap(tester);
    await tester.longPress(find.byKey(MapDemoKeys.pin('Brick Lane market')));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Brick Lane market');
  });

  testWidgets('waits for loaded tiles after changing cities or palettes', (
    tester,
  ) async {
    await _pumpMap(tester);
    expect(find.text('Loading map…'), findsOneWidget);

    tester.widget<WiredMap>(find.byType(WiredMap)).onMapIdle!();
    await tester.pumpAndSettle();
    expect(find.text('Map ready'), findsOneWidget);

    final map = tester.widget<WiredMap>(find.byType(WiredMap));
    map.onCameraChanged!(map.controller!.camera);
    await tester.pumpAndSettle();
    expect(find.text('Loading map…'), findsOneWidget);
    map.onMapIdle!();
    await tester.pumpAndSettle();
    expect(find.text('Map ready'), findsOneWidget);

    for (final choice in ['Tokyo', 'Night', 'Paper', 'London']) {
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
      expect(find.text('Loading map…'), findsOneWidget);
      tester.widget<WiredMap>(find.byType(WiredMap)).onMapIdle!();
      await tester.pumpAndSettle();
      expect(find.text('Map ready'), findsOneWidget);

      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
      expect(find.text('Map ready'), findsOneWidget);
    }
  });

  testWidgets('selects stops and clears the selection when changing cities', (
    tester,
  ) async {
    await _pumpMap(tester);
    expect(_nextStop(tester), 'Tap a pin to choose the next stop');

    await tester.tap(find.byKey(MapDemoKeys.pin('Brick Lane market')));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Brick Lane market');

    await tester.tap(find.text('Dubai'));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Tap a pin to choose the next stop');
    expect(find.byKey(MapDemoKeys.pin('Brick Lane market')), findsNothing);
    await tester.tap(find.byKey(MapDemoKeys.pin('Dubai Mall')));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Dubai Mall');

    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MapDemoKeys.pin('Shibuya crossing')));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Shibuya crossing');
    expect(tester.takeException(), isNull);
  });

  testWidgets('night mode preserves selection and keeps markers interactive', (
    tester,
  ) async {
    await _pumpMap(tester);
    await tester.tap(find.byKey(MapDemoKeys.pin('Brick Lane market')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Night'));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Brick Lane market');
    expect(_mapPaper(tester), WiredPalette.night);
    await tester.tap(find.byKey(MapDemoKeys.pin('Coffee stop')));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Coffee stop');

    await tester.tap(find.text('Paper'));
    await tester.pumpAndSettle();
    expect(_mapPaper(tester), WiredPalette.paper);
    expect(_nextStop(tester), 'Coffee stop');
  });

  testWidgets('a place in the list chooses the next stop, like its pin', (
    tester,
  ) async {
    await _pumpMap(tester);
    final pin = find.byKey(MapDemoKeys.pin('Gallery stop'));
    final idle = tester.getSize(pin);

    await tester.ensureVisible(find.byKey(MapDemoKeys.stop('Gallery stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MapDemoKeys.stop('Gallery stop')));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Gallery stop');
    expect(tester.getSize(pin).height, greaterThan(idle.height));

    await tester.tap(find.byKey(MapDemoKeys.pin('Coffee stop')));
    await tester.pumpAndSettle();
    expect(_nextStop(tester), 'Coffee stop');
    expect(tester.getSize(pin), idle);
  });

  testWidgets('the map starts with the day or night of its page', (
    tester,
  ) async {
    await _pumpMap(tester, brightness: Brightness.dark);
    expect(_mapPaper(tester), WiredPalette.night);
    await tester.tap(find.text('Paper'));
    await tester.pumpAndSettle();
    expect(_mapPaper(tester), WiredPalette.paper);
  });

  testWidgets(
    'zoom moves projected pins and restores their original position',
    (
      tester,
    ) async {
      await _pumpMap(tester);
      final pin = find.byKey(MapDemoKeys.pin('Coffee stop'));
      final original = tester.getCenter(pin);

      await tester.tap(find.bySemanticsLabel('Zoom in'));
      await tester.pumpAndSettle();
      expect(tester.getCenter(pin), isNot(original));

      await tester.tap(find.bySemanticsLabel('Zoom out'));
      await tester.pumpAndSettle();
      expect((tester.getCenter(pin) - original).distance, lessThan(.01));
      await tester.tap(pin);
      await tester.pumpAndSettle();
      expect(_nextStop(tester), 'Coffee stop');
    },
  );

  testWidgets('announces a selected stop through a live region', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpMap(tester);
    await tester.tap(find.byKey(MapDemoKeys.pin('Brick Lane market')));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.byKey(MapDemoKeys.status)),
      matchesSemantics(label: 'Brick Lane market', isLiveRegion: true),
    );
    semantics.dispose();
  });

  for (final size in [
    const Size(320, 740),
    const Size(390, 844),
    const Size(844, 390),
    const Size(1440, 900),
  ]) {
    testWidgets('map controls and selected stop fit at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _pumpMap(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(WiredMap)).height, greaterThan(80));
      await tester.tap(find.text('Dubai'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('large text fits a phone and keeps the map reachable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpMap(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.byType(WiredMap), 150);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(WiredMap)).height, greaterThan(80));
    expect(tester.takeException(), isNull);
  });

  testWidgets('repeated city changes and disposal leave no pending errors', (
    tester,
  ) async {
    await _pumpMap(tester);
    for (final city in ['Dubai', 'Tokyo', 'London', 'Tokyo', 'Dubai']) {
      await tester.tap(find.text(city));
      await tester.pump();
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
