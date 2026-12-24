import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/examples/catalog.dart';
import 'package:skribble_docs_site/src/examples/example.dart';

import 'support/skribble_fonts.dart';

/// Readers copy these examples, so a control with no name here ends up in
/// their apps too.
void main() {
  setUpAll(loadSkribbleFonts);

  for (final MapEntry(key: id, value: definition) in examples.entries) {
    testWidgets('every control in $id says its name', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(1000, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WiredMaterialApp(
          wiredTheme: WiredThemeData.cuddly(),
          home: Material(
            type: MaterialType.transparency,
            child: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 720,
                  child: LiveExample(id: id, definition: definition),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // Let looping examples and their timers wind down.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      semantics.dispose();
    });
  }
}
