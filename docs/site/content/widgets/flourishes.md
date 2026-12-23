---
title: Flourishes and logo
description: Hand-drawn spring meadows, butterflies, hearts, smiles, and other uplifting drawings.
---

# Little drawings, made by you

`WiredDoodle` generates smooth, slightly uneven curves for the corners of a page, an empty state, or a small thank-you. Choose a drawing and an integer seed. The same seed keeps the same shape across rebuilds.

## Guide the next step

Reserve a vertical margin beside the work. A single butterfly can follow the reader from the first step to the last. Keep the current step visible in the text too, so the drawing can stay decorative.

```dart
// Static example: api
SizedBox(
  height: 140,
  child: WiredGuide.butterfly(position: done ? 1 : 0),
)
```

`position` runs from 0 at the top to 1 at the bottom. In an evenly spaced list, use `index / (count - 1)` for two or more steps. For a single step use 0.5. The default butterfly is 40 logical pixels across and a flight takes 560ms. Pass `size` or `duration` to change either. The guide mirrors its turn in right-to-left layouts and lands immediately with reduced motion. See the storybook sketchbook for a working checkbox and input.

## Choose a flourish

```dart
// Static example: api
WiredDoodle(
  kind: WiredDoodleKind.butterfly,
  seed: 8,
  size: 96,
  color: WiredPalette.ink,
  fillColor: WiredPalette.sunshine,
)
```

Available kinds are `butterfly`, `heart`, `smile`, `flower`, `sparkle`, `scribble`, `leaf`, `cloud`, `sun`, `moon`, `rainbow`, `comet`, `balloon`, `mushroom`, `cupcake`, `bird`, `sprout`, `wave`, and `confetti`. `fillColor` adds a solid wash inside closed contours. A drawing made only of open lines (`rainbow`, `comet`, `wave`, `confetti`, and `scribble`) has nothing to colour in, so there it is a swipe of marker under the lines. The pen defaults to two logical pixels at the requested size. A smaller parent scales the whole drawing down without stretching it.

The surrounding `WiredThemeData.roughnessLevel` controls the amount of curve variation. Gentle, playful, and expressive remain smooth; these drawings vary long curves instead of introducing short, jagged segments. Scribbles use the seed to choose a different angle and two to four loops, so they are useful as a small background accent without looking stamped out.

## Place drawings around content

Keep flourishes out of text and touch areas. All drawings ignore pointer events. They are excluded from semantics unless you supply a meaningful `semanticLabel`.

```dart
// Static example: api
Stack(
  children: [
    content,
    const Positioned(
      right: 16,
      top: 16,
      child: WiredDoodle(kind: WiredDoodleKind.heart, seed: 21),
    ),
  ],
)
```

## Set a scene

`WiredMeadow` draws a whole spring meadow: rolling hills, flowers, clouds, and a sun that comes up behind them while a butterfly visits. On night paper the same meadow sleeps under a crescent moon, with stars and fireflies. Every colour comes from the theme, so it follows any colourway, and each part takes the wash that suits it: the sun is yellow and the grass green wherever a theme has them. Give it a `child` and the content sits in the sky, above the hills, inked to read on it.

```dart
// Live example: meadow
WiredMeadow(
  trees: 2,
  child: Text('Make something lovely', style: const TextStyle(fontSize: 22)),
)
```

Use it as the scenery of one focal place on a screen, such as a home page's header, an empty state, or a welcome card. For the foot of a page, turn the `sky` off: the hills and flowers stand on whatever paper is behind them.

```dart
// Static example: api
const WiredMeadow(sky: false, height: 160, groundHeight: 56)
```

