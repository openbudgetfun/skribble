import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/src/wired_focus_frame.dart';
import 'package:skribble/src/wired_segment_wash.dart';
import 'package:skribble/src/wired_tick.dart';

import '../helpers/skribble_test_support.dart';

/// Whether two pictures of the same screen look different. A layer that comes
/// and goes can round the odd pixel another way, which no eye can see.
bool _differ(Uint8List a, Uint8List b) {
  var changed = 0;
  for (var i = 0; i < a.length; i += 4) {
    if (a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2]) changed++;
  }
  return changed > 4;
}

/// Every control answers a mouse, a finger, and the keyboard the same way, and
/// looks the same when it is off.
void main() {
  final controls = <String, Widget Function({required bool on})>{
    'WiredButton': ({required on}) =>
        WiredButton(onPressed: on ? () {} : null, child: const Text('Go')),
    'WiredFilledButton': ({required on}) => WiredFilledButton(
      onPressed: on ? () {} : null,
      child: const Text('Go'),
    ),
    'WiredOutlinedButton': ({required on}) => WiredOutlinedButton(
      onPressed: on ? () {} : null,
      child: const Text('Go'),
    ),
    'WiredElevatedButton': ({required on}) => WiredElevatedButton(
      onPressed: on ? () {} : null,
      child: const Text('Go'),
    ),
    'WiredTextButton': ({required on}) =>
        WiredTextButton(onPressed: on ? () {} : null, child: const Text('Go')),
    'WiredIconButton': ({required on}) =>
        WiredIconButton(icon: Icons.add, onPressed: on ? () {} : null),
    'WiredIconButton.bare': ({required on}) =>
        WiredIconButton.bare(icon: Icons.add, onPressed: on ? () {} : null),
    'WiredFloatingActionButton': ({required on}) => WiredFloatingActionButton(
      icon: Icons.add,
      onPressed: on ? () {} : null,
    ),
    'WiredCheckbox': ({required on}) =>
        WiredCheckbox(value: true, onChanged: on ? (_) {} : null),
    'WiredRadio': ({required on}) => WiredRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: on ? (_) {} : null,
    ),
    'WiredSwitch': ({required on}) =>
        WiredSwitch(value: true, onChanged: on ? (_) {} : null),
    'WiredCupertinoSwitch': ({required on}) =>
        WiredCupertinoSwitch(value: true, onChanged: on ? (_) {} : null),
    'WiredToggle': ({required on}) =>
        WiredToggle(value: true, onChanged: on ? (_) {} : null),
    'WiredSlider': ({required on}) =>
        WiredSlider(value: .5, onChanged: on ? (_) => false : null),
    'WiredFilterChip': ({required on}) => WiredFilterChip(
      label: const Text('Go'),
      onSelected: on ? (_) {} : null,
    ),
    'WiredChoiceChip': ({required on}) => WiredChoiceChip(
      label: const Text('Go'),
      onSelected: on ? (_) {} : null,
    ),
    'WiredActionChip': ({required on}) =>
        WiredActionChip(label: const Text('Go'), onPressed: on ? () {} : null),
    'WiredInputChip': ({required on}) => WiredInputChip(
      label: const Text('Go'),
      enabled: on,
      onPressed: () {},
    ),
    'WiredCombo': ({required on}) => WiredCombo<int>.options(
      options: on ? const {1: Text('Go')} : const {},
      value: 1,
    ),
    'WiredSwitchListTile': ({required on}) => WiredSwitchListTile(
      value: true,
      title: const Text('Go'),
      onChanged: on ? (_) {} : null,
    ),
    'WiredCheckboxListTile': ({required on}) => WiredCheckboxListTile(
      value: true,
      title: const Text('Go'),
      onChanged: on ? (_) {} : null,
    ),
  };

  void useKeyboardHighlights() {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
  }

  const stage = Key('stage');
  Widget sized(Widget control) => SizedBox(
    key: stage,
    width: 240,
    child: Center(child: control),
  );

  group('every control', () {
    for (final MapEntry(key: name, value: build) in controls.entries) {
      testWidgets('$name colours in under the mouse and more when held', (
        tester,
      ) async {
        await pumpWired(tester, sized(build(on: true)));
        await tester.pumpAndSettle();
        final rest = (await screenPixels(tester)).bytes;

        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(find.byKey(stage)));
        await tester.pumpAndSettle();
        final hovered = (await screenPixels(tester)).bytes;
        expect(_differ(hovered, rest), isTrue, reason: 'hovering shows');

        await mouse.down(tester.getCenter(find.byKey(stage)));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        final held = (await screenPixels(tester)).bytes;
        expect(
          _differ(held, hovered),
          isTrue,
          reason: 'holding shows more',
        );

        await mouse.cancel();
        await tester.pumpAndSettle();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(
          _differ((await screenPixels(tester)).bytes, rest),
          isFalse,
          reason: 'and settles',
        );
        await mouse.removePointer();
      });

      testWidgets('$name is one stop for the keyboard, with one ring', (
        tester,
      ) async {
        useKeyboardHighlights();
        final theme = WiredThemeData();
        await pumpWired(
          tester,
          Column(
            children: [
              sized(build(on: true)),
              const Focus(child: Text('after')),
            ],
          ),
          theme: theme,
        );
        expect(findFocusRings(), findsNothing);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(findFocusRings(), findsOneWidget);
        final size = tester.getSize(findFocusRings());

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(findFocusRings(), findsNothing);
        expect(size.isEmpty, isFalse);
      });

      testWidgets('$name gives up its colours and its stop when off', (
        tester,
      ) async {
        useKeyboardHighlights();
        final theme = WiredThemeData();
        await pumpWired(tester, sized(build(on: false)), theme: theme);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(findFocusRings(), findsNothing);

        final rest = await screenPixels(tester);
        for (final colour in [
          theme.activeColor,
          theme.accentColor,
          theme.markerColor,
        ]) {
          expect(rest.count(colour), 0, reason: '$colour');
        }

        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(tester.getCenter(find.byKey(stage)));
        await tester.pumpAndSettle();
        expect(
          _differ((await screenPixels(tester)).bytes, rest.bytes),
          isFalse,
        );
        await mouse.removePointer();
      });
    }
  });

  group('the focus ring', () {
    testWidgets('takes up no room and lets taps through', (tester) async {
      useKeyboardHighlights();
      var taps = 0;
      await pumpWired(
        tester,
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WiredFilledButton(onPressed: () {}, child: const Text('One')),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox(width: 200, height: 40),
              ),
            ],
          ),
        ),
      );
      final before = tester.getRect(findWired<WiredFilledButton>());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(findFocusRings(), findsOneWidget);
      expect(tester.getRect(findWired<WiredFilledButton>()), before);
      // Just under the button, where the ring reaches.
      await tester.tapAt(before.bottomCenter + const Offset(0, 3));
      expect(taps, 1);
    });

    testWidgets('is the theme ink round a band of the active colour', (
      tester,
    ) async {
      useKeyboardHighlights();
      const ink = Color(0xFFB00020);
      final theme = WiredThemeData(borderColor: ink);
      await pumpWired(
        tester,
        Center(
          child: WiredIconButton.bare(icon: Icons.add, onPressed: () {}),
        ),
        theme: theme,
      );
      expect((await screenPixels(tester)).count(ink), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final pixels = await screenPixels(tester);
      expect(pixels.count(ink), greaterThan(100));
      expect(pixels.count(theme.activeColor), greaterThan(100));
    });

    testWidgets('keeps paper inside it on a coloured card', (tester) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        ColoredBox(
          color: WiredPalette.sunshine,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: WiredFilledButton(onPressed: () {}, child: const Text('Go')),
          ),
        ),
        theme: theme,
      );
      Future<int> paper() async {
        final box = tester.getRect(findWired<WiredFilledButton>());
        return (await screenPixels(tester)).count(
          theme.fillColor,
          within: Rect.fromLTRB(box.left, box.top - 6, box.right, box.top + 6),
        );
      }

      expect(await paper(), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(await paper(), greaterThan(40));
    });

    testWidgets('stays away while a slider is dragged and comes with a key', (
      tester,
    ) async {
      useKeyboardHighlights();
      for (final slider in <Widget>[
        WiredSlider(value: .5, onChanged: (_) => true),
        WiredRangeSlider.between(
          start: .2,
          end: .8,
          onChanged: (_, _) => true,
        ),
        WiredCupertinoSlider(value: .5, onChanged: (_) {}),
      ]) {
        await pumpWired(tester, sized(slider));
        final ring = WiredThemeData().activeColor;
        final middle = tester.getCenter(find.byWidget(slider));
        await tester.dragFrom(middle, const Offset(30, 0));
        await tester.pumpAndSettle();
        expect(findFocusRings(), findsNothing, reason: '$slider');

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        final blue = (await screenPixels(tester)).count(ring);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(
          (await screenPixels(tester)).count(ring),
          greaterThan(blue),
          reason: '$slider',
        );
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('the splash of colour', () {
    testWidgets('jumps into place when motion is off', (tester) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        WiredMotion(
          enabled: false,
          child: Center(
            child: WiredOutlinedButton(
              onPressed: () {},
              child: const Text('Later'),
            ),
          ),
        ),
        theme: theme,
      );
      final touch = await tester.startGesture(
        tester.getCenter(findWired<WiredOutlinedButton>()),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(
        (await screenPixels(tester)).count(theme.pressedColor()),
        greaterThan(500),
      );
      await touch.up();
    });

    testWidgets('of a row leaves the switch in it alone', (tester) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        WiredSwitchListTile(
          value: true,
          title: const Text('Remind me'),
          onChanged: (_) {},
        ),
        theme: theme,
      );
      final blue = (await screenPixels(tester)).count(theme.activeColor);
      final touch = await tester.startGesture(
        tester.getCenter(find.text('Remind me')),
      );
      await tester.pumpAndSettle();
      final pixels = await screenPixels(tester);
      expect(pixels.count(theme.pressedColor()), greaterThan(1000));
      expect(pixels.count(theme.activeColor), blue);
      await touch.up();
    });
  });

  group('icons beside text', () {
    for (final (name, control, icon) in <(String, Widget, Finder)>[
      (
        'a list tile',
        const WiredListTile(
          leading: WiredIcon(icon: Icons.eco),
          title: Text('Sorrel'),
        ),
        findWired<WiredIcon>(),
      ),
      (
        'an error',
        const WiredInput(errorText: 'Too few'),
        findWired<WiredIcon>(),
      ),
      ('a search bar', const WiredSearchBar(), findWired<WiredSvgIcon>()),
      (
        'a dropdown',
        const WiredCombo<int>(items: []),
        findWired<WiredSvgIcon>(),
      ),
    ]) {
      testWidgets('grow with it in $name, but only so far', (tester) async {
        Future<double> at(double scale) async {
          await pumpWiredScaled(tester, control, scale: scale);
          return tester.getSize(icon.first).width;
        }

        final normal = await at(1);
        expect(await at(1.3), closeTo(normal * 1.3, .5));
        expect(await at(3), closeTo(normal * 1.6, .5));
        expect(await at(.8), normal);
      });
    }
  });

  group('controls beside text', () {
    for (final (name, control, drawing) in <(String, Widget, Finder)>[
      (
        'a checkbox',
        WiredCheckbox(value: true, onChanged: (_) {}),
        find.byType(Container),
      ),
      (
        'a radio',
        WiredRadio<int>(value: 1, groupValue: 1, onChanged: (_) {}),
        find.byType(WiredFocusFrame),
      ),
      (
        'a switch',
        WiredSwitch(value: true, onChanged: (_) {}),
        findWired<WiredCanvas>(),
      ),
      (
        'a Cupertino switch',
        WiredCupertinoSwitch(value: true, onChanged: (_) {}),
        findWired<WiredCanvas>(),
      ),
    ]) {
      testWidgets('grow with it as $name, but only so far', (tester) async {
        Future<double> at(double scale) async {
          await pumpWiredScaled(tester, control, scale: scale);
          await tester.pumpAndSettle();
          return tester.getSize(drawing.first).width;
        }

        final normal = await at(1);
        expect(await at(1.2), closeTo(normal * 1.2, .5));
        expect(await at(3), closeTo(normal * 1.4, .5));
        expect(await at(.8), normal);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('the ring of a destination', () {
    for (final (name, bar) in <(String, Widget)>[
      (
        'a navigation bar',
        WiredNavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: const [
            WiredNavigationDestination(icon: Icons.home, label: 'Garden'),
            WiredNavigationDestination(icon: Icons.eco, label: 'Seeds'),
          ],
        ),
      ),
      (
        'a bottom bar',
        WiredBottomNavigationBar(
          currentIndex: 0,
          onTap: (_) {},
          items: const [
            WiredBottomNavItem(icon: Icons.home, label: 'Garden'),
            WiredBottomNavItem(icon: Icons.eco, label: 'Seeds'),
          ],
        ),
      ),
    ]) {
      testWidgets('goes round its label too in $name', (tester) async {
        await pumpWired(tester, bar);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final ring = tester.getRect(findFocusRings());
        expect(
          ring.top,
          lessThan(tester.getRect(find.byType(WiredIcon).first).top),
        );
        final label = tester.getRect(find.text('Garden').first);
        expect(ring.bottom, greaterThanOrEqualTo(label.bottom));
        expect(ring.left, lessThanOrEqualTo(label.left));
        expect(ring.right, greaterThanOrEqualTo(label.right));
      });
    }
  });

  group('a text field', () {
    for (final (name, field) in <(String, Widget Function(bool enabled))>[
      ('WiredInput', (enabled) => WiredInput(enabled: enabled)),
      ('WiredTextArea', (enabled) => WiredTextArea(enabled: enabled)),
    ]) {
      testWidgets('$name colours in under the mouse until it has focus', (
        tester,
      ) async {
        final theme = WiredThemeData();
        final hover = Color.lerp(
          theme.fillColor,
          theme.pressedColor(theme.fillColor),
          .5,
        )!;
        await pumpWired(tester, field(true), theme: theme);
        Future<int> washed() async => (await screenPixels(tester)).count(hover);
        expect(await washed(), lessThan(50));

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.byType(EditableText)));
        await tester.pumpAndSettle();
        expect(await washed(), greaterThan(1000));

        await tester.showKeyboard(find.byType(EditableText));
        await tester.pumpAndSettle();
        expect(await washed(), lessThan(50));
      });

      testWidgets('$name is no stop when it is off', (tester) async {
        await pumpWired(tester, field(false));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(findFocusRings(), findsNothing);
        expect(
          tester
              .state<EditableTextState>(find.byType(EditableText))
              .widget
              .focusNode
              .hasFocus,
          isFalse,
        );
      });
    }

    testWidgets('quiets its error when it is off', (tester) async {
      final theme = WiredThemeData();
      Future<Color?> errorInk({required bool enabled}) async {
        await pumpWired(
          tester,
          WiredInput(enabled: enabled, errorText: 'Too few'),
          theme: theme,
        );
        return tester
            .renderObject<RenderParagraph>(
              find.text('Too few', findRichText: true),
            )
            .text
            .style
            ?.color;
      }

      expect(await errorInk(enabled: true), theme.textColor);
      expect(await errorInk(enabled: false), theme.disabledTextColor);
    });

    testWidgets('shows no handle under the caret for the keyboard', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredInput(controller: TextEditingController(text: 'Sorrel')),
      );
      final handle = find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            '${widget.painter.runtimeType}' == '_PinPainter',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(handle, findsNothing);

      await tester.tap(find.byType(EditableText));
      await tester.pumpAndSettle();
      expect(handle, findsWidgets);
    });
  });

  group('a choice that is switched off', () {
    for (final (name, control) in <(String, Widget)>[
      (
        'a choice chip',
        const WiredChoiceChip(label: Text('Day'), selected: true),
      ),
      (
        'a filter chip',
        const WiredFilterChip(label: Text('Day'), selected: true),
      ),
      (
        'an input chip',
        const WiredInputChip(
          label: Text('Day'),
          selected: true,
          enabled: false,
        ),
      ),
      (
        'a segmented button',
        const WiredSegmentedButton<int>(
          segments: [
            WiredButtonSegment(value: 1, label: Text('Day')),
            WiredButtonSegment(value: 2, label: Text('Week')),
          ],
          selected: {1},
          onSelectionChanged: null,
        ),
      ),
      (
        'toggle buttons',
        WiredToggleButtons(
          isSelected: const [true, false],
          onPressed: null,
          children: const [Text('Day'), Text('Week')],
        ),
      ),
      (
        'a sliding control',
        const WiredSlidingSegmentedControl<int>(
          children: {1: Text('Day'), 2: Text('Week')},
          groupValue: 1,
          onValueChanged: null,
        ),
      ),
    ]) {
      testWidgets('keeps a wash of ink, not the marker, on $name', (
        tester,
      ) async {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            WiredColorway.sunny,
            brightness: brightness,
          );
          await pumpWired(tester, control, theme: theme);
          await tester.pumpAndSettle();
          final pixels = await screenPixels(tester);
          expect(pixels.count(theme.markerColor), 0);
          expect(pixels.count(theme.chosenOffColor), greaterThan(300));
        }
      });
    }
  });

  group('list tiles beside large text', () {
    testWidgets('end their controls on one line', (tester) async {
      for (final scale in [1.0, 2.0]) {
        await pumpWiredScaled(
          tester,
          Column(
            children: [
              WiredCheckboxListTile(
                value: true,
                onChanged: (_) {},
                title: const Text('Peas'),
              ),
              WiredSwitchListTile(
                value: true,
                onChanged: (_) {},
                title: const Text('Beans'),
              ),
            ],
          ),
          scale: scale,
        );
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byType(WiredTick)).right,
          closeTo(tester.getRect(findWired<WiredSwitch>()).right, 1.5),
          reason: 'at $scale',
        );
      }
    });
  });

  group('WiredListTile.enabled', () {
    testWidgets('mutes the words and ignores taps', (tester) async {
      var taps = 0;
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        WiredListTile(
          title: const Text('Sorrel'),
          onTap: () => taps++,
          enabled: false,
        ),
        theme: theme,
      );
      await tester.tap(find.text('Sorrel'));
      expect(taps, 0);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Sorrel'))).style.color,
        theme.disabledTextColor,
      );
      expectSemantics(
        tester,
        find.text('Sorrel'),
        isEnabled: false,
        hasTapAction: false,
      );
    });
  });
}
