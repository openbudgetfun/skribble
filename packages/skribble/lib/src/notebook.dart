/// Notebook pen weights shared by the Flutter theme and pure Dart exporters.
///
/// The full width belongs to the caller. Surface and control widths keep their
/// proportions when an app changes pens.
enum NotebookPen {
  /// Cards, panels and rules.
  surface(0.5),

  /// Fields and secondary controls at rest.
  control(0.75),

  /// Primary actions, selection and focus.
  emphasis(1);

  const NotebookPen(this.factor);

  /// Fraction of the full pen.
  final double factor;

  /// Full pen in logical pixels.
  static const double base = 2;

  /// Logical width for a given full pen.
  double width([double full = base]) => full * factor;
}

/// The default sRGB colours, also available to tools without dart:ui.
abstract final class NotebookColors {
  /// Day paper and night ink.
  static const paper = 0xFFFFFFFF;

  /// Night paper.
  static const night = 0xFF181232;

  /// Day ink.
  static const ink = 0xFF2A1A40;

  /// Selected items.
  static const marker = 0xFFFADB2C;

  /// Primary action.
  static const accent = 0xFFFB6A50;

  /// Active controls.
  static const active = 0xFF60CCFC;

  /// Violet behind the white smile on night paper.
  static const nightFace = 0xFF7B52D6;

  /// Six-digit CSS and SVG notation for opaque colours.
  static String hex(int argb) =>
      '#${(argb & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