| Parameter          | Type                   | Default              | Description                                                                                                                                        |
| ------------------ | ---------------------- | -------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `child`            | `Widget?`              | `null`               | Content in the sky, above the hills.                                                                                                               |
| `height`           | `double`               | `180`                | The least height. The meadow grows to keep `child` above the hills.                                                                                |
| `groundHeight`     | `double`               | `84`                 | How tall the hills are. The flowers, sun, and clouds scale with them.                                                                              |
| `hills`            | `bool`                 | `true`               | Whether hills roll behind the front lawn. With `sky: false` too, the scene is one strip of grass and flowers.                                      |
| `sky`              | `bool`                 | `true`               | Whether to draw the sun or moon and the frame. Without them the sky fades into the paper.                                                          |
| `sunPosition`      | `double`               | `.82`                | Where the sun or moon stands, as a fraction of the width from the start edge.                                                                      |
| `flowerDensity`    | `double`               | `1`                  | How thickly the flowers grow, from 0 for bare hills to 4.                                                                                          |
| `trees`            | `int`                  | `0`                  | How many blossom trees to grow, up to 12. A narrow scene grows only those with room.                                                               |
| `landmark`         | `WiredMeadowLandmark?` | `null`               | Something that makes this meadow a place of its own, such as a cottage. See [Give each scene its own landmark](#give-each-scene-its-own-landmark). |
| `landmarkPosition` | `double`               | `.7`                 | Where the landmark stands, as a fraction of the width from the start edge.                                                                         |
| `clouds`           | `bool?`                | `null`               | Whether clouds and birds drift by. Null draws them only without a `child`.                                                                         |
| `breeze`           | `bool`                 | `true`               | Whether the flowers sway as a pointer brushes past, and a tap sends a gust through them.                                                           |
| `visitors`         | `bool`                 | `true`               | Whether a butterfly visits by day and fireflies by night. Turn them off in one of several small scenes.                                            |
| `rainbow`          | `bool`                 | `false`              | Whether a rainbow of the theme's washes stands behind the hills by day, where the sky has room for one.                                            |
| `skyWash`          | `Color?`               | `null`               | The wash that colours the sky, such as `theme.accentAt(0)` for a pink dawn.                                                                        |
| `guest`            | `Widget?`              | `null`               | Something of your own on the middle hill, such as a [`WiredMeadowFriend`](/widgets/emoji) or an emoji. The flowers and trees leave it room.        |
| `guestPosition`    | `double`               | `.55`                | Where the guest stands, as a fraction of the width from the start edge.                                                                            |
| `seed`             | `int`                  | `1`                  | Which meadow to draw. The same seed always grows the same flowers.                                                                                 |
| `borderRadius`     | `BorderRadius`         | 16 on every corner   | The corners of the framed sky. `BorderRadius.zero` leaves the frame off, for a scene that fills a header.                                          |
| `padding`          | `EdgeInsets`           | `EdgeInsets.all(16)` | The space between the frame and `child`.                                                                                                           |
| `duration`         | `Duration`             | `1400ms`             | How long the sunrise and the flowers take. Zero draws them at rest.                                                                                |
| `semanticLabel`    | `String?`              | `null`               | A description for scenery that means something. Null keeps it silent.                                                                              |

The sun rises and the flowers spring up once when the meadow first appears, then nothing moves until someone touches it. It mirrors in right-to-left layouts.

### Brush past the flowers

Move a pointer through the grass and the flowers lean with it, then swing back until they are still. A tap or a click knocks a handful of petals loose, which fly up behind the guest and flutter down, and sends a gust out both ways: the flowers bow as it passes, the guest jumps and lands where it stood, the butterfly is carried along, and the sails of a windmill turn. Nothing ticks once the air is still, so a meadow that nobody touches costs nothing.

The scenery only feels the pointer. It never takes a tap from its `child` or from anything behind it, and the open sky feels nothing. With `breeze: false`, with [motion off](/core/motion), or with the platform's reduced-motion setting, the meadow stays still, and with motion off it is also simply there, without its sunrise.

Keep it to one meadow on a screen. Several side by side, or one behind running text, stop being a treat.

### Let a little of it grow further down

Where a page opens on a meadow, a strip of the same lawn along the foot of one card carries the spring down to the rest of it. Leave out the `sky`, the `hills`, and the `visitors`, and let the guest from the header turn up again:

```dart
// Live example: meadow-strip
WiredCard(
  height: null,
  padding: const EdgeInsets.all(3),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(13),
    child: WiredMeadow(
      sky: false,
      hills: false,
      visitors: false,
      height: 72,
      groundHeight: 46,
      borderRadius: BorderRadius.zero,
      guestPosition: .8,
      guest: WiredEmoji.named('hedgehog', size: 48),
      child: Text('Make something lovely'),
    ),
  ),
)
```

On a coloured card, pass its wash as `skyWash` to tint the air to match. The clip keeps the grass inside the card's corners.

At the foot of a page, `sky: false` with the hills left in fills whatever the window leaves above it. The deeper that air is, the more there is in it: clouds by day unless `clouds` is false, and stars by night.

### Give each scene its own landmark

An app with a meadow on several pages can put something different in each with `landmark`, so every page feels like another stop on the same walk.

```dart
// Live example: meadow-landmark
const WiredMeadow(
  landmark: WiredMeadowLandmark.windmill,
  landmarkPosition: .4,
  child: Text('Room to grow', style: TextStyle(fontSize: 22)),
)
```

| Landmark   | What it draws                                               |
| ---------- | ----------------------------------------------------------- |
| `cottage`  | A cottage with a smoking chimney and a light in the window. |
| `windmill` | A windmill with four sails.                                 |
| `pond`     | A pond on the front lawn, with lily pads and bulrushes.     |
| `fence`    | A picket fence that follows the hill.                       |
| `path`     | A path that winds up over the hills, past a signpost.       |
| `balloon`  | A hot-air balloon, low in the sky.                          |
| `stall`    | A market stall under a striped awning.                      |
| `pines`    | Three pines on the hill.                                    |

A landmark is drawn with the scene's own pen in the theme's washes, and it grows up with the flowers. Trees, clouds, and tall flowers leave it room, so its face is never hidden, and it mirrors in right-to-left layouts. Beside a `child` that fills the width, such as a headline on a phone, it is drawn small enough to stay under the last line, and the `balloon`, which needs open sky, is left out. A scene without `hills` has ground for the `pond` and the `path` only, and a scene too low for a landmark goes without.

## Reveal the ink

Wrap a drawing in `WiredDraw` for a one-time entrance, or use `WiredDrawTransition` with an animation you own. Reduced-motion preferences take precedence. Ordinary drawings have no ticker and never move by themselves.

## Make it boil

Wrap a focal drawing, such as an empty-state doodle or the logo, in `WiredBoil` to redraw it a few times a second with a slightly different hand, the way hand-drawn animation wriggles. Keep it to a handful of drawings per screen. The boil rests on the usual drawing when motion is off.

```dart
// Static example: api
WiredBoil(
  child: WiredDoodle(
    kind: WiredDoodleKind.sun,
    size: 96,
    fillColor: WiredTheme.of(context).accentAt(0),
  ),
)
```

## Mark the words that matter

`WiredHighlight` swipes the theme's marker behind a word or phrase, or underlines it in the accent with `style: WiredHighlightStyle.underline`, and draws itself on when it appears. The marker's round ends reach a few pixels past the widget's box, so in the middle of a sentence wrap it in a `Padding` of about 5 pixels at the sides. See [Ink motion](/core/motion#highlights) and [Vivid and alive](/guides/vivid-design).

## The logo: inked brackets

`WiredLogo(size: 48)` renders the skribble logo: a smiling face in square brackets, inked with a fineliner over a marker-filled face with rosy cheeks. The face follows the marker colour. The sunny night logo puts its white smile on violet, and every other night logo draws a dark smile on its bright face, so its features stay visible. Pass `color` to ink the whole mark in one colour. The outlines have fixed geometry and ink the same way at every roughness, so the mark stays recognisable everywhere.

```dart
// Static example: api

// The full-colour mark.
const WiredLogo(size: 96)

// A single-colour mark, such as for a stamp or a watermark.
const WiredLogo(
  size: 96,
  color: WiredPalette.coral,
  faceColor: Color(0x00000000),
  cheekColor: Color(0x00000000),
)

// Watch the pen draw it.
WiredDrawTransition(progress: animation, child: const WiredLogo(size: 96))
```

Set `semanticLabel: null` when nearby text already identifies the brand. `cheekColor` defaults to `WiredPalette.blush`. The `mark` loader style sketches the same outlines with the same pen weight, so a splash hands over to `WiredLogo` without the mark jumping.

## Figma and downloads

The [Figma design system](https://www.figma.com/design/pjRi0rh4NWkGRROPlWLLBo/Skribble-Design-System) includes editable versions of these same curves. Download the [logo SVGs](https://github.com/openbudgetfun/skribble/tree/main/assets/brand) and [flourish SVGs](https://github.com/openbudgetfun/skribble/tree/main/assets/flourishes) from GitHub.

Regenerate assets from the repository root with `devenv shell dart run packages/skribble/tool/export_design_assets.dart`.
