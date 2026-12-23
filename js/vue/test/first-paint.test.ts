// @vitest-environment jsdom
//
// The first frame a server sends must be the finished drawing: hydration
// keeps every server node and changes nothing, so nothing flashes or moves.
import { describe, expect, it } from "vitest";
import { createSSRApp, h } from "vue";
import { renderToString } from "vue/server-renderer";
import { Sketch, skribbleFontHeadTags, skribbleFontStack } from "../src/index.js";

const app = () =>
  createSSRApp({
    render: () =>
      h("main", [
        h(Sketch, {
          shape: { type: "rectangle", x: 4, y: 4, width: 92, height: 42 },
          width: 100,
          height: 50,
          seed: 1,
          fill: "gold",
          fillStyle: "hachure",
        }),
        h(Sketch, { shape: { type: "ellipse", x: 50, y: 25, width: 80, height: 36 }, width: 100, height: 50, seed: 2 }),
        h(Sketch, {
          shape: { type: "curve", points: [[4, 40], [40, 8], [96, 30]], arrowhead: true },
          width: 100,
          height: 50,
          seed: 3,
          label: "An arrow",
        }),
      ]),
  });

describe("first paint", () => {
  it("hydrates server markup without a mismatch or a DOM change", async () => {
    const root = document.createElement("div");
    root.innerHTML = await renderToString(app());
    document.body.append(root);
    const before = root.innerHTML;
    const paths = Array.from(root.querySelectorAll("path"));
    const problems: unknown[] = [];
    const observer = new MutationObserver((records) => problems.push(...records));
    observer.observe(root, { subtree: true, childList: true, attributes: true, characterData: true });
    const originalError = console.error;
    console.error = (...args: unknown[]) => problems.push(args);

    try {
      const client = app();
      client.config.warnHandler = (message) => problems.push(message);
      client.config.errorHandler = (error) => problems.push(error);
      client.mount(root);
      await Promise.resolve();
    } finally {
      console.error = originalError;
      observer.disconnect();
    }

    expect(problems).toEqual([]);
    expect(root.innerHTML).toBe(before);
    const hydrated = Array.from(root.querySelectorAll("path"));
    expect(hydrated.every((path, index) => path === paths[index])).toBe(true);
    expect(paths.length).toBeGreaterThan(3);
    root.remove();
  });

  it("gives useHead the first-frame lettering", () => {
    const tags = skribbleFontHeadTags({ nonce: "n" });
    expect(tags.style[0]?.innerHTML).toMatch(/^@font-face\{font-family:"SkribbleNoto Fallback"/);
    expect(tags.style[0]?.nonce).toBe("n");
    expect(tags.script[0]?.innerHTML).toContain('new FontFace("SkribbleNoto"');
    expect(skribbleFontStack).toContain('"SkribbleNoto Fallback"');
  });
});
