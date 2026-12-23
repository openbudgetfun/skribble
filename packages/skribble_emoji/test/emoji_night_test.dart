import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

final WiredThemeData _day = WiredThemeData.cuddly();
final WiredThemeData _night = WiredThemeData.cuddly(
  brightness: Brightness.dark,
);

/// What a [width] by [height] pixel picture painted by [paint] shows on
/// [paper].
Future<List<Color>> _seen(
  Color paper,
  int width,
  int height,
  void Function(Canvas canvas) paint,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..drawColor(paper, BlendMode.src);
  paint(canvas);
  final image = await recorder.endRecording().toImage(width, height);
  final bytes = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  return [
    for (var i = 0; i < bytes.length; i += 4)
      Color.fromARGB(255, bytes[i], bytes[i + 1], bytes[i + 2]),
  ];
}

double _contrast(Color a, Color b) {
  final one = a.computeLuminance() + .05;
  final two = b.computeLuminance() + .05;
  return math.max(one, two) / math.min(one, two);
}

EmojiDrawing _drawing(
  EmojiArt art, {
  EmojiPalette palette = EmojiPalette.skribble,
  double size = 72,
}) => EmojiDrawing.art(
  art,
  size: size,
  config: emojiDrawConfig(_night, size),
  palette: palette,
);

/// The colours a drawing of [art] shows on night paper.
Future<List<Color>> _atNight(EmojiArt art, {EmojiPalette? palette}) => _seen(
  _night.fillColor,
  72,
  72,
  _drawing(
    art,
    palette: palette ?? EmojiPalette.skribble.on(_night),
  ).paint,
);

Color _at(List<Color> pixels, int x, int y) => pixels[y * 72 + x];

bool _isLight(Color color) => color.computeLuminance() > .6;

