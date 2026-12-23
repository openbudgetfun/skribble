import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/widgets.dart' show Matrix4;
import 'package:skribble/skribble.dart';

import 'package:skribble_emoji/src/emoji_art.dart';
import 'package:skribble_emoji/src/emoji_catalog.dart';
import 'package:skribble_emoji/src/emoji_palette.dart';

/// The side of the 36-unit square emoji art is drawn in.
const double kEmojiArtSize = 36;

/// Maximum sub-pixel Ramer–Douglas–Peucker tolerance for emoji pen outlines.
const double _maxEmojiOutlineTolerance = 0.15;

/// An emoji prepared for painting: wavered fills and pen-inked outlines.
///
/// Preparation parses, wavers, and inks every shape once; [paint] only draws
/// cached paths with cached [Paint] objects, so a drawing can repaint every
/// animation frame cheaply with zero per-frame allocations. Shapes are kept in
/// paint order and remember their part, so [paint] can move parts as rigid
/// groups.
final class EmojiDrawing {
  /// Prepares [entry] at [size] logical pixels.
  ///
  /// [config] supplies the wavering, seed, and pen; [weight] multiplies the
  /// pen width; [palette] resolves the art's colour tokens for the entry's
  /// skin tones.
  factory EmojiDrawing(
    EmojiEntry entry, {
    required double size,
    required DrawConfig config,
    EmojiPalette palette = EmojiPalette.skribble,
    double weight = 1,
    int inking = 0,
  }) => EmojiDrawing.art(
    entry.drawing,
    size: size,
    config: config,
    palette: palette,
    weight: weight,
    tone: entry.tone,
    tone2: entry.tone2,
    variant: entry.variant ?? EmojiVariant.person,
    mirrored: entry.mirrored,
    seed: entry.art.hashCode,
    inking: inking,
  );

  /// Prepares any [art] in skribble's emoji style, including your own.
  ///
  /// [tone] and [tone2] resolve the person tokens, [variant] picks which
  /// hair variant to draw, and [mirrored] flips the art horizontally. [seed]
  /// varies the marker registration between drawings that share a config.
  ///
  /// [inking] retraces the same wavering shapes by a fresh hand: the pen's
  /// pressure and the marker's registration change, the shapes do not.
  /// Cycling a few inkings is the "boil" of hand-drawn animation.
  factory EmojiDrawing.art(
    EmojiArt art, {
    required double size,
    required DrawConfig config,
    EmojiPalette palette = EmojiPalette.skribble,
    double weight = 1,
    EmojiSkinTone tone = EmojiSkinTone.none,
    EmojiSkinTone tone2 = EmojiSkinTone.none,
    EmojiVariant variant = EmojiVariant.person,
    bool mirrored = false,
    int seed = 0,
    int inking = 0,
  }) => EmojiDrawing._(
    size,
    [
      for (final shape in _prepare(
        art,
        output: const _PathOutput(),
        size: size,
        config: config,
        palette: palette,
        weight: weight,
        tone: tone,
        tone2: tone2,
        variant: variant,
        mirrored: mirrored,
        seed: seed,
        inking: inking,
      ))
        _PaintableShape(shape),
    ],
  );

  EmojiDrawing._(this.size, this._shapes);

  /// The side of the square this drawing fills, in logical pixels.
  final double size;

  final List<_PaintableShape> _shapes;
  final Paint _fadePaint = Paint();

  /// The bounds of [part] in this drawing, or null when it has no such part.
  Rect? boundsOf(String part) => _bounds.putIfAbsent(part, () {
    Rect? bounds;
    for (final shape in _shapes) {
      if (shape.part != part) continue;
      if (shape.fill case final fill?) {
        final rect = fill.getBounds();
        bounds = bounds == null ? rect : bounds.expandToInclude(rect);
      }
      if (shape.ink case final ink?) {
        final rect = ink.getBounds();
        bounds = bounds == null ? rect : bounds.expandToInclude(rect);
      }
    }
    return bounds;
  });

  final Map<String, Rect?> _bounds = {};

  /// The distinct parts in this drawing, in paint order.
  late final List<String> parts = [
    for (final part in {for (final shape in _shapes) ?shape.part}) part,
  ];

