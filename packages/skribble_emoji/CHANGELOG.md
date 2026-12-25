# Changelog

Earlier unpublished versions are documented in [the pre-release development history](PRE_RELEASE_HISTORY.md).

## [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.4) (2026-12-25)

### Changed

- **No package-specific changes were recorded; `skribble_emoji` was updated to 0.5.4 as part of group `main`.**

## [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.3) (2026-12-25)

### Features

#### Keep dark emoji in sight on night paper

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #350](https://github.com/openbudgetfun/skribble/pull/350)

Emoji drawn in dark ink, such as 🫥, 🖤, 🕸️, and 🐈‍⬛, no longer vanish on a dark theme. A line drawn straight onto the page takes the theme's light ink, and a dark shape that meets the page keeps its colour and gets a thin light rim. Emoji with colours of their own look the same as before.

`WiredEmoji`, `WiredAnimatedEmoji`, and `WiredEmojiText` do this by themselves. If you paint an `EmojiDrawing` or export an `EmojiVector` for a dark page, pass `palette: EmojiPalette.skribble.on(theme)`, or choose the light pen with the new `EmojiPalette.bareInk`.

#### Add animals for a meadow

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #351](https://github.com/openbudgetfun/skribble/pull/351)

`WiredMeadowFriend` draws one of seventeen animals, or a mailbox, to stand in a `WiredMeadow`:

```dart
const WiredMeadow(
  guest: WiredMeadowFriend(MeadowFriend.rabbit),
)
```

Each is drawn flat in the ink and washes of the flowers around it, so it belongs in the field by day and by night, where an emoji with its own colours and shading can look stuck on. The storybook and the documentation site now use them.

### Fixes

#### Make the first app you build look finished

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #361](https://github.com/openbudgetfun/skribble/pull/361)

The smallest skribble app now reads by day and at night without any setup, and every example you copy from pub.dev or the docs is a small working app: a garden planner, a price chart, a mood diary, an icon search, and a walk on a map.

- `SkribbleApp` lays the theme's paper under every route, so a page without a scaffold is no longer black.
- `WiredScaffold`, `WiredPageScaffold`, `WiredTabScaffold`, and buttons use the theme's lettering in an app without `WiredMaterialTheme`. Their text used to come out in Material's black Roboto, which can't be read on night paper. Inside a Material `Theme` of your own they still follow that theme.
- `WiredPageScaffold` and `WiredTabScaffold` are solid paper, where they used to be 30% of the fill colour over whatever was behind them.
- Dots in line icons are drawn. About 190 Lucide icons, such as `info`, `circleAlert`, `dice5`, and `calendarDays`, had lost theirs, and the dots of the "more" icon are now round.
- Candles and volume bars too narrow for an ink outline keep their mint and pink instead of going pale, in Flutter and in Rust.
- A mark in the same colour as the card it sits on deepens, so a ticked box shows on a sky-blue card. `WiredThemeData.inkOn` does this for `activeColor`, `markerColor`, and `accentColor`.

**Check your colours if you use `berry`, `ocean`, `citrus`, or `quiet`.** Their accent now comes last in `accents` instead of second, on every platform, so cards coloured with `accentAt(i)` don't match the primary button beside them. The other washes move up, and `citrus` swaps two of them to keep lime and sunshine apart. `sunny` is unchanged. Pass your own `accents` to `copyWith` to keep the old order.

#### Make every colourway as lively as sunny

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #353](https://github.com/openbudgetfun/skribble/pull/353)

Berry, ocean, citrus, and quiet now get the care the sunny colourway had.

- **Quiet is a real pastel colourway, by night too.** Its lilac, peach, sage, and butter are fresher, and its primary action is peach instead of the same lilac as its marker. On night paper it keeps those colours, where the marker, the accent, the active colour, and every card used to turn the same dusk violet.
- **Ocean has a sunshine wash** in place of lime, so its meadows have a yellow sun, and its skies are blue instead of aqua.
- **Aqua, lime, and magenta are a little softer**, so they no longer glare beside the other washes.
- `WiredMeadow` and `WiredMeadowFriend` paint by hue: the sun is yellow, the grass is green, and a squirrel is orange in every colourway that has those colours. So is the sun beside `WiredTimePicker`, whose clock face is paler, to stand out on a panel.
- `WiredLogo` draws a dark smile on a bright face at night.
- `WiredPalette.nightTint` and Rust's `night_tint` turn a peach into a rosy berry instead of brown.

