import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import 'rendering.dart';

/// What a widget painted, read back from an in-memory render.
///
/// Use it for the claims [expectPaints] cannot make, such as "the picked day
/// is washed with the marker" or "nothing is drawn outside the box". Assert on
/// flat areas of colour and on counts, never on the exact path of the ink.
class PaintedPixels {
  /// Wraps the raw RGBA [bytes] of an image [width] by [height], whose top
  /// left corner is at [origin] on the screen.
  const PaintedPixels(this.bytes, this.width, this.height, this.origin);

  /// The raw RGBA bytes, row by row.
  final Uint8List bytes;

  /// The width in pixels.
  final int width;

  /// The height in pixels.
  final int height;

  /// Where the image's top left corner is on the screen.
  final Offset origin;

  /// The colour painted at [point], in the screen's coordinates.
  Color at(Offset point) {
    final local = point - origin;
    final i = (local.dy.floor() * width + local.dx.floor()) * 4;
    return Color.fromARGB(bytes[i + 3], bytes[i], bytes[i + 1], bytes[i + 2]);
  }

  /// The bounds, in the screen's coordinates, of every pixel painted in
  /// [color] inside [within], or null when there is none.
  Rect? boundsOf(Color color, {Rect? within}) {
    Rect? bounds;
    _visit(color, within, (point) {
      final pixel = point & const Size(1, 1);
      bounds = bounds?.expandToInclude(pixel) ?? pixel;
    });
    return bounds;
  }

  /// How many pixels inside [within] are painted in [color].
  int count(Color color, {Rect? within}) {
    var count = 0;
    _visit(color, within, (_) => count++);
    return count;
  }

  void _visit(Color color, Rect? within, void Function(Offset point) found) {
    bool near(double channel, int byte) => (channel * 255 - byte).abs() < 6;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final point = origin + Offset(x.toDouble(), y.toDouble());
        if (within != null && !within.contains(point)) continue;
        final i = (y * width + x) * 4;
        if (bytes[i + 3] > 250 &&
            near(color.r, bytes[i]) &&
            near(color.g, bytes[i + 1]) &&
            near(color.b, bytes[i + 2])) {
          found(point);
        }
      }
    }
  }
}

/// Pumps [widget] on the theme's paper and returns what it painted.
///
/// Settles first unless [settle] is false, which a looping animation needs.
Future<PaintedPixels> paintWired(
  WidgetTester tester,
  Widget widget, {
  WiredThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  Size surfaceSize = const Size(320, 240),
  bool settle = true,
}) async {
  final data = theme ?? WiredThemeData();
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: textDirection,
        child: WiredTheme(
          data: data,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: Material(
                color: data.fillColor,
                child: SizedBox.fromSize(
                  size: surfaceSize,
                  child: Center(child: widget),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return repaintedPixels(tester, find.byKey(key));
}

/// Reads back what the [RepaintBoundary] at [boundary] last painted.
Future<PaintedPixels> repaintedPixels(
  WidgetTester tester,
  Finder boundary,
) async {
  final render = tester.renderObject<RenderRepaintBoundary>(boundary);
  final (bytes, width, height) = (await tester.runAsync(() async {
    final image = await render.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final size = (image.width, image.height);
    image.dispose();
    return (data!.buffer.asUint8List(), size.$1, size.$2);
  }))!;
  return PaintedPixels(bytes, width, height, tester.getTopLeft(boundary));
}

/// Reads back everything the current screen last painted, such as a control
/// after it has been hovered or held.
Future<PaintedPixels> screenPixels(WidgetTester tester) =>
    repaintedPixels(tester, find.byType(RepaintBoundary).first);
