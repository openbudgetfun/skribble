// @vitest-environment jsdom
//
// The first frame a server sends must be the finished drawing: hydration
// keeps every server node and changes nothing, so nothing flashes or moves.
import { act } from "react";
import { hydrateRoot } from "react-dom/client";
import { renderToStaticMarkup, renderToString } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { Sketch, SkribbleFonts, skribbleFontStack } from "../src/index.js";

const shapes = [
  { type: "rectangle", x: 4, y: 4, width: 92, height: 42 },
  { type: "ellipse", x: 50, y: 25, width: 80, height: 36 },
  { type: "curve", points: [[4, 40], [40, 8], [96, 30]], arrowhead: true },
] as const;

function App() {
  return (
    <main>
      {shapes.map((shape, index) => (
        <Sketch key={index} shape={shape} width={100} height={50} seed={index + 1} fill="gold" fillStyle="hachure" />
      ))}
    </main>
  );
}

describe("server rendering", () => {
  it("hydrates without a mismatch or a single DOM change", async () => {
    const container = document.createElement("div");
    container.innerHTML = renderToString(<App />);
    document.body.append(container);
    const before = container.innerHTML;
    const paths = Array.from(container.querySelectorAll("path"));
    const errors: unknown[] = [];
    const observer = new MutationObserver((records) => errors.push(...records));
    observer.observe(container, { subtree: true, childList: true, attributes: true, characterData: true });

    await act(async () => {
      hydrateRoot(container, <App />, {
        onRecoverableError: (error) => errors.push(error),
      });
    });
    observer.disconnect();

    expect(errors).toEqual([]);
    expect(container.innerHTML).toBe(before);
    // The same path elements, not replacements.
    const hydrated = Array.from(container.querySelectorAll("path"));
    expect(hydrated.every((path, index) => path === paths[index])).toBe(true);
    expect(paths.length).toBeGreaterThan(3);
    container.remove();
  });

  it("letters the first frame with <SkribbleFonts>", () => {
    const html = renderToStaticMarkup(
      <head>
        <SkribbleFonts fontUrl="/fonts/SkribbleNoto-Regular.ttf" nonce="abc" />
      </head>,
    );
    expect(html).toMatch(/^<head><style nonce="abc">@font-face\{font-family:"SkribbleNoto Fallback"/);
    expect(html).toContain('src:url("/fonts/SkribbleNoto-Regular.ttf") format("truetype")');
    expect(html).toContain('<script nonce="abc">(function(){');
    expect(html).toContain('new FontFace("SkribbleNoto"');
    expect(skribbleFontStack).toContain('"SkribbleNoto Fallback"');
  });
});
