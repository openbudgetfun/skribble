import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<void> pumpSubject(
    WidgetTester tester, {
    Widget content = const Text('Banner message'),
    Widget? leading,
    List<Widget> actions = const [],
    Color? backgroundColor,
    bool forceActionsBelow = false,
  }) async {
    await pumpApp(
      tester,
      Column(
        children: [
          WiredMaterialBanner(
            content: content,
            leading: leading,
            actions: actions,
            backgroundColor: backgroundColor,
            forceActionsBelow: forceActionsBelow,
          ),
        ],
      ),
    );
  }

  group('WiredMaterialBanner', () {
    testWidgets('renders without error', (tester) async {
      await pumpSubject(tester);
      expect(find.byType(WiredMaterialBanner), findsOneWidget);
    });

    testWidgets('renders content text', (tester) async {
      await pumpSubject(tester);
      expect(find.text('Banner message'), findsOneWidget);
    });

    testWidgets('renders leading widget', (tester) async {
      await pumpSubject(
        tester,
        leading: const Icon(Icons.warning, key: Key('lead')),
      );
      expect(find.byKey(const Key('lead')), findsOneWidget);
    });

    testWidgets('renders action buttons', (tester) async {
      await pumpSubject(
        tester,
        actions: [
          TextButton(onPressed: () {}, child: const Text('Dismiss')),
          TextButton(onPressed: () {}, child: const Text('Learn More')),
        ],
      );
      expect(find.text('Dismiss'), findsOneWidget);
      expect(find.text('Learn More'), findsOneWidget);
    });

    testWidgets('action button is tappable', (tester) async {
      var tapped = false;
      await pumpSubject(
        tester,
        actions: [
          TextButton(onPressed: () => tapped = true, child: const Text('OK')),
        ],
      );
      await tester.tap(find.text('OK'));
      expect(tapped, isTrue);
    });

    testWidgets('renders with custom background color', (tester) async {
      await pumpSubject(tester, backgroundColor: Colors.amber);
      expect(find.byType(WiredMaterialBanner), findsOneWidget);
    });

    testWidgets('forceActionsBelow puts actions below content', (tester) async {
      await pumpSubject(
        tester,
        forceActionsBelow: true,
        actions: [TextButton(onPressed: () {}, child: const Text('Close'))],
      );
      expect(find.text('Close'), findsOneWidget);
      expect(find.text('Banner message'), findsOneWidget);
    });

    testWidgets('forceActionsBelow applies default leading padding', (
      tester,
    ) async {
      await pumpSubject(
        tester,
        forceActionsBelow: true,
        leading: const Icon(Icons.info, key: Key('below-leading')),
      );

      final icon = tester.getRect(find.byKey(const Key('below-leading')));
      final text = tester.getRect(find.text('Banner message'));
      expect(text.left - icon.right, 16);
    });

    testWidgets('its icon keeps clear of the words in either direction', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pumpWired(
          tester,
          Directionality(
            textDirection: direction,
            child: const WiredMaterialBanner(
              content: Text('Three things to fix'),
              leading: Icon(Icons.info),
              actions: [],
            ),
          ),
        );
        final icon = tester.getRect(find.byIcon(Icons.info));
        final words = tester.getRect(find.byType(DefaultTextStyle).last);
        expect(
          direction == TextDirection.ltr
              ? words.left - icon.right
              : icon.left - words.right,
          greaterThanOrEqualTo(16),
          reason: '$direction',
        );
      }
    });

    testWidgets('calls onVisible on build', (tester) async {
      var visible = false;
      await pumpApp(
        tester,
        WiredMaterialBanner(
          content: const Text('test'),
          onVisible: () => visible = true,
        ),
      );
      expect(visible, isTrue);
    });

    testWidgets('showWiredMaterialBanner shows a MaterialBanner', (
      tester,
    ) async {
      ScaffoldFeatureController<MaterialBanner, MaterialBannerClosedReason>?
      controller;
      var visibleCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  controller = showWiredMaterialBanner(
                    context,
                    content: const Text('Saved to your sketchbook'),
                    leading: const Icon(Icons.info),
                    actions: [
                      WiredTextButton(
                        onPressed: () {},
                        child: const Text('Undo'),
                      ),
                    ],
                    onVisible: () => visibleCalls++,
                  );
                },
                child: const Text('Show Banner'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Banner'));
      await tester.pump();

      expect(controller, isNotNull);
      expect(find.byType(MaterialBanner), findsOneWidget);
      // The helper shows the caller's banner, not an empty placeholder.
      expect(find.byType(WiredMaterialBanner), findsOneWidget);
      expect(find.text('Saved to your sketchbook'), findsOneWidget);
      expect(find.byIcon(Icons.info), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(visibleCalls, 1);

      controller!.close();
      await tester.pumpAndSettle();
      expect(find.byType(WiredMaterialBanner), findsNothing);
    });
  });

  group('WiredMaterialBanner long actions', () {
    testWidgets('move to a second line instead of overflowing', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredMaterialBanner(
          content: const Text('You are offline.'),
          forceActionsBelow: true,
          actions: [
            WiredTextButton(
              onPressed: () {},
              child: const Text('Keep working offline'),
            ),
            WiredTextButton(
              onPressed: () {},
              child: const Text('Try again now'),
            ),
          ],
        ),
        surfaceSize: const Size(260, 400),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getCenter(find.text('Try again now')).dy,
        greaterThan(tester.getCenter(find.text('Keep working offline')).dy),
      );
    });
  });
}
