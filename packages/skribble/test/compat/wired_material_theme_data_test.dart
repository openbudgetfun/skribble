import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../helpers/skribble_test_support.dart';

/// Material's own controls inside a skribble app. They are the subject here:
/// `toThemeData` gives them skribble's ink, washes, and lettering.
void main() {
  final day = WiredThemeData.colorway(WiredColorway.sunny);
  final night = WiredThemeData.colorway(
    WiredColorway.sunny,
    brightness: Brightness.dark,
  );

  double contrast(Color a, Color b) {
    final (one, two) = (a.computeLuminance() + .05, b.computeLuminance() + .05);
    return one > two ? one / two : two / one;
  }

  const screen = ValueKey('screen');

  /// Everything on the screen, open menus and dialogs included.
  Future<PaintedPixels> screenPixels(WidgetTester tester) =>
      repaintedPixels(tester, find.byKey(screen));

  /// Pumps [child] on a page of a Material app in [theme].
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    WiredThemeData? theme,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: screen,
        child: WiredMaterialApp(
          wiredTheme: theme ?? day,
          debugShowCheckedModeBanner: false,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: Directionality(
              textDirection: direction,
              child: Scaffold(body: Center(child: child)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The colour the icon or words in [finder] are drawn in.
  Color inkOf(WidgetTester tester, Finder finder) => tester
      .widget<RichText>(
        find.descendant(of: finder, matching: find.byType(RichText)),
      )
      .text
      .style!
      .color!;

  group('Colours', () {
    test('every surface is paper, by day and at night', () {
      for (final theme in [day, night]) {
        final scheme = theme.toColorScheme();
        for (final surface in [
          scheme.surface,
          scheme.surfaceDim,
          scheme.surfaceBright,
          scheme.surfaceContainerLowest,
          scheme.surfaceContainerLow,
          scheme.surfaceContainer,
          scheme.surfaceContainerHigh,
        ]) {
          expect(surface, theme.fillColor);
        }
        expect(
          contrast(scheme.surfaceContainerHighest, scheme.onSurface),
          greaterThan(4.5),
        );
      }
    });

    test('a theme on night paper is dark without being told', () {
      expect(night.toThemeData().brightness, Brightness.dark);
      expect(day.toThemeData().brightness, Brightness.light);
      expect(
        night.toThemeData(brightness: Brightness.light).brightness,
        Brightness.light,
      );
    });

    test('each colourway keeps labels readable on its fills', () {
      for (final colorway in WiredColorway.values) {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            colorway,
            brightness: brightness,
          );
          final scheme = theme.toColorScheme();
          for (final (fill, label) in [
            (scheme.primary, scheme.onPrimary),
            (scheme.secondary, scheme.onSecondary),
            (scheme.primaryContainer, scheme.onPrimaryContainer),
            (scheme.tertiary, scheme.onTertiary),
            (scheme.surface, scheme.onSurface),
            (scheme.surface, scheme.onSurfaceVariant),
          ]) {
            expect(
              contrast(fill, label),
              greaterThan(4.5),
              reason: '$colorway $brightness: $label on $fill',
            );
          }
        }
      }
    });
  });

  group('Menus and pickers with only a night theme', () {
    testWidgets('a popup menu opens on night paper', (tester) async {
      await pump(
        tester,
        PopupMenuButton<int>(
          child: const Text('Open'),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 1, child: Text('Water')),
          ],
        ),
        theme: night,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final pixels = await screenPixels(tester);
      final item = tester.getRect(find.text('Water'));
      expect(pixels.at(item.topRight + const Offset(6, 2)), night.fillColor);
      expect(
        contrast(inkOf(tester, find.text('Water')), night.fillColor),
        greaterThan(4.5),
      );
    });

    testWidgets('a date picker marks the chosen day in the marker', (
      tester,
    ) async {
      await pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showDatePicker(
              context: context,
              initialDate: DateTime(2026, 4, 14),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
            ),
            child: const Text('Open'),
          ),
        ),
        theme: night,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final pixels = await screenPixels(tester);
      final chosen = tester.getRect(find.text('14'));
      expect(
        pixels.count(night.markerColor, within: chosen.inflate(8)),
        greaterThan(100),
      );
      final other = tester.getRect(find.text('20'));
      expect(pixels.at(other.topLeft - const Offset(4, 4)), night.fillColor);
      expect(
        contrast(inkOf(tester, find.text('20')), night.fillColor),
        greaterThan(4.5),
      );
    });
  });

  group('Icon buttons', () {
    testWidgets('a filled one shows its icon', (tester) async {
      for (final theme in [day, night]) {
        await pump(
          tester,
          IconButton.filled(
            onPressed: () {},
            icon: const Icon(Icons.favorite, key: ValueKey('icon')),
          ),
          theme: theme,
        );
        expect(
          contrast(
            inkOf(tester, find.byKey(const ValueKey('icon'))),
            theme.borderColor,
          ),
          greaterThan(4.5),
        );
      }
    });

    testWidgets('a plain one takes the ink of whatever it lies on', (
      tester,
    ) async {
      await pump(
        tester,
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.favorite, key: ValueKey('icon')),
        ),
      );
      expect(
        inkOf(tester, find.byKey(const ValueKey('icon'))),
        day.textColor,
      );

      const card = Color(0xFF123456);
      await pump(
        tester,
        WiredThemeScope(
          data: day.copyWith(textColor: card),
          child: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite, key: ValueKey('icon')),
          ),
        ),
      );
      expect(inkOf(tester, find.byKey(const ValueKey('icon'))), card);
    });
  });

  group('Buttons', () {
    testWidgets('the loud one is filled with the accent, inside ink', (
      tester,
    ) async {
      var presses = 0;
      await pump(
        tester,
        FilledButton(onPressed: () => presses++, child: const Text('Save')),
      );
      final box = tester.getRect(find.text('Save')).inflate(20);
      final pixels = await screenPixels(tester);
      expect(
        pixels.count(day.accentColor, within: box),
        greaterThan(500),
      );
      expect(
        pixels.count(day.borderColor, within: box),
        greaterThan(100),
      );

      await tester.tap(find.text('Save'));
      expect(presses, 1);
    });

    testWidgets('one that is off has no fill', (tester) async {
      await pump(
        tester,
        const FilledButton(onPressed: null, child: Text('Save')),
      );
      final box = tester.getRect(find.text('Save')).inflate(20);
      final pixels = await screenPixels(tester);
      expect(pixels.count(day.accentColor, within: box), 0);
      expect(pixels.count(day.borderColor, within: box), 0);
    });

    testWidgets('text buttons are underlined at every text size', (
      tester,
    ) async {
      for (final scale in [1.0, 2.0]) {
        await pump(
          tester,
          TextButton(onPressed: () {}, child: const Text('Skip')),
          scale: scale,
        );
        final label = tester.getRect(find.text('Skip'));
        final pixels = await screenPixels(tester);
        // A band just under the letters holds a line as wide as the word.
        var inked = 0;
        for (var x = label.left; x < label.right; x++) {
          for (var y = label.bottom - 2; y < label.bottom + 8; y++) {
            if (pixels.at(Offset(x, y)) != day.fillColor) {
              inked++;
              break;
            }
          }
        }
        expect(inked, greaterThan(label.width * .9), reason: 'at $scale');
      }
    });

    testWidgets('keyboard focus rings a button and a field', (tester) async {
      await pump(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(onPressed: () {}, child: const Text('Preview')),
            const SizedBox(height: 40),
            const SizedBox(width: 240, child: TextField()),
          ],
        ),
      );
      expect((await screenPixels(tester)).count(day.activeColor), 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        (await screenPixels(tester)).count(day.activeColor),
        greaterThan(100),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        (await screenPixels(tester)).count(day.activeColor),
        greaterThan(100),
      );
    });
  });

  group('Controls', () {
    testWidgets('checked, on, and chosen ones fill with the active colour', (
      tester,
    ) async {
      for (final control in <Widget Function({required bool on})>[
        ({required on}) => Checkbox(value: on, onChanged: (_) {}),
        ({required on}) => Switch(value: on, onChanged: (_) {}),
        ({required on}) => Slider(value: on ? .8 : 0, onChanged: (_) {}),
      ]) {
        await pump(tester, control(on: false));
        final off = (await screenPixels(tester)).count(day.activeColor);
        await pump(tester, control(on: true));
        final on = (await screenPixels(tester)).count(day.activeColor);
        expect(on, greaterThan(off + 50), reason: '${control(on: true)}');
      }
    });

    testWidgets('a slider keeps its ink still as it moves', (tester) async {
      var value = .3;
      await pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 300,
            child: Slider(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      final slider = Rect.fromCenter(
        center: const Offset(400, 300),
        width: 300,
        height: 48,
      );
      // The far end of the track, which the thumb never reaches.
      final end = Rect.fromLTRB(
        slider.right - 60,
        slider.top,
        slider.right,
        slider.bottom,
      );
      final before = await screenPixels(tester);
      await tester.tapAt(slider.center);
      await tester.pumpAndSettle();
      expect(value, closeTo(.5, .05));
      final after = await screenPixels(tester);
      for (var x = end.left; x < end.right; x++) {
        for (var y = end.top; y < end.bottom; y++) {
          expect(after.at(Offset(x, y)), before.at(Offset(x, y)));
        }
      }
    });

    testWidgets('a pointer over a chip washes it, and leaving clears it', (
      tester,
    ) async {
      await pump(
        tester,
        ActionChip(label: const Text('Share'), onPressed: () {}),
      );
      final edge = tester.getRect(find.text('Share')).centerLeft;
      final spot = edge - const Offset(3, 0);
      final idle = (await screenPixels(tester)).at(spot);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(edge);
      await tester.pumpAndSettle();
      expect((await screenPixels(tester)).at(spot), isNot(idle));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect((await screenPixels(tester)).at(spot), idle);
    });
  });

  group('Skribble widgets ignore the look meant for Material ones', () {
    /// A Material theme nobody could miss.
    ThemeData loud() {
      const shape = RoundedRectangleBorder(
        side: BorderSide(color: Color(0xFFFF00FF), width: 6),
      );
      const words = TextStyle(fontSize: 40);
      const style = ButtonStyle(
        shape: WidgetStatePropertyAll(shape),
        side: WidgetStatePropertyAll(
          BorderSide(color: Color(0xFFFF00FF), width: 6),
        ),
        backgroundColor: WidgetStatePropertyAll(Color(0xFFFF00FF)),
        textStyle: WidgetStatePropertyAll(words),
      );
      return day.toThemeData().copyWith(
        cardTheme: const CardThemeData(shape: shape),
        dialogTheme: const DialogThemeData(shape: shape),
        textButtonTheme: const TextButtonThemeData(style: style),
        checkboxTheme: const CheckboxThemeData(
          shape: shape,
          side: BorderSide(color: Color(0xFFFF00FF), width: 6),
        ),
      );
    }

    for (final (name, build) in <(String, Widget Function())>[
      ('WiredCard', () => WiredCard(child: const Text('Roses'))),
      ('WiredDialog', () => const WiredDialog(child: Text('Roses'))),
      (
        'WiredFilledButton',
        () => WiredFilledButton(onPressed: () {}, child: const Text('Save')),
      ),
      (
        'WiredTextButton',
        () => WiredTextButton(onPressed: () {}, child: const Text('Skip')),
      ),
      ('WiredCheckbox', () => WiredCheckbox(value: true, onChanged: (_) {})),
    ]) {
      testWidgets(name, (tester) async {
        Future<PaintedPixels> paint(ThemeData theme) async {
          await pump(tester, Theme(data: theme, child: build()));
          return screenPixels(tester);
        }

        final own = await paint(day.toThemeData());
        final under = await paint(loud());
        expect(under.bytes, own.bytes);
      });
    }
  });

  group('Theme changes', () {
    testWidgets('day turns to night without a jump or an error', (
      tester,
    ) async {
      Widget page(WiredThemeData theme) => WiredMaterialApp(
        wiredTheme: theme,
        home: Scaffold(
          appBar: AppBar(title: const Text('Garden')),
          body: ListView(
            children: [
              const TextField(decoration: InputDecoration(labelText: 'Name')),
              Row(
                children: [
                  FilledButton(onPressed: () {}, child: const Text('Save')),
                  TextButton(onPressed: () {}, child: const Text('Skip')),
                  IconButton.filled(
                    onPressed: () {},
                    icon: const Icon(Icons.favorite),
                  ),
                ],
              ),
              const Card(child: ListTile(title: Text('Roses'))),
              Slider(value: .4, onChanged: (_) {}),
              ChoiceChip(
                label: const Text('Small'),
                selected: true,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(page(day));
      await tester.pumpWidget(page(night));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    test('equal themes make equal outlines', () {
      final one = day.toThemeData().cardTheme.shape;
      final two = day.toThemeData().cardTheme.shape;
      expect(one, two);
      expect(one.hashCode, two.hashCode);
      expect(night.toThemeData().cardTheme.shape, isNot(one));
    });
  });

  testWidgets('everything fits right to left at large text', (tester) async {
    await pump(
      tester,
      SingleChildScrollView(
        child: Column(
          children: [
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add),
              label: const Text('Plant a seed'),
            ),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                errorText: 'Add an @ to the address',
              ),
            ),
            SwitchListTile(
              value: true,
              onChanged: (_) {},
              title: const Text('Sprinklers'),
            ),
            CheckboxListTile(
              value: true,
              onChanged: (_) {},
              title: const Text('Tulips'),
            ),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Day')),
                ButtonSegment(value: 1, label: Text('Week')),
              ],
              selected: const {1},
              onSelectionChanged: (_) {},
            ),
          ],
        ),
      ),
      scale: 2,
      direction: TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
    expect(crampedText(tester.binding.rootElement!.renderObject!), isEmpty);
  });
}
