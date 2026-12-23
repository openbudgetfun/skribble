import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

void main() {
  const boundary = Key('drawing');
  final day = WiredThemeData.cuddly();
  final night = WiredThemeData.cuddly(brightness: Brightness.dark);

  Future<void> pumpFriend(
    WidgetTester tester,
    Widget friend, {
    WiredThemeData? theme,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    final data = theme ?? day;
    return tester.pumpWidget(
      Directionality(
        textDirection: textDirection,
        child: WiredTheme(
          data: data,
          child: Center(
            child: RepaintBoundary(
              key: boundary,
              child: ColoredBox(
                color: data.fillColor,
                // The feet of some friends stand a little below their square.
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: friend,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<Uint8List> pixels(WidgetTester tester) async {
    final render = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundary),
    );
    return (await tester.runAsync(() async {
      final image = await render.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!.buffer.asUint8List();
    }))!;
  }

  /// How many pixels show each colour.
  Map<Color, int> colours(Uint8List bytes) {
    final counts = <Color, int>{};
    for (var i = 0; i < bytes.length; i += 4) {
      final color = Color.fromARGB(255, bytes[i], bytes[i + 1], bytes[i + 2]);
      counts.update(color, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  for (final theme in [day, night]) {
    final time = theme == day ? 'day' : 'night';
    testWidgets('draws eighteen different friends by $time', (tester) async {
      final drawings = <String>{};
      for (final friend in MeadowFriend.values) {
        await pumpFriend(tester, WiredMeadowFriend(friend), theme: theme);
        expect(tester.takeException(), isNull, reason: friend.name);
        final bytes = await pixels(tester);
        final painted = colours(bytes)..remove(theme.fillColor);
        // A drawing in ink and at least one colour, not a speck of one.
        expect(painted.length, greaterThan(2), reason: friend.name);
        expect(
          painted.values.fold(0, (sum, count) => sum + count),
          greaterThan(800),
          reason: friend.name,
        );
        drawings.add(String.fromCharCodes(bytes));
      }
      expect(MeadowFriend.values, hasLength(18));
      expect(drawings, hasLength(MeadowFriend.values.length));
    });
  }

  testWidgets('fills the square it is given', (tester) async {
    await pumpFriend(tester, const WiredMeadowFriend(MeadowFriend.rabbit));
    expect(
      tester.getSize(find.byType(WiredMeadowFriend)),
      const Size.square(84),
    );

    await pumpFriend(
      tester,
      const WiredMeadowFriend(MeadowFriend.rabbit, size: 40),
    );
    expect(
      tester.getSize(find.byType(WiredMeadowFriend)),
      const Size.square(40),
    );
  });

  testWidgets('survives having no room at all', (tester) async {
    for (final size in [0.0, 1.0, 600.0]) {
      await pumpFriend(
        tester,
        WiredMeadowFriend(MeadowFriend.snail, size: size),
      );
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });

  testWidgets('wears the colours of its theme', (tester) async {
    const friend = WiredMeadowFriend(MeadowFriend.snail);
    await pumpFriend(tester, friend);
    // Its shell is grape.
    expect(colours(await pixels(tester))[day.accentAt(4)], greaterThan(200));

    // The quiet colourway has no grape, but its lilac is the next thing to it.
    final quiet = WiredThemeData.colorway(WiredColorway.quiet);
    await pumpFriend(tester, friend, theme: quiet);
    final painted = colours(await pixels(tester));
    expect(painted[WiredPalette.lilac], greaterThan(200));
    expect(painted[day.accentAt(4)], isNull);
  });

  testWidgets('a chick is yellow in every vivid colourway', (tester) async {
    for (final way in WiredColorway.values) {
      if (way == WiredColorway.quiet) continue;
      await pumpFriend(
        tester,
        const WiredMeadowFriend(MeadowFriend.chick),
        theme: WiredThemeData.colorway(way),
      );
      expect(
        colours(await pixels(tester))[WiredPalette.sunshine],
        greaterThan(200),
        reason: way.name,
      );
    }
  });

  testWidgets('changes when it is given another friend', (tester) async {
    await pumpFriend(tester, const WiredMeadowFriend(MeadowFriend.frog));
    final frog = await pixels(tester);
    await pumpFriend(tester, const WiredMeadowFriend(MeadowFriend.owl));
    expect(await pixels(tester), isNot(frog));
    await pumpFriend(tester, const WiredMeadowFriend(MeadowFriend.frog));
    expect(await pixels(tester), frog);
  });

  testWidgets('says nothing unless it has a label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpFriend(tester, const WiredMeadowFriend(MeadowFriend.cat));
    expect(find.bySemanticsLabel(RegExp('.+')), findsNothing);

    await pumpFriend(
      tester,
      const WiredMeadowFriend(MeadowFriend.cat, semanticLabel: 'Your cat'),
    );
    expect(find.bySemanticsLabel('Your cat'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('faces the same way in every language', (tester) async {
    const friend = WiredMeadowFriend(MeadowFriend.horse);
    await pumpFriend(tester, friend);
    final ltr = await pixels(tester);
    await pumpFriend(tester, friend, textDirection: TextDirection.rtl);
    expect(await pixels(tester), ltr);
  });

  testWidgets('keeps the meadow company', (tester) async {
    await pumpFriend(
      tester,
      const SizedBox(
        width: 320,
        child: WiredMeadow(
          height: 160,
          guest: WiredMeadowFriend(MeadowFriend.hedgehog),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final meadow = tester.getRect(find.byType(WiredMeadow));
    expect(
      meadow.contains(tester.getCenter(find.byType(WiredMeadowFriend))),
      isTrue,
    );
  });
}
