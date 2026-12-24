// Renders the pictures that the READMEs show, by day and by night:
//
//   flutter test tool/readme_pictures_test.dart --dart-define=README_PICTURES_OUT=build/readme
//
// The images are generated, never committed. See "README pictures" in the
// contributing guide for where they go.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../test/support/skribble_fonts.dart';
import 'readme_pictures.dart';

const String _out = String.fromEnvironment('README_PICTURES_OUT');

void main() {
  for (final MapEntry(key: name, value: picture) in readmePictures.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('render $name-${brightness.name}', (tester) async {
        if (_out.isEmpty) {
          markTestSkipped('Set --dart-define=README_PICTURES_OUT=<directory>.');
          return;
        }
        await tester.runAsync(loadSkribbleFonts);
        const ratio = 2.0;
        tester.view
          ..physicalSize = Size(picture.width, picture.height) * ratio
          ..devicePixelRatio = ratio;
        addTearDown(tester.view.reset);

        final frame = GlobalKey();
        await tester.pumpWidget(
          SkribbleApp(
            wiredTheme: WiredThemeData.cuddly(brightness: brightness),
            home: RepaintBoundary(key: frame, child: picture),
          ),
        );
        // Let the ink finish drawing on.
        await tester.pump(const Duration(seconds: 3));

        final boundary =
            frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          // Outside the frame's round corners the picture stays clear.
          final image = await boundary.toImage(pixelRatio: ratio);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          File('$_out/$name-${brightness.name}.png')
            ..parent.createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      });
    }
  }
}
