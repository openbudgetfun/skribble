import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/loading_cycle.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';

/// A faint placeholder with bowed pencil hatching and a slow ink pulse.
///
/// Use finite [width] and [height] for text lines or avatars. Null dimensions
/// follow parent constraints; inside a positioned overlay they fill its bounds.
/// Individual placeholders are decorative. Label their containing loading state.
class WiredSkeleton extends HookWidget {
  /// Creates a skeleton block. A circular border radius makes an avatar.
  const WiredSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
    this.color,
    this.animating = true,
  }) : assert(width == null || (width >= 0 && width < double.infinity)),
       assert(height == null || (height >= 0 && height < double.infinity));

  /// Preferred width, or the width allowed by the parent.
  final double? width;

  /// Preferred height, or the height allowed by the parent.
  final double? height;

  /// Shape of the wash and clipped pencil hatching.
  final BorderRadius borderRadius;

  /// Ink colour, drawn at low opacity.
  ///
  /// Defaults to the theme's [WiredThemeData.activeColor] mixed into its paper,
  /// so a page that is still arriving is already a colourful one.
  final Color? color;

  /// Whether to pulse. Reduced-motion and ticker policies take precedence.
  final bool animating;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: WiredLoadingCycle(
          duration: const Duration(milliseconds: 2200),
          animating: animating,
          builder: (context, phase) => SizedBox(
            width: width,
            height: height,
            child: CustomPaint(
              painter: _SkeletonPainter(
                phase: phase,
                ink: _SkeletonInk.of(WiredTheme.of(context), color),
                borderRadius: borderRadius,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The colours a placeholder is drawn in.
@immutable
class _SkeletonInk {
  const _SkeletonInk({
    required this.wash,
    required this.hatch,
    required this.hatchPeak,
  });

  /// A [color] thinned over whatever is behind it, or the [theme]'s switched-on
  /// colour mixed into its paper.
  factory _SkeletonInk.of(WiredThemeData theme, Color? color) {
    if (color != null) {
      return _SkeletonInk(
        wash: color.withValues(alpha: color.a * .055),
        hatch: color.withValues(alpha: color.a * .09),
        hatchPeak: color.withValues(alpha: color.a * .16),
      );
    }
    Color mix(double amount) =>
        WiredPalette.mix(theme.activeColor, theme.fillColor, amount);
    return _SkeletonInk(
      wash: mix(.28),
      hatch: mix(.56),
      hatchPeak: mix(.8),
    );
  }

  final Color wash;

  /// The pencil hatching at rest.
  final Color hatch;

  /// The pencil hatching at the top of its pulse.
  final Color hatchPeak;

  @override
  bool operator ==(Object other) =>
      other is _SkeletonInk &&
      other.wash == wash &&
      other.hatch == hatch &&
      other.hatchPeak == hatchPeak;

  @override
  int get hashCode => Object.hash(wash, hatch, hatchPeak);
}

/// Replaces a component visually while retaining its layout and mounted state.
///
/// While [loading], the child is invisible and excluded from pointer input,
/// focus, semantics, and tickers. The overlay fills the child's measured bounds.
/// Use a matching arrangement of [WiredSkeleton] blocks for structured content.
/// The skeleton is decorative; [semanticLabel] announces the containing state.
class WiredSkeletonOverlay extends HookWidget {
  /// Creates a layout-preserving loading overlay.
  const WiredSkeletonOverlay({
    super.key,
    required this.loading,
    required this.child,
    this.skeleton = const WiredSkeleton(height: null),
    this.semanticLabel = 'Loading',
  });

  /// Whether the placeholder covers the component.
  final bool loading;

  /// The real component. Its state remains mounted through loading changes.
  final Widget child;

  /// Placeholder constrained to exactly the child's size.
  final Widget skeleton;

  /// Localizable announcement while loading. Null makes the overlay silent.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ExcludeFocus(
        excluding: loading,
        child: ExcludeSemantics(
          excluding: loading,
          child: IgnorePointer(
            ignoring: loading,
            child: TickerMode(
              enabled: !loading && TickerMode.of(context),
              child: Opacity(opacity: loading ? 0 : 1, child: child),
            ),
          ),
        ),
      ),
      if (loading)
        Positioned.fill(
          child: Semantics(
            container: true,
            liveRegion: true,
            label: semanticLabel,
            child: ExcludeFocus(
              child: ExcludeSemantics(child: IgnorePointer(child: skeleton)),
            ),
          ),
        ),
    ],
  );
}

class _SkeletonPainter extends CustomPainter {
  _SkeletonPainter({
    required this.phase,
    required this.ink,
    required this.borderRadius,
  }) : super(repaint: phase);

  final Animation<double> phase;
  final _SkeletonInk ink;
  final BorderRadius borderRadius;
  Size? _cachedSize;
  Path _hatching = Path();

  // Skeletons pulse continuously, so both paints are built once and mutated
  // in place per frame instead of allocating fresh Paints on every tick.
  late final Paint wash = Paint()..color = ink.wash;
  late final Paint hatch = Paint()
    ..strokeWidth = 1.2
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Geometry depends on layout, not time. Keep pencil marks stationary.
    if (size != _cachedSize) {
      _cachedSize = size;
      _hatching = Path();

      for (var x = -size.height; x < size.width; x += 9) {
        _hatching.moveTo(x, size.height);
        _hatching.quadraticBezierTo(
          x + size.height * .5 + 2,
          size.height * .45,
          x + size.height,
          0,
        );
      }
    }

    final pulse = .5 - .5 * math.cos(phase.value * math.pi * 2);
    final shape = borderRadius.toRRect(Offset.zero & size);
    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRRect(shape, wash);

    canvas.drawPath(
      _hatching,
      hatch..color = Color.lerp(ink.hatch, ink.hatchPeak, pulse)!,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SkeletonPainter oldDelegate) =>
      phase != oldDelegate.phase ||
      ink != oldDelegate.ink ||
      borderRadius != oldDelegate.borderRadius;
}
