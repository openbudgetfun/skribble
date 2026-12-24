// Generated from design/tokens.json by
// tool/sync_design_tokens.dart. Do not edit by hand.

/** The full pen, and what a surface and a control take of it. */
export const pen = {
  full: 2,
  surface: 0.5,
  control: 0.75,
} as const;

/** How much ink each softened outline keeps. */
export const outline = {
  surface: 0.46,
  control: 0.7,
  outlinedButton: 0.85,
  disabled: 0.46,
} as const;

/** How a large surface takes a tint, by day and by night. */
export const tint = {
  amount: 0.38,
  nightAmount: 0.24,
  nightLift: 1.8,
  warmHueMin: 20,
  warmHueMax: 140,
  warmChromaMin: 0.02,
  warmHueFrom: 58,
  warmHueTo: 354,
  warmHueScale: 1.65,
  warmChromaDivisor: 0.17,
  warmPastelStrength: 0.6,
  warmPastelChroma: 0.055,
  warmChroma: 0.142,
  warmLightnessLift: 0,
} as const;

/** Corner radii, in pixels. */
export const radii = {
  button: 10,
  card: 16,
  input: 12,
  checkbox: 6,
  box: 12,
} as const;

/** skribble's named colours. */
export const palette = {
  paper: "#ffffff",
  night: "#181232",
  ink: "#2a1a40",
  nightFace: "#7b52d6",
  lilac: "#d6c8f8",
  peach: "#fbcfbb",
  sage: "#b2dfa7",
  butter: "#f9e294",
  mutedInk: "#6c5984",
  mutedPaper: "#bcb1d3",
  dusk: "#413362",
  coral: "#e87960",
  blush: "#f59c9c",
  sunshine: "#fadb2c",
  tomato: "#fb6a50",
  tangerine: "#fca35a",
  sky: "#60ccfc",
  aqua: "#4fe2ee",
  mint: "#2feda1",
  lime: "#b8ee4c",
  bubblegum: "#fc7eb3",
  magenta: "#f857c0",
  grape: "#a879fa",
  cobalt: "#5497fa",
  cherry: "#cf1748",
  cherryGlow: "#fb7188",
} as const;

/** The roles each colourway gives those colours. */
export const colorways = {
  sunny: {
    light: {
      marker: palette.sunshine,
      accent: palette.tomato,
      active: palette.sky,
      washes: [
        palette.bubblegum,
        palette.sky,
        palette.sunshine,
        palette.mint,
        palette.grape,
        palette.tangerine,
      ],
    },
    dark: {
      marker: palette.sunshine,
      accent: palette.tomato,
      active: palette.sky,
      washes: [
        palette.bubblegum,
        palette.sky,
        palette.sunshine,
        palette.mint,
        palette.grape,
        palette.tangerine,
      ],
    },
  },
  berry: {
    light: {
      marker: palette.bubblegum,
      accent: palette.grape,
      active: palette.aqua,
      washes: [
        palette.magenta,
        palette.tangerine,
        palette.aqua,
        palette.sunshine,
        palette.mint,
        palette.grape,
      ],
    },
    dark: {
      marker: palette.bubblegum,
      accent: palette.grape,
      active: palette.aqua,
      washes: [
        palette.magenta,
        palette.tangerine,
        palette.aqua,
        palette.sunshine,
        palette.mint,
        palette.grape,
      ],
    },
  },
  ocean: {
    light: {
      marker: palette.aqua,
      accent: palette.cobalt,
      active: palette.mint,
      washes: [
        palette.aqua,
        palette.mint,
        palette.tangerine,
        palette.sunshine,
        palette.grape,
        palette.cobalt,
      ],
    },
    dark: {
      marker: palette.aqua,
      accent: palette.cobalt,
      active: palette.mint,
      washes: [
        palette.aqua,
        palette.mint,
        palette.tangerine,
        palette.sunshine,
        palette.grape,
        palette.cobalt,
      ],
    },
  },
  citrus: {
    light: {
      marker: palette.lime,
      accent: palette.tangerine,
      active: palette.magenta,
      washes: [
        palette.lime,
        palette.bubblegum,
        palette.sunshine,
        palette.sky,
        palette.mint,
        palette.tangerine,
      ],
    },
    dark: {
      marker: palette.lime,
      accent: palette.tangerine,
      active: palette.magenta,
      washes: [
        palette.lime,
        palette.bubblegum,
        palette.sunshine,
        palette.sky,
        palette.mint,
        palette.tangerine,
      ],
    },
  },
  quiet: {
    light: {
      marker: palette.lilac,
      accent: palette.peach,
      active: palette.sage,
      washes: [
        palette.lilac,
        palette.sage,
        palette.butter,
        palette.peach,
      ],
    },
    dark: {
      marker: palette.lilac,
      accent: palette.peach,
      active: palette.sage,
      washes: [
        palette.lilac,
        palette.sage,
        palette.butter,
        palette.peach,
      ],
    },
  },
} as const;
