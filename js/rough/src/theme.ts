/**
 * skribble's colours for the web and React Native: the same colourways,
 * tints, and outlines as the Flutter widgets, ready to hand to a sketch.
 *
 * {@link skribbleTheme} resolves one colourway by day or by night. Its
 * {@link SkribbleTheme.surface}, {@link SkribbleTheme.control}, and
 * {@link SkribbleTheme.action} return sketch options, so a drawing is inked
 * and filled as skribble inks a card, a field, or its one loud button:
 *
 * ```js
 * const theme = skribbleTheme();
 * const card = sketch(
 *   { type: "roundedRectangle", x: 4, y: 4, width: 192, height: 92, radius: theme.radii.card },
 *   { seed: 7, ...theme.surface(theme.accentAt(0)) },
 * );
 * ```
 *
 * Import it from `@skribble.dev/rough/theme`, so bundles that bring colours of
 * their own leave it out.
 *
 * @packageDocumentation
 */
import type { SketchOptions } from "./sketch.js";
import { colorways, outline, palette, pen, radii, tint } from "./tokens.js";

/** skribble's named colours, as `#rrggbb`. */
export const skribblePalette = palette;

/** The name of a colourway. `sunny` is the default; `quiet` is the muted one. */
export type SkribbleColorway = keyof typeof colorways;

/** Whether a theme is drawn on white paper or on indigo night. */
export type SkribbleAppearance = "light" | "dark";

/** What {@link skribbleTheme} resolves. */
export interface SkribbleThemeOptions {
  /** Which colours to draw with. Defaults to `"sunny"`. */
  colorway?: SkribbleColorway;
  /** The page they are drawn on. Defaults to `"light"`. */
  appearance?: SkribbleAppearance;
}

/** One colourway on one paper. Every colour is `#rrggbb`. */
export interface SkribbleTheme {
  /** Which colourway this is. */
  readonly colorway: SkribbleColorway;
  /** Which paper it is on. */
  readonly appearance: SkribbleAppearance;
  /** Outlines and running text. */
  readonly ink: string;
  /** Secondary text, 4.5:1 on {@link paper}. */
  readonly mutedInk: string;
  /** The page. */
  readonly paper: string;
  /** Marks what is selected. */
  readonly marker: string;
  /** Fills the one loud action on a screen. */
  readonly accent: string;
  /** Fills what is switched on: checks, switches, sliders, progress. */
  readonly active: string;
  /** The colours that tell cards, chips, tags, and series apart. */
  readonly washes: readonly string[];
  /** Corner radii in pixels: `button`, `card`, `input`, `checkbox`, `box`. */
  readonly radii: typeof radii;
  /** The wash for item `index`, starting again after the last. */
  accentAt(index: number): string;
  /** A soft tint of {@link accentAt} for a page section, panel, or banner. */
  tintAt(index: number): string;
  /** A soft tint of any colour, for a large surface on this paper. */
  tint(wash: string): string;
  /** The colour for a label or an icon on `background`. */
  onColor(background: string): string;
  /** Sketch options for a card or a panel, on `wash` or on bare paper. */
  surface(wash?: string): SketchOptions;
  /** Sketch options for an idle field or a secondary button. */
  control(): SketchOptions;
  /** Sketch options for a primary action, or anything switched on. */
  action(wash?: string): SketchOptions;
}

type Oklab = readonly [lightness: number, a: number, b: number];

function channels(color: string): [number, number, number] {
  const digits = /^#([0-9a-f]{3}|[0-9a-f]{6})$/i.exec(color)?.[1];
  if (!digits) throw new TypeError(`Expected a #rgb or #rrggbb colour, got "${color}".`);
  const pairs = digits.length === 3 ? [...digits].map((digit) => digit + digit) : (digits.match(/../g) ?? []);
  const [red = 0, green = 0, blue = 0] = pairs.map((pair) => {
    const value = parseInt(pair, 16) / 255;
    return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4;
  });
  return [red, green, blue];
}

function toOklab(color: string): Oklab {
  const [r, g, b] = channels(color);
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [
    0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
  ];
}

