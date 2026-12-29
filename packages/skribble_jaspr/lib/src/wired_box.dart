import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/src/design_tokens.g.dart';
import 'package:skribble_jaspr/src/ink.dart';
import 'package:skribble_rough/skribble_rough.dart';

/// Wraps [child] in an element with a hand-drawn rectangle behind it.
///
/// The border is generated on the server from [seed], so the same seed
/// always renders the same wobble and static builds stay byte-stable. It is
/// drawn into an absolutely positioned, decorative `<svg>` that stretches
/// with the element, so the box can be any size and needs no JavaScript.
///
/// Include `skribbleCss` on the page for positioning and theming. Every
/// other wired component is built on the same overlay.
///
/// ```dart
/// WiredBox(
///   seed: 4,
///   fillStyle: RoughFillStyle.hachure,
///   fill: '#ffe08a',
///   classes: 'pricing-tier',
///   child: Component.text('Pro'),
/// )
/// ```
class WiredBox extends StatelessComponent {
  /// Creates a hand-drawn box around [child].
  const WiredBox({
    required this.child,
    this.seed = 1,
    this.roughness = kWiredRoughness,
    this.fill,
    this.fillStyle = RoughFillStyle.none,
    this.tag = 'div',
    this.classes,
    this.attributes,
    super.key,
  });

  /// The nominal canvas a box is drawn on before it stretches.
  static const InkCanvas boxCanvas = InkCanvas(
    240,
    120,
    radius: kSkribbleRadiusBox,
  );

  /// The content drawn over the ink.
  final Component child;

  /// Chooses the wobble. The same seed always draws the same border.
  final int seed;

  /// How far the hand wanders from a straight line; zero is ruler-straight.
  /// Defaults to [kWiredRoughness], Flutter's playful amplitude.
  final double roughness;

  /// The fill colour, as any CSS colour.
  ///
  /// Sets the `--skribble-fill` custom property on the element. When null,
  /// fills use `--skribble-accent`. Only visible when [fillStyle] is not
  /// [RoughFillStyle.none]. Rendering throws an [ArgumentError] when the
  /// value contains `;`, `{`, or `}`, which would inject other declarations.
  final String? fill;

  /// The fill pattern drawn inside the border.
  final RoughFillStyle fillStyle;

  /// The HTML tag of the wrapping element, such as `section` or `li`.
  final String tag;

  /// Extra CSS classes, added after the component's own classes.
  final String? classes;

  /// Extra HTML attributes for the wrapping element, such as `id` or
  /// `aria-label`.
  ///
  /// A `class` entry is added to the component's classes and a `style`
  /// entry is appended after the `--skribble-fill` declaration, so neither
  /// replaces what the component renders.
  final Map<String, String>? attributes;

  @override
  Component build(BuildContext context) {
    return _inkBox(
      shape: InkShape.roundedRectangle,
      canvas: boxCanvas,
      baseClass: 'skribble-box',
      seed: seed,
      roughness: roughness,
      fill: fill,
      fillStyle: fillStyle,
      tag: tag,
      classes: classes,
      attributes: attributes,
      child: child,
    );
  }
}

/// A hand-drawn card: a padded [WiredBox] for grouping related content.
///
/// Renders a `<div class="skribble-card">`. Give it a heading inside [child]
/// for screen readers; the border itself is decorative. A card with a fill
/// softens its outline into that fill, like Flutter's `surfaceBorderColor`.
/// A hatched card is coloured in as Flutter's is: with the full pen, in lines
/// [kSkribbleHachureGapCard] apart on its nominal [cardCanvas]. The hatching
/// stretches with the card, so the lines spread further apart on a card much
/// wider or taller than 320 by 200 pixels.
class WiredCard extends StatelessComponent {
  /// Creates a hand-drawn card around [child].
  const WiredCard({
    required this.child,
    this.seed = 1,
    this.fill,
    this.fillStyle = RoughFillStyle.none,
    this.classes,
    super.key,
  });

  /// The nominal canvas a card is drawn on before it stretches.
  static const InkCanvas cardCanvas = InkCanvas(
    320,
    200,
    gap: kSkribbleHachureGapCard,
    radius: kSkribbleRadiusCard,
  );

  /// The card's content.
  final Component child;

