import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

import '../tool/readme_pictures.dart';
import 'support/skribble_fonts.dart';

void main() {
  setUpAll(loadSkribbleFonts);

  for (final MapEntry(key: name, value: picture) in readmePictures.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('the $name picture has room to breathe, ${brightness.name}', (
        tester,
      ) async {
        tester.view
          ..physicalSize = Size(picture.width, picture.height)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          SkribbleApp(
            wiredTheme: WiredThemeData.cuddly(brightness: brightness),
            home: picture,
          ),
        );
        await tester.pump(const Duration(seconds: 3));

        expect(tester.takeException(), isNull);
        final root = tester.binding.renderViews.first;
        expect(crampedText(root), isEmpty);
        expect(squeezedText(root), isEmpty);
      });
    }
  }
}
