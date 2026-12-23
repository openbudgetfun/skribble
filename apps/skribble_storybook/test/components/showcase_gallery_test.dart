import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/showcase_gallery.dart';

import '../support/skribble_fonts.dart';

void main() {
  setUpAll(loadSkribbleFonts);

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1280, 900),
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: WiredThemeData.cuddly(),
        home: Directionality(textDirection: direction, child: child),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Widget gallery({int count = 500}) => ShowcaseGallery(
    scene: PageScene.icons,
    tagline: 'A long shelf',
    caption: '$count jars',
    index: 1,
    controls: const Text('Controls'),
    slivers: [
      SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 104,
          mainAxisExtent: 110,
        ),
        itemCount: count,
        itemBuilder: (context, index) => GalleryTile(
          index: index,
          label: 'Jar $index',
          onTap: () {},
          child: const SizedBox.square(dimension: 20),
        ),
      ),
    ],
  );

  testWidgets('builds only the tiles near the window', (tester) async {
    await pump(tester, gallery());
    expect(find.text('Jar 0'), findsOneWidget);
    expect(find.text('Jar 499'), findsNothing);
    expect(find.text('500 jars'), findsOneWidget);
    expect(find.text('Controls'), findsOneWidget);
  });

  testWidgets('keeps the measure of a page of sections', (tester) async {
    await pump(tester, gallery(), size: const Size(1800, 900));
    expect(tester.getSize(find.byType(ShowcaseMeadow)).width, 1240);
    expect(tester.getCenter(find.byType(ShowcaseMeadow)).dx, 900);
    await pump(tester, gallery(), size: const Size(360, 700));
    expect(tester.getSize(find.byType(ShowcaseMeadow)).width, 328);
  });

  testWidgets('a short gallery ends in a lawn at the foot of the window', (
    tester,
  ) async {
    await pump(tester, gallery(count: 3));
    expect(tester.getBottomLeft(find.byType(ShowcaseLawn)).dy, 900);
  });

  testWidgets('tiles in a row are as tall, however long their names', (
    tester,
  ) async {
    await pump(
      tester,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final name in ['Tin', 'A very long name on two lines'])
            SizedBox(
              width: 104,
              child: GalleryTile(
                index: 0,
                label: name,
                detail: 'Round',
                onTap: () {},
                child: const SizedBox.square(dimension: 20),
              ),
            ),
        ],
      ),
    );
    Rect tile(int i) => tester.getRect(
      find.descendant(
        of: find.byType(GalleryTile).at(i),
        matching: find.byType(WiredCanvas),
      ),
    );
    expect(tile(0).height, GalleryTile.height);
    expect(tile(1).height, GalleryTile.height);
    expect(find.text('Round'), findsNWidgets(2));
  });

  testWidgets('a long row of controls scrolls on a phone and wraps nowhere', (
    tester,
  ) async {
    Widget row({required bool scrolls}) => Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 300,
        child: GalleryControl(
          label: 'Group',
          scrolls: scrolls,
          children: [
            for (var i = 0; i < 9; i++)
              SizedBox(key: ValueKey(i), width: 54, height: 48),
          ],
        ),
      ),
    );
    double top(int i) => tester.getTopLeft(find.byKey(ValueKey(i))).dy;

    await pump(tester, row(scrolls: false));
    expect(top(8), greaterThan(top(0)));

    await pump(tester, row(scrolls: true));
    expect(top(8), top(0));
    final last = find.byKey(const ValueKey(8));
    expect(tester.getRect(last).left, greaterThan(300));
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(tester.getRect(last).right, lessThanOrEqualTo(312));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tile is a button for a finger, a pointer, and the keyboard', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    // As on a computer, where hover and focus show.
    final strategy = FocusManager.instance.highlightStrategy;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = strategy);
    var opened = 0;
    await pump(
      tester,
      Center(
        child: SizedBox.square(
          dimension: 64,
          child: GalleryTile(
            index: 0,
            quiet: true,
            onTap: () => opened++,
            child: const Text('Tin'),
          ),
        ),
      ),
    );
    final tile = find.byType(GalleryTile);
    await tester.tap(tile);
    expect(opened, 1);
    expect(
      tester.getSemantics(find.text('Tin')),
      matchesSemantics(
        label: 'Tin',
        isButton: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );

    // A quiet tile draws nothing until something is on it.
    final canvas = find.descendant(
      of: tile,
      matching: find.byType(WiredCanvas),
    );
    expect(canvas, findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(tile));
    await tester.pump();
    expect(canvas, findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(canvas, findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(canvas, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 2);
    semantics.dispose();
  });

  testWidgets('a control is named beside its choices, or over them', (
    tester,
  ) async {
    const control = GalleryControl(
      label: 'Weight',
      children: [Text('Thin'), Text('Bold')],
    );
    await pump(tester, const Align(child: control));
    expect(
      tester.getTopLeft(find.text('Thin')).dx,
      greaterThanOrEqualTo(tester.getTopRight(find.text('Weight')).dx),
    );
    await pump(
      tester,
      const Align(child: control),
      direction: TextDirection.rtl,
    );
    expect(
      tester.getTopRight(find.text('Thin')).dx,
      lessThanOrEqualTo(tester.getTopLeft(find.text('Weight')).dx),
    );
    await pump(tester, const Align(child: control), size: const Size(360, 700));
    expect(
      tester.getTopLeft(find.text('Thin')).dy,
      greaterThan(tester.getBottomLeft(find.text('Weight')).dy),
    );
  });

  testWidgets('a closer look scrolls on a small phone, and closes', (
    tester,
  ) async {
    await pump(
      tester,
      const GalleryPreview(
        title: 'tin',
        detail: '0xE000',
        children: [
          PreviewRow(
            index: 0,
            title: 'Sizes',
            drawings: [
              (SizedBox.square(dimension: 24), '24px'),
              (SizedBox.square(dimension: 96), '96px'),
            ],
          ),
          GalleryEmpty('Nothing else here'),
        ],
      ),
      size: const Size(320, 420),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('0xE000'), findsOneWidget);
    expect(find.text('Nothing else here'), findsOneWidget);
    await tester.ensureVisible(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Close').hitTestable(), findsOneWidget);
  });
}
