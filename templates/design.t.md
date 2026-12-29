<!-- The design direction for apps and pages built with skribble: vivid
     colour and lively motion by default. Shared by AGENTS.md (the rules
     agents load), the agents reference page, the "Vivid and alive" guide,
     and the package README. Edit it here, then run `mdt update`. -->

<!-- {@docsVividDesignRules} -->

Notebook is the default across skribble. Start with white paper, deep indigo text and plain skribble Noto. The night theme uses white ink on indigo. Keep the handwriting subtle on labels, data and paragraphs. Save Sketch for a short note and Recursive Mono for code.

**Ink**

- Use the theme's surface pen for cards, bars and rules (1 logical pixel), the control pen for idle fields, secondary actions, and paper that floats over the page, such as an open menu, a dialog or a sheet (1.5), and the full pen for selection, focus and primary actions (2). A larger base pen scales all three. Keep the same text padding when a line gets stronger.
- In a long list, use one boundary between rows. Keep hand-drawn icons legible by giving their labels room. Group related content with a tint or whitespace before adding more ink.
- Give motion a destination. Keep one `WiredGuide.butterfly` in the margin and change its `position` as the next step moves. Keep a visible step label and let the reader keep keyboard focus.

**Colour**

- Start from a colourway: `WiredThemeData.colorway(WiredColorway.sunny)` (the default), `berry`, `ocean`, or `citrus`, and pass the same colourway with `brightness: Brightness.dark` as the dark theme. Use `WiredColorway.quiet` only when the brief asks for a calm, muted look.
- Give each screen one loud action: `WiredFilledButton` fills with the theme's `accentColor`. Secondary actions use `WiredOutlinedButton` or `WiredTextButton`.
- Each colour role takes its own colour, so a screen never collapses into one hue: the `markerColor` (sunshine yellow in sunny) marks selected chips, segments, and navigation; the `accentColor` (tomato) fills the primary action; and the `activeColor` (sky blue) fills switched-on switches, checked boxes, radios, sliders, and progress.
- Colour-code content. Cards, chips, tags, and chart series take `theme.accentAt(index)`, as in `WiredCard(color: theme.accentAt(i), ...)`. Five cards should be five colours, not five beige boxes.
- Give big surfaces, such as page sections, panels, and banners, a soft tint with `theme.tintAt(index)` (the wash mixed into the paper in OKLab, like CSS `color-mix(in oklab, …)`, and lifted to glow on night paper) instead of leaving a whole screen on bare paper.
- Mark the words that matter with `WiredHighlight`, and fill empty space with a `WiredDoodle` (sun, sparkle, rainbow, confetti) in an accent colour. Give one focal place per screen, such as a header or an empty state, a `WiredMeadow`: a hand-drawn spring day that turns to moon and fireflies at night.
- Keep indigo ink on paper for running text, and put the colour in fills, washes, highlights, and doodles. Labels on a wash use `theme.onColor(wash)`, or `theme.inkOn(wash)` for a whole subtree, which keeps 4.5:1 contrast in light and dark themes.
- Don't reach for greys, beiges, or washed-out pastels to look tasteful, don't fade a wash with opacity (a translucent marker turns muddy on night paper), and don't hardcode hex colours: use the theme and `WiredPalette`.
- Dark mode is a deep indigo night, not grey: the same vivid washes glow on it, with night-coloured labels.

**Motion**

- Bring screens in. `WiredCascade` springs a column of cards in one after another, `WiredEntrance.staggered(index: i, ...)` does the same for lazily built list items, and `WiredEntrance` brings in a single hero. Their ink draws itself on as they land.
- Let a few focal drawings boil with `WiredBoil`: a logo, an empty-state doodle, a celebration. Wrap a handful of elements, never a whole screen.
- Time your own animations with `WiredCurves.springy`, `snappy`, or `bouncy`, and anything that draws with `WiredCurves.pen`: `AnimatedContainer(curve: WiredCurves.springy, ...)`.
- Give the one or two most important buttons `inkInteraction: WiredInkInteraction.redraw`.
- Motion is decoration, so never hide content behind it. skribble settles everything when motion is off or the platform asks for reduced motion; check `WiredMotion.enabledOf(context)` in animations of your own.

