import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/pages/font_specimen_page.dart';

import '../support/skribble_fonts.dart';

void main() {
  setUpAll(loadSkribbleFonts);

  Future<void> pump(WidgetTester tester, {double width = 1280}) async {
    tester.view
      ..physicalSize = Size(width, 4000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: WiredThemeData.cuddly(),
        home: const FontSpecimenPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  TextStyle letter(WidgetTester tester) =>
      tester.widget<Text>(find.text('Q').last).style!;

  testWidgets('shows a table for every block, with codepoints', (tester) async {
    await pump(tester);
    for (final name in FontSpecimenPage.characterBlocks.keys) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(find.text('0051'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('weight, style, and size change every letter', (tester) async {
    await pump(tester);
    expect(letter(tester).fontWeight, FontWeight.w400);
    await tester.tap(find.text('Black'));
    await tester.tap(find.text('Italic'));
    await tester.tap(find.text('48 px'));
    await tester.pump();
    expect(letter(tester).fontWeight, FontWeight.w900);
    expect(letter(tester).fontStyle, FontStyle.italic);
    expect(letter(tester).fontSize, 48);
    await tester.tap(find.text('Upright'));
    await tester.pump();
    expect(letter(tester).fontStyle, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the largest letters fit a phone', (tester) async {
    await pump(tester, width: 360);
    await tester.tap(find.text('48 px'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  test('the default font has drawn every character shown', () {
    final font = File(
      '../../packages/skribble_font_noto/assets/fonts/SkribbleNoto-Regular.ttf',
    ).readAsBytesSync();
    final drawn = _codepoints(ByteData.sublistView(font));
    for (final MapEntry(key: name, value: characters)
        in FontSpecimenPage.characterBlocks.entries) {
      expect(
        characters.runes.where((rune) => !drawn(rune)).map(String.fromCharCode),
        isEmpty,
        reason: name,
      );
    }
  });
}

/// Whether the font in [data] maps a codepoint to a glyph, from its format 4
/// or format 12 character map.
bool Function(int) _codepoints(ByteData data) {
  late int cmap;
  for (var i = 0; i < data.getUint16(4); i++) {
    final entry = 12 + i * 16;
    if (data.getUint32(entry) == 0x636d6170) cmap = data.getUint32(entry + 8);
  }
  final ranges = <(int, int)>[];
  for (var i = 0; i < data.getUint16(cmap + 2); i++) {
    final table = cmap + data.getUint32(cmap + 4 + i * 8 + 4);
    switch (data.getUint16(table)) {
      case 4:
        final segments = data.getUint16(table + 6) ~/ 2;
        for (var s = 0; s < segments; s++) {
          ranges.add((
            data.getUint16(table + 16 + segments * 2 + s * 2),
            data.getUint16(table + 14 + s * 2),
          ));
        }
      case 12:
        for (var g = 0; g < data.getUint32(table + 12); g++) {
          ranges.add((
            data.getUint32(table + 16 + g * 12),
            data.getUint32(table + 20 + g * 12),
          ));
        }
    }
  }
  return (rune) => ranges.any((range) => rune >= range.$1 && rune <= range.$2);
}
