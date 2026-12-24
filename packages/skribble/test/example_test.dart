import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../example/example.dart';

void main() {
  for (final size in const [Size(360, 800), Size(1100, 760)]) {
    for (final brightness in Brightness.values) {
      testWidgets('the package example fits ${size.width.toInt()} pixels, by '
          '${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(const GardenApp());
        await tester.pump(const Duration(seconds: 2));

        expect(find.byType(WiredMeadow), findsOneWidget);
        expect(find.byType(WiredCheckboxListTile), findsNWidgets(5));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the package example adds a job and ticks it off', (
    tester,
  ) async {
    await tester.pumpWidget(const GardenApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('3 left to do today'), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'Water the tulips');
    await tester.tap(find.text('Add to the list'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('4 left to do today'), findsOneWidget);

    final job = find.widgetWithText(WiredCheckboxListTile, 'Water the tulips');
    await tester.ensureVisible(job);
    await tester.tap(job);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('3 left to do today'), findsOneWidget);

    await tester.ensureVisible(find.text('Still to do'));
    await tester.tap(find.text('Still to do'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(WiredCheckboxListTile), findsNWidgets(3));

    await tester.tap(find.text('All jobs'));
    await tester.pump(const Duration(seconds: 2));
    await tester.ensureVisible(find.text('Clear finished jobs'));
    await tester.tap(find.text('Clear finished jobs'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(WiredCheckboxListTile), findsNWidgets(3));
    expect(
      tester
          .widget<WiredOutlinedButton>(find.byType(WiredOutlinedButton))
          .onPressed,
      isNull,
    );
  });
}