void main() {
  final grin = SkribbleEmoji.lookup('😀')!.drawing;
  final blackHeart = SkribbleEmoji.lookup('🖤')!.drawing;
  final dotted = SkribbleEmoji.lookup('🫥')!.drawing;

  group('EmojiPalette.on', () {
    test('takes the ink of a dark page', () {
      final palette = EmojiPalette.skribble.on(_night);
      expect(palette.bareInk, _night.textColor);
      expect(palette.colors, EmojiPalette.skribble.colors);
      expect(palette, EmojiPalette.skribble.on(_night));
      expect(palette.hashCode, EmojiPalette.skribble.on(_night).hashCode);
      expect(palette, isNot(EmojiPalette.skribble));
    });

    test('changes nothing on a light page', () {
      expect(EmojiPalette.skribble.on(_day), same(EmojiPalette.skribble));
      final onWash = _night.inkOn(WiredPalette.sunshine);
      expect(EmojiPalette.skribble.on(onWash), same(EmojiPalette.skribble));
    });

    test('keeps a pen you chose yourself', () {
      const chalk = Color(0xFFFFE9A8);
      final palette = EmojiPalette.skribble.copyWith(bareInk: chalk);
      expect(palette.on(_night).bareInk, chalk);
      expect(
        palette.copyWith(colors: {EmojiToken.red: chalk}).bareInk,
        chalk,
      );
    });
  });

  group('a drawing on night paper', () {
    test('draws a line with nothing beneath it in the light pen', () async {
      final pixels = await _atNight(dotted);
      final before = await _atNight(dotted, palette: EmojiPalette.skribble);
      expect(before.where(_isLight), isEmpty);
      expect(pixels.where(_isLight).length, greaterThan(200));
    });

    test('rims a black heart and leaves it black', () async {
      final pixels = await _atNight(blackHeart);
      expect(_at(pixels, 36, 40).computeLuminance(), lessThan(.05));
      expect(pixels.where(_isLight).length, greaterThan(100));
    });

    test('leaves an emoji that has its own colours alone', () async {
      expect(
        await _atNight(grin),
        await _atNight(grin, palette: EmojiPalette.skribble),
      );
    });

    test('keeps a dark line dark where it crosses a dark shape', () async {
      const striped = EmojiArt([
        EmojiShape('M6 6h24v24H6z', fill: EmojiPaint.black),
        EmojiShape('M10 18h16', stroke: EmojiPaint.ink),
      ]);
      final pixels = await _atNight(striped);
      expect(_at(pixels, 36, 36).computeLuminance(), lessThan(.05));
    });

    test('puts a rim behind the colours it meets', () async {
      const hair = EmojiArt([
        EmojiShape('M8 14h20v16H8z', fill: EmojiPaint.yellow),
        EmojiShape('M8 6h20v12H8z', fill: EmojiPaint.black),
      ]);
      final pixels = await _atNight(hair);
      // The hair's lower edge lies on the face, so no rim shows there.
      final onFace = [
        for (var y = 34; y < 42; y++) _at(pixels, 36, y),
      ];
      expect(onFace.where(_isLight).where((c) => c.b > .6), isEmpty);
      final onPage = [for (var y = 4; y < 14; y++) _at(pixels, 36, y)];
      expect(onPage.where((c) => c.b > .6), isNotEmpty);
    });

    test('moves a rim with its part', () {
      const art = EmojiArt([
        EmojiShape('M6 6h24v24H6z', fill: EmojiPaint.black, part: 'box'),
      ]);
      final rimmed = _drawing(art, palette: EmojiPalette.skribble.on(_night));
      expect(rimmed.parts, ['box']);
      expect(
        rimmed.boundsOf('box')!.width,
        greaterThan(_drawing(art).boundsOf('box')!.width),
      );
    });

    test('shows every emoji', () async {
      const size = 32;
      const columns = 44;
      final arts = {
        for (final entry in SkribbleEmoji.all)
          if (entry.tone == EmojiSkinTone.none) entry.art: entry,
      }.values.toList();
      final rows = (arts.length / columns).ceil();
      final palette = EmojiPalette.skribble.on(_night);
      final config = emojiDrawConfig(_night, size.toDouble());
      final pixels = await _seen(
        _night.fillColor,
        columns * size,
        rows * size,
        (canvas) {
          for (final (index, entry) in arts.indexed) {
            canvas
              ..save()
              ..translate(
                (index % columns) * size.toDouble(),
                (index ~/ columns) * size.toDouble(),
              );
            EmojiDrawing(
              entry,
              size: size.toDouble(),
              config: config,
              palette: palette,
            ).paint(canvas);
            canvas.restore();
          }
        },
      );
      final faint = [
        for (final (index, entry) in arts.indexed)
          if ([
                for (var y = 0; y < size; y++)
                  for (var x = 0; x < size; x++)
                    pixels[((index ~/ columns) * size + y) * columns * size +
                        (index % columns) * size +
                        x],
              ].where((c) => _contrast(c, _night.fillColor) >= 3).length <
              24)
            entry.emoji,
      ];
      expect(faint, isEmpty);
    });
  });

  group('widgets at night', () {
    Future<Uint8List> shot(
      WidgetTester tester,
      WiredThemeData theme,
      Widget child,
    ) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        WiredTheme(
          data: theme,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: RepaintBoundary(key: key, child: child),
            ),
          ),
        ),
      );
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = (await image.toByteData())!.buffer.asUint8List();
        image.dispose();
        return bytes;
      }))!;
    }

    int light(Uint8List bytes) {
      var count = 0;
      for (var i = 0; i < bytes.length; i += 4) {
        if (bytes[i + 3] > 200 && bytes[i] > 200 && bytes[i + 2] > 200) count++;
      }
      return count;
    }

    testWidgets('WiredEmoji draws bare lines in the theme ink', (tester) async {
      const emoji = WiredEmoji('🫥', size: 48);
      expect(light(await shot(tester, _night, emoji)), greaterThan(60));
      expect(light(await shot(tester, _day, emoji)), 0);
    });

    testWidgets('WiredEmoji.entry and .art do the same', (tester) async {
      const entry = WiredEmoji.entry(SkribbleEmojis.blackHeart, size: 48);
      expect(light(await shot(tester, _night, entry)), greaterThan(40));
      final art = WiredEmoji.art(dotted, size: 48);
      expect(light(await shot(tester, _night, art)), greaterThan(60));
    });

    testWidgets('dark ink stays dark on a bright wash', (tester) async {
      final wash = _night.inkOn(WiredPalette.sunshine);
      const emoji = WiredEmoji('🫥', size: 48);
      expect(light(await shot(tester, wash, emoji)), 0);
    });

    testWidgets('inline emoji follow the text around them', (tester) async {
      const text = WiredEmojiText('🫥', style: TextStyle(fontSize: 48));
      expect(light(await shot(tester, _night, text)), greaterThan(60));
      expect(light(await shot(tester, _day, text)), 0);
    });

    testWidgets('an animated emoji keeps its rim as it moves', (tester) async {
      const emoji = WiredAnimatedEmoji(
        '🖤',
        size: 48,
        progress: AlwaysStoppedAnimation(.4),
      );
      expect(light(await shot(tester, _night, emoji)), greaterThan(40));
    });

    testWidgets('a palette of your own keeps its colours', (tester) async {
      final palette = EmojiPalette.skribble.copyWith(
        bareInk: const Color(0xFFFF0000),
      );
      final emoji = WiredEmoji('🫥', size: 48, palette: palette);
      final bytes = await shot(tester, _night, emoji);
      expect(light(bytes), 0);
      expect(
        [
          for (var i = 0; i < bytes.length; i += 4)
            if (bytes[i] > 200 && bytes[i + 1] < 40) i,
        ].length,
        greaterThan(60),
      );
    });
  });
}