  /// Paints the drawing with its top-left corner at the canvas origin.
  ///
  /// [pose] moves named parts as rigid groups, and [opacity] fades them;
  /// parts neither mentions stay at rest.
  void paint(
    Canvas canvas, {
    Map<String, Matrix4> pose = const {},
    Map<String, double> opacity = const {},
  }) {
    final hasPose = pose.isNotEmpty;
    final hasOpacity = opacity.isNotEmpty;
    for (final shape in _shapes) {
      final part = shape.part;
      final transform = (hasPose && part != null) ? pose[part] : null;
      final alpha = (hasOpacity && part != null) ? (opacity[part] ?? 1.0) : 1.0;
      if (alpha <= 0) continue;
      final clip = shape.clip;
      final needsSave = transform != null || clip != null;
      if (needsSave) canvas.save();
      if (transform != null) canvas.transform(transform.storage);
      if (clip != null) canvas.clipPath(clip);
      if (shape.fill case final fill?) {
        if (alpha >= 1) {
          canvas.drawPath(fill, shape.fillPaint!);
        } else {
          _fadePaint.color = _faded(shape.fillColor!, alpha);
          canvas.drawPath(fill, _fadePaint);
        }
      }
      if (shape.ink case final ink?) {
        if (alpha >= 1) {
          canvas.drawPath(ink, shape.inkPaint!);
        } else {
          _fadePaint.color = _faded(shape.inkColor!, alpha);
          canvas.drawPath(ink, _fadePaint);
        }
      }
      if (needsSave) canvas.restore();
    }
  }

  static Color _faded(Color color, double alpha) =>
      alpha >= 1 ? color : color.withValues(alpha: color.a * alpha);
}

final class _PaintableShape {
  _PaintableShape(_Prepared<Path> prepared)
    : part = prepared.part,
      fill = prepared.fill,
      fillColor = prepared.fillColor,
      fillPaint = prepared.fillColor == null
          ? null
          : (Paint()..color = prepared.fillColor!),
      ink = prepared.ink,
      inkColor = prepared.inkColor,
      inkPaint = prepared.inkColor == null
          ? null
          : (Paint()..color = prepared.inkColor!),
      clip = prepared.clip;

  final String? part;
  final Path? fill;
  final Color? fillColor;
  final Paint? fillPaint;
  final Path? ink;
  final Color? inkColor;
  final Paint? inkPaint;
  final Path? clip;
}

/// An emoji's prepared geometry as SVG path data, for renderers outside
/// Flutter: SVG files, Lottie animations, and design tools.
///
/// The shapes are exactly those [EmojiDrawing] paints for the same arguments:
/// wavered fills and pen-inked outlines (as filled shapes), in paint order,
/// with their parts.
final class EmojiVector {
  /// Prepares [entry] at [size], as [EmojiDrawing.new] does.
  factory EmojiVector(
    EmojiEntry entry, {
    required double size,
    required DrawConfig config,
    EmojiPalette palette = EmojiPalette.skribble,
    double weight = 1,
    int inking = 0,
  }) => EmojiVector.art(
    entry.drawing,
    size: size,
    config: config,
    palette: palette,
    weight: weight,
    tone: entry.tone,
    tone2: entry.tone2,
    variant: entry.variant ?? EmojiVariant.person,
    mirrored: entry.mirrored,
    seed: entry.art.hashCode,
    inking: inking,
  );

  /// Prepares any [art], as [EmojiDrawing.art] does.
  factory EmojiVector.art(
    EmojiArt art, {
    required double size,
    required DrawConfig config,
    EmojiPalette palette = EmojiPalette.skribble,
    double weight = 1,
    EmojiSkinTone tone = EmojiSkinTone.none,
    EmojiSkinTone tone2 = EmojiSkinTone.none,
    EmojiVariant variant = EmojiVariant.person,
    bool mirrored = false,
    int seed = 0,
    int inking = 0,
  }) => EmojiVector._(size, [
    for (final shape in _prepare(
      art,
      output: const _SvgOutput(),
      size: size,
      config: config,
      palette: palette,
      weight: weight,
      tone: tone,
      tone2: tone2,
      variant: variant,
      mirrored: mirrored,
      seed: seed,
      inking: inking,
    ))
      EmojiVectorShape(
        part: shape.part,
        fill: shape.fill,
        fillColor: shape.fillColor,
        evenOdd: shape.evenOdd,
        ink: shape.ink,
        inkColor: shape.inkColor,
        clip: shape.clip,
      ),
  ]);

  const EmojiVector._(this.size, this.shapes);

  /// The side of the square the shapes fill.
  final double size;

  /// The shapes, in paint order.
  final List<EmojiVectorShape> shapes;

