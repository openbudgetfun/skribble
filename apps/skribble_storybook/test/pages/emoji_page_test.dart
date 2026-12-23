import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/pages/emoji_page.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      WiredMaterialApp(wiredTheme: WiredThemeData(), home: const EmojiPage()),
    );
    await tester.pumpAndSettle();
  }

  Finder emoji(String text) => find.byWidgetPredicate(
    (widget) =>
        widget is WiredEmoji &&
        SkribbleEmoji.lookup(widget.emoji) == SkribbleEmoji.lookup(text),
  );

  testWidgets('opens on smileys with the catalog size', (tester) async {
    await pumpPage(tester);
    expect(find.text('Emoji, drawn by hand'), findsOneWidget);
    expect(
      find.textContaining('3,963 emoji'),
      findsOneWidget,
    );
    expect(emoji('😀'), findsWidgets);
  });

  testWidgets('switches groups with the group chips', (tester) async {
    await pumpPage(tester);
    expect(find.text('Smileys & Emotion'), findsOneWidget);
    await tester.tap(emoji('🍕'));
    await tester.pumpAndSettle();
    expect(find.text('Food & Drink'), findsOneWidget);
    final food = SkribbleEmoji.inGroup(EmojiGroup.foodAndDrink);
    expect(
      find.descendant(
        of: find.byType(SliverGrid),
        matching: emoji(food.first.emoji),
      ),
      findsOneWidget,
    );
  });

  testWidgets('searches by name and says when nothing matches', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.enterText(find.byType(TextField), 'party popper');
    await tester.pumpAndSettle();
    expect(emoji('🎉'), findsWidgets);
    expect(find.text('Smileys & Emotion'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz not an emoji');
    await tester.pumpAndSettle();
    expect(find.text('No emoji match "zzzz not an emoji"'), findsOneWidget);
  });

  testWidgets('shows every skin tone at once on a phone', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpPage(tester);

    final panel = tester.getRect(find.byType(ShowcasePanel).first);
    for (final tone in EmojiSkinTone.values) {
      final chip = tester.getRect(
        find.byWidgetPredicate(
          (widget) =>
              widget is WiredChoiceChip &&
              widget.semanticLabel == '${tone.label} skin tone',
        ),
      );
      expect(chip.left, greaterThan(panel.left), reason: tone.label);
      expect(chip.right, lessThan(panel.right), reason: tone.label);
    }
  });

  testWidgets('applies the chosen skin tone to toned emoji', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPage(tester);
    await tester.enterText(find.byType(TextField), 'thumbs up');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('dark skin tone'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is WiredEmoji && widget.emoji == '👍🏿',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('previews an emoji animated, at three sizes and weights', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.enterText(find.byType(TextField), 'popper');
    await tester.pumpAndSettle();
    await tester.tap(emoji('🎉').first);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('party popper'), findsOneWidget);
    await tester.ensureVisible(find.text('Close'));
    await tester.pump();
    expect(find.text('96 px'), findsOneWidget);
    expect(find.byType(WiredAnimatedEmoji), findsOneWidget);
    expect(find.text('Bold'), findsOneWidget);
    // The animation loops forever, so settle by time rather than idleness.
    await tester.tap(find.text('Close'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Bold'), findsNothing);
  });
}
