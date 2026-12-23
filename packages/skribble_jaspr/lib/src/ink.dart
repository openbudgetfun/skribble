import 'dart:math' as math;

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

  /// The part of the canvas inside the outline.
  String get _inside => [
    inset,
    inset,
    width - inset * 2,
    height - inset * 2,
  ].map(_number).join(' ');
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
/// width. Without it, the SVG keeps [canvas] as its intrinsic size. Without
/// [outline] it draws the fill alone, for a frame of its own to go round.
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
  bool outline = true,
  Map<String, String> attributes = const {},
}) {
  final svgAttributes = <String, String>{
    'viewBox': outline ? canvas.viewBox : canvas._inside,
    if (stretch) 'preserveAspectRatio': 'none',
    if (!stretch) 'width': _number(canvas.width),
    if (!stretch) 'height': _number(canvas.height),
    if (decorative) 'aria-hidden': 'true',
    'focusable': 'false',
    // The frame's line keeps its distance in pixels, so its filling does too.
    if (!outline)
      'style': joinStyles([
        'inset:${_number(canvas.inset)}px',
        'width:calc(100% - ${_number(canvas.inset * 2)}px)',
        'height:calc(100% - ${_number(canvas.inset * 2)}px)',
        'overflow:hidden',
        'border-radius:${_number(canvas.radius)}px',
      ]),
    ...attributes,
  };
  return Component.element(
    tag: 'svg',
    classes: classes,
    attributes: svgAttributes,
    children: inkPaths(rough, outline: outline),
  );
}

/// The `<path>` elements that draw [rough]: its solid fill, then its
/// sketched fill, then its [outline], each classed for `skribbleCss`.
List<Component> inkPaths(RoughSvg rough, {bool outline = true}) {
  final ink = rough.compact();

  return [
    if (ink.solid.isNotEmpty)
      _path('skribble-ink-solid', ink.solid, fill: 'currentColor'),
    if (ink.sketch.isNotEmpty)
      _path('skribble-ink-hatch', ink.sketch, stroke: 'currentColor'),
    if (outline && ink.outline.isNotEmpty)
      _path('skribble-ink-outline', ink.outline, stroke: 'currentColor'),
    if (outline && ink.repeat.isNotEmpty)
      _path(
        'skribble-ink-outline skribble-ink-repeat',
        ink.repeat,
        stroke: 'currentColor',
        width: kSkribbleStrokeWidth * RoughPen.ink.repeatWidth,
      ),
  ];
}

