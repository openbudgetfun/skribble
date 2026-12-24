import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { sketch, toSvgString } from "../src/index.js";
import { mixColors, skribblePalette, skribbleTheme, type SkribbleAppearance, type SkribbleColorway } from "../src/theme.js";

interface Recipe {
  outline: string | null;
  outlineWidth: number;
  fill: string | null;
  radius: number;
  content: string | null;
}

interface Samples {
  tintAt: string[];
  mix: Record<string, string>;
  onColor: Record<string, string>;
}

/** What Flutter's widgets and theme draw, recorded for every platform. */
const parity = JSON.parse(readFileSync(new URL("../../../design/component-parity.json", import.meta.url), "utf8")) as {
  cases: Record<string, Record<SkribbleAppearance, Recipe>>;
  colorways: Record<string, Record<SkribbleAppearance, Samples>>;
};

const appearances: SkribbleAppearance[] = ["light", "dark"];

/** Within the one 8-bit step a channel that OKLab rounding allows. */
function expectColor(actual: string | undefined, expected: string | null | undefined, what: string): void {
  const parts = (color: string) => (color.slice(1).match(/../g) ?? []).map((pair) => parseInt(pair, 16));
  const [a, b] = [parts(actual ?? ""), parts(expected ?? "")];
  const near = a.length === 3 && b.length === 3 && a.every((channel, i) => Math.abs(channel - (b[i] ?? 0)) <= 1);
  expect(near, `${what}: ${actual} should be ${expected}`).toBe(true);
}

describe("skribbleTheme", () => {
  it.each(appearances)("inks and fills as Flutter's widgets do, %s", (appearance) => {
    const theme = skribbleTheme({ appearance });
    for (const [name, options, radius, content] of [
      ["card_washed", theme.surface(theme.accentAt(0)), theme.radii.card, theme.onColor(theme.accentAt(0))],
      ["input_idle", theme.control(), theme.radii.input, theme.ink],
      ["checkbox_off", theme.control(), theme.radii.checkbox, null],
      ["button_primary", theme.action(), theme.radii.button, theme.onColor(theme.accent)],
      ["checkbox_on", theme.action(theme.active), theme.radii.checkbox, theme.onColor(theme.active)],
    ] as const) {
      const recipe = parity.cases[name]?.[appearance];
      expectColor(options.stroke, recipe?.outline, `${name} outline`);
      expectColor(options.fill, recipe?.fill, `${name} fill`);
      expect(options.strokeWidth, `${name} width`).toBe(recipe?.outlineWidth);
      expect(radius, `${name} radius`).toBe(recipe?.radius);
      if (content) expectColor(content, recipe?.content, `${name} content`);
    }
    // A bare card has no fill in Flutter; its outline is softened on paper.
    expectColor(theme.surface().stroke, parity.cases["card_bare"]?.[appearance].outline, "card_bare outline");
  });

  it("mixes and labels each colourway as Flutter does", () => {
    for (const [name, sides] of Object.entries(parity.colorways)) {
      for (const appearance of appearances) {
        const theme = skribbleTheme({ colorway: name as SkribbleColorway, appearance });
        const { mix, onColor, tintAt } = sides[appearance];
        const what = `${name}.${appearance}`;
        expectColor(mixColors(theme.accent, theme.paper, 0.3), mix["accentIntoFill30"], `${what} accent`);
        expectColor(mixColors(theme.marker, theme.paper, 0.46), mix["markerIntoFill46"], `${what} marker`);
        expectColor(mixColors(theme.active, theme.paper, 0.7), mix["activeIntoFill70"], `${what} active`);
        expectColor(mixColors(theme.accentAt(0), theme.paper, 0.85), mix["wash0IntoFill85"], `${what} wash`);
        for (const role of ["marker", "accent", "active"] as const) {
          expectColor(theme.onColor(theme[role]), onColor[role], `${what} on ${role}`);
        }
        for (const [index, tint] of tintAt.entries()) {
          expectColor(theme.onColor(theme.accentAt(index)), onColor[`wash${index}`], `${what} on wash ${index}`);
          if (appearance === "light") expectColor(theme.tintAt(index), tint, `${what} tint ${index}`);
        }
      }
    }
  });

  it("tints night paper as Rust and Jaspr do, never olive", () => {
    // Flutter's tintAt mixes plainly; its meadows and the other platforms
    // use WiredPalette.nightTint, which these come from.
    const sunny = skribbleTheme({ appearance: "dark" });
    const expected = ["#531961", "#1f3478", "#402c86", "#01445a", "#3c0f7c", "#64183f"];
    for (const [index, tint] of expected.entries()) expectColor(sunny.tintAt(index), tint, `sunny ${index}`);
    const quiet = skribbleTheme({ colorway: "quiet", appearance: "dark" });
    for (const [index, tint] of ["#413074", "#00485d", "#46376a", "#622b43"].entries()) {
      expectColor(quiet.tintAt(index), tint, `quiet ${index}`);
    }
  });

  it("starts the washes again after the last", () => {
    const theme = skribbleTheme();
    expect(theme.accentAt(6)).toBe(theme.accentAt(0));
    expect(theme.accentAt(-1)).toBe(theme.accentAt(5));
    expect(new Set(theme.washes).size).toBe(6);
  });

  it("is sunny, by day, unless asked", () => {
    const theme = skribbleTheme();
    expect([theme.colorway, theme.appearance]).toEqual(["sunny", "light"]);
    expect(theme.paper).toBe(skribblePalette.paper);
    expect(theme.accent).toBe(skribblePalette.tomato);
    expect(skribbleTheme({ appearance: "dark" }).paper).toBe(skribblePalette.night);
  });

  it("paints a sketch", () => {
    const theme = skribbleTheme();
    const card = sketch({ type: "roundedRectangle", x: 4, y: 4, width: 192, height: 92, radius: theme.radii.card }, theme.surface(theme.accentAt(2)));
    const svg = toSvgString(card, { width: 200, height: 100 });
    expect(svg).toContain('fill="#fadb2c"');
    expect(svg).not.toContain("currentColor");
  });

  it("takes short hex colours and refuses anything else", () => {
    expect(mixColors("#fff", "#000000", 1)).toBe("#ffffff");
    expect(mixColors("#fff", "#000", 0)).toBe("#000000");
    expect(() => mixColors("tomato", "#000", 0.5)).toThrow(/#rrggbb/);
  });
});
