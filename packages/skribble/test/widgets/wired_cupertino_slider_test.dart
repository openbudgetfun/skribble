import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/finders.dart';
import '../helpers/pixels.dart';
import '../helpers/pump_app.dart';

void main() {
  Future<void> pumpSubject(
    WidgetTester tester, {
    double value = 0.5,
    ValueChanged<double>? onChanged,
    ValueChanged<double>? onChangeStart,
    ValueChanged<double>? onChangeEnd,
    double min = 0.0,
    double max = 1.0,
    int? divisions,
    Color? activeColor,
    Color? inactiveColor,
  }) {
    return pumpApp(
      tester,
      Center(
        child: SizedBox(
          width: 300,
          child: WiredCupertinoSlider(
            value: value,
            onChanged: onChanged,
            onChangeStart: onChangeStart,
            onChangeEnd: onChangeEnd,
            min: min,
            max: max,
            divisions: divisions,
            activeColor: activeColor,
            inactiveColor: inactiveColor,
          ),
        ),
      ),
    );
  }

  group('WiredCupertinoSlider', () {
    testWidgets('renders without error', (tester) async {
      await pumpSubject(tester, onChanged: (_) {});
      expect(find.byType(WiredCupertinoSlider), findsOneWidget);
    });

    testWidgets('calls onChanged when tapped', (tester) async {
      double? changed;
      await pumpSubject(tester, onChanged: (v) => changed = v);
      await tester.tap(find.byType(WiredCupertinoSlider));
      expect(changed, isNotNull);
    });

    testWidgets('does not respond when disabled', (tester) async {
      double? changed;
      await pumpSubject(tester);
      await tester.tap(find.byType(WiredCupertinoSlider));
      expect(changed, isNull);
    });

    testWidgets('calls onChangeStart on drag start', (tester) async {
      double? started;
      await pumpSubject(
        tester,
        onChanged: (_) {},
        onChangeStart: (v) => started = v,
      );
      await tester.timedDrag(
        find.byType(WiredCupertinoSlider),
        const Offset(50, 0),
        const Duration(milliseconds: 300),
      );
      expect(started, isNotNull);
    });

    testWidgets('calls onChangeEnd on drag end', (tester) async {
      double? ended;
      await pumpSubject(
        tester,
        onChanged: (_) {},
        onChangeEnd: (v) => ended = v,
      );
      await tester.timedDrag(
        find.byType(WiredCupertinoSlider),
        const Offset(50, 0),
        const Duration(milliseconds: 300),
      );
      expect(ended, isNotNull);
    });

    testWidgets('snaps to divisions when set', (tester) async {
      double? changed;
      await pumpSubject(
        tester,
        value: 0.0,
        onChanged: (v) => changed = v,
        divisions: 4,
      );
      final center = tester.getCenter(find.byType(WiredCupertinoSlider));
      await tester.tapAt(center);
      expect(changed, isNotNull);
      final remainder = (changed! * 4).round() / 4;
      expect(remainder, changed);
    });

    testWidgets('colours in the chosen part and nothing else', (tester) async {
      final theme = WiredThemeData.cuddly();
      for (final (direction, chosenFirst) in [
        (TextDirection.ltr, true),
        (TextDirection.rtl, false),
      ]) {
        final pixels = await paintWired(
          tester,
          SizedBox(
            width: 300,
            child: WiredCupertinoSlider(value: .5, onChanged: (_) {}),
          ),
          theme: theme,
          textDirection: direction,
        );
        final track = tester.getRect(find.byType(WiredCupertinoSlider));
        final left = Rect.fromLTRB(
          track.left,
          track.top,
          track.center.dx - 16,
          track.bottom,
        );
        final right = Rect.fromLTRB(
          track.center.dx + 16,
          track.top,
          track.right,
          track.bottom,
        );
        final (chosen, rest) = chosenFirst ? (left, right) : (right, left);
        expect(
          pixels.count(theme.activeColor, within: chosen),
          greaterThan(200),
        );
        expect(pixels.count(theme.activeColor, within: rest), 0);
      }
    });

    testWidgets('renders with custom active color', (tester) async {
      await pumpSubject(tester, onChanged: (_) {}, activeColor: Colors.red);
      expect(find.byType(WiredCupertinoSlider), findsOneWidget);
    });

    testWidgets('gives up its colour for muted ink when disabled', (
      tester,
    ) async {
      final theme = WiredThemeData();
      Set<Color> outlines() => {
        for (final canvas in tester.widgetList<WiredCanvas>(
          find.byType(WiredCanvas),
        ))
          switch (canvas.painter) {
            final WiredRoundedRectangleBase shape => shape.borderColor,
            final WiredCircleBase shape => shape.borderColor,
            _ => const Color(0x00000000),
          },
      };
      await pumpSubject(tester, onChanged: (_) {});
      expect(outlines(), contains(theme.borderColor));
      await pumpSubject(tester);
      expect(outlines(), {theme.disabledTextColor});
      expect(
        tester
            .widgetList<WiredCanvas>(find.byType(WiredCanvas))
            .where((canvas) => canvas.fillerType == RoughFilter.solidFiller),
        // The thumb alone, which hides the track behind it.
        hasLength(1),
      );
    });

    testWidgets('the arrow keys step the value and show a ring', (
      tester,
    ) async {
      final values = <double>[];
      await pumpSubject(tester, onChanged: values.add);
      expect(findFocusRings(), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(findFocusRings(), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(values, hasLength(2));
      expect(values.first, greaterThan(values.last));
    });
  });
}
