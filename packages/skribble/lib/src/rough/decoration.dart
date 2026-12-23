import 'dart:collection';
import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:skribble_rough/skribble_rough.dart';

import '../canvas/rough_generation_counter.dart';
import 'rough_border.dart';
import 'rough_drawing.dart';

/// Style configuration for rough-drawn strokes and fills.
///
/// Controls [width], [color], [gradient], and [blendMode] of
/// border and fill paints in a `RoughBoxDecoration`.
class RoughDrawingStyle {
  /// The stroke width in logical pixels. Null draws a 0.1 pixel hairline.
  final double? width;

  /// The ink colour. Null paints transparent ink, so set this or [gradient].
  final Color? color;

  /// A gradient shader for the ink, sized to the painted box. Null uses
  /// [color] alone.
  final Gradient? gradient;

  /// How the ink blends with what is beneath it. Null keeps the paint's
  /// default, [BlendMode.srcOver].
  final BlendMode? blendMode;

  /// Creates a stroke and fill style. Every field is optional.
  const RoughDrawingStyle({
    this.width,
    this.color,
    this.gradient,
    this.blendMode,
  });

  /// Interpolates between two styles, so a [RoughBoxDecoration] can animate
  /// its pen weight and ink.
  ///
  /// [width] and [color] interpolate; [gradient] and [blendMode] switch at
  /// the midpoint. Either end may be null.
  static RoughDrawingStyle? lerp(
    RoughDrawingStyle? a,
    RoughDrawingStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return RoughDrawingStyle(
      width: lerpDouble(a?.width, b?.width, t),
      color: Color.lerp(a?.color, b?.color, t),
      gradient: Gradient.lerp(a?.gradient, b?.gradient, t),
      blendMode: t < 0.5 ? a?.blendMode : b?.blendMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RoughDrawingStyle &&
      other.width == width &&
      other.color == color &&
      other.gradient == gradient &&
      other.blendMode == blendMode;

  @override
  int get hashCode => Object.hash(width, color, gradient, blendMode);
}

/// The shape painted by a [RoughBoxDecoration].
enum RoughBoxShape {
  /// A rectangle that fills the box.
  rectangle,

  /// A rectangle with corners rounded by [RoughBoxDecoration.borderRadius].
  roundedRectangle,

  /// A circle centred in the box, with a diameter of its shortest side.
  circle,

  /// An ellipse that fills the box.
  ellipse,
}

/// A `Decoration` that paints a hand-drawn box using the rough engine.
///
/// Supports rectangle, rounded rectangle, circle, and ellipse shapes
/// with configurable border and fill styles.
///
/// Set [color] for a level fill under the hand-drawn outline, the way a
/// `BoxDecoration` paints its colour. The fill, and any clip taken from this
/// decoration (`Container(clipBehavior: ...)`), stop at the centre of the
/// pen line, so neither pokes out past the outline.
///
/// Two decorations with the same values are equal, so a parent that rebuilds
/// with an equal decoration keeps the prepared drawing instead of preparing a
/// new one. [filler] compares by value; [drawConfig], [progress], [pressure],
/// and [wash] compare by identity, so pass a shared instance such as the
/// theme's `drawConfig`. Prepared drawings without gradients are also shared
/// through a bounded cache across equal decorations. Decorations of the same
/// [shape] interpolate, so an `AnimatedContainer` can move between two
/// hand-drawn states.
class RoughBoxDecoration extends Decoration {
  /// Optional pen progress. Resolve ambient motion policy before supplying it.
  /// See WiredDrawTransition.progressOf for context-aware integration.
  final Animation<double>? progress;

  /// Optional pen pressure for interaction feedback, from zero to one.
  final Animation<double>? pressure;

  /// How far the fill has moved from its own colour to [washColor], from zero
  /// to one. Resolve ambient motion policy before supplying it.
  final Animation<double>? wash;

  /// The colour [wash] moves the fill towards, such as a control's colour
  /// while it is pressed. It recolours both [color] and the [filler]'s strokes.
  /// Null leaves the fill alone.
  final Color? washColor;

  /// The outline drawn around the box. Defaults to
  /// [RoughBoxShape.rectangle].
  final RoughBoxShape shape;

  /// A level fill painted beneath the outline, inset to the pen's centre.
  ///
  /// Unlike [fillStyle], which inks the [filler]'s strokes, this is a flat
  /// field that text and artwork can sit on. Null paints no level fill.
  final Color? color;

  /// The pen width, colour and gradient of the outline. Null draws a
  /// transparent 0.1 pixel hairline, so the outline is invisible.
  final RoughDrawingStyle? borderStyle;

  /// The rough engine settings for the outline and fill. Null builds a
  /// default config from [seed].
  final DrawConfig? drawConfig;

  /// The style of the [filler]'s strokes. Null reuses [borderStyle].
  final RoughDrawingStyle? fillStyle;

  /// The pattern that inks the inside of the shape, such as hachure. Null
  /// draws no fill strokes.
  final Filler? filler;

  /// The corner radii for [RoughBoxShape.roundedRectangle]. Null means
  /// square corners. Ignored by the other shapes.
  final BorderRadius? borderRadius;

  /// A fixed seed for deterministic rough shapes. The same seed always
  /// produces the same wobble, so hover/unhover doesn't re-randomise.
  /// Set [seed] to a unique value per widget instance (e.g. hash of label)
  /// for variety, or pass a random value for full randomness. Defaults to 1.
  final int seed;

  /// Creates a hand-drawn box decoration. With no arguments it draws an
  /// invisible rectangle, so set [borderStyle] for an outline.
  const RoughBoxDecoration({
    this.progress,
    this.pressure,
    this.wash,
    this.washColor,
    this.borderStyle,
    this.drawConfig,
    this.fillStyle,
    this.shape = RoughBoxShape.rectangle,
    this.filler,
    this.borderRadius,
    this.seed = 1,
    this.color,
  });

  /// How far inside the box the centre of the outline lands.
  ///
  /// The outline keeps its whole line, including its wobble and the pen's
  /// widest point, inside the box. A fill or clip inset by this much meets
  /// the line at its centre. Boxes too small for the full inset use half
  /// their shortest side instead.
  double get inkInset => roughInkInset(borderStyle?.width ?? 0, drawConfig);

  @override
  EdgeInsetsGeometry get padding =>
      EdgeInsets.all(max(0.1, (borderStyle?.width ?? 0.1) / 2));

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) =>
      _shapePath(rect.deflate(min(inkInset, rect.shortestSide / 2)));

  Path _shapePath(Rect rect) {
    final path = Path();
    switch (shape) {
      case RoughBoxShape.rectangle:
        path.addRect(rect);
      case RoughBoxShape.roundedRectangle:
        path.addRRect((borderRadius ?? BorderRadius.zero).toRRect(rect));
      case RoughBoxShape.circle:
        path.addOval(
          Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2),
        );
      case RoughBoxShape.ellipse:
        path.addOval(rect);
    }
    return path;
  }

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return RoughDecorationPainter(this, onChanged);
  }

  /// Interpolates between two decorations of the same [shape].
  ///
  /// Colours, pen styles, and corner radii interpolate. The seed, draw
  /// config, filler, and animations switch at the midpoint, so the outline
  /// re-rolls its wobble at most once. Returns null when the shapes differ,
  /// which makes `Decoration.lerp` cross over at the midpoint instead.
  static RoughBoxDecoration? lerp(
    RoughBoxDecoration? a,
    RoughBoxDecoration? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null || a.shape != b.shape) return null;
    final RoughBoxDecoration near = t < 0.5 ? a : b;
    return RoughBoxDecoration(
      progress: near.progress,
      pressure: near.pressure,
      wash: near.wash,
      washColor: Color.lerp(a.washColor, b.washColor, t),
      shape: b.shape,
      color: Color.lerp(a.color, b.color, t),
      borderStyle: RoughDrawingStyle.lerp(a.borderStyle, b.borderStyle, t),
      fillStyle: RoughDrawingStyle.lerp(a.fillStyle, b.fillStyle, t),
      borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t),
      drawConfig: near.drawConfig,
      filler: near.filler,
      seed: near.seed,
    );
  }

  @override
  Decoration? lerpFrom(Decoration? a, double t) =>
      a is RoughBoxDecoration ? lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  Decoration? lerpTo(Decoration? b, double t) =>
      b is RoughBoxDecoration ? lerp(this, b, t) : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is RoughBoxDecoration &&
      identical(other.progress, progress) &&
      identical(other.pressure, pressure) &&
      identical(other.wash, wash) &&
      other.washColor == washColor &&
      other.shape == shape &&
      other.color == color &&
      other.borderStyle == borderStyle &&
      identical(other.drawConfig, drawConfig) &&
      other.fillStyle == fillStyle &&
      other.filler == filler &&
      other.borderRadius == borderRadius &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(
    progress,
    pressure,
    wash,
    washColor,
    shape,
    color,
    borderStyle,
    drawConfig,
    fillStyle,
    filler,
    borderRadius,
    seed,
  );
}

