import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/src/wired_activatable.dart';

import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

Finder get _ring => find.byType(WiredFocusRing);

void main() {
  // The field's own frame, and not the focus ring round it.
  WiredRoundedRectangleBase frame(WidgetTester tester) =>
      tester
              .widgetList<WiredCanvas>(find.byType(WiredCanvas))
              .firstWhere(
                (canvas) => find
                    .ancestor(
                      of: find.byWidget(canvas),
                      matching: _ring,
                    )
                    .evaluate()
                    .isEmpty,
              )
              .painter
          as WiredRoundedRectangleBase;
  Color outline(WidgetTester tester) => frame(tester).borderColor;
  double width(WidgetTester tester) => frame(tester).strokeWidth;

  testWidgets('WiredSearchBar uses full ink only while focused', (
    tester,
  ) async {
    final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
    await pumpWired(tester, const WiredSearchBar(), theme: theme);
    expect(outline(tester), theme.controlBorderColor);
    expect(width(tester), theme.controlStrokeWidth);
    await tester.tap(find.byType(WiredSearchBar));
    await tester.pumpAndSettle();
    expect(outline(tester), theme.borderColor);
    expect(width(tester), theme.strokeWidth);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(outline(tester), theme.controlBorderColor);
  });

  for (final field in const [WiredInput(), WiredTextArea()]) {
    testWidgets('${field.runtimeType} wears a ring while focused', (
      tester,
    ) async {
      final theme = WiredThemeData.cuddly(brightness: Brightness.dark);
      await pumpWired(tester, field, theme: theme);
      final size = tester.getSize(find.byWidget(field));
      expect(_ring, findsNothing);

      await tester.tap(find.byWidget(field));
      await tester.pumpAndSettle();
      expect(_ring, findsOneWidget);
      final ring =
          tester
                  .widget<WiredCanvas>(
                    find.descendant(
                      of: _ring,
                      matching: find.byType(WiredCanvas),
                    ),
                  )
                  .painter
              as WiredRoundedRectangleBase;
      expect(ring.borderColor, theme.borderColor);
      expect(ring.strokeWidth, theme.strokeWidth);
      // The field itself does not change, or move anything beside it.
      expect(outline(tester), theme.controlBorderColor);
      expect(width(tester), theme.controlStrokeWidth);
      expect(tester.getSize(find.byWidget(field)), size);
      final box = tester.getRect(find.byWidget(field));
      expect(tester.getRect(_ring).left, lessThan(box.left - 3));
      expect(tester.getRect(_ring).bottom, greaterThan(box.bottom + 3));

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(_ring, findsNothing);
    });
  }

  group('WiredInput', () {
    testWidgets(
      'disabled outlines use ink distinct from labels and idle fields',
      (tester) async {
        final theme = WiredThemeData();
        await pumpWired(tester, const WiredInput(enabled: false), theme: theme);
        expect(outline(tester), theme.disabledBorderColor);
        expect(outline(tester), isNot(theme.controlBorderColor));
        expect(outline(tester), isNot(theme.disabledTextColor));
      },
    );

    testWidgets('a disabled field gives up its paper and its focus', (
      tester,
    ) async {
      RoughFilter filler() =>
          tester.widget<WiredCanvas>(find.byType(WiredCanvas).first).fillerType;
      await pumpWired(tester, const WiredInput());
      expect(filler(), RoughFilter.solidFiller);
      await pumpWired(tester, const WiredInput(enabled: false));
      expect(filler(), RoughFilter.noFiller);
      await tester.tap(find.byType(WiredInput), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(_ring, findsNothing);
    });

    testWidgets('renders TextField', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: WiredInput())));

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('accepts text input via controller', (tester) async {
      final controller = TextEditingController();

      await pumpApp(tester, WiredInput(controller: controller));

      await tester.enterText(find.byType(TextField), 'hello world');

      expect(controller.text, 'hello world');
    });

    testWidgets('shows label text when provided', (tester) async {
      await pumpApp(tester, WiredInput(labelText: 'Username'));

      expect(find.text('Username'), findsOneWidget);
    });

    testWidgets('does not show label when labelText is null', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: WiredInput())));

      // With no labelText, Row should not contain a Text widget for the label.
      // Only the TextField and its internal hint text should be present.
      expect(
        find.descendant(
          of: find.byType(WiredInput),
          matching: find.byType(Text),
        ),
        findsNothing,
      );
    });

    testWidgets('shows hint text', (tester) async {
      await pumpApp(tester, WiredInput(hintText: 'Enter email'));

      // The hint text is rendered inside the TextField decoration.
      expect(find.text('Enter email'), findsOneWidget);
    });

    testWidgets('calls onChanged callback', (tester) async {
      String? changedValue;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredInput(onChanged: (value) => changedValue = value),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'test input');

      expect(changedValue, 'test input');
    });

    testWidgets('supports obscureText', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: WiredInput(obscureText: true))),
      );

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.obscureText, isTrue);
    });

    testWidgets('obscureText defaults to false', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: WiredInput())));

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.obscureText, isFalse);
    });

    testWidgets('applies custom label style', (tester) async {
      const labelStyle = TextStyle(fontSize: 20.0, color: Colors.red);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WiredInput(labelText: 'Styled', labelStyle: labelStyle),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text('Styled'));

      expect(text.style?.fontSize, 20.0);
      expect(text.style?.color, Colors.red);
    });

    testWidgets('disables editing when enabled is false', (tester) async {
      await pumpApp(tester, WiredInput(enabled: false, hintText: 'Locked'));

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enabled, isFalse);
      await tester.enterText(find.byType(TextField), 'nope');
      expect(find.text('nope'), findsNothing);
    });

    testWidgets('forwards keyboard configuration', (tester) async {
      await pumpApp(
        tester,
        WiredInput(
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
        ),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.keyboardType, TextInputType.emailAddress);
      expect(field.textInputAction, TextInputAction.send);
    });

    testWidgets('applies input formatters', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await pumpApp(
        tester,
        WiredInput(
          controller: controller,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      );

      await tester.enterText(find.byType(TextField), 'a1b2');
      expect(controller.text, '12');
    });

    testWidgets('calls onSubmitted', (tester) async {
      String? submitted;

      await pumpApp(
        tester,
        WiredInput(onSubmitted: (value) => submitted = value),
      );

      await tester.enterText(find.byType(TextField), 'hello');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(submitted, 'hello');
    });

    testWidgets('shows a maxLength counter', (tester) async {
      await pumpApp(tester, WiredInput(maxLength: 8));

      await tester.enterText(find.byType(TextField), '12345678');
      await tester.pump();
      expect(find.text('8/8'), findsOneWidget);
    });

    testWidgets('shows prefix and suffix widgets and icons', (tester) async {
      await pumpApp(
        tester,
        WiredInput(
          prefix: const Text('EUR'),
          suffix: const Text('.00'),
          prefixIcon: const Icon(Icons.attach_money),
          suffixIcon: const Icon(Icons.clear),
        ),
      );

      expect(find.text('EUR'), findsOneWidget);
      expect(find.text('.00'), findsOneWidget);
      expect(find.byIcon(Icons.attach_money), findsOneWidget);
      expect(find.byIcon(Icons.clear), findsOneWidget);
    });

    testWidgets('draws the error ink and error text while errorText is set', (
      tester,
    ) async {
      await pumpApp(tester, WiredInput(errorText: 'Required'));

      expect(find.text('Required'), findsOneWidget);
      final painter = tester.widget<WiredCanvas>(
        find.descendant(
          of: find.byType(WiredInput),
          matching: find.byType(WiredCanvas),
        ),
      );
      expect(
        (painter.painter as WiredRoundedRectangleBase).borderColor,
        WiredThemeData().errorColor,
      );
    });

    testWidgets('writes the error and counter below the ink, clear of it', (
      tester,
    ) async {
      await pumpWired(
        tester,
        const SizedBox(
          width: 300,
          child: WiredInput(errorText: 'Required', maxLength: 8),
        ),
      );

      final ink = tester.getRect(
        find.descendant(
          of: find.byType(WiredInput),
          matching: find.byType(WiredCanvas),
        ),
      );
      final error = tester.getRect(find.text('Required'));
      final counter = tester.getRect(find.text('0/8'));

      expect(error.top, greaterThan(ink.bottom));
      expect(counter.top, greaterThan(ink.bottom));
      expect(error.left - ink.left, greaterThanOrEqualTo(12));
    });

    testWidgets('writes the value in the theme text colour', (tester) async {
      const ink = Color(0xFFEEE8DD);
      await pumpWired(
        tester,
        const SizedBox(width: 300, child: WiredInput()),
        theme: WiredThemeData(textColor: ink),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.style?.color, ink);
    });

    testWidgets('autofocuses when requested', (tester) async {
      await pumpApp(tester, WiredInput(autofocus: true));

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofocus, isTrue);
    });
  });

  group('WiredInput label and error', () {
    testWidgets('writes its label in the shared field style', (tester) async {
      await pumpWired(tester, WiredInput(labelText: 'Name'));
      final style = tester.widget<Text>(find.text('Name')).style!;
      expect(style.fontWeight, kWiredFieldLabelStyle.fontWeight);
      expect(style.fontSize, kWiredFieldLabelStyle.fontSize);
    });

    testWidgets('says an error in ink that reads, beside an icon', (
      tester,
    ) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        WiredInput(labelText: 'Name', errorText: 'Add a name'),
        theme: theme,
      );
      final message = tester.widget<Text>(find.text('Add a name'));
      expect(message.style?.color, theme.textColor);
      expect(message.style?.fontWeight, FontWeight.bold);
      final icon = tester.widget<WiredIcon>(
        find.descendant(
          of: find.byType(WiredInput),
          matching: find.byType(WiredIcon),
        ),
      );
      expect(icon.icon, Icons.error_outline);
    });

    testWidgets('fills the field with paper, so it shows on a tint', (
      tester,
    ) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        ColoredBox(
          color: WiredPalette.sky,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: WiredInput(hintText: 'Name'),
          ),
        ),
      );
      final field = tester.getRect(find.byType(WiredInput));
      expect(
        pixels.at(field.centerRight - const Offset(30, 0)),
        theme.fillColor,
      );
    });
  });
}
