import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/src/ink.dart';
import 'package:skribble_rough/skribble_rough.dart';

/// How a [WiredHighlight] marks its text.
enum WiredHighlightKind {
  /// A pen stroke under the text.
  underline,

  /// A loose loop drawn around the text.
  circle,

  /// A highlighter swipe behind the text.
  marker,

  /// A pen stroke through the middle of the text.
  strikethrough,

  /// A rough rectangle drawn around the text.
  box,
}

/// Marks a word or phrase inside running text with hand-drawn ink.
///
/// Renders an inline `<span>` around [child], with the ink in a decorative
/// overlay that sizes itself to the text through `skribbleCss`. An underline
/// draws at twice `--skribble-stroke-width`, like Flutter's underline
/// highlight. The highlight is visual only: wrap [child] in `<em>`,
/// `<strong>`, `<mark>`, or `<del>` when the emphasis carries meaning.
///
/// ```dart
/// Component.element(tag: 'h1', children: [
///   Component.text('Draw it '),
///   WiredHighlight(
///     kind: WiredHighlightKind.circle,
///     child: Component.text('differently'),
///   ),
/// ])
/// ```
class WiredHighlight extends StatelessComponent {
  /// Creates a highlight around [child].
  const WiredHighlight({
    required this.child,
    this.kind = WiredHighlightKind.underline,
    this.seed = 1,
    this.color,
    super.key,
  });

  /// The highlighted content.
  final Component child;

  /// How the text is marked.
  final WiredHighlightKind kind;

  /// Chooses the wobble. The same seed always draws the same mark.
  final int seed;

  /// The ink colour, as any CSS colour.
  ///
  /// Sets `--skribble-highlight` on the span. When null, underlines use
  /// `--skribble-accent`, the marker uses `--skribble-marker`, and other pen
  /// marks use `--skribble-ink`. Rendering throws an [ArgumentError] when
  /// the value contains `;`, `{`, or `}`.
  final String? color;

  @override
  Component build(BuildContext context) {
    final color = this.color;

    return Component.element(
      tag: 'span',
      classes: 'skribble-highlight skribble-highlight--${kind.name}',
      attributes: color == null
          ? null
          : {'style': customProperty('--skribble-highlight', color, 'color')},
      children: [child, _ink()],
    );
  }

  Component _ink() {
    const lineCanvas = InkCanvas(100, 10);
    const underlineCanvas = InkCanvas(100, 20);
    const loopCanvas = InkCanvas(100, 40, inset: 2);

    return switch (kind) {
      WiredHighlightKind.underline => inkSvg(_underline(), underlineCanvas),
      WiredHighlightKind.strikethrough => inkSvg(
        RoughSvg.fromDrawable(inkGenerator(seed: seed).line(2, 5.5, 98, 4.5)),
        lineCanvas,
      ),
      WiredHighlightKind.circle => inkSvg(
        drawInkShape(InkShape.ellipse, loopCanvas, seed: seed),
        loopCanvas,
      ),
      WiredHighlightKind.box => inkSvg(
        drawInkShape(InkShape.rectangle, loopCanvas, seed: seed),
        loopCanvas,
      ),
      WiredHighlightKind.marker => inkSvg(_marker(), loopCanvas),
    };
  }

  /// A single cubic under the text, rising and bowing like Flutter's
  /// `WiredHighlight` pen while the 0.5em overlay stretches it across the
  /// word. The 20-unit canvas maps to 8px at 16px text and 12px at 24px, so
  /// the nominal rise of 6.25 units lands at 2.5px and 3.75px respectively.
  RoughSvg _underline() {
    final random = Randomizer(seed: seed);
    double jitter(double amount) => (random.next() * 2 - 1) * amount;
    final startX = jitter(1);
    final shiftY = jitter(3.75);
    final control1Y = jitter(5);
    final control2Y = jitter(5);
    final endX = jitter(1);
    const baseline = 16.0;
    const side = 1.0;
    final path = OpSet(
      type: OpSetType.path,
      ops: [
        Op.move(PointD(side + startX, baseline + shiftY)),
        Op.curveTo(
          PointD(30, baseline - 5 + control1Y),
          PointD(65, baseline + 2.5 + control2Y),
          PointD(100 - side + endX, baseline - 6.25 + shiftY),
        ),
      ],
    );

    return RoughSvg.fromDrawable(
      Drawable(
        options: DrawConfig.build(seed: seed),
        sets: [path],
      ),
    );
  }

  /// Two overlapping passes of a broad chisel marker, each a little tilted
  /// and starting and stopping where it likes, as Flutter's `WiredHighlight`
  /// draws it.
  RoughSvg _marker() {
    final random = Randomizer(seed: seed);
    double near(double at, double reach) =>
        at + (random.next() * 2 - 1) * reach;

    List<Op> pass(double top, double foot) {
      final tilt = near(0, 1.6);
      final (start, end) = (near(1.4, 1.2), near(98.6, 1.2));
      final (left, right) = (top + tilt, top - tilt);
      final tall = foot - top;
      return [
        Op.move(PointD(start + 6, left)),
        Op.curveTo(
          PointD(34, near(left, .8)),
          PointD(66, near(right, .8)),
          PointD(end - 6, right),
        ),
        Op.curveTo(
          PointD(end + 1, right),
          PointD(end + 1, right + tall),
          PointD(end - 6, right + tall),
        ),
        Op.curveTo(
          PointD(66, near(right + tall, .8)),
          PointD(34, near(left + tall, .8)),
          PointD(start + 6, left + tall),
        ),
        Op.curveTo(
          PointD(start - 1, left + tall),
          PointD(start - 1, left),
          PointD(start + 6, left),
        ),
      ];
    }

    return RoughSvg.fromDrawable(
      Drawable(
        options: DrawConfig.build(seed: seed),
        sets: [
          OpSet(type: OpSetType.fillPath, ops: pass(2, 26)),
          OpSet(type: OpSetType.fillPath, ops: pass(14, 38)),
        ],
      ),
    );
  }
}
