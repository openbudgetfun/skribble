import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/finders.dart';
import '../helpers/pump_app.dart';

void main() {
  group('WiredBadge', () {
    testWidgets('renders without error when badge is hidden', (tester) async {
      await pumpApp(
        tester,
        WiredBadge(isVisible: false, child: const Icon(Icons.mail)),
      );

      expect(find.byType(WiredBadge), findsOneWidget);
    });

    testWidgets('renders child content', (tester) async {
      await pumpApp(
        tester,
        WiredBadge(isVisible: false, child: const Icon(Icons.mail)),
      );

      expect(find.byIcon(Icons.mail), findsOneWidget);
    });

    testWidgets('renders dot badge when visible without label', (tester) async {
      await pumpApp(
        tester,
        Center(child: WiredBadge(child: const SizedBox(width: 48, height: 48))),
      );

      expect(find.byType(WiredBadge), findsOneWidget);
      expect(findWiredCanvas, findsOneWidget);
    });

    testWidgets('hides badge indicator when isVisible is false', (
      tester,
    ) async {
      await pumpApp(
        tester,
        WiredBadge(isVisible: false, label: '3', child: const Icon(Icons.mail)),
      );

      expect(find.byIcon(Icons.mail), findsOneWidget);
      expect(find.text('3'), findsNothing);
      expect(
        find.descendant(of: find.byType(WiredBadge), matching: findWiredCanvas),
        findsNothing,
      );
    });

    testWidgets('no Positioned widget when isVisible is false', (tester) async {
      await pumpApp(
        tester,
        WiredBadge(isVisible: false, child: const Icon(Icons.mail)),
      );

      expect(
        find.descendant(
          of: find.byType(WiredBadge),
          matching: find.byType(Positioned),
        ),
        findsNothing,
      );
    });

    testWidgets('isVisible defaults to true', (tester) async {
      final badge = WiredBadge(child: const SizedBox());
      expect(badge.isVisible, isTrue);
    });

    testWidgets('label defaults to null', (tester) async {
      final badge = WiredBadge(child: const SizedBox());
      expect(badge.label, isNull);
    });

    testWidgets('backgroundColor defaults to null', (tester) async {
      final badge = WiredBadge(child: const SizedBox());
      expect(badge.backgroundColor, isNull);
    });

    testWidgets('accepts custom backgroundColor', (tester) async {
      final badge = WiredBadge(
        backgroundColor: Colors.red,
        child: const SizedBox(),
      );
      expect(badge.backgroundColor, Colors.red);
    });

    testWidgets('accepts label parameter', (tester) async {
      final badge = WiredBadge(label: '5', child: const SizedBox());
      expect(badge.label, '5');
    });

    testWidgets('uses Stack with Clip.none', (tester) async {
      await pumpApp(
        tester,
        WiredBadge(isVisible: false, child: const Icon(Icons.mail)),
      );

      final stack = tester.widget<Stack>(
        find.descendant(
          of: find.byType(WiredBadge),
          matching: find.byType(Stack),
        ),
      );
      expect(stack.clipBehavior, Clip.none);
    });

    testWidgets('shows Positioned indicator when visible', (tester) async {
      await pumpApp(
        tester,
        Center(child: WiredBadge(child: const SizedBox(width: 48, height: 48))),
      );

      expect(
        find.descendant(
          of: find.byType(WiredBadge),
          matching: find.byType(Positioned),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a dot tucks two pixels over the corner', (tester) async {
      await pumpApp(
        tester,
        Center(child: WiredBadge(child: const SizedBox(width: 48, height: 48))),
      );

      final positioned = tester.widget<Positioned>(
        find.descendant(
          of: find.byType(WiredBadge),
          matching: find.byType(Positioned),
        ),
      );
      expect(positioned.right, -2);
      expect(positioned.top, -2);
    });

    testWidgets('dot badge uses SizedBox with 16x16 dimensions', (
      tester,
    ) async {
      await pumpApp(
        tester,
        Center(child: WiredBadge(child: const SizedBox(width: 48, height: 48))),
      );

      final sizedBox = tester.widget<SizedBox>(
        find.descendant(
          of: find.byType(Positioned),
          matching: find.byType(SizedBox),
        ),
      );
      expect(sizedBox.width, 16);
      expect(sizedBox.height, 16);
    });

    testWidgets('dot badge contains WiredCanvas', (tester) async {
      await pumpApp(
        tester,
        Center(child: WiredBadge(child: const SizedBox(width: 48, height: 48))),
      );

      expect(
        find.descendant(of: find.byType(WiredBadge), matching: findWiredCanvas),
        findsOneWidget,
      );
    });

    testWidgets('renders label text when provided', (tester) async {
      await pumpApp(
        tester,
        Center(
          child: WiredBadge(
            label: '12',
            child: const SizedBox(width: 48, height: 48),
          ),
        ),
      );

      expect(find.text('12'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(WiredBadge),
          matching: find.byType(Text),
        ),
        findsOneWidget,
      );
    });

    testWidgets('label badge lays out correctly in unconstrained row', (
      tester,
    ) async {
      await pumpApp(
        tester,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WiredBadge(label: '3', child: Icon(Icons.mail, size: 32)),
                SizedBox(width: 24),
                WiredBadge(
                  label: '99+',
                  child: Icon(Icons.notifications, size: 32),
                ),
              ],
            ),
          ],
        ),
      );

      expect(find.text('3'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a label sits in a marker pill that fits its text', (
      tester,
    ) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        Center(
          child: WiredBadge(
            label: 'new',
            child: const SizedBox(width: 120, height: 48),
          ),
        ),
        theme: theme,
      );

      final canvas = tester.widget<WiredCanvas>(findWiredCanvas);
      final pill = canvas.painter as WiredRoundedRectangleBase;
      expect(pill.fillColor, theme.accentAt(0));
      expect(pill.fillColor, isNot(theme.accentColor));
      expect(canvas.fillerType, RoughFilter.solidFiller);

      final label = tester.getRect(find.text('new'));
      final ink = tester.getRect(findWiredCanvas);
      expect(ink.left, lessThan(label.left));
      expect(ink.right, greaterThan(label.right));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('new'))
            .text
            .style!
            .color,
        theme.textColor,
      );
    });

    testWidgets('a dot badge is a solid marker circle', (tester) async {
      final theme = WiredThemeData();
      await pumpWired(
        tester,
        Center(child: WiredBadge(child: const SizedBox(width: 48, height: 48))),
        theme: theme,
      );

      final canvas = tester.widget<WiredCanvas>(findWiredCanvas);
      expect((canvas.painter as WiredCircleBase).fillColor, theme.accentAt(0));
      expect(tester.getSize(findWiredCanvas), const Size.square(16));
    });

    testWidgets('backgroundColor overrides the marker wash', (tester) async {
      await pumpApp(
        tester,
        Center(
          child: WiredBadge(
            label: '3',
            backgroundColor: WiredPalette.coral,
            child: const SizedBox(width: 48, height: 48),
          ),
        ),
      );

      final canvas = tester.widget<WiredCanvas>(findWiredCanvas);
      expect(
        (canvas.painter as WiredRoundedRectangleBase).fillColor,
        WiredPalette.coral,
      );
    });
  });
}
