# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.4) (2026-12-30)

### Fixes

#### Colour hatched cards in as Flutter does

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #375](https://github.com/openbudgetfun/skribble/pull/375)

A hatched card in `skribble_jaspr`, `skribble_core`, and `leptoskit_skribble` now matches Flutter's `WiredCard`: its lines are 7 px apart on the 320 by 200 card canvas, down from 10, and drawn with the full 2 px pen under the 1 px outline. Jaspr drew them at 1.5 px and the Rust core at 0.75 px. The gap comes from a new `hachureGap.card` entry in `design/tokens.json` (`kSkribbleHachureGapCard` in Flutter and Jaspr), so all three draw with one value. Flutter's card looks the same as before.

Only cards change. Boxes, circles, badges, and other hatched controls keep their gaps and their three-quarter pen.

The web and Rust hatching still stretches with the card. The lines are 7 px apart on a 320 by 200 card, as in Flutter, but about 10 px apart on a 960 by 200 card and about 9 px apart on a 320 by 560 one, where Flutter keeps 7.

##### Upgrading from skribble_core 0.2 and leptoskit_skribble 0.5

`skribble_core`'s `InkFill` has a new public field, `weight`: how wide a sketched pattern's lines are, as a share of the theme's pen. `Ink::sketched(weight)` sets it, and `Ink::filled` keeps the three-quarter weight, so ink built with `Ink::filled` draws as before. `InkFill` is not `#[non_exhaustive]`, so two kinds of code stop compiling:

- A struct literal needs the new field. Write `InkFill { style, tone, weight: 0.75 }` to keep the old look, or let `ink.filled(style, tone)` build the fill and change its weight with `.sketched(...)`.
- A pattern that names every field needs `..` or `weight`. Write `let InkFill { style, tone, .. } = fill;`, and do the same in `match` arms.

```rust
// Before
let fill = InkFill { style, tone };
let InkFill { style, tone } = fill;

// After
let fill = InkFill { style, tone, weight: 0.75 };
let InkFill { style, tone, .. } = fill;
```

Before 1.0, Cargo treats a minor bump as breaking, so this is `skribble_core` 0.3. `leptoskit_skribble` bumps a minor version with it because it re-exports `skribble_core` (`leptoskit_skribble::skribble_core`) and many of its types, including `Theme`, `Tone`, `FillStyle`, and `InkDrawing`. A 0.5.x patch that moved to `skribble_core` 0.3 would break 0.5 apps: those that also depend on `skribble_core` 0.2 would pass it types that no longer match the re-exported ones, and those that name `InkFill` through the re-export would hit the errors above. Upgrade the two crates together.

## [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.3) (2026-12-25)

### Features

#### Letter the first frame of a Jaspr page

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #342](https://github.com/openbudgetfun/skribble/pull/342)

`SkribbleHead` goes in a document's `<head>` and gives the page everything its first frame needs: the stylesheet, the Latin core of skribble Noto embedded in the page, and a fallback font of the same size. Text is never missing or drawn in a system font first, and it doesn't move.

```dart
Document(
  head: [const SkribbleHead(fontUrl: '/fonts/SkribbleNoto-Regular.ttf')],
  body: App(),
)
```

`fontUrl` is optional and serves the characters outside the core. Use `SkribbleFonts` on its own if your site links `skribbleCss` as a file, and `skribbleInlineFontScript` to embed a small font of your own. `skribbleCss` now declares `SkribbleNoto Fallback` and lists it in `--skribble-font`; add it to your own stack if you override that property.

#### Make Notebook the default and guide readers between steps

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #327](https://github.com/openbudgetfun/skribble/pull/327)

Use white paper, fine card and divider lines, medium control outlines and full ink on primary actions and selection. Flutter includes plain skribble Noto automatically. To retain Sketch, keep its package and set `font: WiredFont.notoSketch`. Jaspr sites can self-host `SkribbleNoto-Regular.ttf`.

Use `WiredGuide.butterfly` to follow a changing destination in Flutter or Jaspr. On the web, `skribbleGuideScript` moves a single butterfly between elements and `WiredGuide.trail` connects steps on scroll. The guides respect reduced motion.

