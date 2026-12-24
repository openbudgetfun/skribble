// COMPATIBILITY LAYER -- transitional, sanctioned Material/Cupertino import.
//
// See `wired_theme_interop.dart` and docs/site/content/core/material-bridge.md
// for why this directory is the one place allowed to import Material.
//
// The shapes a Material theme hands to Material's own widgets, so that the
// ones an app has not replaced yet are drawn with the same pen as the rest.
// Internal to the library: apps reach them through `toThemeData`.

import 'dart:math' as math;
import 'dart:ui' show ClipOp, lerpDouble;

import 'package:flutter/material.dart';

import '../rough/skribble_rough.dart';
import '../wired_focus_frame.dart';
import '../wired_theme.dart';
import '../wired_track_pen.dart';
import 'rough_input_border.dart';

/// The hand-drawn outline of a Material control.
///
/// Corners never pass half the shape's height, so a large [borderRadius] makes
/// a pill or a circle of any size.
class MaterialInk extends RoughOutlinedBorder {
  /// Creates an outline drawn with the theme's pen.
  const MaterialInk({
    super.side,
    super.borderRadius,
    super.drawConfig,
    this.room = EdgeInsets.zero,
    this.flush = false,
    this.shadow = 0,
    this.ring,
  });

  /// The space between the control's box and its ink. A negative side runs the
  /// ink past the box.
  final EdgeInsets room;

  /// Whether the pen runs along the edge of the control's box, for one that
  /// Material fills or divides to the edge. Other outlines keep their wobble
  /// inside the box.
  final bool flush;

  /// How far a block of ink shows past the bottom right corner, as under a
  /// `WiredElevatedButton`.
  final double shadow;

  /// The theme of the focus ring to draw round the control, or null for none.
  final WiredThemeData? ring;

  Rect _box(Rect rect) {
    final box = room.deflateRect(rect);
    if (box.width <= 0 || box.height <= 0) return rect;
    return flush && side.style != BorderStyle.none && side.width > 0
        ? box.inflate(roughInkInset(side.width, drawConfig))
        : box;
  }

  BorderRadius _corners(Rect box) {
    final most = Radius.circular(box.shortestSide / 2);
    Radius least(Radius corner) => corner.x > most.x ? most : corner;
    return BorderRadius.only(
      topLeft: least(borderRadius.topLeft),
      topRight: least(borderRadius.topRight),
      bottomLeft: least(borderRadius.bottomLeft),
      bottomRight: least(borderRadius.bottomRight),
    );
  }

