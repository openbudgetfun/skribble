import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredMenuBar', () {
    testWidgets('renders menu bar with children', (tester) async {
      await pumpApp(
        tester,
        WiredMenuBar(
          children: [
            WiredSubmenuButton(
              menuChildren: [
                WiredMenuItemButton(onPressed: () {}, child: const Text('New')),
                WiredMenuItemButton(
                  onPressed: () {},
                  child: const Text('Open'),
                ),
              ],
              child: const Text('File'),
            ),
          ],
        ),
      );

      expect(find.byType(WiredMenuBar), findsOneWidget);
      expect(find.text('File'), findsOneWidget);
      expect(find.byType(RepaintBoundary), findsWidgets);
    });

    testWidgets('opens submenu on tap', (tester) async {
      await pumpApp(
        tester,
        WiredMenuBar(
          children: [
            WiredSubmenuButton(
              menuChildren: [
                WiredMenuItemButton(onPressed: () {}, child: const Text('Cut')),
                WiredMenuItemButton(
                  onPressed: () {},
                  child: const Text('Copy'),
                ),
              ],
              child: const Text('Edit'),
            ),
          ],
        ),
      );

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('calls onPressed for menu item', (tester) async {
      var pressed = false;

      await pumpApp(
        tester,
        WiredMenuBar(
          children: [
            WiredSubmenuButton(
              menuChildren: [
                WiredMenuItemButton(
                  onPressed: () => pressed = true,
                  child: const Text('Save'),
                ),
              ],
              child: const Text('File'),
            ),
          ],
        ),
      );

      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(pressed, isTrue);
    });
  });

  group('WiredMenuBar from the keyboard', () {
    late List<String> pressed;

    Future<void> pump(
      WidgetTester tester, {
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      pressed = [];
      WiredMenuItemButton item(String name) => WiredMenuItemButton(
        onPressed: () => pressed.add(name),
        child: Text(name),
      );
      await pumpWired(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WiredMenuBar(
              children: [
                WiredSubmenuButton(
                  menuChildren: [item('New'), item('Open')],
                  child: const Text('File'),
                ),
                WiredSubmenuButton(
                  menuChildren: [item('Undo'), item('Redo')],
                  child: const Text('Edit'),
                ),
                item('Help'),
              ],
            ),
            WiredButton(
              onPressed: () => pressed.add('After'),
              child: const Text('After'),
            ),
          ],
        ),
        textDirection: textDirection,
      );
    }

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    /// Whether the focus is on the place on the bar called [name].
    bool isOn(WidgetTester tester, String name) => tester
        .getSemantics(find.text(name))
        .getSemanticsData()
        .flagsCollection
        .isFocused
        .toBoolOrNull()!;

    testWidgets('takes one Tab, and the arrows go round it', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      expect(isOn(tester, 'File'), isFalse);
      await press(tester, LogicalKeyboardKey.tab);
      expect(isOn(tester, 'File'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(isOn(tester, 'File'), isFalse);
      expect(isOn(tester, 'Edit'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(isOn(tester, 'Help'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(isOn(tester, 'File'), isTrue);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(isOn(tester, 'Help'), isTrue);

      await press(tester, LogicalKeyboardKey.tab);
      expect(isOn(tester, 'Help'), isFalse);
      await press(tester, LogicalKeyboardKey.enter);
      expect(pressed, ['After']);
      semantics.dispose();
    });

    testWidgets('opens a menu, picks from it, and comes back', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.enter);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.text('New'), findsNothing);

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      expect(pressed, ['Redo']);
      expect(find.text('Redo'), findsNothing);
      expect(isOn(tester, 'Edit'), isTrue);
      semantics.dispose();
    });

    testWidgets('Escape closes the menu and puts the focus back', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('New'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.escape);
      expect(find.text('New'), findsNothing);
      expect(isOn(tester, 'File'), isTrue);
      semantics.dispose();
    });

    testWidgets('a button with no menu does its work', (tester) async {
      await pump(tester);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.space);
      expect(pressed, ['Help']);
    });

    testWidgets('the arrows follow the reading direction', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, textDirection: TextDirection.rtl);
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(isOn(tester, 'Edit'), isTrue);
      semantics.dispose();
    });

    testWidgets('an empty bar is no stop at all', (tester) async {
      var after = 0;
      await pumpWired(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const WiredMenuBar(children: []),
            WiredButton(onPressed: () => after++, child: const Text('After')),
          ],
        ),
      );
      await press(tester, LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.enter);
      expect(after, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('WiredDropdownMenu', () {
    testWidgets('renders with entries', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 300,
          child: WiredDropdownMenu<String>(
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: 'a', label: 'Alpha'),
              DropdownMenuEntry(value: 'b', label: 'Beta'),
            ],
            hintText: 'Select',
          ),
        ),
      );

      expect(find.byType(WiredDropdownMenu<String>), findsOneWidget);
      expect(find.byType(DropdownMenu<String>), findsOneWidget);
    });

    testWidgets('calls onSelected when item tapped', (tester) async {
      String? selected;

      await pumpApp(
        tester,
        SizedBox(
          width: 300,
          child: WiredDropdownMenu<String>(
            width: 300,
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: 'x', label: 'X-ray'),
              DropdownMenuEntry(value: 'y', label: 'Yankee'),
            ],
            onSelected: (v) => selected = v,
          ),
        ),
      );

      // Tap the dropdown to open it
      await tester.tap(find.byType(DropdownMenu<String>));
      await tester.pumpAndSettle();

      // Tap an option
      await tester.tap(find.text('Yankee').last);
      await tester.pumpAndSettle();

      expect(selected, 'y');
    });

    testWidgets('is as tall as a combo, and grows with its text', (
      tester,
    ) async {
      for (final scale in [1.0, 2.0]) {
        await pumpWiredScaled(
          tester,
          Column(
            children: [
              WiredDropdownMenu<String>(
                initialSelection: 'a',
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'a', label: 'Every day'),
                ],
              ),
              WiredCombo<String>.options(
                value: 'a',
                options: const {'a': Text('Every day')},
              ),
            ],
          ),
          scale: scale,
        );
        expect(
          tester.getSize(findWired<WiredDropdownMenu<String>>()).height,
          tester.getSize(findWired<WiredCombo<String>>()).height,
          reason: 'at $scale',
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('takes the full pen while it is open', (tester) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        WiredDropdownMenu<String>(
          initialSelection: 'a',
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 'a', label: 'Every day'),
            DropdownMenuEntry(value: 'b', label: 'Once a week'),
          ],
        ),
        theme: theme,
      );
      WiredRoundedRectangleBase field() =>
          paperOf(tester, WiredDropdownMenu<String>);
      expect(field().strokeWidth, theme.controlStrokeWidth);

      await tester.tap(find.byType(WiredDropdownMenu<String>));
      await tester.pumpAndSettle();
      expect(field().strokeWidth, theme.strokeWidth);
      expect(field().borderColor, theme.borderColor);

      await tester.tap(find.text('Once a week').last);
      await tester.pumpAndSettle();
      expect(field().strokeWidth, theme.controlStrokeWidth);

      // Taking it away while it is open is harmless.
      await tester.tap(find.byType(WiredDropdownMenu<String>));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders with initial selection', (tester) async {
      await pumpApp(
        tester,
        SizedBox(
          width: 300,
          child: WiredDropdownMenu<String>(
            initialSelection: 'b',
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: 'a', label: 'Alpha'),
              DropdownMenuEntry(value: 'b', label: 'Beta'),
            ],
          ),
        ),
      );

      expect(find.byType(WiredDropdownMenu<String>), findsOneWidget);
    });

    testWidgets('renders within WiredTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WiredTheme(
            data: WiredThemeData(borderColor: Colors.lime),
            child: Scaffold(
              body: WiredMenuBar(
                children: [
                  WiredSubmenuButton(
                    menuChildren: [
                      WiredMenuItemButton(
                        onPressed: () {},
                        child: const Text('Item'),
                      ),
                    ],
                    child: const Text('Menu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Menu'), findsOneWidget);
    });
  });

  group('WiredCheckboxMenuButton', () {
    Future<void> openMenu(WidgetTester tester, Widget menuChild) async {
      await pumpApp(
        tester,
        WiredMenuBar(
          children: [
            WiredSubmenuButton(
              menuChildren: [menuChild],
              child: const Text('View'),
            ),
          ],
        ),
      );
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders inside menu with label', (tester) async {
      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          value: false,
          onChanged: (_) {},
          child: const Text('Show rulers'),
        ),
      );

      expect(find.byType(WiredCheckboxMenuButton), findsOneWidget);
      expect(find.text('Show rulers'), findsOneWidget);
    });

    testWidgets('tapping calls onChanged with true when unchecked', (
      tester,
    ) async {
      bool? reported;

      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          value: false,
          onChanged: (v) => reported = v,
          child: const Text('Toggle'),
        ),
      );

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();

      expect(reported, isTrue);
    });

    testWidgets('tapping calls onChanged with false when checked', (
      tester,
    ) async {
      bool? reported;

      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          value: true,
          onChanged: (v) => reported = v,
          child: const Text('Toggle'),
        ),
      );

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();

      expect(reported, isFalse);
    });

    testWidgets('tristate cycles null to true', (tester) async {
      bool? reported;

      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          tristate: true,
          value: null,
          onChanged: (v) => reported = v,
          child: const Text('Tri'),
        ),
      );

      await tester.tap(find.text('Tri'));
      await tester.pumpAndSettle();

      expect(reported, isTrue);
    });

    testWidgets('tristate cycles true back to null', (tester) async {
      bool? reported;

      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          tristate: true,
          value: true,
          onChanged: (v) => reported = v,
          child: const Text('Tri'),
        ),
      );
      await tester.tap(find.text('Tri'));
      await tester.pumpAndSettle();

      expect(reported, isNull);
    });

    testWidgets('menu stays open by default after activation', (tester) async {
      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          value: false,
          onChanged: (_) {},
          child: const Text('Stay'),
        ),
      );

      await tester.tap(find.text('Stay'));
      await tester.pumpAndSettle();

      expect(find.text('Stay'), findsOneWidget);
    });

    testWidgets('closes menu when closeOnActivate is true', (tester) async {
      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          value: false,
          onChanged: (_) {},
          closeOnActivate: true,
          child: const Text('Dismiss'),
        ),
      );

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(find.text('Dismiss'), findsNothing);
    });

    testWidgets('renders leading rough checkbox icon', (tester) async {
      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          value: true,
          onChanged: (_) {},
          child: const Text('Checked item'),
        ),
      );

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      expect(checkbox.value, isTrue);
      // The icon is framed by a rough hand-drawn border
      // (RoughBoxDecoration), not a WiredCanvas like the radio icon.
      expect(
        find.descendant(
          of: find.byType(WiredCheckboxMenuButton),
          matching: findWiredCanvas,
        ),
        findsNothing,
      );
    });

    testWidgets('disabled without onChanged', (tester) async {
      await openMenu(
        tester,
        WiredCheckboxMenuButton(
          value: false,
          onChanged: null,
          child: const Text('Disabled'),
        ),
      );

      final item = tester.widget<MenuItemButton>(find.byType(MenuItemButton));
      expect(item.onPressed, isNull);
    });
  });

  group('WiredRadioMenuButton', () {
    Future<void> openMenu(WidgetTester tester, Widget menuChild) async {
      await pumpApp(
        tester,
        WiredMenuBar(
          children: [
            WiredSubmenuButton(
              menuChildren: [menuChild],
              child: const Text('Theme'),
            ),
          ],
        ),
      );
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders inside menu with label', (tester) async {
      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'light',
          groupValue: 'light',
          onChanged: (_) {},
          child: const Text('Light'),
        ),
      );

      expect(find.text('Light'), findsOneWidget);
      expect(find.byType(WiredRadioMenuButton<String>), findsOneWidget);
    });

    testWidgets('selected item reports checked semantics', (tester) async {
      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'light',
          groupValue: 'light',
          onChanged: (_) {},
          child: const Text('Light'),
        ),
      );

      final checkedSemantics = find.descendant(
        of: find.byType(WiredRadioMenuButton<String>),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.checked ?? false),
        ),
      );
      expect(checkedSemantics, findsOneWidget);
    });

    testWidgets('unselected item is not checked', (tester) async {
      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'dark',
          groupValue: 'light',
          onChanged: (_) {},
          child: const Text('Dark'),
        ),
      );

      final checkedSemantics = find.descendant(
        of: find.byType(WiredRadioMenuButton<String>),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && (widget.properties.checked ?? false),
        ),
      );
      expect(checkedSemantics, findsNothing);
    });

    testWidgets('tapping unselected item selects it and closes menu', (
      tester,
    ) async {
      String? reported;

      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'dark',
          groupValue: 'light',
          onChanged: (v) => reported = v,
          child: const Text('Dark'),
        ),
      );

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(reported, 'dark');
      expect(find.text('Dark'), findsNothing);
    });

    testWidgets('stays open when closeOnActivate is false', (tester) async {
      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'dark',
          groupValue: 'light',
          closeOnActivate: false,
          onChanged: (_) {},
          child: const Text('Dark'),
        ),
      );

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(find.text('Dark'), findsOneWidget);
    });

    testWidgets('toggleable selection toggles selected item off', (
      tester,
    ) async {
      String? reported;

      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'light',
          groupValue: 'light',
          toggleable: true,
          closeOnActivate: false,
          onChanged: (v) => reported = v,
          child: const Text('Light'),
        ),
      );

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();

      expect(reported, isNull);
    });

    testWidgets('disabled without onChanged', (tester) async {
      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'dark',
          groupValue: 'light',
          onChanged: null,
          child: const Text('Dark'),
        ),
      );

      final item = tester.widget<MenuItemButton>(find.byType(MenuItemButton));
      expect(item.onPressed, isNull);
    });

    testWidgets('draws hand-drawn radio icon', (tester) async {
      await openMenu(
        tester,
        WiredRadioMenuButton<String>(
          value: 'dark',
          groupValue: 'dark',
          onChanged: (_) {},
          child: const Text('Dark'),
        ),
      );

      // The leading icon paints a rough circle via WiredCanvas: the outer
      // ring and the inner dot when selected.
      expect(
        find.descendant(
          of: find.byType(WiredRadioMenuButton<String>),
          matching: findWiredCanvas,
        ),
        findsNWidgets(2),
      );
    });
  });

  group('the marks of a menu', () {
    final theme = WiredThemeData.cuddly();

    /// How much of the active wash the mark of the only item shows.
    Future<int> washOf(WidgetTester tester, Widget item) async {
      final pixels = await paintWired(tester, item, theme: theme);
      return pixels.count(theme.activeColor);
    }

    testWidgets('a checkbox fills with the active wash once checked', (
      tester,
    ) async {
      WiredCheckboxMenuButton box(bool? value, {bool enabled = true}) =>
          WiredCheckboxMenuButton(
            value: value,
            tristate: true,
            onChanged: enabled ? (_) {} : null,
            child: const Text('Rulers'),
          );
      expect(await washOf(tester, box(true)), greaterThan(40));
      expect(await washOf(tester, box(null)), greaterThan(40));
      expect(await washOf(tester, box(false)), 0);
      expect(await washOf(tester, box(true, enabled: false)), 0);
    });

    testWidgets('a radio fills with the active wash once selected', (
      tester,
    ) async {
      WiredRadioMenuButton<int> radio(int value, {bool enabled = true}) =>
          WiredRadioMenuButton<int>(
            value: value,
            groupValue: 1,
            onChanged: enabled ? (_) {} : null,
            child: const Text('Small'),
          );
      expect(await washOf(tester, radio(1)), greaterThan(80));
      expect(await washOf(tester, radio(2)), 0);
      expect(await washOf(tester, radio(1, enabled: false)), 0);
    });
  });

  group('WiredDropdownMenu field', () {
    testWidgets('opens from a pen chevron', (tester) async {
      await pumpApp(
        tester,
        WiredDropdownMenu<int>(
          dropdownMenuEntries: const [
            DropdownMenuEntry(value: 1, label: 'Spring'),
          ],
        ),
      );
      // One shows while the menu is closed, and its flip while it is open.
      expect(findWiredGlyph(SkribbleGlyphs.chevronDown), findsWidgets);
    });
  });

  group('menu rows', () {
    Future<void> open(WidgetTester tester, WiredThemeData theme) async {
      await pumpWired(
        tester,
        WiredMenuBar(
          children: [
            WiredSubmenuButton(
              menuChildren: [
                WiredMenuItemButton(
                  onPressed: () {},
                  child: const Text('Everything'),
                ),
                const WiredMenuItemButton(child: Text('Nothing yet')),
              ],
              child: const Text('View'),
            ),
          ],
        ),
        theme: theme,
      );
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
    }

    Color? inkOf(WidgetTester tester, String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.color;

    for (final brightness in Brightness.values) {
      testWidgets('an item that does nothing is written in quiet ink, '
          'in ${brightness.name}', (tester) async {
        final theme = WiredThemeData.cuddly(brightness: brightness);
        await open(tester, theme);
        expect(inkOf(tester, 'Everything'), theme.textColor);
        expect(inkOf(tester, 'Nothing yet'), theme.disabledTextColor);
      });
    }

    testWidgets('an open menu on a coloured card is on the page paper', (
      tester,
    ) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      await pumpWired(
        tester,
        WiredCard(
          color: theme.accentAt(0),
          child: WiredMenuBar(
            children: [
              WiredSubmenuButton(
                menuChildren: [
                  WiredMenuItemButton(
                    onPressed: () {},
                    child: const Text('Everything'),
                  ),
                ],
                child: const Text('View'),
              ),
            ],
          ),
        ),
        theme: theme,
      );
      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(inkOf(tester, 'Everything'), theme.textColor);
    });
  });
}
