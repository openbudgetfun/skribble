---
title: Emoji
description: skribble's own hand-drawn emoji, every Unicode emoji, inked live by the theme pen with skin tones, a themeable palette, and inline emoji text.
---

# Emoji

`skribble_emoji` is skribble's own emoji set. Every fully-qualified emoji in Unicode Emoji 18.0 (3,963 of them, including skin tones, gendered variants, families, keycaps, and flags) is drawn for skribble in one style: bold friendly shapes, flat marker colours, and ink outlines.

The drawings are not pictures. Each one is a handful of shapes that the app inks at runtime with the theme's pen, so outlines taper and swell, fills sit a hair off the line like marker, and the whole emoji wavers with the theme's roughness. An emoji in a calm theme looks calm; the same emoji in a scribbly theme looks scribbled.

---

## Installation

```bash
dart pub add skribble_emoji
```

```dart
// Static example: setup
import 'package:skribble_emoji/skribble_emoji.dart';
```

---

## WiredEmoji

Pass the emoji itself. `WiredEmoji` fills a square of `size` logical pixels and reads the emoji's Unicode name to screen readers.

```dart
// Live example: emoji
Wrap(
  spacing: 20,
  runSpacing: 20,
  children: [
    for (final emoji in ['😀', '🎉', '👩🏽‍💻', '🐱', '🍕', '🚀', '🇯🇵'])
      WiredEmoji(emoji, size: 56, weight: 400),
  ],
)
```

Variation selectors are optional: `'❤'` and `'❤️'` draw the same heart. Text that is not an emoji falls back to the platform's own rendering, so passing user input is safe.

### Parameters

| Parameter       | Type           | Default                 | Description                                                 |
| --------------- | -------------- | ----------------------- | ----------------------------------------------------------- |
| `emoji`         | `String`       | required                | The emoji to draw, such as `'🎉'` or `'👩🏽‍💻'`.                |
| `size`          | `double`       | `24`                    | The side of the square, in logical pixels.                  |
| `semanticLabel` | `String?`      | the Unicode name        | Accessible description. `''` marks the emoji decorative.    |
| `palette`       | `EmojiPalette` | `EmojiPalette.skribble` | The colours the emoji is drawn with.                        |
| `weight`        | `double?`      | `IconTheme` weight, 400 | Pen weight from 100 to 700, as for [icons](/widgets/icons). |
| `drawConfig`    | `DrawConfig?`  | from the theme          | Overrides the theme's wavering and pen for this emoji only. |

`WiredEmoji.named('red_heart')` looks an emoji up by its snake-case Unicode name instead.

### Ship only the emoji you name

`SkribbleEmojis` exposes every untoned emoji as a named constant, and `SkribbleEmojiArt` exposes every underlying drawing. Pass one to `WiredEmoji.entry` (or `WiredEmoji.art` when you only need the artwork) and release compilers drop every unused entry and drawing from the bundle:

```dart
// Static example: api
import 'package:skribble_emoji/skribble_emoji.dart';

const party = WiredEmoji.entry(SkribbleEmojis.partyPopper, size: 48);
const rocket = WiredEmoji.art(SkribbleEmojiArt.rocket, size: 48);
```

A web release build that draws one emoji via `WiredEmoji.entry(SkribbleEmojis.partyPopper)` compiles to a **1.26 MB** `main.dart.js` (**418 KB** gzipped), compared with **3.67 MB** (**1,036 KB** gzipped) when looking up `WiredEmoji('🎉')` through the full Unicode table.

Screen readers hear the Unicode name, such as "party popper", unless you pass a `semanticLabel`. Pass `semanticLabel: ''` when the emoji only decorates text that already says the same thing; it is then left out of semantics. Text that falls back to plain text keeps a custom label too.

Prepared drawings are cached by emoji, size, theme, palette, and weight, so a chat list that shows the same reaction a hundred times prepares it once.

---

## Skin tones

People and hands take the five Fitzpatrick skin tones. A toned emoji is just text, so `'👋🏾'` works directly; `SkribbleEmoji.withTone` builds one from its base emoji.

```dart
// Live example: emoji-tones
Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    for (final tone in EmojiSkinTone.values)
      WiredEmoji(
        SkribbleEmoji.withTone(SkribbleEmoji.lookup('👋')!, tone)!.emoji,
        size: 48,
      ),
  ],
)
```

The tone colours the skin and the hair together. Two-person emoji such as couples and handshakes take a tone for each person.

---

## Emoji in text

`WiredEmojiText` draws text with every emoji in it replaced by a `WiredEmoji` sized to the font. Use it for messages, labels, and anything else that mixes words with emoji.

```dart
// Live example: emoji-text
const WiredEmojiText(
  'Shipped it 🚀 and the whole team ❤️ it 🎉',
  style: TextStyle(fontSize: 24),
)
```

`emojiScale` sets how large emoji are compared with the font size (default `1.15`). `emojiSpans` returns the same spans for building your own `Text.rich`.