**On the web**, `skribble_jaspr`'s stylesheet uses the same sunny colours, written as modern CSS colour: hex values that upgrade to wider-gamut `oklch()` on Display P3 screens, light and dark pairs in `light-dark()`, and tints mixed with `color-mix(in oklab, …)`. Colour-code boxes with the `skribble-wash-1` to `skribble-wash-6` classes, tint big surfaces with `skribble-tint-1` to `skribble-tint-6`, stagger entrances with `skribble-pop` and an inline `--i`, draw ink on with `skribble-draw`, and lift cards on hover with `skribble-lift`.

**In Rust**, `skribble_core`'s default `Theme` is the same sunny colourway, and skribble's `leptoskit_skribble` draws with it. Colour-code cards with `theme.accent_at(i)`, fill switched-on controls with `theme.active()`, keep `ButtonVariant::Primary` for the one loud action, tint large surfaces with `theme.tint_at(i)`, give one focal place a `WiredMeadow`, and pick another colourway with `Theme::colorway(Colorway::Berry)`.

<!-- {/docsVividDesignRules} -->

<!-- {@docsDesignTokens} -->

Platform design constants come from one authored file, `design/tokens.json`: the named sRGB swatches (with the Display P3 `oklch()` upgrades Jaspr uses), the five colourways and their light and dark roles, the base stroke width and pen role factors, outline softening weights, tint amounts and night-tint parameters, roughness presets, the default font family name, shared corner radii, the card hachure gap, the edge contrast and tick size of checkboxes and radios, Flutter's ink and button padding, and the shared motion durations. Generated constants live in `packages/skribble/lib/src/design_tokens.g.dart`, `packages/skribble_jaspr/lib/src/design_tokens.g.dart`, `rust/core/src/tokens.rs`, and `js/rough/src/tokens.ts`.

Run `dart run tool/sync_design_tokens.dart` (or `fix:tokens`) to regenerate them, and `--check` (or `lint:tokens`, part of `lint:all` and `fix:all`) to verify they are current. A look change starts in `design/tokens.json`: change the value there, regenerate, and commit the generated files. Never edit a generated constants file by hand. Where a platform deliberately differs from Flutter, such as Jaspr's CSS spacing units, the value stays hand-written beside that platform's code. A swatch with a `p3` value needs both its `hex` and `p3` changed together; the generator rejects a `p3` lightness, hue, or chroma that no longer matches its `hex`.

The lettering web pages embed is generated too. `dart run tool/sync_web_font.dart` (also part of `fix:tokens` and `lint:tokens`) reads `SkribbleNoto-Regular.ttf` and `design/fonts/SkribbleNoto-core.woff2`, and writes the font constants for Jaspr, Rust, and JavaScript and the block in the documentation's and the storybook's `web/index.html`. The same command copies the loading screen that visitors see before Flutter's first frame from `docs/site/web/index.html` to the storybook's page, so change it in the documentation's page only. When the TTF changes, run it with `--subset` inside `devenv shell` to rebuild the WOFF2 first; the check fails until you do.

<!-- {/docsDesignTokens} -->

<!-- {@docsFirstPaintRule} -->

A server-rendered page is finished in its first frame. Keep it that way in every web package, both sites, and the examples:

- Draw ink while rendering, from a fixed seed. Never measure the DOM, or wait for an effect or a font, before drawing or showing something.
- Put `SkribbleHead`, `SkribbleFonts`, `skribbleFontHead()`, or `web_font::head_html` in the `<head>` of every page (a leptoskit app declares the font under `[theme.fonts]` instead), and list `"SkribbleNoto Fallback"` after `"SkribbleNoto"` wherever you write a font stack by hand.
- Don't hide content until a script or a font arrives. Start an entrance from the finished page, and only when the script that ends it is running.
- When you change a page's head, record its load with the fonts slowed down: the first frame with text must be lettered in skribble Noto, and the layout shift must stay at 0.

<!-- {/docsFirstPaintRule} -->

<!-- {@docsComponentParity} -->

Every platform draws the same component recipe. Flutter is the reference; `design/component-parity.json` records what its real widgets pass to the painter (outline colour and width, fill style and colour, corner radius, content colour, and the focus-ring gap) for Notebook's light and dark themes, plus `tintAt`, `mix`, and `onColor` samples for the sunny, berry, and quiet colourways.