  /// A standalone SVG document of the emoji.
  ///
  /// Each shape is a `<g>` with a `data-part` attribute when it belongs to a
  /// part, so CSS or script can animate parts on the web.
  String toSvg() {
    final side = _number(size);
    final svg = StringBuffer(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $side $side" '
      'width="$side" height="$side">',
    );
    final clips = <String>[];
    final body = StringBuffer();
    for (final shape in shapes) {
      body.write('<g');
      if (shape.part case final part?) body.write(' data-part="$part"');
      if (shape.clip case final clip?) {
        body.write(' clip-path="url(#c${clips.length})"');
        clips.add(clip);
      }
      body.write('>');
      if (shape.fill case final fill?) {
        body.write('<path d="$fill"${_paint(shape.fillColor!)}');
        if (shape.evenOdd) body.write(' fill-rule="evenodd"');
        body.write('/>');
      }
      if (shape.ink case final ink?) {
        body.write('<path d="$ink"${_paint(shape.inkColor!)}/>');
      }
      body.write('</g>');
    }
    if (clips.isNotEmpty) {
      svg.write('<defs>');
      for (final (index, clip) in clips.indexed) {
        svg.write('<clipPath id="c$index"><path d="$clip"/></clipPath>');
      }
      svg.write('</defs>');
    }
    return (svg
          ..write(body)
          ..write('</svg>'))
        .toString();
  }

  static String _paint(Color color) {
    final rgb = (color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return color.a >= 1
        ? ' fill="#$rgb"'
        : ' fill="#$rgb" fill-opacity="${_number(color.a)}"';
  }
}

/// One shape of an [EmojiVector]: SVG path data for its fill and its inked
/// outline, which is itself a filled shape.
@immutable
final class EmojiVectorShape {
  /// Creates a shape.
  const EmojiVectorShape({
    this.part,
    this.fill,
    this.fillColor,
    this.evenOdd = false,
    this.ink,
    this.inkColor,
    this.clip,
  });

  /// The part the shape belongs to, or null.
  final String? part;

  /// Path data for the marker fill, or null.
  final String? fill;

  /// The fill's colour.
  final Color? fillColor;

  /// Whether the fill uses the even-odd rule.
  final bool evenOdd;

  /// Path data for the inked outline, filled with [inkColor], or null.
  final String? ink;

  /// The ink's colour.
  final Color? inkColor;

  /// Path data the shape is clipped to, or null.
  final String? clip;
}

/// One prepared shape, with geometry in an output's own form.
final class _Prepared<P> {
  const _Prepared({
    required this.part,
    required this.fill,
    required this.fillColor,
    required this.ink,
    required this.inkColor,
    required this.clip,
    required this.evenOdd,
  });

  final String? part;
  final P? fill;
  final Color? fillColor;
  final P? ink;
  final Color? inkColor;
  final P? clip;
  final bool evenOdd;
}

/// Where prepared geometry goes: Flutter paths to paint, or SVG path data to
/// export. Both receive exactly the same wavered and inked shapes.
abstract interface class _Output<P> {
  /// [contours] as polygons, moved by [shift].
  P polygons(
    List<WaveredContour> contours, {
    required bool evenOdd,
    Offset shift = Offset.zero,
  });

  /// The outline [write] inks.
  P ink(void Function(InkOutlineSink sink) write);
}

final class _PathOutput implements _Output<Path> {
  const _PathOutput();

  @override
  Path polygons(
    List<WaveredContour> contours, {
    required bool evenOdd,
    Offset shift = Offset.zero,
  }) {
    final path = waveredPolygons(
      contours,
      fillType: evenOdd ? PathFillType.evenOdd : PathFillType.nonZero,
    );
    return shift == Offset.zero ? path : path.shift(shift);
  }

  @override
  Path ink(void Function(InkOutlineSink sink) write) {
    final sink = PathInkOutline();
    write(sink);
    return sink.path;
  }
}

final class _SvgOutput implements _Output<String> {
  const _SvgOutput();

  @override
  String polygons(
    List<WaveredContour> contours, {
    required bool evenOdd,
    Offset shift = Offset.zero,
  }) {
    final data = StringBuffer();
    for (final contour in contours) {
      for (final (index, point) in contour.points.indexed) {
        data
          ..write(index == 0 ? 'M' : 'L')
          ..write(_number(point.dx + shift.dx))
          ..write(' ')
          ..write(_number(point.dy + shift.dy));
      }
      if (contour.closed) data.write('Z');
    }
    return data.toString();
  }

