import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/finders.dart';
import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredGridTile', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(child: const SizedBox.shrink()),
        ),
      );

      expect(find.byType(WiredGridTile), findsOneWidget);
    });

    testWidgets('renders child content', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(child: const Text('Tile content')),
        ),
      );

      expect(find.text('Tile content'), findsOneWidget);
    });

    testWidgets('renders header when provided', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(
            header: const WiredGridTileBar(title: Text('Header')),
            child: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.text('Header'), findsOneWidget);
    });

    testWidgets('renders footer when provided', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(
            footer: const WiredGridTileBar(title: Text('Footer')),
            child: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.text('Footer'), findsOneWidget);
    });

    testWidgets('renders both header and footer', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 200,
          child: WiredGridTile(
            header: const WiredGridTileBar(title: Text('Top')),
            footer: const WiredGridTileBar(title: Text('Bottom')),
            child: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.text('Top'), findsOneWidget);
      expect(find.text('Bottom'), findsOneWidget);
    });

    testWidgets('footer is anchored below header', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 200,
          child: WiredGridTile(
            header: const WiredGridTileBar(title: Text('Top')),
            footer: const WiredGridTileBar(title: Text('Bottom')),
            child: const SizedBox.shrink(),
          ),
        ),
      );

      final topCenter = tester.getCenter(find.text('Top'));
      final bottomCenter = tester.getCenter(find.text('Bottom'));
      expect(bottomCenter.dy, greaterThan(topCenter.dy));
    });

    testWidgets('does not render bars when not provided', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(child: const SizedBox.shrink()),
        ),
      );

      expect(find.byType(WiredGridTileBar), findsNothing);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;

      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(
            onTap: () => tapped = true,
            child: const SizedBox.shrink(),
          ),
        ),
      );

      await tester.tap(find.byType(WiredGridTile));
      expect(tapped, isTrue);
    });

    testWidgets('does not throw when tapping without onTap', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(child: const SizedBox.shrink()),
        ),
      );

      await tester.tap(find.byType(WiredGridTile));
      // No crash is the assertion here.
    });

    testWidgets('is glazed with sky while it is held', (tester) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(
            onTap: () {},
            child: const SizedBox.shrink(),
          ),
        ),
        theme: theme,
      );
      Future<Color> middle() async => (await screenPixels(
        tester,
      )).at(tester.getCenter(findWired<WiredGridTile>()));

      final rest = await middle();
      final touch = await tester.startGesture(
        tester.getCenter(findWired<WiredGridTile>()),
      );
      await tester.pumpAndSettle();
      final held = await middle();
      expect(held, isNot(rest));
      expect(held.b, greaterThan(held.r));
      await touch.up();
      await tester.pumpAndSettle();
      expect(await middle(), rest);
    });

    testWidgets('a tile that cannot be tapped does not react', (tester) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        const SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(child: SizedBox.shrink()),
        ),
        theme: theme,
      );
      final rest = (await screenPixels(tester)).bytes;
      final touch = await tester.startGesture(
        tester.getCenter(findWired<WiredGridTile>()),
      );
      await tester.pumpAndSettle();
      expect(listEquals((await screenPixels(tester)).bytes, rest), isTrue);
      await touch.up();
    });

    testWidgets('marks button semantics when onTap provided', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(
            onTap: () {},
            semanticLabel: 'Photo tile',
            child: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Photo tile'), findsOneWidget);
      final anyButtonSemantics = find.descendant(
        of: find.byType(WiredGridTile),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.button ?? false),
        ),
      );
      expect(anyButtonSemantics, findsOneWidget);
    });

    testWidgets('no button semantics when onTap is null', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 100,
          height: 100,
          child: WiredGridTile(
            semanticLabel: 'Static tile',
            child: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Static tile'), findsOneWidget);
      final anyButtonSemantics = find.descendant(
        of: find.byType(WiredGridTile),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.button ?? false),
        ),
      );
      expect(anyButtonSemantics, findsNothing);
    });
  });

  group('WiredGridTileBar', () {
    testWidgets('renders title', (tester) async {
      await pumpApp(
        tester,
        const WiredGridTileBar(title: Text('Gallery')),
      );

      expect(find.text('Gallery'), findsOneWidget);
    });

    testWidgets('renders subtitle when provided', (tester) async {
      await pumpApp(
        tester,
        const WiredGridTileBar(
          title: Text('Title'),
          subtitle: Text('Subtitle'),
        ),
      );

      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Subtitle'), findsOneWidget);
    });

    testWidgets('does not render subtitle when null', (tester) async {
      await pumpApp(
        tester,
        const WiredGridTileBar(title: Text('Title')),
      );

      expect(find.text('Title'), findsOneWidget);
    });

    testWidgets('renders leading and trailing widgets', (tester) async {
      await pumpApp(
        tester,
        const WiredGridTileBar(
          title: Text('Title'),
          leading: Icon(Icons.folder),
          trailing: Icon(Icons.more_vert),
        ),
      );

      expect(find.byIcon(Icons.folder), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsOneWidget);
    });

    testWidgets('honors custom height', (tester) async {
      await pumpApp(
        tester,
        const WiredGridTileBar(height: 40, title: Text('Title')),
      );

      expect(
        tester.getSize(find.byType(WiredGridTileBar)).height,
        40,
      );
    });

    testWidgets('draws a hand-drawn edge line', (tester) async {
      await pumpApp(
        tester,
        const WiredGridTileBar(title: Text('Title')),
      );

      // The bar paints a rough line via WiredCanvas.
      expect(findWiredCanvas, findsOneWidget);
      expect(findRepaintBoundary, findsWidgets);
    });

    testWidgets('bar grows with 2x text instead of overflowing', (
      tester,
    ) async {
      await pumpWiredScaled(
        tester,
        const SizedBox(
          width: 200,
          height: 200,
          child: WiredGridTile(
            footer: WiredGridTileBar(
              title: Text('Gallery item'),
              subtitle: Text('Subtitle'),
            ),
            child: ColoredBox(color: Color(0xFFDDDDDD)),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(WiredGridTileBar)).height,
        greaterThan(56),
      );
    });

    testWidgets('bar keeps its least height for short content', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const SizedBox(
          width: 200,
          child: WiredGridTileBar(title: Text('Short')),
        ),
      );

      expect(tester.getSize(find.byType(WiredGridTileBar)).height, 56);
    });

    testWidgets('bar keeps its text clear of the line at large text', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const SizedBox(
          width: 200,
          child: WiredGridTileBar(
            title: Text('Footer'),
            subtitle: Text('Footer with subtitle'),
          ),
        ),
        textScaler: const TextScaler.linear(1.3),
      );

      final bar = tester.getRect(find.byType(WiredGridTileBar));
      final subtitle = tester.getRect(find.text('Footer with subtitle'));
      expect(bar.bottom - subtitle.bottom, greaterThanOrEqualTo(8));
      final root = tester.binding.renderViews.first;
      expect(crampedText(root, lines: true), isEmpty);
    });
  });

  group('WiredGridTile outline', () {
    testWidgets('cuts its picture to the rounded corners', (tester) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        SizedBox.square(
          dimension: 120,
          child: WiredGridTile(
            child: const ColoredBox(color: WiredPalette.sky),
          ),
        ),
        theme: theme,
      );
      final tile = tester.getRect(find.byType(WiredGridTile));
      expect(pixels.at(tile.topLeft + const Offset(1, 1)), theme.fillColor);
      expect(pixels.at(tile.center), WiredPalette.sky);
      final picture = pixels.boundsOf(WiredPalette.sky)!;
      expect(tile.contains(picture.topLeft), isTrue);
      expect(tile.contains(picture.bottomRight), isTrue);
    });
  });
}