To change a component's look:

1. Change shared values in `design/tokens.json` first and run `fix:tokens` (or `dart run tool/sync_design_tokens.dart`). Never edit a generated token file by hand.
2. Make the change in Flutter (`packages/skribble`). Run `flutter test test/design/component_parity_test.dart` in `packages/skribble`; it fails until the fixture is re-recorded.
3. Re-record the fixture from Flutter's widgets with `UPDATE_COMPONENT_PARITY=1 flutter test test/design/component_parity_test.dart` in `packages/skribble`, and commit `design/component-parity.json`.
4. Update `packages/skribble_jaspr`, the Rust crates, and `@skribble.dev/rough`'s theme until their parity tests pass:
   - `packages/skribble_jaspr/test/component_parity_test.dart` checks the stylesheet and rendered markup;
   - `rust/core/tests/component_parity.rs` checks the public recipes and theme maths;
   - `rust/leptoskit/tests/component_parity.rs` checks rendered output for representative components;
   - `js/rough/test/theme.test.ts` checks `skribbleTheme()`'s card, field, and button pens and its theme maths.
5. Update the documentation and any known differences as described below.

The tests allow at most one 8-bit step per channel for OKLab rounding; everything else must match exactly. Each parity test has one explicit known-differences list of case, property, the platform's current value, and a one-line reason. The test asserts that each listed difference still has its current value, so fixing a difference fails until its entry is removed, and an entry for a case the test does not check fails too. Each test also has an explicit unsupported list with a reason for fixture cases the platform has no component for, and an accounting check that every fixture case is checked, a known difference, unsupported, or (for Rust) checked in the other crate; an unaccounted case fails the test. Do not loosen the comparison to hide a new difference: either match Flutter or add a documented entry and call it out in the pull request. Do not change any platform's rendering in a test-only change.

<!-- {/docsComponentParity} -->

<!-- {@docsVividThemeExample} -->

```dart
// Static example: setup
SkribbleApp(
  wiredTheme: WiredThemeData.colorway(WiredColorway.berry),
  darkWiredTheme: WiredThemeData.colorway(
    WiredColorway.berry,
    brightness: Brightness.dark,
  ),
  home: const Garden(),
)

class Garden extends StatelessWidget {
  const Garden({super.key});

  static const plants = ['Fern', 'Cactus', 'Basil', 'Monstera'];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return WiredScaffold(
      // One comfortable column, however wide the window is.
      body: Center(
        child: SizedBox(
          width: 560,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              WiredMeadow(
                trees: 2,
                // Sets the marked word as well as the text round it.
                child: DefaultTextStyle.merge(
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  child: const Wrap(
                    spacing: 12,
                    children: [
                      Text('Your garden is'),
                      WiredHighlight(child: Text('thriving')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              WiredCascade(
                spacing: 12,
                children: [
                  for (final (i, plant) in plants.indexed)
                    WiredCard(
                      height: null,
                      color: theme.accentAt(i),
                      padding: const EdgeInsets.all(16),
                      child: Text(plant),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              WiredFilledButton(
                inkInteraction: WiredInkInteraction.redraw,
                onPressed: () {},
                child: const Text('Water everything'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

<!-- {/docsVividThemeExample} -->

<!-- {@docsNotebookStart} -->

## Design your first screen

Notebook is built in. Start with `SkribbleApp`, keep plain skribble Noto for reading and choose one action that moves the task forward. In a note editor, **Save note** gets a `WiredFilledButton`. Put **Cancel** in a `WiredTextButton` and give **Preview** a `WiredOutlinedButton` if it needs a visible boundary.

Let each widget choose its pen. A 1 px card groups the fields, a 1.5 px outline invites input and a 2 px stroke shows focus. To change the palette, pass the same `WiredColorway` to the light and dark themes. An explicit `borderColor` requests uniform borders. Set `softenBorders: true` alongside it to keep the three widths.

See [Notebook patterns for forms, lists and multi-step tasks](https://openbudgetfun.github.io/skribble/guides/vivid-design#choose-a-pattern) for examples you can use in your app.

<!-- {/docsNotebookStart} -->