/// A least-recently-used store of prepared decoration drawings, shared across
/// equal `RoughBoxDecoration` instances (such as repeated buttons or cards, or
/// frames cycling inside a `WiredBoil`).
abstract final class _RoughDecorationCache {
  static const int _capacity = 256;
  static final LinkedHashMap<_RoughDecorationCacheKey, RoughDrawing> _drawings =
      LinkedHashMap<_RoughDecorationCacheKey, RoughDrawing>();

  static RoughDrawing resolve(
    _RoughDecorationCacheKey key,
    RoughDrawing Function() prepare,
  ) {
    final drawing = _drawings.remove(key) ?? prepare();
    _drawings[key] = drawing;
    if (_drawings.length > _capacity) {
      _drawings.remove(_drawings.keys.first);
    }
    return drawing;
  }
}

final class _RoughDecorationCacheKey {
  const _RoughDecorationCacheKey(
    this.size,
    this.shape,
    this.borderRadius,
    this.drawConfig,
    this.filler,
    this.borderStyle,
    this.fillStyle,
  );

  final Size size;
  final RoughBoxShape shape;
  final BorderRadius? borderRadius;
  final DrawConfig drawConfig;
  final Filler filler;
  final RoughDrawingStyle borderStyle;
  final RoughDrawingStyle fillStyle;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _RoughDecorationCacheKey &&
          other.size == size &&
          other.shape == shape &&
          other.borderRadius == borderRadius &&
          other.drawConfig == drawConfig &&
          other.filler == filler &&
          other.borderStyle == borderStyle &&
          other.fillStyle == fillStyle;