  /// Chooses the wobble. The same seed always draws the same border.
  final int seed;

  /// The fill colour, as any CSS colour. See [WiredBox.fill].
  final String? fill;

  /// The fill pattern drawn inside the border.
  final RoughFillStyle fillStyle;

  /// Extra CSS classes, added after `skribble-card`.
  final String? classes;

  @override
  Component build(BuildContext context) {
    return _inkBox(
      shape: InkShape.roundedRectangle,
      canvas: cardCanvas,
      baseClass: 'skribble-box skribble-card',
      seed: seed,
      roughness: kWiredRoughness,
      fill: fill,
      fillStyle: fillStyle,
      tag: 'div',
      classes: classes,
      attributes: null,
      child: child,
    );
  }
}

/// Wraps [child] in a hand-drawn ellipse, like a circled note.
///
/// The ellipse stretches with the element: a square element gets a circle.
/// Use it for badges, stickers, and step numbers. For circling a word in a
/// sentence, use `WiredHighlight` with `WiredHighlightKind.circle`.
class WiredCircle extends StatelessComponent {
  /// Creates a hand-drawn ellipse around [child].
  const WiredCircle({
    required this.child,
    this.seed = 1,
    this.roughness = kWiredRoughness,
    this.fill,
    this.fillStyle = RoughFillStyle.none,
    this.tag = 'div',
    this.classes,
    this.attributes,
    super.key,
  });

  /// The nominal canvas an ellipse is drawn on before it stretches.
  static const InkCanvas circleCanvas = InkCanvas(120, 120, inset: 4);

  /// The content drawn inside the ellipse.
  final Component child;

  /// Chooses the wobble. The same seed always draws the same ellipse.
  final int seed;

  /// How far the hand wanders from a perfect curve. Defaults to
  /// [kWiredRoughness], Flutter's playful amplitude.
  final double roughness;

  /// The fill colour, as any CSS colour. See [WiredBox.fill].
  final String? fill;

  /// The fill pattern drawn inside the ellipse.
  final RoughFillStyle fillStyle;

  /// The HTML tag of the wrapping element.
  final String tag;

  /// Extra CSS classes, added after `skribble-circle`.
  final String? classes;

  /// Extra HTML attributes for the wrapping element. See
  /// [WiredBox.attributes].
  final Map<String, String>? attributes;

  @override
  Component build(BuildContext context) {
    return _inkBox(
      shape: InkShape.ellipse,
      canvas: circleCanvas,
      baseClass: 'skribble-box skribble-circle',
      seed: seed,
      roughness: roughness,
      fill: fill,
      fillStyle: fillStyle,
      tag: tag,
      classes: classes,
      attributes: attributes,
      child: child,
    );
  }
}

/// Renders [child] inside [tag] with a rough [shape] stretched behind it.
Component _inkBox({
  required InkShape shape,
  required InkCanvas canvas,
  required String baseClass,
  required int seed,
  required double roughness,
  required String? fill,
  required RoughFillStyle fillStyle,
  required String tag,
  required String? classes,
  required Map<String, String>? attributes,
  required Component child,
}) {
  final layers = switch (shape) {
    InkShape.roundedRectangle => [
      // Only a pattern stretches. The line around it keeps its round corners.
      if (fillStyle != RoughFillStyle.none && fillStyle != RoughFillStyle.solid)
        inkSvg(
          drawInkShape(
            shape,
            canvas,
            seed: seed,
            roughness: roughness,
            fillStyle: fillStyle,
          ),
          canvas,
          outline: false,
        ),
      inkFrame(
        canvas,
        seed: seed,
        roughness: roughness,
        solid: fillStyle == RoughFillStyle.solid,
      ),
    ],
    InkShape.rectangle || InkShape.ellipse => [
      inkSvg(
        drawInkShape(
          shape,
          canvas,
          seed: seed,
          roughness: roughness,
          fillStyle: fillStyle,
        ),
        canvas,
      ),
    ],
  };
  final merged = mergeAttributes(
    classes: [baseClass, classes],
    styles: [if (fill != null) customProperty('--skribble-fill', fill, 'fill')],
    attributes: attributes,
  );

  return Component.element(
    tag: tag,
    classes: merged.classes,
    attributes: merged.attributes,
    children: [...layers, child],
  );
}
