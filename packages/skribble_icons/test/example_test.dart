import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../example/example.dart';

void main() {
  testWidgets('the package example finds icons by any word in their name', (
    tester,
  ) async {
    await tester.pumpWidget(
      SkribbleApp(
        wiredTheme: WiredThemeData(),
        builder: (context, child) => WiredMaterialTheme(child: child!),
        home: const IconsExample(),
      ),
    );

    expect(find.text('sunset'), findsOneWidget);
    expect(find.text('cloud-\u200bsun'), findsOneWidget);
    expect(find.text('samsung'), findsNothing);
    expect(tester.getSize(find.byType(WiredSvgIcon).first).width, 48);

    await tester.enterText(find.byType(EditableText), 'no such icon');
    await tester.pump();
    expect(find.byType(WiredSvgIcon), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