  @override
  String ink(void Function(InkOutlineSink sink) write) {
    final sink = SvgInkOutline();
    write(sink);
    return sink.toString();
  }
}

/// [value] with at most two decimals and no trailing zeros.
String _number(double value) {
  final fixed = value.toStringAsFixed(2);
  final dot = fixed.indexOf('.');
  if (dot == -1) return fixed == '-0' ? '0' : fixed;
  var end = fixed.length;
  while (end > dot + 1 && fixed.codeUnitAt(end - 1) == 0x30) {
    end--;
  }
  if (end == dot + 1) end = dot;
  final trimmed = end == fixed.length ? fixed : fixed.substring(0, end);
  return trimmed == '-0' ? '0' : trimmed;
}

/// Wavers and inks every shape of [art] into [output].
List<_Prepared<P>> _prepare<P>(
  EmojiArt art, {
  required _Output<P> output,
  required double size,
  required DrawConfig config,
  required EmojiPalette palette,
  required double weight,
  required EmojiSkinTone tone,
  required EmojiSkinTone tone2,
  required EmojiVariant variant,
  required bool mirrored,
  required int seed,
  required int inking,
}) {
  final scale = size / kEmojiArtSize;
  final scaleX = mirrored ? -scale : scale;
  final dx = mirrored ? size : 0.0;
  final bounds = Offset.zero & Size.square(size);
  final random = math.Random(config.seed * 31 + seed + inking * 7);
  // Marker fills sit a little off the line, all in one direction, like a
  // second pass that never quite registers with the first.
  final angle = random.nextDouble() * math.pi * 2;
  final drift = Offset(math.cos(angle), math.sin(angle)) * (0.55 * scale);

  final shapes = <_Prepared<P>>[];
  final contoursByPath = <String, List<WaveredContour>>{};
  List<WaveredContour> waverFor(String data) => contoursByPath.putIfAbsent(
    data,
    () => waverSvgPath(
      data,
      config,
      scaleX: scaleX,
      scaleY: scale,
      dx: dx,
      bounds: bounds,
    ),
  );
  final drawn = [
    for (final shape in art.shapes)
      if (shape.variant == null || shape.variant == variant) shape,
  ];
  Color? resolve(EmojiPaint? paint) =>
      paint?.resolve(palette, tone: tone, tone2: tone2);
  P inkOutline(
    List<WaveredContour> contours,
    int shapeIndex, {
    required double width,
  }) {
    final tolerance = math.min(_maxEmojiOutlineTolerance, width * 0.08);
    return output.ink((sink) {
      for (final (contourIndex, contour) in contours.indexed) {
        contour
            .toInkStroke(
              width: width,
              pen: config.pen,
              seed:
                  config.seed * 7919 +
                  inking * 104729 +
                  shapeIndex * 131 +
                  contourIndex,
            )
            .writeOutline(sink, tolerance: tolerance);
      }
    });
  }

  final bareInk = palette.bareInk;
  final bare = bareInk == null
      ? const <_Bareness>[]
      : _barenessOf(
          [
            for (final shape in drawn)
              (
                contours: waverFor(shape.d),
                fill: resolve(shape.fill),
                stroke: resolve(shape.stroke),
                strokeWidth: shape.width * scale * weight,
                evenOdd: shape.evenOdd,
                clipped: shape.clip != null,
              ),
          ],
          scale: scale,
          pen: config.pen,
        );
  // Rims go under everything, so only their outer edge shows and an emoji's
  // own colours cover the rest.
  for (final (index, bareness) in bare.indexed) {
    if (bareness != _Bareness.rim) continue;
    final shape = drawn[index];
    final line = shape.stroke == null ? 0.0 : shape.width * scale * weight;
    shapes.add(
      _Prepared(
        part: shape.part,
        fill: null,
        fillColor: null,
        ink: inkOutline(
          waverFor(shape.d),
          index,
          width: line + 2 * math.max(_rimWidth * scale, _minRimWidth),
        ),
        inkColor: bareInk,
        clip: null,
        evenOdd: false,
      ),
    );
  }
  for (final (index, shape) in drawn.indexed) {
    final contours = waverFor(shape.d);
    final onPage = bareInk != null && bare[index] == _Bareness.line;
    shapes.add(
      _Prepared(
        part: shape.part,
        fill: shape.fill == null
            ? null
            : output.polygons(contours, evenOdd: shape.evenOdd, shift: drift),
        fillColor: shape.fill == null || !onPage
            ? resolve(shape.fill)
            : bareInk,
        ink: shape.stroke == null
            ? null
            : inkOutline(
                contours,
                index,
                width: shape.width * scale * weight,
              ),
        inkColor: onPage ? bareInk : resolve(shape.stroke),
        clip: switch (shape.clip) {
          null => null,
          final clip => output.polygons(
            waverFor(clip),
            evenOdd: false,
          ),
        },
        evenOdd: shape.evenOdd,
      ),
    );
  }
  return shapes;
}

/// How far a rim of [EmojiPalette.bareInk] shows past a dark shape, in art
/// units, and the least it shows on a small emoji, in logical pixels.
const double _rimWidth = 0.9;
const double _minRimWidth = 0.7;

/// The longest side of a dot, in art units: small enough to be part of a line
/// drawing, as the eyes of a dotted-line face are.
const double _dotSize = 8;

/// How a shape's dark ink meets a dark page.
enum _Bareness {
  /// It is not dark, or it sits on the emoji's own colours.
  covered,

