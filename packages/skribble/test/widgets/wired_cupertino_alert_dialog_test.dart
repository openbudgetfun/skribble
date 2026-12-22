import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<void> pumpSubject(
    WidgetTester tester, {
    Widget? title,
    Widget? content,
    List<Widget> actions = const [],
  }) async {
    await pumpApp(
      tester,
      WiredCupertinoAlertDialog(
        title: title,
        content: content,
        actions: actions,
      ),
    );
  }

  group('WiredCupertinoAlertDialog', () {
    testWidgets('renders without error', (tester) async {
      await pumpSubject(tester);
      expect(find.byType(WiredCupertinoAlertDialog), findsOneWidget);
    });

    testWidgets('renders title', (tester) async {
      await pumpSubject(tester, title: const Text('Alert'));
      expect(find.text('Alert'), findsOneWidget);
    });

    testWidgets('renders content', (tester) async {
      await pumpSubject(tester, content: const Text('Are you sure?'));
      expect(find.text('Are you sure?'), findsOneWidget);
    });

    testWidgets('renders title and content together', (tester) async {
      await pumpSubject(
        tester,
        title: const Text('Delete'),
        content: const Text('This action cannot be undone.'),
      );
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('This action cannot be undone.'), findsOneWidget);
    });

    testWidgets('renders action buttons', (tester) async {
      await pumpSubject(
        tester,
        title: const Text('Confirm'),
        actions: [
          WiredCupertinoDialogAction(
            onPressed: () {},
            child: const Text('Cancel'),
          ),
          WiredCupertinoDialogAction(
            onPressed: () {},
            isDefaultAction: true,
            child: const Text('OK'),
          ),
        ],
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
    });

    testWidgets('action button calls onPressed', (tester) async {
      var tapped = false;
      await pumpSubject(
        tester,
        actions: [
          WiredCupertinoDialogAction(
            onPressed: () => tapped = true,
            child: const Text('OK'),
          ),
        ],
      );
      await tester.tap(find.text('OK'));
      expect(tapped, isTrue);
    });

    testWidgets('disabled destructive actions use quiet ink in a stack', (
      tester,
    ) async {
      final night = WiredThemeData.cuddly(brightness: Brightness.dark);
      await pumpWired(
        tester,
        WiredCupertinoAlertDialog(
          title: const Text('Notebook'),
          actions: [
            WiredCupertinoDialogAction(
              onPressed: () {},
              child: const Text('Save'),
            ),
            const WiredCupertinoDialogAction(
              isDestructiveAction: true,
              child: Text('Delete'),
            ),
            WiredCupertinoDialogAction(
              onPressed: () {},
              child: const Text('Cancel'),
            ),
          ],
        ),
        theme: night,
      );
      final remove = find.text('Delete');
      expect(
        tester.getCenter(remove).dy,
        greaterThan(tester.getCenter(find.text('Save')).dy),
      );
      expect(
        tester.getCenter(remove).dy,
        lessThan(tester.getCenter(find.text('Cancel')).dy),
      );
      expect(
        DefaultTextStyle.of(tester.element(remove)).style.color,
        night.disabledTextColor,
      );
      expect(
        tester.getSemantics(remove),
        containsSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
    });

    testWidgets('destructive action renders', (tester) async {
      await pumpSubject(
        tester,
        actions: [
          WiredCupertinoDialogAction(
            onPressed: () {},
            isDestructiveAction: true,
            child: const Text('Delete'),
          ),
        ],
      );
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('showWiredCupertinoDialog shows dialog', (tester) async {
      await pumpApp(
        tester,
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showWiredCupertinoDialog<void>(
              context: context,
              title: const Text('Test'),
              actions: [
                WiredCupertinoDialogAction(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
            child: const Text('Show'),
          ),
        ),
      );
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(find.text('Test'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
    });
  });

  group('WiredCupertinoAlertDialog text scale', () {
    testWidgets('stacks its two actions once the text is enlarged', (
      tester,
    ) async {
      Future<(Offset, Offset)> actionsAt(double scale) async {
        await pumpWiredScaled(
          tester,
          WiredCupertinoAlertDialog(
            title: const Text('Delete note?'),
            actions: [
              WiredCupertinoDialogAction(
                onPressed: () {},
                child: const Text('Keep'),
              ),
              WiredCupertinoDialogAction(
                onPressed: () {},
                child: const Text('Delete'),
              ),
            ],
          ),
          scale: scale,
        );
        return (
          tester.getCenter(find.text('Keep')),
          tester.getCenter(find.text('Delete')),
        );
      }

      final (keep, delete) = await actionsAt(1);
      expect(keep.dy, delete.dy);
      expect(keep.dx, lessThan(delete.dx));

      final (tallKeep, tallDelete) = await actionsAt(1.3);
      expect((tallKeep.dy - tallDelete.dy).abs(), greaterThan(30));
      expect(tester.takeException(), isNull);
    });
  });
}
