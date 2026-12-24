import { sketch, toSvgString } from "@skribble.dev/rough";
import { render } from "svelte/server";
import { describe, expect, it } from "vitest";
import { Sketch, skribbleTheme, type SketchProps } from "../src/lib/index.js";

const shape = { type: "rectangle", x: 4, y: 4, width: 92, height: 42 } as const;

/** The rendered markup without Svelte's hydration comments. */
function html(props: Record<string, unknown>): string {
  return render(Sketch, { props: props as never }).body.replace(/<!--[^>]*-->/g, "");
}

describe("<Sketch> for Svelte", () => {
  it("exports its props type for wrapper components", () => {
    const props: SketchProps = { shape, width: 100, height: 50, seed: 3, label: "A box", class: "box" };
    expect(render(Sketch, { props }).body).toContain('aria-label="A box"');
  });

  it("paints the core sketch's paths", () => {
    const body = html({ shape, width: 100, height: 50, seed: 3, ink: false, fillStyle: "hachure", fill: "gold" });
    const expected = toSvgString(sketch(shape, { seed: 3, ink: false, fillStyle: "hachure", fill: "gold" }), {
      width: 100,
      height: 50,
    });
    for (const path of expected.match(/<path [^>]*>/g) ?? []) {
      expect(body).toContain(path.replace(/\/>$/, "></path>"));
    }
    expect(body).toContain('viewBox="0 0 100 50"');
  });

  it("inks with the pen by default", () => {
    const body = html({ shape, width: 100, height: 50, seed: 3 });
    const { paths } = sketch(shape, { seed: 3 });
    expect(body.match(/<path /g)).toHaveLength(paths.length);
  });

  it("labels images and hides decoration", () => {
    expect(html({ shape, width: 10, height: 10 })).toContain('aria-hidden="true"');
    const labelled = html({ shape, width: 10, height: 10, label: "A box" });
    expect(labelled).toContain('role="img"');
    expect(labelled).toContain('aria-label="A box"');
    expect(labelled).not.toContain("aria-hidden");
  });

  it("passes other attributes to the svg", () => {
    const body = html({ shape, width: 10, height: 10, class: "doodle", "data-x": "1" });
    expect(body).toContain('class="doodle"');
    expect(body).toContain('data-x="1"');
  });

  it("crops and zooms through a custom viewBox", () => {
    const body = html({ shape, width: 100, height: 50, viewBox: "-10 -5 60 30" });
    expect(body).toContain('viewBox="-10 -5 60 30"');
    expect(body).toContain('width="100"');
  });

  it("renders a title and description", () => {
    const body = html({ shape, width: 10, height: 10, title: "A box", description: "A wobbling rectangle" });
    expect(body).toContain("<title>A box</title>");
    expect(body).toContain("<desc>A wobbling rectangle</desc>");
    expect(body).toContain('role="img"');
    expect(body).not.toContain("aria-hidden");
  });

  it("keeps a label as the accessible name beside a title", () => {
    const body = html({ shape, width: 10, height: 10, label: "Named", title: "Hovered" });
    expect(body).toContain('aria-label="Named"');
    expect(body).toContain("<title>Hovered</title>");
  });
});

describe("skribble's colours", () => {
  it.each(["light", "dark"] as const)("inks and fills a card on %s paper", (appearance) => {
    const theme = skribbleTheme({ appearance });
    const options = theme.surface(theme.accentAt(1));
    const body = html({ shape, width: 100, height: 50, ...options });
    expect(body).toContain(`fill="${options.fill}"`);
    expect(body).toContain(`fill="${options.stroke}"`);
    expect(body).not.toContain("currentColor");
  });
});

describe("<SkribbleFonts> for Svelte", () => {
  it("letters the first frame from <svelte:head>", async () => {
    const { SkribbleFonts, skribbleFontStack } = await import("../src/lib/index.js");
    const { head, body } = render(SkribbleFonts, { props: { fontUrl: "/fonts/Noto.woff2", nonce: "abc" } });
    const markup = head.replace(/<!--[^>]*-->/g, "");
    expect(body.replace(/<!--[^>]*-->/g, "")).toBe("");
    expect(markup).toMatch(/^<style nonce="abc">@font-face\{font-family:"SkribbleNoto Fallback"/);
    expect(markup).toContain('src:url("/fonts/Noto.woff2") format("woff2")');
    expect(markup).toContain('<script nonce="abc">(function(){');
    expect(skribbleFontStack).toContain('"SkribbleNoto Fallback"');
  });

  it("renders the same sketch markup every time, so hydration keeps it", () => {
    const props = { shape, width: 100, height: 50, seed: 7, fill: "gold", fillStyle: "zigzag" };
    expect(html(props)).toBe(html(props));
  });
});
