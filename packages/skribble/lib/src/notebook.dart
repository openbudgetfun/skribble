import 'design_tokens.g.dart';

/// Notebook pen weights shared by the Flutter theme and pure Dart exporters.
///
/// The full width belongs to the caller. Surface and control widths keep their
/// proportions when an app changes pens.
enum NotebookPen {
  /// Cards, panels and rules.
  surface(kSkribblePenSurface),

  /// Fields and secondary controls at rest.
  control(kSkribblePenControl),

  /// Primary actions, selection and focus.
  emphasis(kSkribblePenEmphasis);

  const NotebookPen(this.factor);

  /// Fraction of the full pen.
  final double factor;

  /// Full pen in logical pixels.
  static const double base = kSkribbleStrokeBase;

  /// Logical width for a given full pen.
  double width([double full = base]) => full * factor;
}

/// The default sRGB colours, also available to tools without dart:ui.
abstract final class NotebookColors {
  /// Day paper and night ink.
  static const int paper = kSkribbleColorPaper;

  /// Night paper.
  static const int night = kSkribbleColorNight;

  /// Day ink.
  static const int ink = kSkribbleColorInk;

  /// Selected items.
  static const int marker = kSkribbleColorwaySunnyMarker;

  /// Primary action.
  static const int accent = kSkribbleColorwaySunnyAccent;

  /// Active controls.
  static const int active = kSkribbleColorwaySunnyActive;

  /// Violet behind the white smile on night paper.
  static const int nightFace = kSkribbleColorNightFace;

  /// Six-digit CSS and SVG notation for opaque colours.
  static String hex(int argb) =>
      '#${(argb & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