The new `WiredThemeData.accentLike` gives your own drawings the same help:

```dart
final sun = theme.accentLike(WiredPalette.sunshine);
```

If you compare colours in tests, `WiredColorway.quiet` no longer uses `WiredPalette.dusk`, and Rust's `COLORWAY_QUIET_WASHES_DARK` has four washes instead of one. `dusk` is still in the palette.

- **See what each package draws on its pub.dev page.** The pages for the widgets, charts, emoji, icons, and Noto lettering open with a picture of what is inside, drawn with the package itself. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #362](https://github.com/openbudgetfun/skribble/pull/362)

## [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.2) (2026-12-16)

### Features

#### Speed up icons and emoji, compact emoji art, and add tree-shakeable emoji constants

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #322](https://github.com/openbudgetfun/skribble/pull/322)

- **`skribble_rough`**: Added `InkStroke.fromPoints` to sample polyline contours directly without intermediate `Op`/`PointD` allocations.
- **`skribble`**: Added pure-Dart `waverSvgPath`, `waverOval`, and `WaveredContour.toInkStroke`, bypassing Skia `PathMetric` FFI round-trips; hoisted `_WaverField` boundary trig; cached `WiredSvgIconData.hashCode` and `WiredSvgPathPrimitive.hashCode`; split colour-independent `WiredSvgIconGeometry` from `WiredSvgIconPainter` so ink and marker colour changes reuse prepared geometry; and switched icon hachures to fast rough centrelines.
- **`skribble_emoji` & `skribble_emoji_gen`**: Compacted generated emoji SVG paths with `compactSvgPath`, hoisted repeated path constants, and added tree-shakeable `SkribbleEmojis`, `SkribbleEmojiArt`, `WiredEmoji.entry`, `WiredEmoji.art`, and `emojiDrawingForArt` so apps that name their emoji drop unused catalog entries and artwork in release builds; replaced per-entry `RegExp` calls in `EmojiEntry.identifier` with a single-pass code-unit loop; deduplicated contour wavering and cached per-shape `Paint` objects in `EmojiDrawing`; and tightened the `skribble_emoji` compressed package-size budget.

## [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_emoji` was updated to 0.5.1 as part of group `main`.**

## [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.0) (2026-12-10)

### Changed

#### No package-specific changes were recorded; `skribble_emoji` was updated to 0.5.0 as part of group `main`.

## [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.1) (2026-11-25)

### Changed

- **No package-specific changes were recorded; `skribble_emoji` was updated to 0.4.1 as part of group `main`.**

## [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.0) (2026-11-07)

### Fixes

#### Decorative emoji can stay out of semantics, and both packages ship an example

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- `WiredEmoji` and `WiredAnimatedEmoji` treat `semanticLabel: ''` as decorative and leave the emoji out of semantics. Before, an empty label still added an unlabelled image node, so an emoji beside text that already said the same thing was announced as a blank image.
- Text that is not a known emoji now keeps a custom `semanticLabel`, which the plain-text fallback used to drop.
- `skribble_emoji` and `skribble_icons` add a runnable `example/example.dart`, each covered by a smoke test.

## [0.3.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.1) (2026-10-08)

### Changed

- **No package-specific changes were recorded; `skribble_emoji` was updated to 0.3.1 as part of group `main`.**

## [0.3.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.0) (2026-10-08)

### Breaking changes

#### skribble draws its own emoji

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #230](https://github.com/openbudgetfun/skribble/pull/230)

`skribble_emoji` no longer converts OpenMoji. Every fully-qualified emoji in Unicode Emoji 18.0 (3,963, including skin tones, gendered variants, families, keycaps, and flags) is drawn for skribble as SVG art in one style and inked at runtime by the theme pen, so emoji follow the theme's roughness, pen, and `weight`. The art is MIT.

```dart
// Before
WiredEmoji.fromName('grinning_face', size: 32);
PrecomputedEmoji.fromSequence('🇬🇧', size: 32);
lookupSkribbleEmojiByName('red_heart');
EmojiSearch.search('cat');

// After
const WiredEmoji('😀', size: 32);
const WiredEmoji('🇬🇧', size: 32);
SkribbleEmoji.named('red_heart');
SkribbleEmoji.search('cat');
```