/// Renders a rough rounded rectangle that keeps its corners round at any size.
///
/// A stretched drawing squashes its corners in a wide, low box. This frame
/// measures its corners in pixels from the corner they belong to and only its
/// edges in percentages, so the browser can lay it out at any size without a
/// script. The line sits [InkCanvas.inset] pixels inside the element, turns
/// [InkCanvas.radius] pixels round each corner, and wanders further from it
/// with more [roughness].
///
/// [solid] puts a flat fill under the line.
Component inkFrame(
  InkCanvas canvas, {
  required int seed,
  double roughness = kWiredRoughness,
  bool solid = false,
}) {
  final random = math.Random(seed);
  final wander = roughness * .75;
  double nudge(double most) => (random.nextDouble() * 2 - 1) * most;
  final InkCanvas(:inset, :radius) = canvas;
  // Hand-drawn corners are never quite the same size.
  final corners = [
    for (var i = 0; i < 4; i++) radius + nudge(math.min(roughness, radius / 8)),
  ];

  // The box's own corner is the origin, and `x` and `y` point into the box.
  Component corner(int index, {required bool right, required bool bottom}) {
    final turn = inset + corners[index];
    String at(double x, double y) =>
        '${_short(right ? -x : x)} ${_short(bottom ? -y : y)}';
    // The handles of a round corner, one looser than the other.
    final handle = inset + corners[index] * .45;
    return _stroke('path', {
      'd':
          'M${at(turn, inset)}'
          'C${at(handle + nudge(wander), inset + nudge(wander / 3))} '
          '${at(inset + nudge(wander / 3), handle + nudge(wander))} '
          '${at(inset, turn)}',
    });
  }

  // An edge runs from one corner to the next through points where the hand
  // wandered off the line: two along the top, one down a side, which can be
  // short. Its ends are measured in pixels from their own corners.
  _Edge edge({required bool upright, required bool far}) {
    final (from, to) = switch ((upright, far)) {
      (false, false) => (corners[0], corners[1]),
      (false, true) => (corners[3], corners[2]),
      (true, false) => (corners[0], corners[3]),
      (true, true) => (corners[1], corners[2]),
    };
    final line = (far ? -1 : 1) * inset;
    return (
      upright: upright,
      line: line,
      from: inset + from,
      to: inset + to,
      stops: [
        for (final at in upright ? const [50.0] : const [30.0, 68.0])
          (at: at + nudge(upright ? 5 : 8), across: line + nudge(wander)),
      ],
    );
  }

  List<Component> draw(_Edge edge) {
    final (:upright, :line, :from, :to, :stops) = edge;
    final (first, last) = (stops.first, stops.last);
    return [
      _run(upright, _short(from), line, _percent(first.at), first.across),
      if (stops.length > 1)
        _run(
          upright,
          _percent(first.at),
          first.across,
          _percent(last.at),
          last.across,
        ),
      _shifted(x: !upright, y: upright, [
        _run(upright, _percent(last.at - 100), last.across, _short(-to), line),
      ]),
    ];
  }

  // The second pass is a lighter one, which meets the first again where that
  // changed its mind. Along the top and the bottom it bows away from it. A side
  // can be too short for that, so there it only sets off beside it.
  List<Component> again(_Edge edge) {
    final (:upright, :line, :from, to: _, :stops) = edge;
    final end = stops.last;
    final bow = roughness * (.7 + random.nextDouble() * .7);
    final aside = random.nextBool() ? bow : -bow;
    if (upright) {
      return [
        _run(
          upright,
          _short(from),
          line + aside / 2,
          _percent(end.at),
          end.across,
        ),
      ];
    }
    final middle = end.at * (.5 + nudge(.08));
    final across = line + aside;
    return [
      _run(upright, _short(from), line, _percent(middle), across),
      _run(upright, _percent(middle), across, _percent(end.at), end.across),
    ];
  }

  final top = edge(upright: false, far: false);
  final left = edge(upright: true, far: false);
  final right = edge(upright: true, far: true);
  final bottom = edge(upright: false, far: true);

  Component pass(String classes, double width, List<Component> children) =>
      Component.element(
        tag: 'g',
        classes: classes,
        attributes: {
          'fill': 'none',
          'stroke': 'currentColor',
          'stroke-width': _number(width),
          'stroke-linecap': 'round',
          'stroke-linejoin': 'round',
        },
        children: children,
      );

  return Component.element(
    tag: 'svg',
    classes: 'skribble-ink',
    attributes: const {'aria-hidden': 'true', 'focusable': 'false'},
    children: [
      if (solid)
        Component.element(
          tag: 'rect',
          classes: 'skribble-ink-solid',
          attributes: {
            'x': _number(inset),
            'y': _number(inset),
            'rx': _number(radius),
            'fill': 'currentColor',
            'style': joinStyles([
              'width:calc(100% - ${_number(inset * 2)}px)',
              'height:calc(100% - ${_number(inset * 2)}px)',
            ]),
          },
        ),
      pass('skribble-ink-outline', kSkribbleStrokeWidth, [
        corner(0, right: false, bottom: false),
        ...draw(top),
        ...draw(left),
        _shifted(x: true, [
          corner(1, right: true, bottom: false),
          ...draw(right),
        ]),
        _shifted(y: true, [
          corner(3, right: false, bottom: true),
          ...draw(bottom),
        ]),
        _shifted(x: true, y: true, [
          corner(2, right: true, bottom: true),
        ]),
      ]),
      pass(
        'skribble-ink-outline skribble-ink-repeat',
        kSkribbleStrokeWidth * RoughPen.ink.repeatWidth,
        [
          ...again(top),
          ...again(left),
          _shifted(x: true, again(right)),
          _shifted(y: true, again(bottom)),
        ],
      ),
    ],
  );
}

/// One edge of a frame: the line it follows, where it leaves its first corner
/// and reaches its second in pixels, and where in between, in percent, the hand
/// wandered off that line.
typedef _Edge = ({
  bool upright,
  double line,
  double from,
  double to,
  List<({double at, double across})> stops,
});

/// [children] drawn from the far end of the frame, so a negative length
/// reaches back into it.
Component _shifted(
  List<Component> children, {
  bool x = false,
  bool y = false,
}) => Component.element(
  tag: 'svg',
  attributes: {
    if (x) 'x': '100%',
    if (y) 'y': '100%',
    'overflow': 'visible',
  },
  children: children,
);

/// A straight stroke of a frame from [from] to [to] along it, [here] and
/// [there] across it. An [upright] one runs down a side.
Component _run(
  bool upright,
  String from,
  double here,
  String to,
  double there,
) => _stroke('line', {
  upright ? 'y1' : 'x1': from,
  upright ? 'x1' : 'y1': _short(here),
  upright ? 'y2' : 'x2': to,
  upright ? 'x2' : 'y2': _short(there),
});

/// One stroke of a frame. One dash covers it, for the `skribble-draw` reveal.
Component _stroke(String tag, Map<String, String> geometry) =>
    Component.element(tag: tag, attributes: {...geometry, 'pathLength': '1'});

String _percent(double value) => '${_short(value)}%';

/// [value] with at most one decimal, which is as fine as a pen on paper.
String _short(double value) => _number((value * 10).roundToDouble() / 10);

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
