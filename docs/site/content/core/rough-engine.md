---
title: Rough engine
description: Complete guide to skribble's Dart port of rough.js -- DrawConfig, Generator, Filler system, Drawable data structures, and canvas rendering.
---

# Rough engine

Rounded rectangles use two continuous closed pen contours. Long edges can bow and wander according to the theme; each corner joins the adjacent edge without overlapping independent arc fragments. This prevents tangled ink at small button and checkbox radii. Fill polygons retain their nominal rounded perimeter.

skribble's hand-drawn aesthetic comes from a Dart port of [rough.js](https://roughjs.com/). The Flutter-free engine (configuration, generator, fillers, pens, geometry, and drawing data structures) lives in the pure-Dart package [`skribble_rough`](https://github.com/openbudgetfun/skribble/tree/main/packages/skribble_rough), so command-line tools, servers, and web frameworks such as [Jaspr](../guides/jaspr) can use it without Flutter. The `dart:ui` painting layer (`RoughDrawing`, the `Rough` canvas extension, and `RoughBoxDecoration`) stays in `packages/skribble/lib/src/rough/`. `package:skribble/skribble.dart` re-exports the same engine names it always has, so Flutter apps keep a single import. Every wobbly border, hachure fill, and imperfect line in skribble passes through this engine.

## Overview

The engine has five core pieces:

| Concept              | Purpose                                                                  |
| -------------------- | ------------------------------------------------------------------------ |
| `DrawConfig`         | Controls randomness, roughness, bowing, curve parameters, and the pen    |
| `Generator`          | Produces `Drawable` shapes (rectangles, circles, polygons, etc.)         |
| `Filler`             | Fills polygon interiors with patterns (hachure, dots, zigzag, etc.)      |
| `Drawable` / `OpSet` | Data structures holding drawing operations for the canvas                |
| `RoughPen`           | Decides how wide the ink is along each line: taper, pressure, and passes |

The generator decides _where_ a line goes. The pen decides _how the ink lands_ on it. Keeping the two apart means every shape, fill, and icon gets the same handwriting, and the same geometry can be inked differently without moving a single point.

The typical flow is:

```dart
// Static example: configuration
final config = DrawConfig.build(roughness: 1.5, seed: 42);
final filler = HachureFiller(FillerConfig.defaultConfig);
final generator = Generator(config, filler);
final drawable = generator.rectangle(0, 0, 200, 100);
canvas.drawRough(drawable, pathPaint, fillPaint);
```

## DrawConfig

`DrawConfig` describes how a shape is drawn. Every field controls a different aspect of the hand-drawn imperfection.

### Fields

Every field has a value; none are nullable.