- **Match Flutter's paper controls and evening tints in Jaspr.** Secondary buttons fill with paper, so they stand off a tinted section, and a disabled button gives up its fill and writes its label in the muted ink. Highlights draw an opaque marker swipe with softer ends. Tints mix 38% of a wash by day, and the night tints use the same 24% mix, deep indigo, and berry red as Flutter's `WiredPalette.nightTint`. Outlines are as light as Flutter's: the pen's second pass is a path of its own, `skribble-ink-repeat`, at half the width. Existing markup keeps working; only the drawing changes. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

#### Colour buttons in under the mouse, and ring them in ink and sky

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #354](https://github.com/openbudgetfun/skribble/pull/354)

`WiredButton` now answers a visitor the way Flutter's does. Under the mouse it colours in half way to its pressed colour, and all the way when it is held. Keyboard focus draws a ring of ink 4 px outside the button, with a band of `--skribble-active` inside it and a sliver of paper round the button, so the ring stays clear on a coloured card.

Under `forced-colors: active` a button keeps the system's colours and leaves the splash out.

#### Bring the spring meadow to the web, and keep corners round

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #356](https://github.com/openbudgetfun/skribble/pull/356)

`WiredMeadow` gives a Jaspr page the focal place Flutter's screens have: rolling hills with flowers, clouds, a sun, and a butterfly behind its header, and a moon, stars, and fireflies by night. `rabbit`, `rainbow`, and `trees` add more to find, and `WiredMeadow.hills` draws the hills alone for the foot of a page. It needs no JavaScript, takes its colours from the page's washes, and keeps still when the reader asks for less motion. Size and recolour it with the new `--skribble-meadow-*` properties.

The frame of a `WiredBox`, `WiredCard`, or `WiredButton` now keeps its corners round and its line 3px inside the element at any size. Wide, low cards used to squash them into flat ovals. The frame is drawn from `<path>` and `<line>` strokes inside a group, so a stylesheet or a script of yours that looks for a single `path.skribble-ink-outline` should look for `.skribble-ink-outline`. Hatching stays inside the frame.

Other fixes:

- A `WiredButton` with an `href` is as tall as one without. It used to be 24px taller.
- A tinted card or box is coloured up to its drawn line, instead of poking out of its round corners.
- A sketch, a button, or a divider on a solid wash keeps dark lines and white paper by night, like Flutter's `inkOn`. `--skribble-wash-paper` is new.
- A `WiredCircle` around one digit is round.
- In loosely set text, a highlight keeps to the words instead of growing with the line height. An underline sits closer to its words, and a boxed word has 0.5em of room at each side.

`example/main.dart` is a garden journal that uses every component, and writes to the file you name.

### Fixes

- **Hold every platform to one component parity fixture.** Record Flutter's real component recipes in `design/component-parity.json` and check Jaspr and Rust against it. Each parity test lists known differences with their current values, so a visual change fails until every platform matches or the difference is documented. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #338](https://github.com/openbudgetfun/skribble/pull/338)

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

#### Generate platform design constants from one token file

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #337](https://github.com/openbudgetfun/skribble/pull/337)

Add `design/tokens.json` as the single authored source for the shared swatches, colourways, pen widths, outline weights, tint parameters, roughness presets, default font family, corner radii, padding, and motion durations. `tool/sync_design_tokens.dart` validates the file and writes the constants used by `skribble`, `skribble_jaspr`, and `skribble_core`; `fix:tokens` and `lint:tokens` run the generator and its stale-output check through `fix:all` and `lint:all`.

All rendered output stays unchanged in this PR. Values unique to one platform or deliberately different between platforms remain hand-written beside that platform's code.

#### Match Flutter Notebook roughness, radii, and night tints

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #335](https://github.com/openbudgetfun/skribble/pull/335)

Draw Jaspr shapes at Flutter's playful 1.1 roughness and round cards at radius 16. Night tints now follow `WiredPalette.nightTint`, mixing 24% of a wash into night paper, lifting their chroma, and turning warm washes to deep indigo and berry red; washed cards soften their outlines into their own fill.

Button labels are 16px at weight 600 primary and 500 secondary with the 44px tap target, underline highlights default to the accent colour, and draw and highlight swipe timings match Flutter at 650ms and 560ms. Correct the React Native `Sketch` examples to Notebook ink and sunshine colours and the stale roughness and focus-ring docs.

