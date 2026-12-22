import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/pages/buttons_page.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

void main() {
  group('ButtonsPage', () {
    Future<void> navigateToButtons(WidgetTester tester) async {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Buttons'), 200);
      // Bring the whole card on screen so the tap lands on it.
      await tester.ensureVisible(find.text('Buttons'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buttons'));
      await tester.pumpAndSettle();
    }

    testWidgets('renders ButtonsPage', (tester) async {
      await navigateToButtons(tester);
      expect(find.byType(ButtonsPage), findsOneWidget);
    });

    testWidgets('rapid presses replace the live message without a queue', (
      tester,
    ) async {
      await navigateToButtons(tester);
      final ship = find.text('Ship it');
      await tester.ensureVisible(ship);
      await tester.pumpAndSettle();
      final position = tester.getCenter(ship);
      await tester.tap(ship);
      await tester.pumpAndSettle();
      final message = find.text('You pressed “Ship it”');
      expect(tester.getSemantics(message).flagsCollection.isLiveRegion, isTrue);

      await tester.tap(ship);
      await tester.pump();
      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();
      expect(message, findsNothing);
      expect(find.text('You pressed “Save draft”'), findsOneWidget);
      expect(tester.getCenter(ship), position);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(WiredSnackBarContent), findsNothing);
    });

    for (final width in [360.0, 1280.0]) {
      testWidgets('feedback floats clear of the trigger at width $width', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await navigateToButtons(tester);
        final ship = find.widgetWithText(WiredFilledButton, 'Ship it');
        final before = tester.getRect(ship);
        await tester.tap(ship);
        await tester.pumpAndSettle();

        final note = tester.getRect(find.byType(WiredSnackBarContent));
        expect(note.width, lessThanOrEqualTo(256));
        expect(note.center.dx, closeTo(width / 2, 1));
        expect(note.bottom, lessThan(800));
        expect(note.overlaps(before), isFalse);
        expect(tester.getRect(ship), before);
      });
    }

    testWidgets('Enter activates the focused button and keeps focus', (
      tester,
    ) async {
      await navigateToButtons(tester);
      final focus = Focus.of(tester.element(find.text('Ship it')));
      focus.requestFocus();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('You pressed “Ship it”'), findsOneWidget);
      expect(focus.hasPrimaryFocus, isTrue);
    });

    testWidgets('the disabled example gives no feedback', (tester) async {
      await navigateToButtons(tester);
      await tester.tap(find.widgetWithText(WiredFilledButton, 'Disabled'));
      await tester.pumpAndSettle();
      expect(find.byType(WiredSnackBarContent), findsNothing);
    });

    testWidgets('shows WiredButton section', (tester) async {
      await navigateToButtons(tester);
      await tester.scrollUntilVisible(
        find.text('WiredButton'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('WiredButton'), findsOneWidget);
    });

    testWidgets('has back button', (tester) async {
      await navigateToButtons(tester);
      expect(find.byType(StorybookBackButton), findsOneWidget);
    });

    testWidgets('navigates back to home', (tester) async {
      await navigateToButtons(tester);
      await tester.tap(find.text('Ship it'));
      await tester.pumpAndSettle();
      expect(find.byType(WiredSnackBarContent), findsOneWidget);
      await tester.tap(find.byType(StorybookBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Skribble Storybook'), findsOneWidget);
      expect(find.byType(WiredSnackBarContent), findsNothing);
    });

    testWidgets('renders WiredAppBar with Buttons title', (tester) async {
      await navigateToButtons(tester);
      expect(find.byType(WiredAppBar), findsOneWidget);
      expect(find.text('Buttons'), findsAtLeast(1));
    });

    testWidgets('shows WiredFilledButton section on scroll', (tester) async {
      await navigateToButtons(tester);
      await tester.scrollUntilVisible(
        find.text('WiredFilledButton'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('WiredFilledButton'), findsOneWidget);
    });

    testWidgets('shows WiredCupertinoButton section on scroll', (tester) async {
      await navigateToButtons(tester);
      await tester.scrollUntilVisible(
        find.text('WiredCupertinoButton'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('WiredCupertinoButton'), findsOneWidget);
    });
  });
}