  RoughOutlinedBorder _outline(Rect box) => RoughOutlinedBorder(
    side: side,
    borderRadius: _corners(box),
    seed: seed,
    drawConfig: drawConfig,
  );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final box = _box(rect);
    return _outline(box).getInnerPath(box, textDirection: textDirection);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final box = _box(rect);
    return _outline(box).getOuterPath(box, textDirection: textDirection);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final box = _box(rect);
    final outline = _outline(box);
    if (shadow > 0) {
      // Material paints a shape over its fill, so the block of ink behind the
      // face is only drawn where the face does not cover it.
      final block = box.translate(shadow, shadow);
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(block.expandToInclude(box).inflate(8))
            ..addPath(outline.getOuterPath(box), Offset.zero),
        )
        ..drawPath(outline.getOuterPath(block), Paint()..color = side.color);
      outline.paint(canvas, block);
      canvas.restore();
    }
    outline.paint(canvas, box, textDirection: textDirection);
    if (ring case final theme?) {
      WiredFocusRing(
        theme: theme,
        radius: borderRadius.topLeft.x,
        gap: kWiredFocusRingGap,
      ).paint(canvas, box);
    }
  }

  @override
  MaterialInk copyWith({
    BorderSide? side,
    BorderRadius? borderRadius,
    int? seed,
  }) => MaterialInk(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    drawConfig: drawConfig,
    room: room,
    flush: flush,
    shadow: shadow,
    ring: ring,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is MaterialInk ? _lerp(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is MaterialInk ? _lerp(this, b, t) : super.lerpTo(b, t);

  static MaterialInk _lerp(MaterialInk a, MaterialInk b, double t) {
    final near = t < .5 ? a : b;
    return MaterialInk(
      side: BorderSide.lerp(a.side, b.side, t),
      borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
      drawConfig: near.drawConfig,
      room: EdgeInsets.lerp(a.room, b.room, t)!,
      flush: near.flush,
      shadow: lerpDouble(a.shadow, b.shadow, t)!,
      // The ring shows at once, as it does round skribble's own controls.
      ring: b.ring,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MaterialInk &&
      super == other &&
      other.room == room &&
      other.flush == flush &&
      other.shadow == shadow &&
      other.ring == ring;

  @override
  int get hashCode => Object.hash(super.hashCode, room, flush, shadow, ring);
}

/// The line under a Material text button, close below its label.
///
/// It stands [rise] above the bottom of the button, the room the button's
/// padding leaves there, and [indent] in from its sides. The line is not the
/// button's [side], which toggle buttons and steppers would draw as a box.
class MaterialUnderline extends OutlinedBorder {
  /// Creates a line drawn with the theme's pen.
  const MaterialUnderline({
    super.side,
    required this.line,
    required this.rise,
    required this.indent,
    this.radius = 0,
    this.drawConfig,
    this.ring,
  });

  /// The pen under the label.
  final BorderSide line;

  /// How far the line stands above the bottom of the button.
  final double rise;

  /// How far the line starts and ends from the button's sides.
  final double indent;

  /// The corners of the paper behind the button while it is hovered.
  final double radius;

  /// The pen the line is drawn with.
  final DrawConfig? drawConfig;

  /// The theme of the focus ring to draw round the button, or null for none.
  final WiredThemeData? ring;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    paintRoughLine(
      canvas,
      Offset(rect.left + indent, rect.bottom - rise),
      Offset(rect.right - indent, rect.bottom - rise),
      side: line,
      drawConfig: drawConfig,
    );
    if (ring case final theme?) {
      WiredFocusRing(
        theme: theme,
        radius: radius,
        gap: kWiredInsideRingGap,
        paper: false,
      ).paint(canvas, rect);
    }
  }

  @override
  MaterialUnderline copyWith({BorderSide? side}) => MaterialUnderline(
    side: side ?? this.side,
    line: line,
    rise: rise,
    indent: indent,
    radius: radius,
    drawConfig: drawConfig,
    ring: ring,
  );

  @override
  ShapeBorder scale(double t) => MaterialUnderline(
    side: side.scale(t),
    line: line.scale(t),
    rise: rise * t,
    indent: indent * t,
    radius: radius * t,
    drawConfig: drawConfig,
    ring: ring,
  );

  @override
  bool operator ==(Object other) =>
      other is MaterialUnderline &&
      other.side == side &&
      other.line == line &&
      other.rise == rise &&
      other.indent == indent &&
      other.radius == radius &&
      other.ring == ring &&
      identical(other.drawConfig, drawConfig);

  @override
  int get hashCode =>
      Object.hash(side, line, rise, indent, radius, ring, drawConfig);
}

/// The outline of a Material text field with the keyboard's focus.
class FocusedInputBorder extends RoughInputBorder {
  /// Creates an outline inside a focus ring in [ring]'s colours.
  const FocusedInputBorder({
    super.borderSide,
    super.borderRadius,
    super.drawConfig,
    required this.ring,
  });

  /// The theme whose ink and active colour the ring takes.
  final WiredThemeData ring;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    super.paint(canvas, rect);
    WiredFocusRing(
      theme: ring,
      radius: borderRadius.topLeft.x,
      gap: kWiredFocusRingGap,
    ).paint(canvas, rect);
  }

  @override
  FocusedInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    int? seed,
  }) => FocusedInputBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    drawConfig: drawConfig,
    ring: ring,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      switch (super.lerpFrom(a, t)) {
        // The ring shows at once, as it does round a WiredInput.
        final RoughInputBorder line => FocusedInputBorder(
          borderSide: line.borderSide,
          borderRadius: line.borderRadius,
          drawConfig: line.drawConfig,
          ring: ring,
        ),
        final other => other,
      };

  @override
  bool operator ==(Object other) =>
      other is FocusedInputBorder && super == other && other.ring == ring;

  @override
  int get hashCode => Object.hash(super.hashCode, ring);
}

/// The track of a Material slider: a line of the pen, with a coloured bar over
/// the chosen part.
class MaterialTrack extends SliderTrackShape with BaseSliderTrackShape {
  /// Creates a track in [theme]'s ink and active colour.
  const MaterialTrack(this.theme);