- **Match Flutter underlines, disabled buttons and focus corners.** Fix the remaining cross-platform parity differences: underline highlights draw at twice the theme pen in `skribble_core` and `skribble_jaspr` (4 px at the default 2 px pen) as Flutter's slightly rising, bowed cubic while strikethrough, circle, box and marker highlights keep the base pen. The Rust underline uses a short anchored strip so stretching keeps its hand; Jaspr draws the same cubic in its inline overlay. Jaspr disabled buttons now swap to Flutter's disabled colours instead of fading with opacity, covering both `:disabled` and `aria-disabled="true"` and using `GrayText` under forced colours. Jaspr's button focus ring stands 4 px outside the button. The landing page uses the current Flutter pen presets and night tints, and the JavaScript and Rust guide examples use the sunshine swatch. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #339](https://github.com/openbudgetfun/skribble/pull/339)

## [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.2) (2026-12-16)

### Changed

- **No package-specific changes were recorded; `skribble_jaspr` was updated to 0.5.2 as part of group `main`.**

## [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.1) (2026-12-12)

### Changed

- **No package-specific changes were recorded; `skribble_jaspr` was updated to 0.5.1 as part of group `main`.**

## [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.0) (2026-12-10)

### Features

#### Brighter, more colourful skribble in light and dark

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #303](https://github.com/openbudgetfun/skribble/pull/303)

skribble looked faded: everything sat on cream paper, every selected or switched-on control was the same sunshine yellow, and dark mode was a grey plum. The palette and how the widgets use it are revamped so a screen is bright and multi-coloured by default.

- **Clean paper and a deep night.** `WiredPalette.paper` is clean white with a whisper of pink (`#fffafe`) instead of cream, `ink` is a deeper indigo (`#2a1a40`), and `night` is a deep indigo (`#181232`) instead of grey plum. `paperBackgroundColor` no longer lifts dark paper toward white, which greyed it out.
- **Vivid colours at the edge of the gamut.** Every vivid swatch is defined in OKLCH and sits at the edge of sRGB for its lightness. `WiredPalette.magenta` is new. Each still reads with indigo or night lettering at 4.5:1 or better.
- **Each role has its own colour.** `WiredThemeData.activeColor` (sky blue in sunny) fills switched-on switches, checked checkboxes, selected radios, slider and progress fills, and completed steps; `markerColor` stays the highlighter for selection, and `accentColor` the primary action. Every `WiredColorway` gains `active` and `activeFor`, and `onActiveColor` gives the ink for marks on it. The sunny washes now start with bubblegum, so the first card is no longer yellow.
- **Tints.** `theme.tintAt(index)` mixes a wash into the paper for big surfaces, and `WiredPalette.mix` blends any two colours in OKLab, the same as CSS `color-mix(in oklab, …)`.

`skribble_jaspr`'s stylesheet uses modern CSS colour: hex values that upgrade to wider-gamut `oklch()` on Display P3 screens, `light-dark()` pairs that follow `color-scheme` (so `color-scheme: dark` pins a subtree to night paper), `--skribble-active` and `--skribble-on-wash`, text on solid washes that stays readable in dark mode, and `skribble-tint-1` to `skribble-tint-6` classes mixed with `color-mix(in oklab, …)`. Highlights draw at full strength instead of 90% opacity, which turned muddy on night paper.

`skribble_core` follows the same values. `Colorway::active`, `Theme::active`, and `Theme::on_active` are new, and switches and progress bars fill with the active colour. `Palette` gains a public `active` field, so code that builds a `Palette` with a struct literal must set it.

Apps that relied on the old values can pin them: pass `fillColor`, `textColor`, `borderColor`, and `activeColor: theme.markerColor` to `WiredThemeData`, or pick `WiredColorway.quiet` for the calm look.

#### A design pass: clearer selection, readable controls, and glowing night panels

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #306](https://github.com/openbudgetfun/skribble/pull/306)

A council of five design reviewers (visual, accessibility, typography, system, and craft) scored skribble's storybook, example app, and landing page from screenshots over several rounds. These are the widget changes that came out of it.