`SkribbleEmoji` is the catalog (`all`, `defaults`, `lookup`, `named`, `inGroup`, `search`, `withTone`), and `EmojiEntry` carries each emoji's name, group, subgroup, and art. `WiredEmojiText` draws emoji inside text. `EmojiPalette` restyles every emoji by colour role and compares by value; `EmojiDrawing` prepares an emoji for custom painters with named parts that a pose can move. `PrecomputedEmoji`, `EmojiSearch`, `EmojiSearchResult`, the `kSkribbleEmoji*` maps, the `lookupSkribbleEmojiBy*` functions, and the `WiredSvgIconData` re-exports are removed.

`skribble_emoji_gen` replaces the OpenMoji conversion with `EmojiArtCompiler`, which enforces the authoring rules in `art/STYLE.md`, and `parseEmojiTest` and `planEmoji`, which plan the pinned Unicode list onto art. `generate_emoji.dart` takes `--art`, `--output`, `--unicode`, `--report`, `--allow-missing`, and `--check`, and `update_assets.dart` no longer downloads OpenMoji.

`skribble` exports `waverPath`, `waveredPolygons`, and `WaveredContour`, the smooth wavering that icons and emoji share.

### Features

#### Animated emoji, and emoji outside Flutter

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #231](https://github.com/openbudgetfun/skribble/pull/231)

`WiredAnimatedEmoji` brings an emoji to life: its parts move and its lines boil, retraced eight times a second by a fresh hand like a hand-drawn cartoon. The most-used emoji have their own choreography (a heart beats, a hand waves around its wrist, a flame flickers, tears fall and fade), and every other emoji moves with its family. Motion follows `WiredMotion`, the platform's reduced-motion setting, and `TickerMode`, showing the emoji at rest when motion is off, and `loops` plays a reaction a set number of times before it rests.

```dart
const WiredAnimatedEmoji('❤️', size: 48);

const wave = EmojiMotion([
  EmojiTrack('hand', EmojiMove.wave(swings: 3), pivot: Alignment(0, .8)),
]);
const WiredAnimatedEmoji('👋', motion: wave);
```

`EmojiMotion`, `EmojiTrack`, `EmojiMove`, and `EmojiPose` describe motion, and `EmojiMotions.of` gives skribble's own. `EmojiDrawing` gains `inking` (a retraced inking of the same shapes), `boundsOf(part)`, and per-part `opacity` when painting.

`EmojiVector` exposes the same inked geometry as SVG path data, with `toSvg()`, and `package:skribble_emoji/lottie.dart` exports `emojiLottie`, which builds a Lottie animation of an emoji's motion and boil for lottie-web and the iOS and Android players. Releases attach the choreographed emoji as `skribble-emoji-lottie.zip`.

## [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.1) (2026-09-22)

### Fixes

#### Keep hand-drawn icons upright and rounded borders visibly irregular

Preserve authored icon endpoints while adding small bends along each stroke. Remove the shared displacement that made unrelated icon sets lean to the right, and regenerate the icon and emoji catalogs. Runtime icon drawing removes overall tilt, while wide rounded borders gain local variation with smooth corner joins.

Normalize insignificant floating-point drift so ARM and x64 generate identical icon and emoji coordinates.

The documentation and storybook activate the rough icon catalog at startup. The storybook bundles the current font package, exposes all six icon catalogs, and adds the missing loading, doodle, fill, typography, and table demonstrations.

_Owner:_ Ifiok Jr. · _Introduced in:_ [26f116a](https://github.com/openbudgetfun/skribble/commit/26f116ae5da5dcdfc1b29b90c341b62ba1fb17f4)

## [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.0) (2026-09-14)

### Documentation

- **Lowercase the skribble brand word across documentation.** READMEs, docs site pages and titles, package descriptions, and source comments now write the brand word as lowercase skribble. Dart identifiers, bundled font families such as SkribbleGentle, asset names, and runtime strings keep their casing, so no API or behaviour changes. _Owner:_ Ifiok Jr. · _Introduced in:_ [5e3937c](https://github.com/openbudgetfun/skribble/commit/5e3937ccb6db77bc38e9ac95d273e018def98843) · _Last updated in:_ [77bb664](https://github.com/openbudgetfun/skribble/commit/77bb6649c58d5be1876aec0eb1cc3a2389c7dc89)

## [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.1.1) (2026-09-13)

### Changed

- **No package-specific changes were recorded; `skribble_emoji` was updated to 0.1.1 as part of group `main`.**

## [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.1.0) (2026-09-11)

### Changed

#### No package-specific changes were recorded; `skribble_emoji` was updated to 0.1.0 as part of group `main`.
