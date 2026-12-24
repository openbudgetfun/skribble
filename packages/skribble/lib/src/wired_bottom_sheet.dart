import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_floating_paper.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// A bottom sheet: a sheet of paper with round corners, slid up from the foot
/// of the page.
///
/// The bottom sheet is wrapped in [Semantics] for accessibility, providing
/// screen readers with the sheet label and content. Its [child] is padded
/// above the bottom safe area, clear of the home indicator.
class WiredBottomSheet extends HookWidget {
  /// The sheet's content.
  final Widget child;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Creates a hand-drawn bottom sheet around [child].
  const WiredBottomSheet({super.key, required this.child, this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      label: semanticLabel ?? 'Bottom sheet',
      // The paper runs on past the foot of the screen, so its ink goes up one
      // side, round both corners, and down the other. Only the foot is cut:
      // the pen may stray over the other edges.
      child: ClipRect(
        clipper: const _FootClipper(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              bottom: -_kOverrun,
              child: WiredFloatingPaper(
                radius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: const SizedBox.expand(),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Center(
                    child: SizedBox(
                      width: 48,
                      height: 6,
                      child: WiredCanvas(
                        painter: WiredRoundedRectangleBase(
                          strokeWidth: theme.surfaceStrokeWidth,
                          borderRadius: BorderRadius.circular(3),
                          fillColor: theme.controlBorderColor,
                          borderColor: theme.controlBorderColor,
                        ),
                        fillerType: RoughFilter.solidFiller,
                      ),
                    ),
                  ),
                ),
                // The content stays above the home indicator of notched
                // phones.
                SafeArea(top: false, child: child),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// How far the paper runs past the foot of the sheet.
const double _kOverrun = 32;

class _FootClipper extends CustomClipper<Rect> {
  const _FootClipper();

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -_kOverrun,
    -_kOverrun,
    size.width + _kOverrun,
    size.height,
  );

  @override
  bool shouldReclip(_FootClipper oldClipper) => false;
}

/// Shows a modal bottom sheet with hand-drawn styling.
Future<T?> showWiredBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final theme = WiredThemeScope.paperOf(context);
  return showModalBottomSheet<T>(
    context: context,
    // The sheet draws its own paper, with the ink round its corners.
    backgroundColor: const Color(0x00000000),
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    clipBehavior: Clip.none,
    barrierColor: theme.scrimColor,
    builder: (context) => WiredThemeScope(
      data: theme,
      child: WiredBottomSheet(child: Builder(builder: builder)),
    ),
  );
}