- **Night tints.** `WiredPalette.nightTint(wash, night)` mixes a wash into night paper in OKLab and lifts its colourfulness, so dark panels glow in the wash's own hue instead of turning grey, olive, or brown. `WiredMaterialBanner` uses it on night paper, with the marker drawing the outline.
- **One selection mark.** `WiredCupertinoTabBar` puts the selected icon on a marker pill, like the other navigation controls. It gains `indicatorColor`, `activeColor` and `inactiveColor` now default to the theme, and its least `height` is 70 (was 50) so the pill keeps the ink padding around the icon. A selected `WiredInputChip` fills with the `markerColor` and writes in `onMarkerColor`, like choice and filter chips.
- **Switched-on colour.** `WiredRangeSlider` washes the chosen range in the `activeColor`, and `WiredCircularProgress` draws a broad arc in it (`strokeWidth` now defaults to 6).
- **Readable labels.** Chip labels are 14 pixels. `WiredFilledButton` sets its label at weight 600, and a disabled one keeps a pale trace of its wash. `WiredTextButton` draws a hand-drawn underline. Label badges sit on the child's corner instead of covering the icon, and `WiredBottomNavigationBar` labels share a baseline.
- **Icons.** `WiredIcon` and `WiredSvgIcon` take a `markerColor` for the `marker` fill style.
- **Time picker.** The clock face is a soft sky tint with hour ticks, and the minute hand is the accent colour.
- **Glass labels.** Each `WiredGlass` variant picks its label ink and halo for what shows through it, so tinted and clear panes keep their contrast.

`skribble_charts`: when hand-drawn, falling candles are solid and rising ones hatched, volume bars follow the same rule with rough sides, and indicator lines are 2.2 pixels wide with round caps.

`skribble_jaspr`: `WiredButton`, `WiredBox`, and `WiredCard` draw rounded rectangles like the Flutter widgets (`InkShape.roundedRectangle` with `InkCanvas.radius`), and `WiredBox` pads `0.8rem 1.25rem` so content keeps 8 pixels from the ink.

- **Draw multi-colour scenes with `WiredSketch.layers`.** Sites built with `skribble_jaspr` drew each doodle as its own `WiredSketch`, one shape and one ink colour per `<svg>`, so a small illustration meant stacking positioned sketches or hand-writing SVG paths. `WiredSketch.layers` draws several `SketchLayer` shapes (rectangle, ellipse, line, polygon, curve) in one `<svg>`, bottom first. Each layer is a `<g class="skribble-sketch-layer">` with its own `color`, `fill`, `fillStyle`, `seed`, `roughness`, and `classes`, so `skribble-wash-1` to `skribble-wash-6` colour-code it from the stylesheet. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #299](https://github.com/openbudgetfun/skribble/pull/299)

## [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.1) (2026-11-25)

### Features

#### Vivid colourways and lively motion by default

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #283](https://github.com/openbudgetfun/skribble/pull/283)

skribble now looks like a sticker book out of the box instead of a pencil sketch on grey paper, and the docs and agent instructions steer people and coding agents toward colour and motion rather than safe, muted designs.

**Colour.** `WiredColorway` (`sunny`, `berry`, `ocean`, `citrus`, and the calm `quiet`) and `WiredThemeData.colorway(...)` build light and dark themes from a set of vivid washes added to `WiredPalette` (`sunshine`, `tomato`, `tangerine`, `sky`, `aqua`, `mint`, `lime`, `bubblegum`, `grape`, `cobalt`, `cherry`, `cherryGlow`). Every wash keeps 4.5:1 contrast with plum ink and night text. `WiredThemeData` gains `accentColor` and `accents`, with `accentAt(index)` for colour-coding content, and `onColor`, `onMarkerColor`, `onAccentColor`, and `inkOn` for labels on a wash. `cuddly()` is the sunny colourway.

The defaults change: the marker is `sunshine` (was `lilac`), errors use `cherry`, `WiredFilledButton`, `WiredFloatingActionButton`, and `WiredBadge` fill with the accent (tomato), and selected choice and filter chips are coloured in with the marker instead of solid ink. Selected navigation, segmented, toggle, and stepper items use `onMarkerColor`. Pass `WiredThemeData.colorway(WiredColorway.quiet)` to keep the earlier lilac look. `WiredCard` takes a `color` and inks its content to match. The Material bridge maps `accentColor` to and from `ColorScheme.tertiary`.

