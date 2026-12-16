import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

void main() {
  group('EmojiEntry.identifier parity', () {
    test(
      'zero-RegExp identifier matches reference RegExp for all 3,963 entries',
      () {
        final strip = RegExp("[’'.!]");
        final sep = RegExp('[^a-z0-9]+');
        final trim = RegExp(r'^_+|_+$');
        for (final entry in SkribbleEmoji.all) {
          final expected = entry.name
              .toLowerCase()
              .replaceAll(strip, '')
              .replaceAll(sep, '_')
              .replaceAll(trim, '');
          expect(entry.identifier, expected, reason: entry.name);
        }
      },
    );
  });

  group('Tree-shakeable constants (SkribbleEmojis & SkribbleEmojiArt)', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: WiredThemeScope(
          data: WiredThemeData(),
          child: Center(child: child),
        ),
      ),
    );

    test('named emoji constants embed their EmojiArt drawing directly', () {
      expect(SkribbleEmojis.partyPopper.emoji, '🎉');
      expect(
        SkribbleEmojis.partyPopper.drawing,
        same(SkribbleEmojiArt.partyPopper),
      );
      expect(SkribbleEmojis.keycapHash.emoji, '#️⃣');
      expect(SkribbleEmojis.keycapAsterisk.emoji, '*️⃣');
      expect(SkribbleEmojis.pinata.name, 'piñata');
      expect(SkribbleEmojis.flagJapan.art, 'flag-jp');
      expect(SkribbleEmojiArt.partyPopper.shapes, isNotEmpty);
    });

    testWidgets('WiredEmoji.entry renders with Unicode name semantics', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        const WiredEmoji.entry(SkribbleEmojis.partyPopper, size: 44),
      );
      expect(tester.getSize(find.byType(WiredEmoji)), const Size.square(44));
      expect(find.bySemanticsLabel('party popper'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('WiredEmoji.art renders without catalog lookup', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        const WiredEmoji.art(
          SkribbleEmojiArt.partyPopper,
          size: 40,
          semanticLabel: 'Celebration',
        ),
      );
      expect(tester.getSize(find.byType(WiredEmoji)), const Size.square(40));
      expect(find.bySemanticsLabel('Celebration'), findsOneWidget);
      semantics.dispose();
    });

    test('emojiDrawingForArt caches prepared drawings by art identity', () {
      final config = emojiDrawConfig(WiredThemeData(), 36);
      final first = emojiDrawingForArt(
        SkribbleEmojiArt.partyPopper,
        size: 36,
        config: config,
      );
      final second = emojiDrawingForArt(
        SkribbleEmojiArt.partyPopper,
        size: 36,
        config: config,
      );
      expect(second, same(first));
    });
  });

  group('Emoji performance regression gates', () {
    test('warm identifier generation for all 3,963 entries stays fast', () {
      final entries = SkribbleEmoji.all;
      // Warm up JIT.
      for (final entry in entries) {
        entry.identifier;
      }

      final sw = Stopwatch()..start();
      var totalLen = 0;
      for (final entry in entries) {
        totalLen += entry.identifier.length;
      }
      sw.stop();

      expect(totalLen, greaterThan(0));
      expect(
        sw.elapsedMilliseconds,
        lessThan(40),
        reason: '3,963 zero-RegExp identifiers should finish well under 40 ms',
      );
    });

    test('warm EmojiDrawing preparation and painting stay fast', () {
      const sample = [
        SkribbleEmojis.grinningFace,
        SkribbleEmojis.partyPopper,
        SkribbleEmojis.rocket,
        SkribbleEmojis.redHeart,
        SkribbleEmojis.thumbsUp,
        SkribbleEmojis.womanTechnologist,
        SkribbleEmojis.flagJapan,
        SkribbleEmojis.fire,
        SkribbleEmojis.rainbow,
        SkribbleEmojis.guitar,
        SkribbleEmojis.pizza,
        SkribbleEmojis.octopus,
        SkribbleEmojis.unicorn,
        SkribbleEmojis.trophy,
        SkribbleEmojis.lightBulb,
        SkribbleEmojis.books,
        SkribbleEmojis.artistPalette,
        SkribbleEmojis.highVoltage,
        SkribbleEmojis.brain,
        SkribbleEmojis.globeShowingEuropeAfrica,
      ];

      // Warm up JIT and SVG flattening cache.
      final warmupCfg = DrawConfig.build(seed: 1);
      for (final entry in sample) {
        EmojiDrawing(entry, size: 40, config: warmupCfg);
      }

      // Measure fresh preparation with a new seed (full waver + ink pass).
      final freshCfg = DrawConfig.build(seed: 2);
      final drawings = <EmojiDrawing>[];
      final swPrep = Stopwatch()..start();
      for (final entry in sample) {
        drawings.add(EmojiDrawing(entry, size: 40, config: freshCfg));
      }
      swPrep.stop();

      // Measure 1,000 zero-allocation paints.
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final swPaint = Stopwatch()..start();
      for (var i = 0; i < 50; i++) {
        for (final drawing in drawings) {
          drawing.paint(canvas);
        }
      }
      swPaint.stop();
      recorder.endRecording().dispose();

      expect(
        swPrep.elapsedMilliseconds,
        lessThan(150),
        reason:
            '20 warm EmojiDrawing preparations should finish well under 150 ms',
      );
      expect(
        swPaint.elapsedMilliseconds,
        lessThan(120),
        reason: '1,000 EmojiDrawing paints should finish well under 120 ms',
      );
    });
  });
}