---

## Animated emoji

`WiredAnimatedEmoji` brings an emoji to life. Its parts move (a heart beats, a hand waves, a flame flickers, faces blink) and its lines boil: eight times a second the pen retraces the same shapes by a fresh hand, the way hand-drawn cartoons shimmer.

```dart
// Live example: emoji-animated
Wrap(
  spacing: 20,
  runSpacing: 20,
  children: [
    for (final emoji in ['❤️', '😂', '👋', '🔥', '🎉', '🚀'])
      WiredAnimatedEmoji(emoji, size: 56),
  ],
)
```

The 140-odd most-used emoji have their own choreography, and every other emoji moves with its family: faces blink, hearts beat, hands wave, flowers sway, weather floats. Emoji without a natural motion, such as flags, only boil. An animated emoji loops for as long as it is shown, which is what you get when you leave `loops` out (or pass `null`). Play a reaction a set number of times with `loops: 1`: the emoji comes to rest afterwards and plays again when it changes or is animated again. Turn the boil off with `boil: false`, or stop everything with `animating: false`.

Animation follows [skribble's motion policy](/core/motion): a `WiredMotion(enabled: false)` ancestor, the platform's reduced-motion setting, or a muted `TickerMode` shows the emoji at rest, exactly as `WiredEmoji` draws it.

### Your own motion

A motion is a list of tracks, each moving one part (or the whole emoji, with `null`) around a pivot in that part's bounds. Tracks for parts a drawing does not have are skipped.

```dart
// Static example: api
import 'package:flutter/widgets.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

const wave = EmojiMotion([
  EmojiTrack('hand', EmojiMove.wave(swings: 3), pivot: Alignment(0, .8)),
  EmojiTrack(null, EmojiMove.bob()),
], duration: Duration(milliseconds: 1400));

const hello = WiredAnimatedEmoji('👋', size: 64, motion: wave);
```

The built-in moves are `beat`, `blink`, `bob`, `wave`, `sway`, `shake`, `flicker`, `spin`, `hop`, `breathe`, `drip`, `float`, and `burst`; `move.delayed(fraction)` staggers one. Subclass `EmojiMove` to write your own: it maps loop progress to an `EmojiPose` of movement, rotation, scale, and opacity. Pass `progress` to drive the loop from your own `Animation<double>`; the widget borrows it and never starts or disposes it.

### Outside Flutter: SVG and Lottie

`EmojiVector` gives the same inked geometry as plain SVG path data, and `toSvg()` writes a standalone SVG with a `data-part` attribute on every part. `emojiLottie` in `package:skribble_emoji/lottie.dart` builds a Lottie animation of the motion and the boil, which plays in lottie-web and the iOS and Android Lottie players.

```dart
// Static example: api
import 'dart:convert';

import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/lottie.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

final fire = SkribbleEmoji.lookup('🔥')!;
final config = emojiDrawConfig(WiredThemeData(), 72);
final svg = EmojiVector(fire, size: 72, config: config).toSvg();
final lottie = jsonEncode(emojiLottie(fire, config: config));
```

Every release attaches the choreographed emoji as Lottie files: [skribble-emoji-lottie.zip](https://github.com/openbudgetfun/skribble/releases/latest/download/skribble-emoji-lottie.zip). Rive's editor can import Lottie files as a starting point on Rive's Enterprise plan; skribble does not produce `.riv` files itself.

---

## Looking emoji up

`SkribbleEmoji` is the catalog. Every entry carries its Unicode name, group, subgroup, and the art it is drawn with.

```dart
// Static example: api
import 'package:skribble_emoji/skribble_emoji.dart';

final party = SkribbleEmoji.lookup('🎉')!;
print(party.name); // party popper
print(party.group.label); // Activities

// Every emoji in a group, without skin-tone variants: one picker tab.
final animals = SkribbleEmoji.inGroup(EmojiGroup.animalsAndNature);

// Search by name. Word starts and shorter names rank first.
final hearts = SkribbleEmoji.search('heart');

// Skin tones.
final wave = SkribbleEmoji.withTone(
  SkribbleEmoji.lookup('👋')!,
  EmojiSkinTone.medium,
);
print(wave?.emoji); // 👋🏽
```

| Member                        | Description                                                       |
| ----------------------------- | ----------------------------------------------------------------- |
| `SkribbleEmoji.all`           | Every fully-qualified emoji, in Unicode order.                    |
| `SkribbleEmoji.defaults`      | Every emoji without a skin-tone modifier, in Unicode order.       |
| `SkribbleEmoji.lookup(text)`  | The entry for an emoji, ignoring variation selectors.             |
| `SkribbleEmoji.named(id)`     | The entry for a snake-case name such as `grinning_face`.          |
| `SkribbleEmoji.inGroup(g)`    | The emoji in one `EmojiGroup`, without skin-tone variants.        |
| `SkribbleEmoji.search(query)` | Emoji whose names contain every word of the query, best first.    |
| `SkribbleEmoji.withTone(e,t)` | The entry drawn with skin tone `t`, or null when it has no tones. |

---

## Palettes

Art paints with colour roles (`ink`, `yellow`, `skin`, `hair`, and so on) rather than colours, and `EmojiPalette` decides what each role looks like. Restyle every emoji at once without redrawing anything:

```dart
// Static example: api
import 'package:flutter/widgets.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

final pastel = EmojiPalette.skribble.copyWith(
  colors: {
    EmojiToken.ink: const Color(0xFF5B4B6E),
    EmojiToken.yellow: const Color(0xFFFFE08A),
    EmojiToken.red: const Color(0xFFF08A8A),
  },
);

final heart = WiredEmoji('❤️', size: 48, palette: pastel);
```

Palettes compare by value, so building one inside `build` still reuses cached drawings.

### On a dark page

Emoji outlines are plum ink, which would vanish on night paper. Where nothing else shows an emoji's shape, `WiredEmoji`, `WiredAnimatedEmoji`, and `WiredEmojiText` borrow the theme's own ink:

- A line drawn straight onto the page, such as all of 🫥 or 🕸️, turns light.
- A dark shape that meets the page, such as 🖤, 🐈‍⬛, or a head of dark hair, stays dark and gets a thin light rim.
- An emoji with colours of its own, such as 😀, looks the same by day and by night.

This follows the theme, so an emoji on a bright card under `theme.inkOn(wash)` keeps its dark ink. Pass `EmojiPalette.skribble.copyWith(bareInk: color)` to choose that pen yourself.

---

## Friends for a meadow

An emoji has colours and shading of its own, so in a field of flat, inked flowers it can look stuck on. `WiredMeadowFriend` draws an animal in the same ink and washes as the [meadow](/widgets/flourishes) around it, by day and by night:

```dart
// Live example: meadow-friend
const WiredMeadow(
  guest: WiredMeadowFriend(MeadowFriend.owl),
  guestPosition: .75,
  child: Text('A quiet evening', style: TextStyle(fontSize: 22)),
)
```

`MeadowFriend` holds seventeen animals and a mailbox. Give each page a different one and it becomes the page's own mascot, as on this site. They keep their natural colours in every colourway, as near as it has them: a chick is yellow and a frog is green.

```dart
// Live example: meadow-friends
Wrap(
  spacing: 12,
  runSpacing: 12,
  alignment: WrapAlignment.center,
  children: [
    for (final friend in MeadowFriend.values)
      WiredMeadowFriend(friend, semanticLabel: friend.name),
  ],
)
```

| Parameter       | Type           | Default  | Description                                                            |
| --------------- | -------------- | -------- | ---------------------------------------------------------------------- |
| `friend`        | `MeadowFriend` | required | Who to draw.                                                           |
| `size`          | `double`       | `84`     | The side of the square it fills, in logical pixels.                    |
| `semanticLabel` | `String?`      | `null`   | A description for a friend that means something. Null keeps it silent. |

---

## Drawing emoji yourself

`EmojiDrawing` prepares an emoji once and paints it onto any canvas, which is how you put emoji into custom painters, charts, or animations. Drawings are split into named parts (`eyes`, `mouth`, `hand`, `flame`, …), and `paint` takes a pose that moves parts as rigid groups:

```dart
// Static example: api
import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

void paintWink(Canvas canvas, WiredThemeData theme) {
  final drawing = EmojiDrawing(
    SkribbleEmoji.lookup('😀')!,
    size: 96,
    config: emojiDrawConfig(theme, 96),
    palette: EmojiPalette.skribble.on(theme),
  );
  drawing.paint(
    canvas,
    pose: {'eyes': Matrix4.diagonal3Values(1, 0.2, 1)},
  );
}
```

`drawing.parts` lists the parts a drawing has. `EmojiPalette.on(theme)` keeps dark ink in sight on a dark page, as the widgets do.

---

## How the art is made

Each drawing is a small SVG on a 36-unit grid in `packages/skribble_emoji/art/`, written by hand against the rules in `art/STYLE.md`: which colour roles to use, line widths, where the shade falls, and how parts are named. Shared pieces, such as the smiley face, a person's head, and the keycap, are included rather than copied, and one drawing serves many emoji:

- Gendered emoji share a drawing whose hair and clothing switch between person, man, and woman.
- Skin tones and the "facing right" emoji are applied at runtime, not drawn again.
- Flags are drawn flat with their official colours, then waved, clipped, and outlined by the generator.

`skribble_emoji_gen` compiles the SVGs and the pinned Unicode `emoji-test.txt` into the Dart catalog. Regenerate from the repository root:

```bash
dart run packages/skribble_emoji_gen/bin/generate_emoji.dart
```

The art is skribble's own, under the same MIT license as the rest of the project.