**Motion.** `WiredEntrance` springs a child in while its ink draws on, `WiredEntrance.staggered` and `WiredCascade` bring lists and columns in one after another, `WiredBoil` gives focal drawings the wriggle of hand-drawn animation, `WiredHighlight` swipes a marker or underline behind words, and `WiredCurves` (`springy`, `snappy`, `bouncy`, `pen`) and `WiredSpringCurve` time your own animations. All of it settles at once when `WiredMotion` is off or the platform asks for reduced motion.

**Web.** `skribble_jaspr`'s stylesheet uses the sunny colours, adds `--skribble-marker`, `--skribble-on-marker`, and six `--skribble-wash-*` properties with matching `skribble-wash-1` to `skribble-wash-6` classes, and adds the `skribble-draw`, `skribble-pop`, and `skribble-lift` motion classes, all behind `prefers-reduced-motion: no-preference`. Stroked paths carry `pathLength="1"` so they can draw on.

The new [Vivid and alive](https://openbudgetfun.github.io/skribble/guides/vivid-design) guide holds the design rules, shared with `AGENTS.md` and the agents reference page.

### Fixes

#### Smaller SVG path data for server-rendered sketches

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #290](https://github.com/openbudgetfun/skribble/pull/290)

`compactSvgPath` rewrites SVG path data in its smallest equivalent form: relative commands, implicit command repeats, no leading zeros, and no separator where a minus sign or second decimal point already starts the next number. It rounds absolute coordinates to the precision you ask for (one decimal by default) and writes the deltas in whole units of that precision, so a long path never drifts. Every path command is understood, including arcs with packed flags; data it cannot parse comes back unchanged.

`RoughSvg.compact()` applies it to all three groups. At its default of two decimals it draws exactly the shape `RoughSvg.fromDrawable` writes, in about a fifth fewer bytes.

`skribble_jaspr` components now write compact path data in every ink overlay, with no change to what they draw.

## [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.0) (2026-11-07)

### Features

#### Add hand-drawn Jaspr components that render with zero client JavaScript

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #247](https://github.com/openbudgetfun/skribble/pull/247)

The new `skribble_jaspr` package brings skribble to Jaspr sites. `WiredBox`, `WiredCard`, `WiredCircle`, `WiredButton`, `WiredHighlight`, `WiredDivider`, and `WiredSketch` draw their rough ink on the server into inline SVG, so static and server-rendered pages ship no drawing JavaScript and the same `seed` always produces the same markup.

Each overlay stretches to its element with `preserveAspectRatio="none"` and keeps strokes crisp with `vector-effect="non-scaling-stroke"`. The `skribbleCss` stylesheet themes everything through CSS custom properties (`--skribble-ink`, `--skribble-paper`, `--skribble-accent`, `--skribble-stroke-width`, `--skribble-font`), switches palettes for dark mode, draws a dashed keyboard focus ring, and adds a hover tilt and two-frame "line boil" on buttons that stop under `prefers-reduced-motion`. Ink is decorative and hidden from assistive technology; buttons and links keep native semantics.

#### Noto Sketch is the default lettering outside Flutter too

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #263](https://github.com/openbudgetfun/skribble/pull/263)

`skribbleCss` now lists `SkribbleNotoSketch` first in `--skribble-font`, then a locally installed "Skribble Noto Sketch", then the previous Recursive `Skribble` family, so pages that self-host only the old font keep working. Self-host `SkribbleNotoSketch-Regular.ttf` from `skribble_font_noto_sketch` to use the default.

`WiredLoadingScreen`, `WiredCupertinoPicker`, and `WiredCupertinoDatePicker` now pass the theme's `fontFamilyFallback` through with the qualified family, so kit scripts such as Japanese or Korean render in Noto Sketch there as well. The design kit exported by `packages/skribble/tool/design_kit.dart` includes the three Skribble Noto faces, with Noto Sketch marked as the default.

### Fixes

#### Cached rough geometry, per-widget seeds, a shipped refresh indicator

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #271](https://github.com/openbudgetfun/skribble/pull/271)

##### Performance, held by regression gates

Every shape painter (`WiredRectangleBase`, `WiredCircleBase`, `WiredLineBase`, `WiredRoundedRectangleBase`, `WiredInvertedTriangleBase`) now has a const constructor and value equality, so the 128 call sites that build painters inline in `build` reuse their prepared rough geometry across ancestor rebuilds instead of re-running the generator, filler, and ink sampler. `WiredToggle`'s 250 ms thumb travel animates inside an `AnimatedBuilder` around a prebuilt child: a tick repositions the thumb and regenerates nothing. Icons whose `WiredSvgIconData` is built at runtime compare structurally, so they hit the icon painter cache that only const glyphs hit before. Loaders and skeletons stopped allocating `Paint` objects on every frame.

`package:skribble/testing.dart` ships `RoughGenerationCounter` and icon-cache stats so widget tests can pin all of this: rebuilding with an equal painter, a stable seed, or a runtime-equal icon must not move the counter, and a toggle animation must hold it flat. Those gates live in `test/perf/`.

##### Per-widget seeds

Same-sized shapes of the same kind drew identical wobbles — a column of cards read as photocopies. `WiredCard`, `WiredChip`, `WiredChoiceChip`, `WiredBadge`, `WiredInput`, `WiredToggle`, `WiredRadio`, and `WiredOutlinedButton` now take a `seed` (null keeps the theme's), and `WiredCanvas` derives a memoised seeded config from it.

##### WiredInput grows the common TextField surface

`enabled`, `keyboardType`, `textInputAction`, `inputFormatters`, `onSubmitted`, `maxLength`, `autofocus`, `prefix`/`suffix`, `prefixIcon`/`suffixIcon`, and `errorText` (which draws the ink and the message in the new `WiredThemeData.errorColor`); the doc comment no longer overstates the surface.

##### Callbacks follow the framework convention

`WiredRadio.onChanged` is now an optional `ValueChanged<T?>` — null disables the radio — and `WiredToggle` takes `onChanged`; the boolean-returning `onChange` is deprecated but keeps its veto semantics for one migration window.

##### WiredRefreshIndicator ships

Exported, tested, and documented. `WiredCustomRefreshIndicator` clears its spinner when a refresh fails (it wedged forever before), no longer announces its label twice, and `WiredContextMenu` ignores a long press that arrives after unmounting instead of throwing.

##### Engine types stop lying about null

`OpSet`, `Drawable`, `EllipseParams`, `EllipseResult`, `ComputedEllipsePoints`, and `Edge` have required, non-nullable fields (breaking in the pre-1.0 sense), and a filler built without a configuration owns a fresh default random stream instead of advancing one shared global stream — identical calls now draw identically regardless of construction order. The Dart-to-JS parity fixtures are unchanged.

- **Circle and marker highlights cover their whole word under an `svg` reset.** Many sites reset `svg { max-width: 100% }`. That capped the ink of a `WiredHighlight` at the width of its text, so a circle was drawn to the left of its word and a marker stopped short of the last letter. `skribbleCss` now gives every ink overlay `max-width: none`, so highlights keep their margin around the text whatever the page's own resets. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #257](https://github.com/openbudgetfun/skribble/pull/257)

#### Jaspr components keep their attributes, respect reduced motion, and give content room

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- **Reduced motion is honoured.** The button's line boil kept running under `prefers-reduced-motion: reduce`, because the reduce rule had lower specificity than the hover rule. All hover and press motion now sits behind `prefers-reduced-motion: no-preference`, and disabled or `aria-disabled="true"` buttons and links stay still.
- **No repeated attributes.** A `class` or `style` entry in `WiredBox`, `WiredCircle`, or `WiredButton` `attributes` rendered a second `class` or `style` attribute, which browsers ignore, so the caller's classes and styles were lost. They are now merged with the component's own.
- **CSS values cannot inject declarations.** `fill` and `color` values containing `;`, `{`, or `}` now fail the build with an `ArgumentError` instead of adding declarations to the inline style.
- **Room for the ink.** `WiredBox` now pads its content `0.75rem 1.25rem` through a zero-specificity `:where(.skribble-box)` rule, and `WiredButton` pads `0.7em 1.3em` (was `0.55em`), so content keeps at least 8px above and below and 12px beside the drawn line.
- **Forced colours.** Under `forced-colors: active` the ink uses system colours and solid fills are dropped, so forced text never lands on the accent fill.
- Adds a runnable `example/main.dart`.
