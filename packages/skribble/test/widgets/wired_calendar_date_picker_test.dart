import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/finders.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredCalendarDatePicker', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(
        tester,
        WiredCalendarDatePicker(
          initialDate: DateTime(2025, 6, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
        ),
      );

      expect(find.byType(WiredCalendarDatePicker), findsOneWidget);
      expect(find.byType(CalendarDatePicker), findsOneWidget);
      expect(findRepaintBoundary, findsWidgets);
    });

    testWidgets('calls onDateChanged when day tapped', (tester) async {
      DateTime? selected;

      await pumpApp(
        tester,
        WiredCalendarDatePicker(
          initialDate: DateTime(2025, 6, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (d) => selected = d,
        ),
      );

      // Tap a visible day number
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.day, 20);
    });

    testWidgets('respects selectableDayPredicate', (tester) async {
      await pumpApp(
        tester,
        WiredCalendarDatePicker(
          initialDate: DateTime(2025, 6, 16),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
          selectableDayPredicate: (d) => d.weekday != DateTime.sunday,
        ),
      );

      expect(find.byType(CalendarDatePicker), findsOneWidget);
    });

    testWidgets('wraps picker in hand-drawn border', (tester) async {
      await pumpApp(
        tester,
        WiredCalendarDatePicker(
          initialDate: DateTime(2025, 3, 1),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
        ),
      );

      expect(findWiredCanvas, findsWidgets);
    });

    testWidgets('accepts onDisplayedMonthChanged callback', (tester) async {
      await pumpApp(
        tester,
        WiredCalendarDatePicker(
          initialDate: DateTime(2025, 6, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
          onDisplayedMonthChanged: (_) {},
        ),
      );

      // Tap the forward chevron to go to next month
      final chevrons = find.byIcon(Icons.chevron_right);
      expect(chevrons, findsWidgets);
      await tester.tap(chevrons.first);
      await tester.pumpAndSettle();

      // Should have navigated without error
      expect(find.byType(WiredCalendarDatePicker), findsOneWidget);
    });

    testWidgets('renders in year mode', (tester) async {
      await pumpApp(
        tester,
        WiredCalendarDatePicker(
          initialDate: DateTime(2025, 6, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
          initialCalendarMode: DatePickerMode.year,
        ),
      );

      expect(find.byType(WiredCalendarDatePicker), findsOneWidget);
      // In year mode, year numbers should be visible
      expect(find.text('2025'), findsOneWidget);
    });

    testWidgets('marks the selected day with a highlighter swipe, not a '
        'circle', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: const ValueKey('capture'),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  child: WiredCalendarDatePicker(
                    initialDate: DateTime(2025, 6, 15),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    onDateChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final marker = WiredTheme.of(
        tester.element(find.byType(WiredCalendarDatePicker)),
      ).markerColor;
      final centre = tester.getCenter(find.text('15'));
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('capture')),
      );
      final (pixels, width) = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final width = image.width;
        image.dispose();
        return (data!.buffer.asUint8List(), width);
      }))!;
      bool isMarker(int x, int y) {
        final i = (y * width + x) * 4;
        int channel(double c) => (c * 255).round();
        return (pixels[i] - channel(marker.r)).abs() < 8 &&
            (pixels[i + 1] - channel(marker.g)).abs() < 8 &&
            (pixels[i + 2] - channel(marker.b)).abs() < 8;
      }

      // The bounds of the marker around the day: a swipe is wider than it
      // is tall, where a circle would be as tall as it is wide.
      final cx = centre.dx.round();
      final cy = centre.dy.round();
      var (left, right, top, bottom) = (cx, cx, cy, cy);
      for (var dy = -30; dy <= 30; dy++) {
        for (var dx = -30; dx <= 30; dx++) {
          if (!isMarker(cx + dx, cy + dy)) continue;
          left = math.min(left, cx + dx);
          right = math.max(right, cx + dx);
          top = math.min(top, cy + dy);
          bottom = math.max(bottom, cy + dy);
        }
      }
      expect(right - left, greaterThan(20));
      expect(right - left, greaterThan(bottom - top + 4));
    });

    testWidgets('renders within WiredTheme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WiredTheme(
            data: WiredThemeData(borderColor: Colors.indigo),
            child: Scaffold(
              body: WiredCalendarDatePicker(
                initialDate: DateTime(2025, 3, 15),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onDateChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(find.byType(WiredCalendarDatePicker), findsOneWidget);
    });
  });
}
