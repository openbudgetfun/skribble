import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Handles for the ends of a selection, for a field or text that is selected
/// with a finger.
///
/// Internal to the library. Null on a desktop, where the mouse needs none.
TextSelectionControls? wiredSelectionHandles(Color ink) =>
    switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => WiredSelectionHandles(ink),
      _ => null,
    };

/// A pin at each end of a selection: a thin stem beside the text, with a dot
/// over its start and under its end, clear of the words on the next line.
///
/// Internal to the library.
class WiredSelectionHandles extends TextSelectionControls
    with TextSelectionHandleControls {
  /// Creates handles drawn in [ink].
  WiredSelectionHandles(this.ink);

  /// The colour of the pins.
  final Color ink;

  static const double _dot = 4.5;

  /// How far a dot reaches past the line: less than the space between two
  /// lines, so it never covers a letter.
  static const double _reach = 5;
  static const double _stem = 2;

  @override
  Size getHandleSize(double textLineHeight) =>
      Size(_dot * 2 + 2, textLineHeight + _reach);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      Offset(_dot + 1, switch (type) {
        // Its dot stands over the line.
        TextSelectionHandleType.left => textLineHeight + _reach,
        // Its dot hangs under the line.
        TextSelectionHandleType.right => textLineHeight,
        TextSelectionHandleType.collapsed => 0,
      });

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final size = getHandleSize(textLineHeight);
    // The caret is enough for someone who came with the keyboard.
    if (type == TextSelectionHandleType.collapsed &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional) {
      return SizedBox.fromSize(size: size);
    }
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox.fromSize(
        size: size,
        child: CustomPaint(
          painter: _PinPainter(type: type, ink: ink),
        ),
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  const _PinPainter({required this.type, required this.ink});

  final TextSelectionHandleType type;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    const dot = WiredSelectionHandles._dot;
    final middle = size.width / 2;
    final paint = Paint()
      ..color = ink
      ..strokeWidth = WiredSelectionHandles._stem
      ..strokeCap = StrokeCap.round;
    // The insertion point has the caret for a stem.
    final centre = Offset(middle, switch (type) {
      TextSelectionHandleType.left || TextSelectionHandleType.collapsed => dot,
      TextSelectionHandleType.right => size.height - dot,
    });
    // A dot from a felt tip is a little wider than it is tall.
    canvas.drawOval(
      Rect.fromCenter(center: centre, width: dot * 2 + 1, height: dot * 2),
      paint,
    );
    if (type == TextSelectionHandleType.collapsed) return;
    canvas.drawLine(
      Offset(middle, type == TextSelectionHandleType.left ? dot : 1),
      Offset(
        middle,
        type == TextSelectionHandleType.left
            ? size.height - 1
            : size.height - dot,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) =>
      type != oldDelegate.type || ink != oldDelegate.ink;
}
