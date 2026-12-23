import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// The band behind the selected row of a picker wheel: the theme's marker
/// inside the full pen, as on a selected day or tab.
///
/// Internal to the library. The wheel writes the row on it in
/// `WiredThemeData.onMarkerColor`.
class WiredPickerBand extends HookWidget {
  /// Creates a band for rows [itemExtent] tall.
  const WiredPickerBand({super.key, required this.itemExtent});

  /// The height of the wheel's rows.
  final double itemExtent;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: SizedBox(
        width: double.infinity,
        // A little taller than its row, so the pen clears the words.
        height: itemExtent + 2,
        child: WiredCanvas(
          painter: WiredRoundedRectangleBase(
            borderRadius: BorderRadius.circular(10),
            strokeWidth: theme.strokeWidth,
            fillColor: theme.markerColor,
            borderColor: theme.borderColor,
          ),
          fillerType: RoughFilter.solidFiller,
        ),
      ),
    );
  }
}

/// Writes the rows of a picker wheel legibly.
///
/// Internal to the library. Cupertino fades every row but the selected one
/// to 45%, which is too faint for thin handwriting, so this lifts them to
/// three quarters of full ink and leaves the selected row alone.
class WiredPickerInk extends HookWidget {
  /// Creates an ink filter over a wheel.
  const WiredPickerInk({super.key, required this.child});

  /// The wheel.
  final Widget child;

  static const double _lift = 1.7;

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: const ColorFilter.matrix([
      1, 0, 0, 0, 0, //
      0, 1, 0, 0, 0, //
      0, 0, 1, 0, 0, //
      0, 0, 0, _lift, 0, //
    ]),
    child: child,
  );
}

/// The window a wheel turns behind: nothing it writes reaches past the
/// picker's outline.
///
/// Internal to the library.
class WiredPickerWindow extends CustomClipper<RRect> {
  /// Creates a window with corners of [borderRadius].
  const WiredPickerWindow({
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  /// The corners of the picker's outline.
  final BorderRadius borderRadius;

  @override
  RRect getClip(Size size) =>
      borderRadius.toRRect((Offset.zero & size).deflate(3));

  @override
  bool shouldReclip(WiredPickerWindow oldClipper) =>
      oldClipper.borderRadius != borderRadius;
}

/// Fades the outermost rows of a picker into its paper, so the frame never
/// cuts a row in half.
///
/// Internal to the library. It sits just inside the picker's ink outline.
class WiredPickerFade extends HookWidget {
  /// Creates a fade that starts [clear] pixels from the middle row's centre
  /// and is all paper [gone] pixels from it.
  const WiredPickerFade({
    super.key,
    required this.clear,
    required this.gone,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  /// How far the rows keep all their ink, from the centre of the wheel.
  final double clear;

  /// How far from the centre the last of the ink goes.
  final double gone;

  /// The corners of the picker's outline.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final paper = WiredTheme.of(context).fillColor;
    final glass = paper.withValues(alpha: 0);
    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: LayoutBuilder(
          builder: (context, box) {
            double reach(double distance) => box.maxHeight <= 0
                ? 0
                : (distance / box.maxHeight).clamp(0, .5).toDouble();
            final (near, far) = (reach(clear), reach(gone));
            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [paper, paper, glass, glass, paper, paper],
                  stops: [0, .5 - far, .5 - near, .5 + near, .5 + far, 1],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
