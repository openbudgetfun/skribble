import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/src/design_tokens.g.dart';
import 'package:skribble_rough/skribble_rough.dart';

/// The default roughness shared by every Jaspr component, matching
/// Flutter's `WiredRoughness.playful` amplitude.
const double kWiredRoughness = kSkribbleRoughnessPlayfulAmplitude;

/// The closed shapes the stretched ink overlays can draw.
enum InkShape {
  /// A rough rectangle.
  rectangle,

  /// A rough ellipse touching the middle of each side.
  ellipse,

  /// A rough rectangle with rounded corners, matching the corners of
  /// skribble's Flutter buttons and cards. The radius is
  /// [InkCanvas.radius], in nominal canvas units.
  roundedRectangle,
}

/// A coordinate system for ink that is later stretched to its element.
///
/// Server rendering cannot measure elements, so shapes are drawn into a
/// nominal [width] by [height] box and the `<svg>` stretches with
/// `preserveAspectRatio="none"`. Choosing a nominal size near the element's
/// usual proportions keeps the wobble from looking squashed.
final class InkCanvas {
  /// Creates a nominal canvas.
  const InkCanvas(
    this.width,
    this.height, {
    this.inset = 3,
    this.gap = 8,
    this.radius = 0,
  });

  /// Nominal width, in SVG user units.
  final double width;

  /// Nominal height, in SVG user units.
  final double height;

  /// Distance from the canvas edge to the ideal outline, which leaves room
  /// for the wobble.
  final double inset;

  /// Distance between sketched fill lines.
  final double gap;

  /// Corner radius of [InkShape.roundedRectangle], in nominal units. It
  /// stretches with the canvas, so a wide element gets slightly wider
  /// corners, as a hand-drawn box would.
  final double radius;

  /// The `viewBox` attribute for this canvas.
  String get viewBox => '0 0 ${_number(width)} ${_number(height)}';
}

/// Creates a generator whose outline and fill both replay from [seed].
///
/// The fill gets its own configuration because fillers that share
/// [FillerConfig.defaultConfig] advance one global random stream.
Generator inkGenerator({
  required int seed,
  double roughness = kWiredRoughness,
  RoughFillStyle fillStyle = RoughFillStyle.none,
  double gap = 8,
}) {
  // Flutter's playful hand: without its small offset, the two passes of an
  // outline drift apart and the pen looks heavier on one side than the other.
  final config = DrawConfig.build(
    seed: seed,
    roughness: roughness,
    maxRandomnessOffset: kSkribbleRoughnessPlayfulOffset,
    lineWobble: kSkribbleRoughnessPlayfulLineWobble,
  );
  return Generator(
    config,
    fillStyle.filler(
      FillerConfig.build(
        drawConfig: config.copyWith(),
        hachureGap: gap,
      ),
    ),
  );
}

/// Draws [shape] inset inside [canvas].
RoughSvg drawInkShape(
  InkShape shape,
  InkCanvas canvas, {
  required int seed,
  double roughness = kWiredRoughness,
  RoughFillStyle fillStyle = RoughFillStyle.none,
}) {
  final generator = inkGenerator(
    seed: seed,
    roughness: roughness,
    fillStyle: fillStyle,
    gap: canvas.gap,
  );
  final inset = canvas.inset;
  final width = canvas.width - inset * 2;
  final height = canvas.height - inset * 2;
  final drawable = switch (shape) {
    InkShape.rectangle => generator.rectangle(inset, inset, width, height),
    InkShape.roundedRectangle => generator.roundedRectangle(
      inset,
      inset,
      width,
      height,
      canvas.radius,
      canvas.radius,
      canvas.radius,
      canvas.radius,
    ),
    InkShape.ellipse => generator.ellipse(
      canvas.width / 2,
      canvas.height / 2,
      width,
      height,
    ),
  };

  // The painter's second pass is a lighter, partial one, so the web's is too.
  return RoughSvg.fromDrawable(drawable, lightRepeats: true);
}