  /// The theme the track is drawn in.
  final WiredThemeData theme;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
  }) {
    final track = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final rtl = textDirection == TextDirection.rtl;
    _paintTrack(
      context.canvas,
      theme,
      track,
      rtl ? thumbCenter.dx : track.left,
      rtl ? track.right : thumbCenter.dx,
      sliderTheme,
      enabled: isEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MaterialTrack && other.theme == theme;

  @override
  int get hashCode => theme.hashCode;
}

/// The track of a Material range slider.
class MaterialRangeTrack extends RangeSliderTrackShape
    with BaseRangeSliderTrackShape {
  /// Creates a track in [theme]'s ink and active colour.
  const MaterialRangeTrack(this.theme);

  /// The theme the track is drawn in.
  final WiredThemeData theme;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
    double additionalActiveTrackHeight = 0,
  }) => _paintTrack(
    context.canvas,
    theme,
    getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    ),
    math.min(startThumbCenter.dx, endThumbCenter.dx),
    math.max(startThumbCenter.dx, endThumbCenter.dx),
    sliderTheme,
    enabled: isEnabled,
  );

  @override
  bool operator ==(Object other) =>
      other is MaterialRangeTrack && other.theme == theme;

  @override
  int get hashCode => theme.hashCode;
}

void _paintTrack(
  Canvas canvas,
  WiredThemeData theme,
  Rect track,
  double from,
  double to,
  SliderThemeData colors, {
  required bool enabled,
}) {
  final ink = enabled ? theme.borderColor : theme.disabledTextColor;
  final line = enabled
      ? colors.inactiveTrackColor
      : colors.disabledInactiveTrackColor;
  // Both parts are ruled along the whole track and cut at the thumbs, which
  // cover the cuts. The ink stays still while a thumb moves.
  final bar = Rect.fromLTRB(
    track.left - 3,
    track.center.dy - kWiredTrackBar / 2,
    track.right + 3,
    track.center.dy + kWiredTrackBar / 2,
  );
  final chosen = Rect.fromLTRB(
    from <= track.left ? bar.left : from,
    bar.top,
    to >= track.right ? bar.right : to,
    bar.bottom,
  );
  canvas
    ..save()
    ..clipRect(chosen, clipOp: ClipOp.difference);
  paintRoughLine(
    canvas,
    track.centerLeft,
    track.centerRight,
    side: BorderSide(color: line ?? ink, width: theme.controlStrokeWidth),
    drawConfig: wiredTrackConfig(theme),
  );
  canvas.restore();
  if (chosen.width <= 0) return;
  final outline = MaterialInk(
    side: BorderSide(color: ink, width: theme.controlStrokeWidth),
    borderRadius: BorderRadius.circular(5),
    drawConfig: theme.drawConfig,
  );
  final fill = enabled ? colors.activeTrackColor : theme.fillColor;
  canvas
    ..save()
    ..clipRect(chosen)
    ..drawPath(
      outline.getOuterPath(bar),
      Paint()..color = fill ?? theme.activeColor,
    );
  outline.paint(canvas, bar);
  canvas.restore();
}

/// The thumb of a Material slider: a circle of paper in a line of ink.
class MaterialThumb extends SliderComponentShape {
  /// Creates a thumb in [theme]'s ink.
  const MaterialThumb(this.theme);

  /// The theme the thumb is drawn in.
  final WiredThemeData theme;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(_thumb);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) => _paintThumb(
    context.canvas,
    theme,
    center,
    enabled: enableAnimation.value > .5,
  );

  @override
  bool operator ==(Object other) =>
      other is MaterialThumb && other.theme == theme;

  @override
  int get hashCode => theme.hashCode;
}

/// Either thumb of a Material range slider.
class MaterialRangeThumb extends RangeSliderThumbShape {
  /// Creates a thumb in [theme]'s ink.
  const MaterialRangeThumb(this.theme);

  /// The theme the thumb is drawn in.
  final WiredThemeData theme;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(_thumb);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool isOnTop = false,
    TextDirection? textDirection,
    required SliderThemeData sliderTheme,
    Thumb? thumb,
    bool isPressed = false,
  }) => _paintThumb(
    context.canvas,
    theme,
    center,
    enabled: enableAnimation.value > .5,
  );

  @override
  bool operator ==(Object other) =>
      other is MaterialRangeThumb && other.theme == theme;

  @override
  int get hashCode => theme.hashCode;
}

const double _thumb = 24;

void _paintThumb(
  Canvas canvas,
  WiredThemeData theme,
  Offset center, {
  required bool enabled,
}) {
  final box = Rect.fromCenter(center: center, width: _thumb, height: _thumb);
  final outline = MaterialInk(
    side: BorderSide(
      color: enabled ? theme.borderColor : theme.disabledTextColor,
      width: theme.strokeWidth,
    ),
    borderRadius: BorderRadius.circular(_thumb / 2),
    drawConfig: theme.drawConfig,
  );
  canvas.drawPath(outline.getOuterPath(box), Paint()..color = theme.fillColor);
  outline.paint(canvas, box);
}
