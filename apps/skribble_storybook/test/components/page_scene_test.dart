import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/page_scene.dart';

import '../support/skribble_fonts.dart';

void main() {
  setUpAll(loadSkribbleFonts);

  Widget app(Widget child, {Brightness brightness = Brightness.light}) =>
      WiredMaterialApp(
        wiredTheme: WiredThemeData.cuddly(brightness: brightness),
        home: Center(child: child),
      );

  WiredMeadow meadow(WidgetTester tester) =>
      tester.widget<WiredMeadow>(find.byType(WiredMeadow));

  test('no two pages share an animal or a meadow', () {
    expect(
      {for (final scene in PageScene.values) scene.guest},
      hasLength(PageScene.values.length),
    );
    expect(
      {for (final scene in PageScene.values) scene.seed},
      hasLength(PageScene.values.length),
    );
  });

  test('the sky takes its wash, and blue needs none', () {
    final day = WiredThemeData.cuddly();
    final night = WiredThemeData.cuddly(brightness: Brightness.dark);
    expect(PageScene.layout.skyWash(day), day.accentAt(2));
    expect(PageScene.layout.skyWash(night), night.accentAt(2));
    expect(PageScene.glass.skyWash(day), isNull);
    // A peach sunrise is a rosy dusk, not a red one.
    expect(PageScene.inputs.skyWash(day), day.accentAt(5));
    expect(PageScene.inputs.skyWash(night), isNot(night.accentAt(5)));
  });

  for (final brightness in Brightness.values) {
    testWidgets('every postcard draws its page by ${brightness.name}', (
      tester,
    ) async {
      for (final scene in PageScene.values) {
        await tester.pumpWidget(
          app(
            SizedBox(width: 380, child: ScenePostcard(scene)),
            brightness: brightness,
          ),
        );
        expect(tester.takeException(), isNull, reason: scene.name);
        final WiredMeadow(:seed, :landmark, :rainbow) = meadow(tester);
        expect(
          (seed, landmark, rainbow),
          (
            scene.seed,
            scene.landmark,
            scene.rainbow,
          ),
        );
        expect(
          tester
              .widget<WiredMeadowFriend>(find.byType(WiredMeadowFriend))
              .friend,
          scene.guest,
        );
      }
    });
  }

  testWidgets('a postcard is as tall as asked and as wide as its card', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 300,
          child: ScenePostcard(PageScene.buttons, height: 90),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ScenePostcard)), const Size(300, 90));
  });

  testWidgets('a window is square, with the scene’s guest in it', (
    tester,
  ) async {
    for (final scene in PageScene.values) {
      await tester.pumpWidget(app(Center(child: SceneWindow(scene))));
      final window = tester.getRect(find.byType(SceneWindow));
      expect(window.size, const Size(76, 76));
      final guest = find.byType(WiredMeadowFriend);
      expect(tester.widget<WiredMeadowFriend>(guest).friend, scene.guest);
      expect(window.contains(tester.getRect(guest).topLeft), isTrue);
      expect(window.contains(tester.getRect(guest).topRight), isTrue);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a picture says nothing to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const Column(
          children: [
            SizedBox(width: 300, child: ScenePostcard(PageScene.emoji)),
            SceneWindow(PageScene.emoji),
          ],
        ),
      ),
    );
    expect(find.semantics.byLabel(RegExp('.+')), findsNothing);
    semantics.dispose();
  });
}