  @override
  int get hashCode => Object.hash(
    size,
    shape,
    borderRadius,
    drawConfig,
    filler,
    borderStyle,
    fillStyle,
  );
}

/// The `BoxPainter` implementation for `RoughBoxDecoration`.
///
/// Generates rough shapes via `Generator` and paints them onto
/// the canvas with the configured styles.
class RoughDecorationPainter extends BoxPainter {
  /// The decoration this painter draws.
  final RoughBoxDecoration roughDecoration;

  /// Creates a painter for [roughDecoration].
  ///
  /// When [onChanged] is given, it is called whenever the decoration's
  /// progress or pressure animation ticks, so the box repaints.
  RoughDecorationPainter(this.roughDecoration, [VoidCallback? onChanged])
    : super(onChanged) {
    if (onChanged != null) {
      for (final animation in _animations) {
        animation.addListener(onChanged);
      }
    }
  }

  Set<Animation<double>> get _animations => {
    ?roughDecoration.progress,
    ?roughDecoration.pressure,
    if (roughDecoration.washColor != null) ?roughDecoration.wash,
  };
  Size? _size;
  late RoughDrawing _drawing;
  Path? _fill;

  @override
  void dispose() {
    final callback = onChanged;
    if (callback != null) {
      for (final animation in _animations) {
        animation.removeListener(callback);
      }
    }
    super.dispose();
  }

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null || size.isEmpty) return;
    if (_size != size) {
      _drawing = _prepare(size);
      _fill = roughDecoration.color == null
          ? null
          : roughDecoration.getClipPath(
              Offset.zero & size,
              configuration.textDirection ?? TextDirection.ltr,
            );
      _size = size;
    }
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    final washColor = roughDecoration.washColor;
    final wash = washColor == null ? 0.0 : roughDecoration.wash?.value ?? 0;
    if (_fill case final fill?) {
      final color = roughDecoration.color!;
      canvas.drawPath(
        fill,
        Paint()..color = Color.lerp(color, washColor ?? color, wash)!,
      );
    }
    _drawing.paint(
      canvas,
      progress: roughDecoration.progress?.value ?? 1,
      pressure: roughDecoration.pressure?.value ?? 0,
      washColor: washColor,
      wash: wash,
    );
    canvas.restore();
  }

  RoughDrawing _prepare(Size size) {
    final DrawConfig drawConfig =
        roughDecoration.drawConfig ??
        DrawConfig.build(seed: roughDecoration.seed);
    final Filler filler = roughDecoration.filler ?? NoFiller();
    final RoughDrawingStyle borderStyle =
        roughDecoration.borderStyle ?? const RoughDrawingStyle();
    final RoughDrawingStyle fillStyle =
        roughDecoration.fillStyle ?? borderStyle;
    final bool hasGradient =
        borderStyle.gradient != null || fillStyle.gradient != null;

    RoughDrawing build() {
      RoughGenerationCounter.record();
      drawConfig.randomizer.reset();
      // The filler draws from its own stream. A filler shared between
      // decorations would otherwise continue where the last shape stopped and
      // hatch every box, and every resize, differently.
      filler.config.drawConfig.randomizer.reset();
      final Generator generator = Generator(drawConfig, filler);
      final Rect rect = (Offset.zero & size).deflate(
        min(roughDecoration.inkInset, size.shortestSide / 2),
      );

      final Paint borderPaint = _buildDrawPaint(borderStyle, rect);
      final Paint fillPaint = roughDecoration.fillStyle == null
          ? borderPaint
          : _buildDrawPaint(fillStyle, rect);

      Drawable drawable;
      switch (roughDecoration.shape) {
        case RoughBoxShape.rectangle:
          drawable = generator.rectangle(
            rect.left,
            rect.top,
            rect.width,
            rect.height,
          );
        case RoughBoxShape.roundedRectangle:
          final br = roughDecoration.borderRadius ?? BorderRadius.zero;
          drawable = generator.roundedRectangle(
            rect.left,
            rect.top,
            rect.width,
            rect.height,
            br.topLeft.x,
            br.topRight.x,
            br.bottomRight.x,
            br.bottomLeft.x,
          );
        case RoughBoxShape.circle:
          final double centerX = rect.center.dx;
          final double centerY = rect.center.dy;
          final double diameter = rect.shortestSide;
          drawable = generator.circle(centerX, centerY, diameter);
        case RoughBoxShape.ellipse:
          final double centerX = rect.center.dx;
          final double centerY = rect.center.dy;
          drawable = generator.ellipse(
            centerX,
            centerY,
            rect.width,
            rect.height,
          );
      }

      return RoughDrawing(drawable, borderPaint, fillPaint);
    }

    if (hasGradient) {
      return build();
    }

    return _RoughDecorationCache.resolve(
      _RoughDecorationCacheKey(
        size,
        roughDecoration.shape,
        roughDecoration.borderRadius,
        drawConfig,
        filler,
        borderStyle,
        fillStyle,
      ),
      build,
    );
  }

  Paint _buildDrawPaint(RoughDrawingStyle roughDrawDecoration, Rect rect) {
    const defaultColor = Color(0x00000000);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = roughDrawDecoration.width ?? 0.1
      ..color = roughDrawDecoration.color ?? defaultColor
      ..shader = roughDrawDecoration.gradient?.createShader(rect);
    if (roughDrawDecoration.blendMode != null) {
      paint.blendMode = roughDrawDecoration.blendMode!;
    }
    return paint;
  }
}