  /// A line, or a dot beside one, with nothing but page beneath it.
  line,

  /// A dark shape, or a line partly over colour, whose edge meets the page.
  rim,
}

typedef _InkedShape = ({
  List<WaveredContour> contours,
  Color? fill,
  Color? stroke,
  double strokeWidth,
  bool evenOdd,
  bool clipped,
});

/// Where each of [shapes] meets the page with nothing but dark ink.
///
/// [scale] is the size of an art unit in logical pixels.
List<_Bareness> _barenessOf(
  List<_InkedShape> shapes, {
  required double scale,
  required RoughPen pen,
}) {
  bool isDark(Color color) => color.computeLuminance() < 0.08;
  final colours = <Path>[];
  final solids = <(_InkedShape, Path)>[];
  for (final shape in shapes) {
    if (shape.fill case final fill? when fill.a > 0.5) {
      final area = waveredPolygons(
        shape.contours,
        fillType: shape.evenOdd ? PathFillType.evenOdd : PathFillType.nonZero,
      );
      isDark(fill) ? solids.add((shape, area)) : colours.add(area);
    }
    if (shape.stroke case final stroke? when stroke.a > 0.5) {
      if (isDark(stroke)) continue;
      final line = PathInkOutline();
      for (final contour in shape.contours) {
        contour
            .toInkStroke(width: shape.strokeWidth, pen: pen)
            .writeOutline(line);
      }
      colours.add(line.path);
    }
  }

  // An outline runs along the edge of the colour it encloses, not inside it,
  // so a colour this near counts as beneath the line.
  final near = [
    Offset.zero,
    for (var turn = 0; turn < 8; turn++)
      Offset.fromDirection(turn * math.pi / 4, 1.4 * scale),
  ];
  // The share of a shape's edge with none of [colours] beneath it, nor any
  // other solid when [overSolids] is false.
  double bareShare(_InkedShape shape, {required bool overSolids}) {
    var seen = 0;
    var bare = 0;
    for (final contour in shape.contours) {
      final points = contour.points;
      for (
        var i = 0;
        i < points.length;
        i += math.max(1, points.length ~/ 24)
      ) {
        final point = points[i];
        seen++;
        if (colours.any((area) => near.any((s) => area.contains(point + s)))) {
          continue;
        }
        if (!overSolids && solids.any((solid) => solid.$2.contains(point))) {
          continue;
        }
        bare++;
      }
    }
    return seen == 0 ? 0 : bare / seen;
  }

  final result = [
    for (final shape in shapes)
      () {
        // A clip already holds the shape inside another one.
        if (shape.clipped) return _Bareness.covered;
        final solid = shape.fill != null;
        final colour = shape.fill ?? shape.stroke;
        if (colour == null || !isDark(colour)) return _Bareness.covered;
        if (bareShare(shape, overSolids: true) <= 0.1) {
          return _Bareness.covered;
        }
        // A rim is safe where a line only partly meets the page, or runs over
        // or along a dark solid: whatever covers it is painted later.
        return !solid && bareShare(shape, overSolids: false) >= 0.9
            ? _Bareness.line
            : _Bareness.rim;
      }(),
  ];
  if (result.contains(_Bareness.line)) {
    for (final (index, shape) in shapes.indexed) {
      if (result[index] != _Bareness.rim || shape.fill == null) continue;
      final area = waveredPolygons(shape.contours).getBounds();
      if (area.longestSide <= _dotSize * scale &&
          bareShare(shape, overSolids: true) == 1) {
        result[index] = _Bareness.line;
      }
    }
  }
  return result;
}
