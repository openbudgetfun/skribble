import { describe, expect, it } from "vitest";
import {
  skribbleFontCoreUnicodeRange,
  skribbleFontFaceCss,
  skribbleFontFallbackCss,
  skribbleFontFallbackFamily,
  skribbleFontFamily,
  skribbleFontHead,
  skribbleFontHeadTags,
  skribbleFontLoaderScript,
  skribbleFontRestUnicodeRange,
  skribbleFontStack,
} from "../src/font.js";

function embeddedFont(): Buffer {
  const match = /atob\("([A-Za-z0-9+/=]+)"\)/.exec(skribbleFontLoaderScript);
  return Buffer.from(match?.[1] ?? "", "base64");
}

describe("skribble's first-frame lettering", () => {
  it("embeds a WOFF2 of the Latin core", () => {
    const font = embeddedFont();
    expect(font.subarray(0, 4).toString("ascii")).toBe("wOF2");
    expect(font.length).toBeGreaterThan(4000);
    expect(font.length).toBeLessThan(24000);
    expect(skribbleFontLoaderScript).toContain(`new FontFace("${skribbleFontFamily}"`);
    expect(skribbleFontLoaderScript).toContain(skribbleFontCoreUnicodeRange);
  });

  it("declares a metric-matched fallback that downloads nothing", () => {
    expect(skribbleFontFallbackCss).toMatch(/^@font-face\{font-family:"SkribbleNoto Fallback";/);
    expect(skribbleFontFallbackCss).not.toContain("url(");
    expect(skribbleFontFallbackCss).toMatch(/size-adjust:1\d\d\.\d\d%/);
    expect(skribbleFontStack).toBe(
      `"SkribbleNoto","Skribble Noto","${skribbleFontFallbackFamily}",system-ui,sans-serif`,
    );
  });

  it("serves the rest of the font from a URL", () => {
    expect(skribbleFontFaceCss("/f/Noto.woff2?v=1")).toBe(
      `@font-face{font-family:"SkribbleNoto";src:url("/f/Noto.woff2?v=1") format("woff2");font-display:swap;unicode-range:${skribbleFontRestUnicodeRange}}`,
    );
    expect(skribbleFontFaceCss("a.TTF")).toContain('format("truetype")');
    expect(skribbleFontFaceCss("/font")).not.toContain("format(");
    expect(skribbleFontFaceCss('a"b.otf')).toContain('url("a\\"b.otf")');
    expect(skribbleFontRestUnicodeRange.endsWith("U+2193-10FFFF")).toBe(true);
  });

  it("renders head HTML that its inputs cannot break out of", () => {
    const head = skribbleFontHead({ fontUrl: "</style><script>x</script>.ttf", nonce: '"><script>' });
    expect(head.match(/<script/g)).toHaveLength(1);
    expect(head.match(/<\/style>/g)).toHaveLength(1);
    expect(head).toContain('nonce="&quot;&gt;&lt;script&gt;"');
    expect(skribbleFontLoaderScript).not.toContain("</");
  });

  it("gives head managers the same tags", () => {
    expect(skribbleFontHeadTags()).toEqual({
      style: [{ innerHTML: skribbleFontFallbackCss }],
      script: [{ innerHTML: skribbleFontLoaderScript }],
    });
    expect(skribbleFontHeadTags({ nonce: "n" }).script[0]?.nonce).toBe("n");
  });
});