/// Renders [rough] as a decorative `<svg>`.
///
/// With [stretch] the SVG fills its positioned parent and distorts to fit,
/// while `vector-effect="non-scaling-stroke"` keeps every stroke at its CSS
/// width. Without it, the SVG keeps [canvas] as its intrinsic size.
///
/// The paths carry `currentColor` presentation attributes so they still draw
/// without `skribbleCss`; the stylesheet then maps them to the theme's
/// custom properties.
///
/// Path data is written with [RoughSvg.compact]: the same shape in about a
/// fifth fewer bytes, so server-rendered pages stay light.
Component inkSvg(
  RoughSvg rough,
  InkCanvas canvas, {
  String classes = 'skribble-ink',
  bool stretch = true,
  bool decorative = true,
  Map<String, String> attributes = const {},
}) {
  final svgAttributes = <String, String>{
    'viewBox': canvas.viewBox,
    if (stretch) 'preserveAspectRatio': 'none',
    if (!stretch) 'width': _number(canvas.width),
    if (!stretch) 'height': _number(canvas.height),
    if (decorative) 'aria-hidden': 'true',
    'focusable': 'false',
    ...attributes,
  };
  return Component.element(
    tag: 'svg',
    classes: classes,
    attributes: svgAttributes,
    children: inkPaths(rough),
  );
}

/// The `<path>` elements that draw [rough]: its solid fill, then its
/// sketched fill, then its outline, each classed for `skribbleCss`.
List<Component> inkPaths(RoughSvg rough) {
  final ink = rough.compact();

  return [
    if (ink.solid.isNotEmpty)
      _path('skribble-ink-solid', ink.solid, fill: 'currentColor'),
    if (ink.sketch.isNotEmpty)
      _path('skribble-ink-hatch', ink.sketch, stroke: 'currentColor'),
    if (ink.outline.isNotEmpty)
      _path('skribble-ink-outline', ink.outline, stroke: 'currentColor'),
    if (ink.repeat.isNotEmpty)
      _path(
        'skribble-ink-outline skribble-ink-repeat',
        ink.repeat,
        stroke: 'currentColor',
        width: kSkribbleStrokeWidth * RoughPen.ink.repeatWidth,
      ),
  ];
}

/// Joins [classes] into one attribute value, skipping null and empty entries.
String joinClasses(Iterable<String?> classes) => classes
    .whereType<String>()
    .where((value) => value.trim().isNotEmpty)
    .join(' ');

/// Joins inline CSS [declarations] into one `style` value, skipping null and
/// empty entries and the trailing `;` of each.
String joinStyles(Iterable<String?> declarations) => declarations
    .whereType<String>()
    .map((value) => value.trim())
    .map(
      (value) =>
          value.endsWith(';') ? value.substring(0, value.length - 1) : value,
    )
    .map((value) => value.trim())
    .where((value) => value.isNotEmpty)
    .join('; ');

/// A custom property declaration such as `--skribble-fill: pink`.
///
/// [value] is a caller's CSS value, such as a colour. It is rejected with an
/// [ArgumentError] naming [argument] when it contains `;`, `{`, or `}`,
/// which would end the declaration and let the value inject other
/// declarations into the inline style.
String customProperty(String property, String value, String argument) {
  if (value.contains(RegExp('[;{}]'))) {
    throw ArgumentError.value(
      value,
      argument,
      'must be a single CSS value without ";", "{", or "}"',
    );
  }

  return '$property: $value';
}

/// Merges caller-supplied [attributes] with a component's own [classes],
/// [styles], and [defaults].
///
/// A `class` entry is added after [classes] and a `style` entry after
/// [styles], so the element never repeats an attribute (browsers keep only
/// the first copy) and the caller's declarations win. Every other entry
/// overrides the matching [defaults] entry.
({String classes, Map<String, String> attributes}) mergeAttributes({
  required Iterable<String?> classes,
  Iterable<String?> styles = const [],
  Map<String, String> defaults = const {},
  Map<String, String>? attributes,
}) {
  final extra = {...?attributes};
  final className = extra.remove('class');
  final style = joinStyles([...styles, extra.remove('style')]);

  return (
    classes: joinClasses([...classes, className]),
    attributes: {if (style.isNotEmpty) 'style': style, ...defaults, ...extra},
  );
}

Component _path(
  String classes,
  String data, {
  String fill = 'none',
  String stroke = 'none',
  double width = kSkribbleStrokeWidth,
}) {
  final stroked = stroke != 'none';

  return Component.element(
    tag: 'path',
    classes: classes,
    attributes: {
      'd': data,
      'fill': fill,
      'stroke': stroke,
      if (stroked) 'stroke-width': _number(width),
      if (stroked) 'stroke-linecap': 'round',
      if (stroked) 'stroke-linejoin': 'round',
      // One dash covers the whole path, for the `skribble-draw` reveal.
      if (stroked) 'pathLength': '1',
      if (stroked) 'vector-effect': 'non-scaling-stroke',
    },
  );
}

String _number(double value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value';
