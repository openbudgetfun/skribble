import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'motion/wired_motion.dart';
import 'wired_base.dart';
import 'wired_theme.dart';

/// A hand-drawn linear progress bar, corresponding to Flutter's
/// `LinearProgressIndicator`.
///
/// Give [value] from 0 to 1 to show how far along something is; the marker
/// fill glides to each new value. Leave it null while the amount is unknown,
/// and a stretch of marker sweeps along the track instead.
///
/// ```dart
/// WiredProgress(value: uploaded / total)
/// const WiredProgress() // indeterminate
/// ```
///
/// The glide is decorative and settles immediately when [WiredMotion] or the
/// platform turns motion off. The indeterminate sweep tells people something
/// is happening, so like Flutter's own indicators it keeps moving.
///
/// See also:
///  * `WiredCircularProgress`, for a circular variant.
class WiredProgress extends HookWidget {
  /// Creates a progress bar showing [value], or an indeterminate one.
  const WiredProgress({
    super.key,
    this.value,
    this.height = 20,
    this.semanticLabel,
  });

  /// How far along, from 0 to 1, or null when unknown.
  final double? value;

  /// The height of the bar in logical pixels, including its ink.
  ///
  /// The pen's line and wobble sit inside this box, so a bar is never drawn
  /// shorter than its ink plus a visible band; smaller values are raised to
  /// that minimum.
  final double height;

  /// Accessible description, such as "Uploading photos".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final motion = WiredMotion.enabledOf(context);
    final sweep = useAnimationController(
      duration: const Duration(milliseconds: 1600),
    );
    final indeterminate = value == null;
    useEffect(() {
      if (indeterminate && motion) {
        sweep.repeat();
      } else {
        sweep.stop();
      }
      return null;
    }, [indeterminate, motion]);

    // The track is bare paper with the marker over it and the ink on top.
    Widget track({required bool filled}) => WiredCanvas(
      painter: WiredRoundedRectangleBase(
        strokeWidth: theme.strokeWidth,
        borderRadius: _corners,
        fillColor: theme.fillColor,
        borderColor: theme.borderColor,
      ),
      fillerType: filled ? RoughFilter.solidFiller : RoughFilter.noFiller,
    );
    final marker = WiredCanvas(
      painter: WiredRoundedRectangleBase(
        strokeWidth: theme.strokeWidth,
        borderRadius: _corners,
        fillColor: theme.activeColor,
        borderColor: theme.activeColor,
      ),
      fillerType: RoughFilter.solidFiller,
    );

    // The track's ink sits half an ink extent inside every edge, and the fill
    // is drawn the same way, so the fill is laid out against the track's
    // interior: its painted edges then land exactly on the value.
    final inkExtent = theme.inkExtent;
    final boxHeight = math.max(height, inkExtent + _minimumBand);

    return Semantics(
      label: semanticLabel,
      value: indeterminate ? null : '${(value!.clamp(0, 1) * 100).round()}%',
      child: buildWiredElement(
        child: SizedBox(
          height: boxHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final interior = math.max(0.0, constraints.maxWidth - inkExtent);
              final rtl = Directionality.of(context) == TextDirection.rtl;
              Widget fill(double start, double fraction) {
                // Still positioned, so the track keeps its size with nothing
                // to fill it.
                if (fraction <= 0) {
                  return const Positioned(
                    width: 0,
                    height: 0,
                    child: SizedBox.shrink(),
                  );
                }
                return Positioned(
                  left: rtl ? null : interior * start,
                  right: rtl ? interior * start : null,
                  top: 0,
                  bottom: 0,
                  // The marker insets itself by the same ink, so its box is
                  // widened by one extent to paint exactly `fraction`.
                  width: interior * fraction + inkExtent,
                  child: _InkedEdge(
                    ink: theme.borderColor,
                    width: theme.controlStrokeWidth,
                    inset: inkExtent / 2,
                    rtl: rtl,
                    child: marker,
                  ),
                );
              }

              return ClipRect(
                child: Stack(
                  children: [
                    Positioned.fill(child: track(filled: true)),
                    if (indeterminate && !motion)
                      // Resting in the middle, it cannot be read as an
                      // amount done.
                      Stack(children: [fill(.3, .4)])
                    else if (indeterminate)
                      AnimatedBuilder(
                        animation: sweep,
                        builder: (context, _) {
                          // A third of the track sweeps in from the start and
                          // out past the end, easing at both.
                          final t = Curves.easeInOut.transform(sweep.value);
                          return Stack(children: [fill(t * 1.4 - .4, .4)]);
                        },
                      )
                    else
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: value!.clamp(0, 1).toDouble()),
                        duration: motion
                            ? const Duration(milliseconds: 320)
                            : Duration.zero,
                        curve: Curves.easeOutCubic,
                        builder: (context, fraction, _) =>
                            Stack(children: [fill(0, fraction)]),
                      ),
                    Positioned.fill(child: track(filled: false)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Cuts a bar's fill off square at the value and rules a stroke down it, so
/// how far it has come never rests on the colour alone.
class _InkedEdge extends HookWidget {
  const _InkedEdge({
    required this.ink,
    required this.width,
    required this.inset,
    required this.rtl,
    required this.child,
  });

  final Color ink;
  final double width;

  /// How far inside its box the fill is painted.
  final double inset;
  final bool rtl;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final end = rtl ? Alignment.centerRight : Alignment.centerLeft;
      return Stack(
        children: [
          ClipRect(
            clipper: _EdgeClip(inset: inset, rtl: rtl),
            child: OverflowBox(
              alignment: end,
              // The fill's own round end runs on past the cut.
              minWidth: box.maxWidth + 8,
              maxWidth: box.maxWidth + 8,
              child: child,
            ),
          ),
          Positioned(
            top: inset,
            bottom: inset,
            left: rtl ? inset : null,
            right: rtl ? null : inset,
            width: width,
            child: ColoredBox(color: ink),
          ),
        ],
      );
    },
  );
}

class _EdgeClip extends CustomClipper<Rect> {
  const _EdgeClip({required this.inset, required this.rtl});

  final double inset;
  final bool rtl;

  @override
  Rect getClip(Size size) => rtl
      ? Rect.fromLTRB(inset, 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, math.max(0, size.width - inset), size.height);

  @override
  bool shouldReclip(_EdgeClip oldClipper) =>
      oldClipper.inset != inset || oldClipper.rtl != rtl;
}

/// The rounded ends of the track and its fill, like the tip of a marker.
const _corners = BorderRadius.all(Radius.circular(6));

/// The thinnest band of fill a bar keeps visible inside its ink.
const double _minimumBand = 6;
