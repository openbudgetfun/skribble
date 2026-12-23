import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/src/wired_activatable.dart';

import '../helpers/finders.dart';
import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredTimePicker', () {
    Widget buildTimePicker({
      TimeOfDay? initialTime,
      ValueChanged<TimeOfDay>? onTimeSelected,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: WiredTimePicker(
                initialTime: initialTime,
                onTimeSelected: onTimeSelected,
              ),
            ),
          ),
        ),
      );
    }

    Finder timeFieldGestures() => find.descendant(
      of: find.byType(WiredTimePicker),
      matching: find.byType(GestureDetector),
    );

    Finder handCustomPaints() => find.descendant(
      of: find.byType(WiredTimePicker),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint &&
            widget.painter != null &&
            widget.painter.runtimeType.toString().contains('HandPainter'),
      ),
    );

    testWidgets('renders without error', (tester) async {
      await tester.pumpWidget(buildTimePicker());
      await tester.pumpAndSettle();

      expect(find.byType(WiredTimePicker), findsOneWidget);
    });

    testWidgets('contains RepaintBoundary wrapper', (tester) async {
      await tester.pumpWidget(buildTimePicker());
      await tester.pumpAndSettle();

      // WiredTimePicker uses buildWiredElement which wraps in
      // RepaintBoundary.
      expect(
        find.descendant(
          of: find.byType(WiredTimePicker),
          matching: findRepaintBoundary,
        ),
        findsWidgets,
      );
    });

    testWidgets('displays initial time', (tester) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 14, minute: 30)),
      );
      await tester.pumpAndSettle();

      // The hour and minute are displayed as zero-padded two-digit strings.
      expect(find.text('14'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
    });

    testWidgets('displays colon separator between hour and minute', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 9, minute: 5)),
      );
      await tester.pumpAndSettle();

      expect(find.text(' : '), findsOneWidget);
    });

    testWidgets('displays zero-padded hours and minutes', (tester) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 3, minute: 7)),
      );
      await tester.pumpAndSettle();

      // Single digit values should be zero-padded.
      expect(find.text('03'), findsOneWidget);
      expect(find.text('07'), findsOneWidget);
    });

    testWidgets('property defaults: initialTime and onTimeSelected are null', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Center(
          child: SizedBox(width: 400, height: 400, child: WiredTimePicker()),
        ),
      );
      await tester.pumpAndSettle();

      final widget = tester.widget<WiredTimePicker>(
        find.byType(WiredTimePicker),
      );
      expect(widget.initialTime, isNull);
      expect(widget.onTimeSelected, isNull);
    });

    testWidgets('has correct inner dimensions (280x340)', (tester) async {
      await tester.pumpWidget(buildTimePicker());
      await tester.pumpAndSettle();

      // The WiredTimePicker wraps content in a SizedBox(280, 340) inside
      // RepaintBoundary.
      final sizedBoxFinder = find.descendant(
        of: find.byType(WiredTimePicker),
        matching: find.byWidgetPredicate(
          (w) => w is SizedBox && w.width == 280 && w.height == 340,
        ),
      );
      expect(sizedBoxFinder, findsOneWidget);
    });

    testWidgets('contains WiredCanvas widgets for clock face and time fields', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 10, minute: 30)),
      );
      await tester.pumpAndSettle();

      // There should be WiredCanvas widgets: 2 for time fields (hour/minute
      // rectangles), 1 for clock face circle, and 1 for center dot = 4
      // minimum.
      expect(
        find.descendant(
          of: find.byType(WiredTimePicker),
          matching: findWiredCanvas,
        ),
        findsAtLeast(4),
      );
    });

    testWidgets('contains CustomPaint for clock hands', (tester) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 10, minute: 30)),
      );
      await tester.pumpAndSettle();

      // The clock face renders two CustomPaint widgets for the hour and
      // minute hands.
      expect(
        find.descendant(
          of: find.byType(WiredTimePicker),
          matching: findCustomPaint,
        ),
        findsAtLeast(2),
      );
    });

    testWidgets('contains GestureDetector for time field interaction', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 10, minute: 30)),
      );
      await tester.pumpAndSettle();

      // There should be at least 2 GestureDetectors for the hour and minute
      // fields.
      expect(timeFieldGestures(), findsAtLeast(2));
    });

    testWidgets('dragging hour field upward increments hour and notifies', (
      tester,
    ) async {
      TimeOfDay? selected;
      await tester.pumpWidget(
        buildTimePicker(
          initialTime: const TimeOfDay(hour: 10, minute: 30),
          onTimeSelected: (value) => selected = value,
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(timeFieldGestures().at(0), const Offset(0, -24));
      await tester.pumpAndSettle();

      expect(find.text('11'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(selected, const TimeOfDay(hour: 11, minute: 30));
    });

    testWidgets(
      'dragging minute field downward decrements minute and notifies',
      (
        tester,
      ) async {
        TimeOfDay? selected;
        await tester.pumpWidget(
          buildTimePicker(
            initialTime: const TimeOfDay(hour: 10, minute: 30),
            onTimeSelected: (value) => selected = value,
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(timeFieldGestures().at(1), const Offset(0, 24));
        await tester.pumpAndSettle();

        expect(find.text('10'), findsOneWidget);
        expect(find.text('29'), findsOneWidget);
        expect(selected, const TimeOfDay(hour: 10, minute: 29));
      },
    );

    testWidgets('hour wraps from 23 to 00 when incremented', (tester) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 23, minute: 15)),
      );
      await tester.pumpAndSettle();

      await tester.drag(timeFieldGestures().at(0), const Offset(0, -24));
      await tester.pumpAndSettle();

      expect(find.text('00'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
    });

    testWidgets('minute wraps from 00 to 59 when decremented', (tester) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 9, minute: 0)),
      );
      await tester.pumpAndSettle();

      await tester.drag(timeFieldGestures().at(1), const Offset(0, 24));
      await tester.pumpAndSettle();

      expect(find.text('09'), findsOneWidget);
      expect(find.text('59'), findsOneWidget);
    });

    testWidgets('small drag delta does not change values', (tester) async {
      TimeOfDay? selected;
      await tester.pumpWidget(
        buildTimePicker(
          initialTime: const TimeOfDay(hour: 10, minute: 30),
          onTimeSelected: (value) => selected = value,
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(timeFieldGestures().at(0), const Offset(0, -1));
      await tester.pumpAndSettle();

      expect(find.text('10'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(selected, isNull);
    });

    testWidgets('clock hand painter repaints only when hand geometry changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 10, minute: 30)),
      );
      await tester.pumpAndSettle();

      final firstPaint = tester.widget<CustomPaint>(handCustomPaints().first);
      final firstPainter = firstPaint.painter!;

      await tester.drag(timeFieldGestures().at(1), const Offset(0, 24));
      await tester.pumpAndSettle();

      final secondPaint = tester.widget<CustomPaint>(handCustomPaints().first);
      final secondPainter = secondPaint.painter!;

      expect((secondPainter as dynamic).shouldRepaint(firstPainter), isTrue);
      expect((secondPainter as dynamic).shouldRepaint(secondPainter), isFalse);
    });

    testWidgets('screen readers can read and adjust each field', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      TimeOfDay? selected;
      await tester.pumpWidget(
        buildTimePicker(
          initialTime: const TimeOfDay(hour: 23, minute: 5),
          onTimeSelected: (value) => selected = value,
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Hour')),
        matchesSemantics(
          label: 'Hour',
          value: '23',
          increasedValue: '00',
          decreasedValue: '22',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
          hasTapAction: true,
          hasSelectedState: true,
          isSelected: true,
        ),
      );

      final minute = tester.getSemantics(find.bySemanticsLabel('Minute'));
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        minute.id,
        SemanticsAction.decrease,
      );
      await tester.pump();

      expect(selected, const TimeOfDay(hour: 23, minute: 4));
      expect(find.text('04'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('arrow keys change the focused field', (tester) async {
      TimeOfDay? selected;
      await tester.pumpWidget(
        buildTimePicker(
          initialTime: const TimeOfDay(hour: 10, minute: 30),
          onTimeSelected: (value) => selected = value,
        ),
      );

      // Tab moves focus to the hour field first.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(selected, const TimeOfDay(hour: 11, minute: 30));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(selected, const TimeOfDay(hour: 11, minute: 29));
    });

    testWidgets('large digits keep the ink padding at 2x text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 10, minute: 30)),
      );

      expect(tester.takeException(), isNull);
      // The fields fit inside the picker, scaled down if they must be...
      final picker = tester.getRect(find.byType(WiredTimePicker));
      expect(
        picker.contains(tester.getRect(find.text('30')).bottomRight),
        isTrue,
      );
      // ...and keep the ink's breathing room in their own proportions.
      final fieldFinder = find
          .ancestor(of: find.text('10'), matching: find.byType(Stack))
          .first;
      final field = tester.getRect(fieldFinder);
      final scale = field.width / tester.getSize(fieldFinder).width;
      final digits = tester.getRect(find.text('10'));
      expect((digits.left - field.left) / scale, greaterThanOrEqualTo(11.5));
      expect((field.right - digits.right) / scale, greaterThanOrEqualTo(11.5));
    });

    testWidgets('renders with midnight time (00:00)', (tester) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 0, minute: 0)),
      );
      await tester.pumpAndSettle();

      expect(find.text('00'), findsNWidgets(2));
    });

    testWidgets('renders with max time (23:59)', (tester) async {
      await tester.pumpWidget(
        buildTimePicker(initialTime: const TimeOfDay(hour: 23, minute: 59)),
      );
      await tester.pumpAndSettle();

      expect(find.text('23'), findsOneWidget);
      expect(find.text('59'), findsOneWidget);
    });
  });

  group('showWiredTimePicker', () {
    Future<TimeOfDay?>? pending;

    Future<void> pumpPickerHost(WidgetTester tester) async {
      pending = null;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: WiredButton(
                onPressed: () {
                  pending = showWiredTimePicker(
                    context: tester.element(
                      find.byType(WiredButton),
                    ),
                    initialTime: const TimeOfDay(hour: 10, minute: 30),
                  );
                },
                child: const Text('Pick a time'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opens a dialog with the wired time picker', (tester) async {
      await pumpPickerHost(tester);

      await tester.tap(find.text('Pick a time'));
      await tester.pumpAndSettle();

      expect(find.byType(WiredTimePicker), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('OK returns the selected time', (tester) async {
      await pumpPickerHost(tester);

      await tester.tap(find.text('Pick a time'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(await pending, const TimeOfDay(hour: 10, minute: 30));
    });

    testWidgets('OK returns an updated time after dragging', (tester) async {
      await pumpPickerHost(tester);

      await tester.tap(find.text('Pick a time'));
      await tester.pumpAndSettle();

      // Increment the hour via the existing drag interaction.
      final gestures = find.descendant(
        of: find.byType(WiredTimePicker),
        matching: find.byType(GestureDetector),
      );
      await tester.drag(gestures.at(0), const Offset(0, -24));
      await tester.pumpAndSettle();

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(await pending, const TimeOfDay(hour: 11, minute: 30));
    });

    testWidgets('Cancel returns null', (tester) async {
      await pumpPickerHost(tester);

      await tester.tap(find.text('Pick a time'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(await pending, isNull);
    });

    testWidgets('dialog is dismissed with null when barrier is tapped', (
      tester,
    ) async {
      await pumpPickerHost(tester);

      await tester.tap(find.text('Pick a time'));
      await tester.pumpAndSettle();

      // Tap outside the dialog (on the barrier).
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(await pending, isNull);
    });
  });

  group('WiredTimePicker hands', () {
    Finder face() => find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_ClockFace',
    );

    testWidgets('the hand being set carries the marker knob', (tester) async {
      final theme = WiredThemeData();
      Future<Offset> knobAt(TimeOfDay time) async {
        final pixels = await paintWired(
          tester,
          WiredTimePicker(key: ValueKey(time), initialTime: time),
          theme: theme,
          surfaceSize: const Size(320, 420),
        );
        final bounds = pixels.boundsOf(
          theme.markerColor,
          within: tester.getRect(face()),
        );
        expect(bounds, isNotNull, reason: '$time');
        return bounds!.center;
      }

      final three = await knobAt(const TimeOfDay(hour: 3, minute: 0));
      final nine = await knobAt(const TimeOfDay(hour: 21, minute: 0));
      expect(three.dx, greaterThan(nine.dx + 30));
      expect(three.dy, closeTo(nine.dy, 6));
    });

    testWidgets('a touch turns the hand of the half that is picked', (
      tester,
    ) async {
      final picked = <TimeOfDay>[];
      await pumpWired(
        tester,
        WiredTimePicker(
          initialTime: const TimeOfDay(hour: 14, minute: 40),
          onTimeSelected: picked.add,
        ),
        surfaceSize: const Size(320, 420),
      );
      final clock = tester.getRect(face());
      Offset toward(double dx, double dy) =>
          clock.center + Offset(dx, dy) * clock.shortestSide * .3;

      // The hour, at first. The face counts twelve, so it stays afternoon.
      await tester.tapAt(toward(1, 0));
      await tester.pump();
      expect(picked.last, const TimeOfDay(hour: 15, minute: 40));
      await tester.tapAt(toward(0, -1));
      await tester.pump();
      expect(picked.last, const TimeOfDay(hour: 12, minute: 40));

      // Then the minutes, once they are tapped.
      await tester.tap(find.text('40'));
      await tester.pump();
      final hand = await tester.startGesture(toward(1, 0));
      await tester.pump(const Duration(milliseconds: 200));
      expect(picked.last, const TimeOfDay(hour: 12, minute: 15));
      await hand.moveTo(toward(.5, .5));
      await hand.moveTo(toward(0, 1));
      await tester.pump();
      expect(picked.last, const TimeOfDay(hour: 12, minute: 30));
      await hand.up();

      // The middle of the face points nowhere.
      final before = picked.length;
      await tester.tapAt(clock.center);
      await tester.pump();
      expect(picked, hasLength(before));
    });

    testWidgets('marks the half it sets, and rings the focused one', (
      tester,
    ) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        const WiredTimePicker(
          initialTime: TimeOfDay(hour: 9, minute: 30),
        ),
        theme: theme,
        surfaceSize: const Size(320, 420),
      );
      Color paper(String digits) =>
          (tester
                      .widget<WiredCanvas>(
                        find
                            .descendant(
                              of: find
                                  .ancestor(
                                    of: find.text(digits),
                                    matching: find.byType(Stack),
                                  )
                                  .first,
                              matching: find.byType(WiredCanvas),
                            )
                            .first,
                      )
                      .painter
                  as WiredRoundedRectangleBase)
              .fillColor;
      expect(paper('09'), theme.markerColor);
      expect(paper('30'), theme.fillColor);
      expect(find.byType(WiredFocusRing), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(paper('09'), theme.fillColor);
      expect(paper('30'), theme.markerColor);
      expect(find.byType(WiredFocusRing), findsOneWidget);
    });
  });

  group('WiredTimePicker daylight', () {
    Finder sky(WiredDoodleKind kind) => find.byWidgetPredicate(
      (widget) => widget is WiredDoodle && widget.kind == kind,
    );

    testWidgets('shows the sun by day and the moon by night', (tester) async {
      for (final (hour, kind) in const [
        (5, WiredDoodleKind.moon),
        (6, WiredDoodleKind.sun),
        (17, WiredDoodleKind.sun),
        (18, WiredDoodleKind.moon),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await pumpWired(
          tester,
          WiredTimePicker(initialTime: TimeOfDay(hour: hour, minute: 0)),
          surfaceSize: const Size(320, 420),
        );
        expect(sky(kind), findsOneWidget, reason: '$hour');
      }
    });

    testWidgets('keeps a yellow sun and moon in every colourway', (
      tester,
    ) async {
      for (final way in WiredColorway.values) {
        if (way == WiredColorway.quiet) continue;
        for (final hour in [9, 21]) {
          await tester.pumpWidget(const SizedBox());
          await pumpWired(
            tester,
            WiredTimePicker(initialTime: TimeOfDay(hour: hour, minute: 0)),
            theme: WiredThemeData.colorway(way),
            surfaceSize: const Size(320, 420),
          );
          final light = tester.widget<WiredDoodle>(
            sky(hour == 9 ? WiredDoodleKind.sun : WiredDoodleKind.moon),
          );
          expect(light.fillColor, WiredPalette.sunshine, reason: way.name);
        }
      }
    });

    testWidgets('hangs beside the time, which stands over the clock', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pumpWired(
          tester,
          Directionality(
            textDirection: direction,
            child: WiredTimePicker(
              initialTime: const TimeOfDay(hour: 9, minute: 30),
            ),
          ),
          surfaceSize: const Size(320, 420),
        );
        final middle = tester.getCenter(find.byType(WiredTimePicker)).dx;
        expect(tester.getCenter(find.text(' : ')).dx, closeTo(middle, 1));
        final sun = tester.getCenter(sky(WiredDoodleKind.sun)).dx;
        expect(
          sun,
          direction == TextDirection.ltr
              ? greaterThan(middle + 80)
              : lessThan(middle - 80),
        );
      }
    });

    testWidgets('a press moves the time by half a day', (tester) async {
      final picked = <TimeOfDay>[];
      await pumpWired(
        tester,
        WiredTimePicker(
          initialTime: const TimeOfDay(hour: 9, minute: 30),
          onTimeSelected: picked.add,
        ),
        surfaceSize: const Size(320, 420),
      );
      await tester.tap(sky(WiredDoodleKind.sun));
      await tester.pumpAndSettle();
      expect(picked, const [TimeOfDay(hour: 21, minute: 30)]);
      await tester.tap(sky(WiredDoodleKind.moon));
      await tester.pumpAndSettle();
      expect(picked.last, const TimeOfDay(hour: 9, minute: 30));
    });

    testWidgets('says which half of the day it is', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpWired(
        tester,
        const WiredTimePicker(initialTime: TimeOfDay(hour: 22, minute: 0)),
        surfaceSize: const Size(320, 420),
      );
      expect(
        find.semantics.byLabel('Daylight'),
        isSemantics(value: 'Night', isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });
  });
}
