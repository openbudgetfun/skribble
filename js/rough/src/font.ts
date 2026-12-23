/**
 * skribble's lettering on the web, ready for the first frame.
 *
 * A page that loads its font the usual way paints twice: first with
 * invisible text or a system font, then again in skribble Noto, and the
 * text moves when the wider hand-drawn letters arrive. Put
 * {@link skribbleFontHead} in the document's `<head>` to prevent both:
 *
 * - {@link skribbleFontFallbackCss} declares a local Arial (or Helvetica,
 *   Liberation Sans, or Roboto) scaled to take up exactly the room skribble
 *   Noto does, so text never moves.
 * - {@link skribbleFontLoaderScript} carries the Latin core of skribble
 *   Noto (about 14 KB) and adds it with `new FontFace(...)` while the head
 *   is parsed, so the browser letters the first frame by hand.
 *
 * Import it from `@skribble.dev/rough/font`, so bundles that never letter
 * text leave the embedded font out. Flutter, Jaspr, and Rust generate the
 * same constants from the same font.
 *
 * @packageDocumentation
 */
import {
  skribbleFontFallbackCss,
  skribbleFontFallbackFamily,
  skribbleFontFamily,
  skribbleFontLoaderScript,
  skribbleFontRestUnicodeRange,
} from "./font-data.js";

export {
  skribbleFontCoreUnicodeRange,
  skribbleFontFallbackCss,
  skribbleFontFallbackFamily,
  skribbleFontFamily,
  skribbleFontLoaderScript,
  skribbleFontRestUnicodeRange,
} from "./font-data.js";

/**
 * The `font-family` list that letters text in skribble Noto, keeping the
 * metric-matched fallback ready while it loads.
 */
export const skribbleFontStack = `"${skribbleFontFamily}","Skribble Noto","${skribbleFontFallbackFamily}",system-ui,sans-serif`;

const formats: readonly (readonly [string, string])[] = [
  [".woff2", ' format("woff2")'],
  [".woff", ' format("woff")'],
  [".ttf", ' format("truetype")'],
  [".otf", ' format("opentype")'],
];

/**
 * An `@font-face` rule that serves every character outside the inline
 * Latin core from `url`: the full `SkribbleNoto-Regular.ttf` (or a WOFF2 of
 * it) on your own server. The browser downloads it only when a page shows
 * a character the core lacks, such as ü or ł.
 */
export function skribbleFontFaceCss(url: string): string {
  const path = (url.split(/[?#]/)[0] ?? "").toLowerCase();
  const format = formats.find(([extension]) => path.endsWith(extension))?.[1] ?? "";
  const escaped = url.replaceAll("\\", "\\\\").replaceAll('"', '\\"');
  return `@font-face{font-family:"${skribbleFontFamily}";src:url("${escaped}")${format};font-display:swap;unicode-range:${skribbleFontRestUnicodeRange}}`;
}

/** Options for {@link skribbleFontHead}. */
export interface SkribbleFontOptions {
  /**
   * The full skribble Noto on your own server, for characters outside the
   * inline Latin core. See {@link skribbleFontFaceCss}.
   */
  fontUrl?: string;
  /** A Content Security Policy nonce for the inline script and styles. */
  nonce?: string;
}

/** The CSS {@link skribbleFontHead} puts in its `<style>` element. */
export function skribbleFontCss(options: SkribbleFontOptions = {}): string {
  const css = options.fontUrl === undefined ? "" : skribbleFontFaceCss(options.fontUrl);
  // `<` cannot appear unescaped, so the rule cannot close its <style>.
  return (skribbleFontFallbackCss + css).replaceAll("<", "\\3c ");
}

function escapeAttribute(value: string): string {
  return value.replaceAll("&", "&amp;").replaceAll('"', "&quot;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");
}

/**
 * Everything a document's `<head>` needs to letter its first frame by hand,
 * as HTML: the fallback and, with `fontUrl`, the rest of the font in a
 * `<style>`, then the loader `<script>`.
 *
 * ```ts
 * import { skribbleFontHead } from "@skribble.dev/rough/font";
 *
 * const head = `<head>${skribbleFontHead({ fontUrl: "/fonts/SkribbleNoto-Regular.ttf" })}</head>`;
 * ```
 */
export function skribbleFontHead(options: SkribbleFontOptions = {}): string {
  const nonce = options.nonce === undefined ? "" : ` nonce="${escapeAttribute(options.nonce)}"`;
  return `<style${nonce}>${skribbleFontCss(options)}</style><script${nonce}>${skribbleFontLoaderScript}</script>`;
}

/** A `<style>` or `<script>` entry of {@link skribbleFontHeadTags}. */
export interface SkribbleHeadTag {
  innerHTML: string;
  nonce?: string;
}

/**
 * The same `<head>` content as {@link skribbleFontHead}, as tag entries for
 * head managers such as unhead (`useHead` in Vue and Nuxt):
 *
 * ```ts
 * import { skribbleFontHeadTags } from "@skribble.dev/rough/font";
 *
 * useHead(skribbleFontHeadTags({ fontUrl: "/fonts/SkribbleNoto-Regular.ttf" }));
 * ```
 */
export function skribbleFontHeadTags(options: SkribbleFontOptions = {}): {
  style: SkribbleHeadTag[];
  script: SkribbleHeadTag[];
} {
  const nonce = options.nonce === undefined ? {} : { nonce: options.nonce };
  return {
    style: [{ innerHTML: skribbleFontCss(options), ...nonce }],
    script: [{ innerHTML: skribbleFontLoaderScript, ...nonce }],
  };
}
