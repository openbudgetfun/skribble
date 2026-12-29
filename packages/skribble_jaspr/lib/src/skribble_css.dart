import 'package:skribble_jaspr/src/design_tokens.g.dart';
import 'package:skribble_jaspr/src/meadow_css.dart';
import 'package:skribble_jaspr/src/skribble_head.dart'
    show SkribbleFonts, SkribbleHead;
import 'package:skribble_jaspr/src/web_font.g.dart';

/// How much of the pen's width an outline's second pass keeps.
const double _kRepeat = 0.5;

/// The base stylesheet for skribble's Jaspr components.
///
/// Put it on every page that renders wired components, either inline or as
/// a file. [SkribbleHead] inlines it together with the lettering:
///
/// ```dart
/// Document(
///   head: [const SkribbleHead()],
///   body: App(),
/// )
/// ```
///
/// It positions the SVG ink behind each component, pads content clear of
/// the ink, maps the ink to theme custom properties, and adds hover, focus,
/// reduced-motion, and forced-colors behaviour. Hover and press motion only
/// runs under `prefers-reduced-motion: no-preference`.
/// Theme a page, or any subtree, by overriding the properties:
///
/// | Property                  | Used for                                   |
/// | ------------------------- | ------------------------------------------ |
/// | `--skribble-ink`          | Outlines, pen highlights, button labels    |
/// | `--skribble-muted-ink`    | Disabled button labels                     |
/// | `--skribble-paper`        | The `.skribble-page` background            |
/// | `--skribble-accent`       | Default fills and primary buttons          |
/// | `--skribble-on-accent`    | Text on accent fills                       |
/// | `--skribble-marker`       | Marker highlights                          |
/// | `--skribble-on-marker`    | Text on a marker highlight                 |
/// | `--skribble-active`       | Switched-on and filled controls            |
/// | `--skribble-wash-1` … `6` | Vivid washes for colour-coding content     |
/// | `--skribble-on-wash`      | Text on a solid wash                       |
/// | `--skribble-tint-amount`  | How much wash the `skribble-tint-*` classes mix in by day (38%) |
/// | `--skribble-night-tint-amount` | How much wash they mix into night paper (24%) |
/// | `--skribble-night-tint-lift` | Night tint chroma lift (1.8)                 |
/// | `--skribble-stroke-width` | Full pen for primary actions and focus                |
/// | `--skribble-font`         | Button labels and `.skribble-page`         |
///
/// Components also read `--skribble-fill` (set by their `fill` argument)
/// and `--skribble-highlight` (set by `WiredHighlight.color`). The classes
/// `skribble-wash-1` to `skribble-wash-6` set `--skribble-fill` to one of
/// the washes, so `WiredBox(fillStyle: RoughFillStyle.solid, classes:
/// 'skribble-wash-3', ...)` colour-codes a box, and text inside a solid
/// wash turns to `--skribble-on-wash`. The classes `skribble-tint-1` to
/// `skribble-tint-6` give any element a soft tint of a wash as its
/// background, for sections and panels that carry colour without shouting.
/// By day they mix 38% of the wash into the paper; on night paper they mix
/// 24%, lift the chroma 1.8 times, and turn warm washes to the evening sky
/// (a deep indigo for sunshine, a berry red for tangerine),
/// matching Flutter's `WiredPalette.nightTint`.
///
/// The defaults are skribble's sunny colourway: indigo ink on clean paper,
/// a tomato accent, a highlighter-yellow marker, a sky-blue active colour,
/// and bubblegum, sky, sunshine, mint, grape, and tangerine washes. Every
/// wash reads with indigo or night text.
///
/// The stylesheet uses modern CSS colour: each colour is an sRGB hex value
/// that every browser understands, upgraded to a wider-gamut `oklch()`
/// colour on Display P3 screens (`@media (color-gamut: p3)`), so the washes
/// glow as brightly as the screen allows. Light and dark values are paired
/// with `light-dark()`, so setting `color-scheme: light` or `dark` on any
/// element pins its subtree to that appearance; browsers without
/// `light-dark()` follow `prefers-color-scheme`. Tints are mixed with
/// `color-mix(in oklab, …)`, the same mix as Flutter's `theme.tintAt`.
///
/// Motion classes, which all stay still under `prefers-reduced-motion: reduce`:
///
/// | Class               | Effect                                                   |
/// | ------------------- | -------------------------------------------------------- |
/// | `skribble-draw`     | Outlines and hatching inside draw on with the pen, fills fade in, and highlights swipe in |
/// | `skribble-pop`      | Springs up into place, small and tilted, like a sticker   |
/// | `skribble-lift`     | Lifts and tilts on hover with a spring                   |
///
/// Notebook uses fine card and divider
/// outlines, medium secondary actions and a separate solid focus ring.
/// `WiredGuide` adds a brief wing beat or a scroll-linked pen stroke.
///
/// Stagger `skribble-draw` and `skribble-pop` with an inline `--i` (the
/// item's index, times 70ms) or `--skribble-delay`. Add the classes when
/// an element scrolls into view to play them there. Defaults are
/// declared with `:where(:root)`, so any rule of yours overrides them, and
/// switch to a dark palette under `prefers-color-scheme: dark`.
///
/// The stylesheet downloads no fonts. It declares `SkribbleNoto Fallback`,
/// a local Arial (or Helvetica, Liberation Sans, or Roboto) scaled to take
/// up exactly the room skribble Noto does, so text never moves when the
/// lettering arrives. Add [SkribbleFonts] (or use [SkribbleHead], which
/// includes this stylesheet) to letter the first frame by hand. A locally
/// installed "Skribble Noto" comes before the fallback.
const String skribbleCss =
    '''
$kSkribbleFontFallbackCss

:where(:root) {
  color-scheme: light dark;
  --skribble-ink: $kSkribbleInk;
  --skribble-muted-ink: $kSkribbleMutedInk;
  --skribble-paper: $kSkribblePaper;
  --skribble-accent: $kSkribbleAccent;
  --skribble-on-accent: $kSkribbleInk;
  --skribble-marker: $kSkribbleMarker;
  --skribble-on-marker: $kSkribbleInk;
  --skribble-active: $kSkribbleActive;
  --skribble-wash-1: $kSkribbleWash1;
  --skribble-wash-2: $kSkribbleWash2;
  --skribble-wash-3: $kSkribbleWash3;
  --skribble-wash-4: $kSkribbleWash4;
  --skribble-wash-5: $kSkribbleWash5;
  --skribble-wash-6: $kSkribbleWash6;
  --skribble-on-wash: $kSkribbleInk;
  --skribble-wash-paper: var(--skribble-paper);
  --skribble-tint-amount: $kSkribbleTintAmount;
  --skribble-night-tint-amount: $kSkribbleNightTintAmount;
  --skribble-night-tint-lift: $kSkribbleNightTintLift;
  --skribble-night-tint-1: $kSkribbleNightTint1;
  --skribble-night-tint-2: $kSkribbleNightTint2;
  --skribble-night-tint-3: $kSkribbleNightTint3;
  --skribble-night-tint-4: $kSkribbleNightTint4;
  --skribble-night-tint-5: $kSkribbleNightTint5;
  --skribble-night-tint-6: $kSkribbleNightTint6;
  --skribble-stroke-width: $kSkribbleStrokeWidthCss;
  --skribble-font: "$kSkribbleFontFamily", "Skribble Noto", "$kSkribbleFontFallbackFamily", system-ui, sans-serif;
}

/* Browsers without light-dark() switch on the system appearance. */
@media (prefers-color-scheme: dark) {
  :where(:root) {
    --skribble-ink: $kSkribblePaper;
    --skribble-muted-ink: $kSkribbleMutedPaper;
    --skribble-paper: $kSkribbleNight;
    --skribble-on-accent: $kSkribbleNight;
    --skribble-on-marker: $kSkribbleNight;
    --skribble-on-wash: $kSkribbleNight;
    --skribble-wash-paper: var(--skribble-ink);
  }
}

/* light-dark() follows color-scheme, so `color-scheme: dark` on any element
   pins its subtree to night paper whatever the system says. */
@supports (color: light-dark(#000, #fff)) {
  :where(:root) {
    --skribble-ink: light-dark($kSkribbleInk, $kSkribblePaper);
    --skribble-muted-ink: light-dark($kSkribbleMutedInk, $kSkribbleMutedPaper);
    --skribble-paper: light-dark($kSkribblePaper, $kSkribbleNight);
    --skribble-on-accent: light-dark($kSkribbleInk, $kSkribbleNight);
    --skribble-on-marker: light-dark($kSkribbleInk, $kSkribbleNight);
    --skribble-on-wash: light-dark($kSkribbleInk, $kSkribbleNight);
    --skribble-wash-paper: light-dark(var(--skribble-paper), var(--skribble-ink));
  }
}

/* On wide-gamut screens every vivid colour reaches further into Display P3:
   the same lightness and hue as the hex value, with more chroma. */
@media (color-gamut: p3) {
  @supports (color: oklch(0% 0 0)) {
    :where(:root) {
      --skribble-accent: $kSkribbleAccentP3;
      --skribble-marker: $kSkribbleMarkerP3;
      --skribble-active: $kSkribbleActiveP3;
      --skribble-wash-1: $kSkribbleWash1P3;
      --skribble-wash-2: $kSkribbleWash2P3;
      --skribble-wash-3: $kSkribbleWash3P3;
      --skribble-wash-4: $kSkribbleWash4P3;
      --skribble-wash-5: $kSkribbleWash5P3;
      --skribble-wash-6: $kSkribbleWash6P3;
    }
  }
}

.skribble-page {
  background: var(--skribble-paper);
  color: var(--skribble-ink);
  font-family: var(--skribble-font);
}

.skribble-box,
.skribble-highlight,
.skribble-divider {
  position: relative;
  isolation: isolate;
}

/* Keep content at least 8px above and below and 12px beside the drawn
   line, which sits a few nominal units inside the box and wobbles. Cards,
   circles, and buttons set their own padding; :where() lets any rule of
   yours override this one. */
:where(.skribble-box) {
  padding: 0.8rem 1.25rem;
}

/* An absolutely positioned <svg> is a replaced element: it ignores
   left/right stretching, so every overlay states its width and height.
   Overlays such as the circle and marker are wider than their box, so a
   page reset like `svg { max-width: 100% }` must not cap them. */
.skribble-ink {
  position: absolute;
  inset: 0;
  z-index: -1;
  width: 100%;
  max-width: none;
  height: 100%;
  overflow: visible;
  pointer-events: none;
}

.skribble-ink-outline {
  stroke: var(--skribble-ink);
  stroke-width: var(--skribble-stroke-width);
}

/* The second pass of an outline is the lighter one, as the Flutter painter
   lays it down. */
.skribble-ink-outline.skribble-ink-repeat {
  stroke-width: calc(var(--skribble-stroke-width) * $_kRepeat);
}

.skribble-ink-hatch {
  stroke: var(--skribble-fill, var(--skribble-accent));
  stroke-width: calc(var(--skribble-stroke-width) * $kSkribblePenControl);
}

.skribble-ink-solid {
  fill: var(--skribble-fill, var(--skribble-accent));
}

.skribble-card {
  display: block;
  padding: 1.25rem 1.5rem;
}

.skribble-circle {
  box-sizing: border-box;
  /* As wide as one line of it is tall, so a lone digit sits in a circle. */
  min-width: calc(1lh + 2em);
  padding: 1em 1.25em;
  text-align: center;
}

.skribble-button {
  /* A link and a <button> measure the same. */
  box-sizing: border-box;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 0.5em;
  min-height: 2.75rem;
  margin: 0;
  padding: 0.75em 1.3em;
  border: 0;
  background: none;
  color: var(--skribble-ink);
  font: inherit;
  font-family: var(--skribble-font);
  font-size: 1rem;
  font-weight: 500;
  line-height: 1.2;
  text-decoration: none;
  /* Browsers expand an outline's radius by its offset and width, so 13px
     draws the line of the 2px focus ring 4px out with a 17px corner radius,
     like Flutter. The box itself has no painted background or border. */
  border-radius: 13px;
  cursor: pointer;
  /* What the fill turns while the button is held, and half way there under a
     mouse, like Flutter's `pressedColor`. A coloured fill deepens as if the
     marker went over it again. */
  --skribble-button-fill: var(--skribble-fill, var(--skribble-accent));
  --skribble-button-pressed: color-mix(in oklab, var(--skribble-button-fill) 94%, black);
  -webkit-tap-highlight-color: transparent;
}

/* Keep the button's full rectangular hit area clickable at the rounded
   corners the focus ring needs. */
.skribble-button::before {
  content: '';
  position: absolute;
  inset: 0;
}

.skribble-button--primary {
  color: var(--skribble-on-accent);
  font-weight: 600;
}

.skribble-button--secondary {
  font-weight: 500;
  /* Bare paper soaks up the active colour. */
  --skribble-button-fill: var(--skribble-paper);
  --skribble-button-pressed: color-mix(in oklab, var(--skribble-active) 50%, var(--skribble-paper));
}

/* Bare paper under a secondary action, so it stands off a tinted page. */
.skribble-button--secondary > .skribble-ink > .skribble-ink-solid {
  fill: var(--skribble-paper);
}

.skribble-button > .skribble-ink + .skribble-ink {
  visibility: hidden;
}

/* Mixing with black, or into night paper, dulls a colour, so browsers with
   relative colours put the chroma back. */
@supports (color: light-dark(oklch(from red l c h), red)) {
  .skribble-button {
    --skribble-button-pressed: oklch(from var(--skribble-button-fill) calc(l - 0.046) calc(c * 1.18) h);
  }

  .skribble-button--secondary {
    --skribble-button-pressed: light-dark(
      color-mix(in oklab, var(--skribble-active) 50%, var(--skribble-paper)),
      oklch(from color-mix(in oklab, var(--skribble-active) 42%, var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h)
    );
  }
}

@media (hover: hover) and (forced-colors: none) {
  .skribble-button:not(:disabled):not([aria-disabled="true"]):hover > .skribble-ink > .skribble-ink-solid {
    fill: color-mix(in oklab, var(--skribble-button-pressed), var(--skribble-button-fill));
  }
}

@media (forced-colors: none) {
  .skribble-button:not(:disabled):not([aria-disabled="true"]):active > .skribble-ink > .skribble-ink-solid {
    fill: var(--skribble-button-pressed);
  }
}

.skribble-button:disabled,
.skribble-button[aria-disabled="true"] {
  cursor: not-allowed;
}

/* Flutter's disabled recipe swaps colours instead of fading the whole
   control: a button gives up its wash or its paper, writes its label in the
   muted ink, and takes the disabled outline tone. */
.skribble-button:disabled > .skribble-ink > .skribble-ink-outline,
.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-outline {
  stroke: color-mix(in oklab, var(--skribble-ink) $kSkribbleOutlineDisabled, var(--skribble-paper));
}

.skribble-button:disabled,
.skribble-button[aria-disabled="true"] {
  color: var(--skribble-muted-ink);
}

.skribble-button:disabled > .skribble-ink > .skribble-ink-solid,
.skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-solid {
  fill: none;
}

.skribble-wobble > .skribble-ink {
  transform-origin: 50% 50%;
}

/* All motion lives behind no-preference, so prefers-reduced-motion: reduce
   stops it whatever the specificity of a page's own rules. Disabled
   buttons and links stay still. */
@media (prefers-reduced-motion: no-preference) {
  .skribble-wobble > .skribble-ink {
    transition: transform 0.18s ease-out;
  }

  .skribble-button > .skribble-ink > .skribble-ink-solid {
    transition: fill 0.18s ease-out;
  }

  .skribble-button:not(:disabled):not([aria-disabled="true"]):active > .skribble-ink,
  .skribble-button:not(:disabled):not([aria-disabled="true"]):active > .skribble-button__label {
    transform: translate(1px, 1px);
  }
}

@media (hover: hover) and (prefers-reduced-motion: no-preference) {
  .skribble-wobble:not(:disabled):not([aria-disabled="true"]):hover > .skribble-ink {
    transform: rotate(-1deg) scale(1.02);
  }

  .skribble-button:not(:disabled):not([aria-disabled="true"]):hover > .skribble-ink {
    animation: skribble-boil-a $kSkribbleDurationBoil steps(1, end);
  }

  .skribble-button:not(:disabled):not([aria-disabled="true"]):hover > .skribble-ink + .skribble-ink {
    animation-name: skribble-boil-b;
  }
}

/* Ink that draws itself on. Stroked paths carry pathLength="1", so one
   dash covers each; the hatching follows the outline, and solid fills and
   highlighter swipes land last. */
@media (prefers-reduced-motion: no-preference) {
  .skribble-draw .skribble-ink-outline,
  .skribble-draw .skribble-ink-hatch {
    stroke-dasharray: 1 1;
    stroke-dashoffset: 1;
    animation: skribble-draw $kSkribbleDurationDraw cubic-bezier(0.45, 0.05, 0.2, 1) forwards;
    animation-delay: calc(var(--i, 0) * $kSkribbleDurationStagger + var(--skribble-delay, 0s));
  }

  .skribble-draw .skribble-ink-hatch {
    animation-duration: 1.1s;
    animation-delay: calc(var(--i, 0) * $kSkribbleDurationStagger + var(--skribble-delay, 0s) + 0.25s);
  }

  .skribble-draw .skribble-ink-solid {
    opacity: 0;
    animation: skribble-ink-in 0.5s ease-out forwards;
    animation-delay: calc(var(--i, 0) * $kSkribbleDurationStagger + var(--skribble-delay, 0s) + 0.2s);
  }

  .skribble-draw .skribble-highlight > .skribble-ink,
  .skribble-highlight.skribble-draw > .skribble-ink {
    clip-path: inset(-20% 100% -20% 0);
    animation: skribble-swipe $kSkribbleDurationHighlight cubic-bezier(0.45, 0.05, 0.2, 1) forwards;
    animation-delay: calc(var(--i, 0) * $kSkribbleDurationStagger + var(--skribble-delay, 0s) + 0.3s);
  }

  .skribble-pop {
    animation: skribble-pop $kSkribbleDurationEntrance cubic-bezier(0.3, 1.4, 0.5, 1) both;
    animation: skribble-pop $kSkribbleDurationEntrance linear(0, 0.0314, 0.1111, 0.2202, 0.3438, 0.4702, 0.5911, 0.701, 0.7965, 0.8762, 0.94, 0.9887, 1.0238, 1.0473, 1.0611, 1.0673, 1.0676, 1.0639, 1.0574, 1.0495, 1.0409, 1.0324, 1.0244, 1.0174, 1.0113, 1.0064, 1.0025, 0.9996, 0.9976, 0.9963, 0.9956, 0.9954, 0.9958, 0.9969, 0.998, 0.999, 1) both;
    animation-delay: calc(var(--i, 0) * $kSkribbleDurationStagger + var(--skribble-delay, 0s));
  }

  .skribble-lift {
    transition: transform 0.6s linear(0, 0.0651, 0.2261, 0.4354, 0.6529, 0.8497, 1.0074, 1.1182, 1.1821, 1.2049, 1.1959, 1.1654, 1.1234, 1.0786, 1.0371, 1.0032, 0.9788, 0.9642, 0.9582, 0.9591, 0.9648, 0.9731, 0.9824, 0.991, 0.9983, 1.0037, 1.007, 1.0085, 1.0058, 1.0021, 0.9994, 0.9983, 0.9987, 1);
  }
}

@media (hover: hover) and (prefers-reduced-motion: no-preference) {
  .skribble-lift:not(:disabled):not([aria-disabled="true"]):hover {
    transform: translateY(-4px) rotate(-1deg);
  }
}

@keyframes skribble-draw {
  to { stroke-dashoffset: 0; }
}

@keyframes skribble-ink-in {
  to { opacity: 1; }
}

@keyframes skribble-swipe {
  to { clip-path: inset(-20% -5% -20% 0); }
}

@keyframes skribble-pop {
  from {
    opacity: 0;
    transform: translateY(18px) scale(0.92) rotate(-2deg);
  }
}

@keyframes skribble-boil-a {
  0% { visibility: visible; }
  50% { visibility: hidden; }
}

@keyframes skribble-boil-b {
  0% { visibility: hidden; }
  50% { visibility: visible; }
}

.skribble-highlight {
  display: inline-block;
  /* In loosely set text the ink keeps to the words, not to the line: the
     lettering is about this tall in Flutter. */
  line-height: min(1lh, 1.35em);
}

.skribble-highlight .skribble-ink-outline {
  stroke: var(--skribble-highlight, var(--skribble-ink));
}

/* An underline is an accent pen mark at twice the base pen by default, like
   Flutter's underline highlight; the other pen kinds stay in ink at the base
   pen. Flutter also floors the width at 8% of the highlight's height, which
   server-rendered CSS cannot measure here. */
.skribble-highlight--underline .skribble-ink-outline {
  stroke: var(--skribble-highlight, var(--skribble-accent));
  stroke-width: calc(var(--skribble-stroke-width) * 2);
}

/* Full strength: a translucent marker on night paper turns muddy. */
.skribble-highlight .skribble-ink-solid {
  fill: var(--skribble-highlight, var(--skribble-marker));
}

/* Along its lower edge a marker's ink lies double, a shade deeper, as
   Flutter's WiredHighlight draws it. */
.skribble-highlight--marker::after {
  content: '';
  position: absolute;
  inset: 80% 0.4em 6% 0.35em;
  z-index: -1;
  border-radius: 45% 55% 50% 50% / 60% 40% 60% 40%;
  background: var(--skribble-highlight, var(--skribble-marker));
  mix-blend-mode: multiply;
  opacity: 0.28;
  rotate: -0.4deg;
  pointer-events: none;
}

.skribble-highlight--underline > .skribble-ink {
  top: auto;
  bottom: calc(-0.1em - var(--skribble-stroke-width));
  height: 0.5em;
}

.skribble-highlight--strikethrough > .skribble-ink {
  top: calc(50% - 0.25em);
  z-index: 1;
  height: 0.5em;
}

.skribble-highlight--circle {
  /* The loop reaches 0.55em past the word, so neighbouring words keep
     clear of it. */
  margin-inline: 0.45em;
}

.skribble-highlight--circle > .skribble-ink {
  top: -0.35em;
  left: -0.55em;
  width: calc(100% + 1.1em);
  height: calc(100% + 0.7em);
}

.skribble-highlight--box {
  margin-inline: 0.55em;
}

.skribble-highlight--box > .skribble-ink {
  top: -0.14em;
  left: -0.5em;
  width: calc(100% + 1em);
  height: calc(100% + 0.28em);
}

.skribble-highlight--marker {
  color: var(--skribble-on-marker);
}

.skribble-wash-1 { --skribble-fill: var(--skribble-wash-1); }
.skribble-wash-2 { --skribble-fill: var(--skribble-wash-2); }
.skribble-wash-3 { --skribble-fill: var(--skribble-wash-3); }
.skribble-wash-4 { --skribble-fill: var(--skribble-wash-4); }
.skribble-wash-5 { --skribble-fill: var(--skribble-wash-5); }
.skribble-wash-6 { --skribble-fill: var(--skribble-wash-6); }

/* Text on a solid wash keeps 4.5:1 in both appearances. */
.skribble-box:has(> .skribble-ink > .skribble-ink-solid)[class*="skribble-wash-"] {
  color: var(--skribble-on-wash);
}

/* What is drawn on a wash swaps ink and paper by night, like Flutter's
   `inkOn`: dark lines, and white paper under a button. */
.skribble-box:has(> .skribble-ink > .skribble-ink-solid)[class*="skribble-wash-"] > :not(.skribble-ink) {
  --skribble-ink: var(--skribble-on-wash);
  --skribble-muted-ink: color-mix(in oklab, var(--skribble-on-wash) 72%, var(--skribble-fill));
  --skribble-paper: var(--skribble-wash-paper);
}

[class*="skribble-tint-"] {
  background-color: var(--skribble-tint);
}

/* A tint fills a box up to its drawn line, round corners and all. */
.skribble-box[class*="skribble-tint-"] {
  background-color: transparent;
}

.skribble-box[class*="skribble-tint-"]::before {
  content: '';
  position: absolute;
  inset: 3px;
  z-index: -2;
  border-radius: ${kSkribbleRadiusBox}px;
  background: var(--skribble-tint);
}

.skribble-card[class*="skribble-tint-"]::before {
  border-radius: ${kSkribbleRadiusCard}px;
}

.skribble-tint-1 { --skribble-tint: color-mix(in oklab, var(--skribble-wash-1) var(--skribble-tint-amount), var(--skribble-paper)); }
.skribble-tint-2 { --skribble-tint: color-mix(in oklab, var(--skribble-wash-2) var(--skribble-tint-amount), var(--skribble-paper)); }
.skribble-tint-3 { --skribble-tint: color-mix(in oklab, var(--skribble-wash-3) var(--skribble-tint-amount), var(--skribble-paper)); }
.skribble-tint-4 { --skribble-tint: color-mix(in oklab, var(--skribble-wash-4) var(--skribble-tint-amount), var(--skribble-paper)); }
.skribble-tint-5 { --skribble-tint: color-mix(in oklab, var(--skribble-wash-5) var(--skribble-tint-amount), var(--skribble-paper)); }
.skribble-tint-6 { --skribble-tint: color-mix(in oklab, var(--skribble-wash-6) var(--skribble-tint-amount), var(--skribble-paper)); }

/* Browsers without light-dark() switch night tints on the system
   appearance. The static values are Flutter's sunny nightTint results. */
@media (prefers-color-scheme: dark) {
  .skribble-tint-1 { --skribble-tint: var(--skribble-night-tint-1); }
  .skribble-tint-2 { --skribble-tint: var(--skribble-night-tint-2); }
  .skribble-tint-3 { --skribble-tint: var(--skribble-night-tint-3); }
  .skribble-tint-4 { --skribble-tint: var(--skribble-night-tint-4); }
  .skribble-tint-5 { --skribble-tint: var(--skribble-night-tint-5); }
  .skribble-tint-6 { --skribble-tint: var(--skribble-night-tint-6); }
}

/* With light-dark(), night tints follow color-scheme on any subtree, like
   the theme custom properties. */
@supports (color: light-dark(#000, #fff)) {
  .skribble-tint-1 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-1) var(--skribble-tint-amount), var(--skribble-paper)),
      var(--skribble-night-tint-1)
    );
  }
  .skribble-tint-2 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-2) var(--skribble-tint-amount), var(--skribble-paper)),
      var(--skribble-night-tint-2)
    );
  }
  .skribble-tint-3 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-3) var(--skribble-tint-amount), var(--skribble-paper)),
      var(--skribble-night-tint-3)
    );
  }
  .skribble-tint-4 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-4) var(--skribble-tint-amount), var(--skribble-paper)),
      var(--skribble-night-tint-4)
    );
  }
  .skribble-tint-5 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-5) var(--skribble-tint-amount), var(--skribble-paper)),
      var(--skribble-night-tint-5)
    );
  }
  .skribble-tint-6 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-6) var(--skribble-tint-amount), var(--skribble-paper)),
      var(--skribble-night-tint-6)
    );
  }
}

/* Compute night tints from the live washes: mix 24% into night paper and
   lift chroma 1.8 times, like Flutter's WiredPalette.nightTint. Warm washes
   (sunshine and tangerine) use the remapped evening colours in
   --skribble-night-tint-3 and --skribble-night-tint-6. */
@supports (color: light-dark(#000, #fff)) and (color: oklch(from red l c h)) {
  .skribble-tint-1 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-1) var(--skribble-tint-amount), var(--skribble-paper)),
      oklch(from color-mix(in oklab, var(--skribble-wash-1) var(--skribble-night-tint-amount), var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h)
    );
  }
  .skribble-tint-2 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-2) var(--skribble-tint-amount), var(--skribble-paper)),
      oklch(from color-mix(in oklab, var(--skribble-wash-2) var(--skribble-night-tint-amount), var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h)
    );
  }
  .skribble-tint-4 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-4) var(--skribble-tint-amount), var(--skribble-paper)),
      oklch(from color-mix(in oklab, var(--skribble-wash-4) var(--skribble-night-tint-amount), var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h)
    );
  }
  .skribble-tint-5 {
    --skribble-tint: light-dark(
      color-mix(in oklab, var(--skribble-wash-5) var(--skribble-tint-amount), var(--skribble-paper)),
      oklch(from color-mix(in oklab, var(--skribble-wash-5) var(--skribble-night-tint-amount), var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h)
    );
  }
}

.skribble-highlight--marker > .skribble-ink {
  top: 0;
  left: -0.25em;
  width: calc(100% + 0.5em);
  height: 100%;
}

.skribble-divider {
  display: block;
  height: 0.75rem;
  margin: 2rem 0;
}

.skribble-sketch {
  display: inline-block;
  max-width: 100%;
  height: auto;
  overflow: visible;
  vertical-align: middle;
}

/* Forced palettes such as Windows High Contrast repaint text but not SVG
   paint, which would leave forced text on the accent fill. Draw the ink in
   system colours instead. */
@media (forced-colors: active) {
  .skribble-ink-outline,
  .skribble-highlight .skribble-ink-outline {
    stroke: CanvasText;
  }

  .skribble-button .skribble-ink-outline {
    stroke: ButtonText;
  }

  .skribble-ink-hatch {
    stroke: GrayText;
  }

  .skribble-ink-solid {
    fill: none;
  }

  .skribble-highlight--marker {
    forced-color-adjust: none;
    color: HighlightText;
  }

  .skribble-highlight--marker .skribble-ink-solid {
    fill: Highlight;
    opacity: 1;
  }
}

/* Notebook keeps the original pen for primary actions. Only the direct
   overlay changes, so nested controls never inherit a card's faint ink. */
.skribble-divider > .skribble-ink > .skribble-ink-outline,
.skribble-card > .skribble-ink > .skribble-ink-outline {
  stroke-width: calc(var(--skribble-stroke-width) * $kSkribblePenSurface);
  stroke: color-mix(in oklab, var(--skribble-ink) $kSkribbleOutlineSurface, var(--skribble-paper));
}

.skribble-divider > .skribble-ink > .skribble-ink-repeat.skribble-ink-outline,
.skribble-card > .skribble-ink > .skribble-ink-repeat.skribble-ink-outline {
  stroke-width: calc(var(--skribble-stroke-width) * $kSkribblePenSurface * $_kRepeat);
}

/* Flutter colours a card in with its full pen, under the lighter outline. */
.skribble-card > .skribble-ink > .skribble-ink-hatch {
  stroke-width: var(--skribble-stroke-width);
}

/* A washed card softens its outline into its own wash, like Flutter's
   surfaceBorderColor(wash). The ink is dark by day and light by night, so a
   card glows on night paper instead of fraying into it. */
@supports selector(:has(*)) {
  .skribble-card:has(> .skribble-ink > :is(.skribble-ink-solid, .skribble-ink-hatch)) > .skribble-ink > .skribble-ink-outline {
    stroke: color-mix(in oklab, var(--skribble-ink) $kSkribbleOutlineSurface, var(--skribble-fill, var(--skribble-accent)));
  }
}

.skribble-button--secondary > .skribble-ink > .skribble-ink-outline {
  stroke-width: calc(var(--skribble-stroke-width) * $kSkribblePenControl);
  stroke: color-mix(in oklab, var(--skribble-ink) $kSkribbleOutlineOutlinedButton, var(--skribble-paper));
}

.skribble-button--secondary > .skribble-ink > .skribble-ink-repeat.skribble-ink-outline {
  stroke-width: calc(var(--skribble-stroke-width) * $kSkribblePenControl * $_kRepeat);
}

.skribble-button:focus-visible {
  outline: 2px solid var(--skribble-ink);
  outline-offset: 3px;
  /* The band of colour inside the line, then paper up to the button's own
     line, so the ring stays clean on a coloured card. */
  box-shadow: 0 0 0 4px var(--skribble-active), inset 0 0 0 3px var(--skribble-paper);
}

.skribble-button[aria-pressed="true"] > .skribble-ink > .skribble-ink-outline,
.skribble-button:focus-visible > .skribble-ink > .skribble-ink-outline {
  stroke-width: var(--skribble-stroke-width);
  stroke: var(--skribble-ink);
}

.skribble-button[aria-pressed="true"] > .skribble-ink > .skribble-ink-repeat.skribble-ink-outline,
.skribble-button:focus-visible > .skribble-ink > .skribble-ink-repeat.skribble-ink-outline {
  stroke-width: calc(var(--skribble-stroke-width) * $_kRepeat);
}

$kSkribbleMeadowCss
.skribble-guide {
  display: inline-block;
  vertical-align: middle;
  pointer-events: none;
  color: var(--skribble-ink);
}

.skribble-butterfly {
  overflow: visible;
  width: 2.5em;
  height: auto;
}

.skribble-trail {
  display: block;
  width: 2rem;
  height: 6rem;
  overflow: visible;
}

@media (prefers-reduced-motion: no-preference) {
  .skribble-butterfly:not(.skribble-guided) .skribble-wings {
    transform-origin: 50% 55%;
    animation: skribble-flap 0.28s ease-in-out 3;
  }

  @supports (animation-timeline: view()) and (view-timeline-name: --skribble-entry) and (animation-range: entry 0% cover 45%) {
    .skribble-trail {
      view-timeline-name: --skribble-entry;
    }

    .skribble-trail > path:first-child {
      stroke-dasharray: 1 1;
      animation: skribble-trace linear both;
      animation-timeline: --skribble-entry;
      animation-range: entry 0% cover 45%;
    }

    .skribble-trail > path:last-child {
      animation: skribble-reveal-arrow linear both;
      animation-timeline: --skribble-entry;
      animation-range: cover 41% cover 45%;
    }
  }
}

@keyframes skribble-flap {
  50% { transform: scaleX(0.42); }
}

@keyframes skribble-reveal-arrow {
  from { opacity: 0; }
  to { opacity: 1; }
}

@keyframes skribble-trace {
  from { stroke-dashoffset: 1; }
  to { stroke-dashoffset: 0; }
}

@media (forced-colors: active) {
  .skribble-card:has(> .skribble-ink > :is(.skribble-ink-solid, .skribble-ink-hatch)) > .skribble-ink > .skribble-ink-outline,
  .skribble-card > .skribble-ink > .skribble-ink-outline,
  .skribble-divider > .skribble-ink > .skribble-ink-outline {
    stroke: CanvasText;
  }

  .skribble-button--secondary > .skribble-ink > .skribble-ink-outline,
  .skribble-button[aria-pressed="true"] > .skribble-ink > .skribble-ink-outline,
  .skribble-button:focus-visible > .skribble-ink > .skribble-ink-outline {
    stroke: ButtonText;
  }

  .skribble-button:disabled,
  .skribble-button[aria-disabled="true"] {
    color: GrayText;
  }

  .skribble-button:disabled > .skribble-ink > .skribble-ink-outline,
  .skribble-button[aria-disabled="true"] > .skribble-ink > .skribble-ink-outline {
    stroke: GrayText;
  }
}
''';