| Field                 | Type         | Default        | Description                                                                                                    |
| --------------------- | ------------ | -------------- | -------------------------------------------------------------------------------------------------------------- |
| `maxRandomnessOffset` | `double`     | `2`            | Maximum pixel offset for random jitter                                                                         |
| `roughness`           | `double`     | `1.8`          | Overall roughness multiplier -- higher values produce wobblier lines                                           |
| `bowing`              | `double`     | `1`            | How much lines bow outward, capped at `maxRandomnessOffset` on long edges                                      |
| `lineWobble`          | `double`     | `1`            | Local wandering along long edges; zero restores a single soft bow                                              |
| `curveFitting`        | `double`     | `0.95`         | How closely curves follow the intended path (0 = loose, 1 = tight)                                             |
| `curveTightness`      | `double`     | `0`            | Tension of Catmull-Rom splines                                                                                 |
| `curveStepCount`      | `double`     | `9`            | Number of steps when generating curved segments                                                                |
| `seed`                | `int`        | `1`            | Random seed for deterministic output; widgets that paint rough shapes expose it directly as a `seed` parameter |
| `pen`                 | `RoughPen`   | `RoughPen.ink` | How ink is laid along the generated geometry; see [Pens](#pens)                                                |
| `randomizer`          | `Randomizer` | seeded         | Pseudo-random number generator, fresh for every `build` and `copyWith`                                         |

### Creating a DrawConfig

Use `DrawConfig.build()` to create a config with defaults for any unspecified field:

```dart
// Static example: configuration
// All defaults
final config = DrawConfig.defaultValues;

// Custom roughness and seed
final config = DrawConfig.build(
  roughness: 2.0,
  seed: 42,
);
```

Use `copyWith` to derive a new config from an existing one:

```dart
// Static example: configuration
final smooth = DrawConfig.build(roughness: 0.5);
final rough = smooth.copyWith(roughness: 3.0);
```

### Offset Methods

`DrawConfig` exposes two helper methods used internally by the renderer:

```dart
// Static example: api
// Random value between min and max, scaled by roughness
double value = config.offset(0, 10);

// Random value between -x and +x, scaled by roughness
double value = config.offsetSymmetric(5);
```

Both accept an optional `roughnessGain` parameter that further scales the output.

### Randomizer

The `Randomizer` class wraps Dart's `Random` with a resettable seed. Calling `reset()` replays the same sequence of random numbers, ensuring that a shape looks identical across rebuilds.

```dart
// Static example: api
final randomizer = Randomizer(seed: 42);
print(randomizer.next()); // 0.548...
print(randomizer.next()); // 0.193...
randomizer.reset();
print(randomizer.next()); // 0.548... (same as first call)
```

The `WiredPainter` `CustomPainter` calls `drawConfig.randomizer.reset()` before preparing a shape, which is why shapes stay visually stable.

## Pens

A `RoughPen` turns the rough centreline into ink. Instead of one constant-width stroke, the pen touches down lightly, swells to full width, varies its pressure slowly, and thins as it lifts. Three more habits of a real hand finish the look:

- **Repeat passes are lighter and partial.** The generator draws most shapes twice. The pen lays the second pass down thinner (`repeatWidth`) and inks only a seeded stretch of it (`repeatCoverage`), so some edges carry more ink than others.
- **Loops close by overshooting.** A closed shape keeps going a little past where it started (`closure`), and the tail curls inward off the line (`closureDrift`). The seam crosses itself instead of vanishing, and because the tail curls inward it never needs extra room outside the shape.
- **Seams move.** Each closed loop starts at a seeded point, so a card's seam is not always in the top-left corner.

Switch pens below. The geometry stays identical; only the ink changes.

```dart
// Live example: pen-presets
Builder(
  builder: (context) => WiredTheme(
    data: WiredTheme.of(context).copyWith(pen: RoughPen.ink),
    child: SizedBox(
      width: 300,
      child: WiredCard(
        height: null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Make something lovely', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              const WiredDivider(),
              const SizedBox(height: 12),
              WiredButton(onPressed: () {}, child: const Text('Ink it')),
            ],
          ),
        ),
      ),
    ),
  ),
)
```

### Presets

| Pen                  | Character                                      | Used by                     |
| -------------------- | ---------------------------------------------- | --------------------------- |
| `RoughPen.uniform`   | Constant width, round caps; the classic stroke | Opt-in; cheapest to paint   |
| `RoughPen.fineliner` | Nearly even, slight touchdown, quiet seams     | `WiredRoughness.gentle`     |
| `RoughPen.ink`       | Tapered ends, gentle swells, lighter repeat    | `WiredRoughness.playful`    |
| `RoughPen.brush`     | Sharp entry and exit, strong pressure, loose   | `WiredRoughness.expressive` |

Every theme picks its pen from its roughness level. Override it for a whole subtree with `WiredThemeData(pen: ...)`, or for one shape with `DrawConfig.build(pen: ...)`:

```dart
// Static example: configuration
final calm = WiredThemeData(pen: RoughPen.fineliner);
final bold = WiredThemeData(
  roughnessLevel: WiredRoughness.expressive,
  pen: RoughPen.brush.copyWith(pressure: 0.4, repeatCoverage: 0.4),
);
final plotted = DrawConfig.build(pen: RoughPen.uniform);
```

### Fields

Widths are fractions of the stroke width, and lengths are measured in pen widths, so a pen keeps its character when the stroke gets thicker.

| Field                | Default | Description                                           |
| -------------------- | ------- | ----------------------------------------------------- |
| `startWidth`         | `0.45`  | Width at the first touch                              |
| `endWidth`           | `0.3`   | Width as the pen lifts                                |
| `taperIn`            | `4`     | Distance over which the stroke reaches full width     |
| `taperOut`           | `7`     | Distance over which the stroke thins before lifting   |
| `pressure`           | `0.14`  | Smooth width variation along the stroke               |
| `pressureWavelength` | `26`    | Distance between pressure swells, in logical pixels   |
| `repeatWidth`        | `0.6`   | Width of repeat passes relative to the first          |
| `repeatCoverage`     | `0.7`   | Share of each repeat pass that is inked               |
| `closure`            | `2.5`   | How far a closed loop continues past its start        |
| `closureDrift`       | `0.45`  | How far the closing stretch curls inward off the line |

`RoughPen.reach` is the furthest the ink extends outward from its centreline, in stroke widths. Painters reserve `strokeWidth * pen.reach` plus the rough displacement as bleed, which is why `WiredThemeData.inkExtent` grows with the pen.

### Ink outside Flutter

The pen is pure Dart. `InkStroke` samples rough operations into variable-width outlines and writes them to any `InkOutlineSink`: `PathInkOutline` builds a Flutter `Path`, `SvgInkOutline` writes exact three-decimal SVG path data for cross-engine parity, and `CompactSvgInkOutline` simplifies collinear outline samples (Ramer–Douglas–Peucker, default tolerance `0.25`) into compact two-decimal SVG path data that is typically over ten times smaller. `InkStroke.writeOutline` also accepts an optional `tolerance` parameter so sinks like `PathInkOutline` can simplify directly while writing. `DrawableInk` prepares a whole `Drawable` for export:

```dart
// Static example: api
final drawable = Generator(DrawConfig.build(seed: 3), NoFiller())
    .roundedRectangle(4, 4, 160, 42, 6, 6, 6, 6);
for (final path in DrawableInk(drawable, outlineWidth: 2.4, sketchWidth: 2).svgPaths()) {
  print('<path d="${path.data}" ${path.filled ? '' : 'fill="none"'}/>');
}
```

The design kit (`dart run packages/skribble/tool/design_kit.dart`) uses this to hand Figma filled ink shapes rather than centreline strokes.

### Scalable SVG centrelines

`DrawableInk` bakes the pen's widths into filled outlines, which only look right at the size they were generated for. When an SVG has to stretch with its container, such as a border drawn behind an HTML element, export centrelines instead and let the browser stroke them:

```dart
// Static example: api
final drawable = Generator(
  DrawConfig.build(seed: 3),
  RoughFillStyle.hachure.filler(
    FillerConfig.build(drawConfig: DrawConfig.build(seed: 3)),
  ),
).rectangle(4, 4, 192, 92);
final svg = RoughSvg.fromDrawable(drawable);
print(svg.toPathElements(stroke: 'currentColor', nonScalingStroke: true));
```

`RoughSvg` groups the op sets the way `RoughDrawing` paints them: `outline` is stroked with the border colour, `sketch` (hachure, zig-zag, dots, dashes) is stroked with the fill colour, and `solid` is filled with the fill colour. A rough outline is two passes of the pen. As plain strokes both carry the same weight, so a shape looks inked with a heavier pen than Flutter's. `RoughSvg.fromDrawable(drawable, lightRepeats: true)` puts the second pass in `repeat` instead, and `toPathElements()` strokes it at half the width (`RoughPen.ink.repeatWidth`). `opSetToSvgPath` converts a single `OpSet`. `RoughFillStyle` names the fill patterns and creates the matching `Filler`; it requires a `FillerConfig` so every fill owns a seeded random stream. Coordinates keep two decimals, so the same seed produces byte-identical markup. `svg.compact()` rewrites every group with `compactSvgPath`: relative commands, implicit repeats, and no redundant zeros or separators. At its default of two decimals it draws exactly the same shape in about a fifth fewer bytes; `compact(fractionDigits: 1)` saves more for drawings shown near their own size. Rounding happens on absolute coordinates, so long paths never drift. [skribble_jaspr](../guides/jaspr) uses these helpers to render components on the server.

## Generator

`Generator` is the main entry point for producing rough shapes. It takes a `DrawConfig` and a `Filler`, and exposes methods for every supported shape.

```dart
// Static example: configuration
final generator = Generator(drawConfig, filler);
```

### Shape Methods

#### line

Draws a single hand-drawn line between two points.

```dart
// Static example: api
final drawable = generator.line(0, 0, 200, 100);
```

#### rectangle

Draws a rectangle with a filled interior.

```dart
// Static example: api
final drawable = generator.rectangle(10, 10, 180, 80);
```

The fill points are the four corners of the rectangle, passed to the active `Filler`.

#### circle

Draws a circle as a special case of `ellipse` with equal width and height.

```dart
// Static example: api
// Center at (100, 100), diameter 80
final drawable = generator.circle(100, 100, 80);
```

#### ellipse

Draws an ellipse with independent width and height.

```dart
// Static example: api
final drawable = generator.ellipse(100, 100, 160, 80);
```

#### polygon

Draws an arbitrary closed polygon from a list of `PointD` vertices.

```dart
// Static example: api
final drawable = generator.polygon([
  PointD(0, 0),
  PointD(100, 0),
  PointD(50, 80),
]);
```

#### arc

Draws an arc segment, optionally closed.

```dart
// Static example: api
import 'dart:math';

// Open arc
final drawable = generator.arc(100, 100, 80, 80, 0, pi);

// Closed arc (pie slice)
final drawable = generator.arc(100, 100, 80, 80, 0, pi, true);
```

Angles are radians from `start` to `stop`. A sweep longer than a full turn draws the whole ellipse. A sweep that is empty (`start == stop`), reversed (`stop < start`), or not finite draws nothing: the drawable has an empty outline and no fill.

#### linearPath

Draws an open path through a series of points (not closed like `polygon`).

```dart
// Static example: api
final drawable = generator.linearPath([
  PointD(0, 50),
  PointD(50, 0),
  PointD(100, 50),
  PointD(150, 0),
]);
```

#### roundedRectangle

Draws a rectangle with individually configurable corner radii.

```dart
// Static example: api
final drawable = generator.roundedRectangle(
  0,    // x
  0,    // y
  200,  // width
  100,  // height
  12,   // topLeft radius
  12,   // topRight radius
  12,   // bottomRight radius
  12,   // bottomLeft radius
);
```

Radii are automatically clamped to half the shortest side to prevent overlapping corners.

#### curvePath

Draws a smooth curve through a series of points.

```dart
// Static example: api
final drawable = generator.curvePath([
  PointD(0, 50),
  PointD(50, 0),
  PointD(100, 50),
  PointD(150, 0),
]);
```

## Filler System

Fillers control how the interior of a closed shape is painted. Every `Filler` subclass implements `fill(List<PointD> points)` and returns an `OpSet` with the fill operations.

### FillerConfig

`FillerConfig` holds parameters shared across all filler types:

| Field          | Type         | Default                    | Description                          |
| -------------- | ------------ | -------------------------- | ------------------------------------ |
| `drawConfig`   | `DrawConfig` | `DrawConfig.defaultValues` | Base drawing config for fill strokes |
| `fillWeight`   | `double`     | `1`                        | Weight / thickness of fill strokes   |
| `hachureAngle` | `double`     | `320`                      | Angle of hachure lines in degrees    |
| `hachureGap`   | `double`     | `15`                       | Spacing between hachure lines        |
| `dashOffset`   | `double`     | `15`                       | Length of each dash in dashed fills  |
| `dashGap`      | `double`     | `2`                        | Gap between dashes                   |
| `zigzagOffset` | `double`     | `5`                        | Amplitude of zigzag lines            |

```dart
// Static example: configuration
final fillerConfig = FillerConfig.build(
  hachureAngle: 45,
  hachureGap: 10,
  fillWeight: 2,
);
```

### Filler Subclasses

#### NoFiller

Produces no fill at all. Shapes render as outlines only.

```dart
// Static example: configuration
final filler = NoFiller();
```

#### HachureFiller

Fills with parallel lines at the configured `hachureAngle`.

```dart
// Static example: configuration
final filler = HachureFiller(FillerConfig.build(
  hachureAngle: 320,
  hachureGap: 15,
));
```

#### ZigZagFiller

Like hachure, but the fill lines connect end-to-end in a zigzag pattern.

```dart
// Static example: configuration
final filler = ZigZagFiller(FillerConfig.build(
  hachureGap: 10,
));
```

#### HatchFiller

Cross-hatching: runs two perpendicular hachure passes (the second rotated 90 degrees from the first).

```dart
// Static example: configuration
final filler = HatchFiller(FillerConfig.build(
  hachureAngle: 45,
));
```

#### DotFiller

Scatters small ellipses (dots) across the fill area.

```dart
// Static example: configuration
final filler = DotFiller(FillerConfig.build(
  hachureGap: 12,
  fillWeight: 2,
));
```

#### DashedFiller

Fills with dashed line segments controlled by `dashOffset` and `dashGap`.

```dart
// Static example: configuration
final filler = DashedFiller(FillerConfig.build(
  dashOffset: 10,
  dashGap: 3,
));
```

#### SolidFiller

Fills with a solid path (no pattern). The path is slightly offset by `fillWeight` for a hand-drawn feel.

```dart
// Static example: configuration
final filler = SolidFiller();
```

### RoughFilter Enum

`RoughFilter` is a convenience enum that maps to `Filler` subclasses. `WiredCanvas` uses it to select the fill type without constructing a `Filler` instance directly.

```dart
// Static example: type
enum RoughFilter {
  noFiller,       // -> NoFiller
  hachureFiller,  // -> HachureFiller
  zigZagFiller,   // -> ZigZagFiller
  hatchFiller,    // -> HatchFiller
  dotFiller,      // -> DotFiller
  dashedFiller,   // -> DashedFiller
  solidFiller,    // -> SolidFiller
}
```

Usage with `WiredCanvas`:

```dart
// Live example: painter-usage-6
Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 200,
      height: 100,
      child: WiredCanvas(
        painter: WiredRectangleBase(
          fillColor: theme.accentAt(3),
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.hachureFiller,
      ),
    );
  },
)
```

## Drawable and OpSet

### OpSet

An `OpSet` is a list of drawing operations (`Op`) with a type that tells the canvas how to render them:

```dart
// Static example: type
class OpSet {
  OpSetType? type;
  List<Op>? ops;
}

enum OpSetType {
  path,       // Outline stroke
  fillPath,   // Solid fill (closed path)
  fillSketch, // Sketchy fill pattern (hachure, dots, etc.)
}
```

### Op

A single drawing operation -- move, lineTo, or curveTo:

```dart
// Static example: type
class Op {
  final OpType op;
  final List<PointD> data;
  final int pass; // Pen pass of the contour a move starts; zero is the first

  Op.move(PointD point, {int pass = 0});                    // Start a contour
  Op.lineTo(PointD point);                                  // Line to point
  Op.curveTo(PointD control1, PointD control2, PointD end); // Cubic bezier
}

enum OpType { move, curveTo, lineTo }
```

The generator marks the second stroke of every doubled line, ellipse, arc, and rounded rectangle with `pass: 1`, which is how the pen knows to draw it lighter and partial.

### Drawable

A `Drawable` is the output of a `Generator` shape method. It contains one or more `OpSet` instances (typically one for the outline and one for the fill) plus the `DrawConfig` that produced them.

```dart
// Static example: type
class Drawable {
  String? shape;
  DrawConfig? options;
  List<OpSet>? sets;
}
```

### PointD

`PointD` extends `Point<double>` with polygon containment testing:

```dart
// Static example: api
final point = PointD(50, 50);
final polygon = [PointD(0, 0), PointD(100, 0), PointD(100, 100), PointD(0, 100)];
print(point.isInPolygon(polygon)); // true
```

## Canvas Extension: drawRough

The `Rough` extension on `Canvas` renders a `Drawable` to the Flutter canvas:

```dart
// Static example: type
extension Rough on Canvas {
  void drawRough(Drawable drawable, Paint pathPaint, Paint fillPaint);
}
```

It paints the drawable once through a `RoughDrawing`, with the drawable's pen:

- **`OpSetType.path`** -- inks the outline at `pathPaint.strokeWidth`
- **`OpSetType.fillPath`** -- closes the path and fills it using `fillPaint` with `PaintingStyle.fill`
- **`OpSetType.fillSketch`** -- strokes the sketchy fill pattern's rough centrelines at `fillPaint.strokeWidth` by default (pass `inkSketch: true` to `RoughDrawing` to lay down variable-width pen outlines for each hatch stroke instead)

A paint whose style is `PaintingStyle.fill` keeps its plain centreline instead of being inked. When the same shape paints more than once, keep a `RoughDrawing`: it samples the pen strokes a single time.

### Full Rendering Example

```dart
// Static example: custom-class
import 'package:flutter/material.dart';
import 'package:skribble/skribble.dart';

class RoughDemoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final config = DrawConfig.build(roughness: 1.5, seed: 7);
    final filler = HachureFiller(FillerConfig.build(
      hachureAngle: 45,
      hachureGap: 8,
    ));
    final generator = Generator(config, filler);

    // Draw a filled rectangle
    final rect = generator.rectangle(20, 20, size.width - 40, size.height - 40);
    canvas.drawRough(
      rect,
      Paint()
        ..color = WiredPalette.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
      Paint()
        ..color = const Color(0xFF4CAF50)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

## RoughBoxDecoration

`RoughBoxDecoration` is a `Decoration` that replaces `BoxDecoration` for sketchy containers. Use it with any `Container` or `DecoratedBox`:

```dart
// Live example: decoration-usage-9
Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      width: 200,
      height: 100,
      decoration: RoughBoxDecoration(
        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),
        fillStyle: RoughDrawingStyle(width: 1, color: theme.accentAt(0)),
        drawConfig: DrawConfig.build(roughness: 1.5),
        filler: HachureFiller(),
      ),
      child: const Center(child: Text('Sketchy box')),
    );
  },
)
```

### RoughBoxShape

The decoration supports four shapes:

```dart
// Static example: type
enum RoughBoxShape {
  rectangle,        // Axis-aligned rectangle
  roundedRectangle, // Rectangle with configurable corner radii
  circle,           // Circle inscribed in the bounding box
  ellipse,          // Ellipse filling the bounding box
}
```

For rounded rectangles, pass a `borderRadius`:

```dart
// Static example: configuration
RoughBoxDecoration(
  shape: RoughBoxShape.roundedRectangle,
  borderRadius: BorderRadius.circular(16),
  borderStyle: RoughDrawingStyle(width: 2, color: Colors.black),
)
```

### RoughDrawingStyle

Controls the paint properties for borders and fills:

| Field       | Type         | Description                       |
| ----------- | ------------ | --------------------------------- |
| `width`     | `double?`    | Stroke width in pixels            |
| `color`     | `Color?`     | Solid color                       |
| `gradient`  | `Gradient?`  | Gradient shader (overrides color) |
| `blendMode` | `BlendMode?` | Blend mode for the paint          |

`RoughDrawingStyle` compares by value, and `RoughDrawingStyle.lerp` interpolates `width` and `color` (and the gradient) between two styles.

### Level fills, clipping, and animation

`fillStyle` inks the filler's strokes. For a flat field that text and artwork can sit on, the way `BoxDecoration.color` works, set `color` instead. The level fill sits under the outline and stops at the centre of the pen line, so it never pokes out past the wobble:

```dart
// Static example: configuration
Container(
  clipBehavior: Clip.antiAlias, // clips the child at the pen's centre line
  decoration: RoughBoxDecoration(
    shape: RoughBoxShape.roundedRectangle,
    borderRadius: BorderRadius.circular(16),
    borderStyle: RoughDrawingStyle(width: 2.4, color: theme.borderColor),
    color: theme.fillColor,
    seed: 7, // a fixed seed per surface keeps its wobble on every frame
  ),
  child: child,
)
```

- **`inkInset`** is the distance from the box edge to the centre of the outline: pen width times the pen's reach, plus the jitter band and one pixel for anti-aliasing. The outline, the level fill, and the clip all use it, so content laid out against it lines up with the ink.
- **`getClipPath`** returns the decoration's shape inset by `inkInset`, so `Container(clipBehavior: ...)` and `ClipPath.shape`-style clipping work with rough decorations.
- **Equality.** Decorations with the same values are equal. A parent that rebuilds with an equal decoration keeps the prepared drawing instead of generating the outline again. `filler` compares by value, while `drawConfig`, `progress`, and `pressure` compare by identity, so pass shared instances (for example the theme's `drawConfig`) rather than building new ones in `build`. Prepared drawings without gradients are also shared through a bounded cache across equal decorations.
- **Interpolation.** Two decorations of the same `shape` interpolate their `color`, pen styles, and `borderRadius`, so `AnimatedContainer` can move between hand-drawn states. The seed, draw config, filler, and animations switch at the midpoint, so the outline re-rolls its wobble at most once. Different shapes cross over at the midpoint.

### RoughOutlinedBorder

`RoughOutlinedBorder` draws the same rough rounded rectangle as an `OutlinedBorder`, for a `ShapeDecoration` or the `shape` of a themed control. It inks only its `side`, keeps a fixed `seed`, and shares prepared outlines through a bounded cache, so it is cheap to repaint every frame. Its outer path stops at the centre of the pen line, like `RoughBoxDecoration`'s level fill. See [Material bridge](material-bridge) for theming Material controls with it and its text-field sibling, `RoughInputBorder`.

## Low-Level Internals

### OpSetBuilder

`OpSetBuilder` is a static utility class that builds `OpSet` instances for each shape type. `Generator` delegates to it internally:

- `OpSetBuilder.buildLine(x1, y1, x2, y2, config)` -- single line segment
- `OpSetBuilder.buildPolygon(points, config)` -- closed polygon outline
- `OpSetBuilder.linearPath(points, close, config)` -- open or closed path
- `OpSetBuilder.ellipse(x, y, width, height, config)` -- ellipse outline
- `OpSetBuilder.arc(center, width, height, start, stop, closed, roughClosure, config)` -- arc segment
- `OpSetBuilder.curve(points, config)` -- smooth curve through points

### OpsGenerator

`OpsGenerator` produces raw `List<Op>` data used by `OpSetBuilder`:

- `OpsGenerator.doubleLine(x1, y1, x2, y2, config)` -- two overlapping line strokes for the hand-drawn look
- `OpsGenerator.curve(points, config)` -- Catmull-Rom spline through points
- `OpsGenerator.curveWithOffset(points, offset, config)` -- offset curve for wobble
- `OpsGenerator.arc(increment, cx, cy, rx, ry, start, stop, offset, config)` -- arc points

The "double line" technique -- drawing each edge twice with slightly different random offsets -- is what gives skribble its characteristic sketchy stroke.

## UI defaults and determinism

The UI defaults are `roughness: 1.1`, `maxRandomnessOffset: 1.2`, a 2-pixel full stroke (`kWiredStrokeWidth`), and `RoughPen.ink`; `DrawConfig.defaultValues` uses the same playful geometry. `WiredThemeData.roughness` and `WiredThemeData.pen` feed the default `DrawConfig`; an explicit `drawConfig` takes precedence. `copyWith` always constructs a fresh randomizer for the resulting seed. Equality compares seeds and pens rather than mutable object identity.

Bowing grows with a line's length but never exceeds `maxRandomnessOffset`, so a very long edge stays inside the bleed its painter reserves.

Edges at least 48 logical pixels long use two independently wandering strokes, with connected curves about every 48 pixels. The curves change direction locally instead of smoothing a whole card edge into one bow. Control points stay inside the configured jitter band, so wider layouts do not require larger insets. Zero roughness remains straight and seeds remain deterministic.

`WiredCircleBase` scales roughness by `min(1, shortestSide / 48)` for small circles. This keeps a switch or slider thumb's paper centre visible while larger circles retain the full roughness.

Icons use a smaller runtime displacement so counters remain open at 24 pixels. Solid fills preserve separate contours and the SVG fill rule. Precomputed emoji have their pen wobble baked into the generated paths and do not receive a second runtime deformation.

### Coordinated levels

`WiredRoughness` supplies three drawing presets together with matching fonts and pens. Gentle uses offset 1, roughness 0.9, `lineWobble: 0`, and `RoughPen.fineliner`; playful uses 1.2, 1.1, 0.35, and `RoughPen.ink`; expressive uses 2, 1.8, 1, and `RoughPen.brush`. Local wandering remains bounded by the jitter band. Setting `lineWobble: 0` restores the earlier single-cubic renderer and its long-edge attenuation. Theme-derived icons scale their smaller outline deformation with the active geometry amplitude; explicit icon configurations take precedence.

## Drawing ink over time

`RoughDrawing` snapshots generated paths, pen outlines, and paints, then reveals cumulative pen distance across contours. A partly drawn pen stroke keeps a round, full-width tip, like a pen that has not lifted yet. It retains measured paths for replay and reverse. Solid fills remain opaque; hatch fills appear stroke by stroke. No random seeds change during animation. `RoughBoxDecoration` also caches local geometry and accepts borrowed paint animations. See [Ink motion](motion).

### Solid polygon fills

Solid fills preserve the shape's slightly perturbed polygon edges. They do not smooth rectangle corners into a spline: that would bulge past long button borders. The coat still lies a little loosely: the hand drifts somewhere new every 24 pixels and glides there in between, so corners get a nudge of their own while a curve stays round. Circles and ellipses fill along `ellipsePolygon`, whose points stray no more than a tenth of a pixel inside the curve, so the colour reaches the outline all the way round. Patterned fills still use their configured hachure strokes. Solid backgrounds remain opaque throughout ink animations.

Icon rendering uses the same smooth displacement field for filled contours and authored SVG strokes. Theme-derived icon amplitude multiplies the base offset by `1 + 1.5 * lineWobble`, then by a size factor capped at 2. Gentle therefore keeps its earlier amplitude, while Playful and Expressive become visibly distinct. Explicit icon `drawConfig` values bypass this adjustment. The field removes its linear trend, anchors sampled corners and open-stroke endpoints, and adds opposing bends between anchors. This keeps interior stems upright as well as the whole silhouette. Wavelength grows with the contour's size so enlarged icons do not accumulate extra ripples. Displaced paths are cached for repeat paints.

Open stroke endpoints retain their source tangents. Their first and last sampled segments retain the original path geometry, so wavering does not rotate square or butt caps into adjacent dash gaps.
