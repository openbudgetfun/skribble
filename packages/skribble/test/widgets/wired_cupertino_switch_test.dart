import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  Future<void> pumpSubject(
    WidgetTester tester, {
    bool value = false,
    ValueChanged<bool>? onChanged,
    Color? activeTrackColor,
    Color? inactiveTrackColor,
    Color? thumbColor,
    String? semanticLabel,
  }) {
    return pumpApp(
      tester,
      Center(
        child: WiredCupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: activeTrackColor,
          inactiveTrackColor: inactiveTrackColor,
          thumbColor: thumbColor,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }

  group('WiredCupertinoSwitch', () {
    testWidgets('pads its tap target to 48 and takes taps in the padding', (
      tester,
    ) async {
      var toggled = false;
      await pumpWired(
        tester,
        WiredCupertinoSwitch(
          value: false,
          onChanged: (value) => toggled = value,
        ),
      );

      expectRenders(
        tester,
        findWired<WiredCupertinoSwitch>(),
        size: const Size(52, 48),
      );
      final box = tester.getRect(findWired<WiredCupertinoSwitch>());
      await tester.tapAt(box.topCenter + const Offset(0, 3));
      await tester.pump();

      expect(toggled, isTrue);
    });

    testWidgets('shrink-wraps to its drawing when asked', (tester) async {
      await pumpWired(
        tester,
        WiredCupertinoSwitch(
          value: false,
          onChanged: (_) {},
          tapTargetSize: WiredTapTargetSize.shrinkWrap,
        ),
      );

      expectRenders(
        tester,
        findWired<WiredCupertinoSwitch>(),
        size: const Size(52, 32),
      );
    });
    testWidgets('renders without error', (tester) async {
      await pumpSubject(tester, onChanged: (_) {});
      expect(find.byType(WiredCupertinoSwitch), findsOneWidget);
    });

    testWidgets('calls onChanged when tapped', (tester) async {
      bool? toggled;
      await pumpSubject(tester, onChanged: (v) => toggled = v);
      await tester.tap(find.byType(WiredCupertinoSwitch));
      expect(toggled, isTrue);
    });

    testWidgets('does not call onChanged when disabled', (tester) async {
      bool? toggled;
      await pumpSubject(tester);
      await tester.tap(find.byType(WiredCupertinoSwitch));
      expect(toggled, isNull);
    });

    testWidgets('animates thumb on value change', (tester) async {
      var current = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return Center(
                  child: WiredCupertinoSwitch(
                    value: current,
                    onChanged: (v) => setState(() => current = v),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(WiredCupertinoSwitch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    });

    testWidgets('renders with custom active track color', (tester) async {
      await pumpSubject(
        tester,
        value: true,
        onChanged: (_) {},
        activeTrackColor: Colors.purple,
      );
      expect(find.byType(WiredCupertinoSwitch), findsOneWidget);
    });

    testWidgets('renders with custom thumb color', (tester) async {
      await pumpSubject(tester, onChanged: (_) {}, thumbColor: Colors.yellow);
      expect(find.byType(WiredCupertinoSwitch), findsOneWidget);
    });

    testWidgets('a disabled switch is inked faintly and keeps no wash', (
      tester,
    ) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        const WiredCupertinoSwitch(value: true, onChanged: null),
        theme: theme,
      );
      expect(pixels.count(theme.activeColor), 0);
      expect(pixels.count(theme.borderColor), 0);

      final enabled = await paintWired(
        tester,
        WiredCupertinoSwitch(value: true, onChanged: (_) {}),
        theme: theme,
      );
      expect(enabled.count(theme.activeColor), greaterThan(100));
      expect(enabled.count(theme.borderColor), greaterThan(0));
    });

    testWidgets('has semantic label when provided', (tester) async {
      await pumpSubject(
        tester,
        onChanged: (_) {},
        semanticLabel: 'Dark mode toggle',
      );
      expect(find.bySemanticsLabel('Dark mode toggle'), findsOneWidget);
    });

    testWidgets('thumb travels the full track width in LTR', (tester) async {
      Finder thumb() => find
          .descendant(
            of: find.byType(WiredCupertinoSwitch),
            matching: find.byType(WiredCanvas),
          )
          .last;

      await pumpSubject(tester);
      final switchLeft = tester
          .getTopLeft(
            find.byType(WiredCupertinoSwitch),
          )
          .dx;

      // The inset thumb starts two pixels into the track.
      expect(tester.getTopLeft(thumb()).dx, switchLeft + 2);

      await pumpSubject(tester, value: true);
      await tester.pumpAndSettle();

      // Track (52) minus thumb (28) and its two-pixel inset is the travel.
      expect(tester.getTopLeft(thumb()).dx, switchLeft + 22);
    });
  });
}