function fromOklab([lightness, a, b]: Oklab): string {
  const l = (lightness + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (lightness - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (lightness - 0.0894841775 * a - 1.291485548 * b) ** 3;
  return `#${[
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
  ]
    .map((linear) => {
      const value = linear <= 0.0031308 ? 12.92 * linear : 1.055 * linear ** (1 / 2.4) - 0.055;
      return Math.round(Math.min(1, Math.max(0, value)) * 255)
        .toString(16)
        .padStart(2, "0");
    })
    .join("")}`;
}

function luminance(color: string): number {
  const [red, green, blue] = channels(color);
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
}

function contrast(first: string, second: string): number {
  const [dark = 0, light = 0] = [luminance(first), luminance(second)].sort((a, b) => a - b);
  return (light + 0.05) / (dark + 0.05);
}

/**
 * `amount` of `color`, from 0 to 1, mixed into `base` in OKLab: the colour
 * CSS gives `color-mix(in oklab, color amount, base)`, as `#rrggbb`.
 */
export function mixColors(color: string, base: string, amount: number): string {
  const share = Math.min(1, Math.max(0, amount || 0));
  const [from, to] = [toOklab(base), toOklab(color)];
  return fromOklab([
    from[0] + (to[0] - from[0]) * share,
    from[1] + (to[1] - from[1]) * share,
    from[2] + (to[2] - from[2]) * share,
  ]);
}

/**
 * A tint of `wash` for a large surface on night paper. A plain mix goes grey
 * there, and a warm one olive, so its colour is lifted, and yellows and
 * oranges turn to the indigo and berry of an evening sky.
 */
function nightTint(wash: string, night: string): string {
  const [from, to] = [toOklab(night), toOklab(wash)];
  const lightness = from[0] + (to[0] - from[0]) * tint.nightAmount;
  const chroma = Math.hypot(to[1], to[2]);
  const hue = ((Math.atan2(to[2], to[1]) * 180) / Math.PI + 360) % 360;
  if (hue >= tint.warmHueMin && hue <= tint.warmHueMax && chroma > tint.warmChromaMin) {
    const turned = ((tint.warmHueTo - Math.max(0, hue - tint.warmHueFrom) * tint.warmHueScale) * Math.PI) / 180;
    // A pastel stays gentle, but not so faint that a peach comes out brown.
    const strength = Math.max(
      Math.min(1, chroma / tint.warmChromaDivisor),
      tint.warmPastelStrength * Math.min(1, chroma / tint.warmPastelChroma),
    );
    const evening = tint.warmChroma * strength;
    return fromOklab([
      lightness + tint.warmLightnessLift * strength,
      evening * Math.cos(turned),
      evening * Math.sin(turned),
    ]);
  }
  return fromOklab([
    lightness,
    (from[1] + (to[1] - from[1]) * tint.nightAmount) * tint.nightLift,
    (from[2] + (to[2] - from[2]) * tint.nightAmount) * tint.nightLift,
  ]);
}

/**
 * Resolves a colourway on white paper, or on indigo night with
 * `appearance: "dark"`. Follow the reader's setting with
 * `matchMedia("(prefers-color-scheme: dark)")`, or React Native's
 * `useColorScheme()`.
 */
export function skribbleTheme({
  colorway = "sunny",
  appearance = "light",
}: SkribbleThemeOptions = {}): SkribbleTheme {
  const night = appearance === "dark";
  const { marker, accent, active, washes } = colorways[colorway][appearance];
  const paper = night ? palette.night : palette.paper;
  const ink = night ? palette.paper : palette.ink;

  const accentAt = (index: number): string => washes[((index % washes.length) + washes.length) % washes.length] ?? accent;
  const tintOf = (wash: string): string => (night ? nightTint(wash, paper) : mixColors(wash, paper, tint.amount));
  const onColor = (background: string): string =>
    contrast(background, ink) >= contrast(background, paper) ? ink : paper;

  return {
    colorway,
    appearance,
    ink,
    mutedInk: night ? palette.mutedPaper : palette.mutedInk,
    paper,
    marker,
    accent,
    active,
    washes,
    radii,
    accentAt,
    tintAt: (index) => tintOf(accentAt(index)),
    tint: tintOf,
    onColor,
    // On night paper a coloured surface keeps a light rim: a dark one would
    // melt into the page.
    surface: (wash = paper) => ({
      fill: wash,
      fillStyle: "solid",
      stroke: mixColors(night ? ink : onColor(wash), wash, outline.surface),
      strokeWidth: pen.full * pen.surface,
    }),
    control: () => ({
      fill: paper,
      fillStyle: "solid",
      stroke: mixColors(ink, paper, outline.control),
      strokeWidth: pen.full * pen.control,
    }),
    action: (wash = accent) => ({
      fill: wash,
      fillStyle: "solid",
      stroke: ink,
      strokeWidth: pen.full,
    }),
  };
}
