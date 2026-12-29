---
title: Vivid and alive
description: Design with skribble the way it is meant to look - bright colourways, colour-coded content, marker highlights, springy entrances, and boiling ink - with rules agents can follow.
---

# Vivid and alive

Notebook gives a busy interface a clear reading order. Let people see the main action first, follow their progress in colour and spot the next step with a small hand-drawn cue. The same approach works on a white page and in the night theme.

## Choose a pattern

| Screen              | Start with                                                                                               | Make the next step clear                                                                                                                   |
| ------------------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| Form                | One `WiredCard(height: null)` for related fields. Keep labels visible above `WiredInput`.                | Use a filled **Save** action and a text **Cancel** action. Show errors beside the field and keep the typed value.                          |
| Inbox or table      | Use a `WiredListTile` per item or a `WiredDataTable` for comparable values. Use one rule between rows.   | Mark the current row or sort column. Keep numbers aligned and reserve bright fills for status or selection.                                |
| Dashboard           | Tint related panels with `theme.tintAt(index)`. Give a category the same colour in its chart and legend. | Label the key value in plain Noto. Pair each status colour with a word or icon.                                                            |
| Checklist or wizard | Keep one `WiredGuide.butterfly` in the margin beside a visible step label.                               | Update its position when the next unfinished step changes. Let it travel back on undo. Keep keyboard focus on the control the person used. |

For a three-step checklist, the guide positions are 0, 0.5 and 1 when the rows are equally spaced. For wrapping rows, measure the step centres. Keep the same guide mounted so a second tap redirects the current flight. The [motion guide](/core/motion) covers reduced motion and [the web guide](/guides/jaspr) shows how to connect the same interaction to native HTML controls.

Before shipping, try a phone width, a wide screen, larger text and both themes. Tab through the controls with motion disabled. The main action, the current step and any error should all be clear from a still frame.

## The rules

<!-- {=docsVividDesignRules} -->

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

## A whole screen

<!-- {=docsVividThemeExample} -->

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

## Colour-code a list

`theme.accentAt(index)` cycles through the colourway's washes, so a list of any length stays colourful. A card with a `color` inks its content with `theme.inkOn(color)`, so the text stays dark on the wash even on night paper. For a drawing that needs a particular colour, such as a yellow star, use `theme.accentLike(WiredPalette.sunshine)`: it finds the nearest one the colourway has.

```dart
// Live example: entrance-cascade
HookBuilder(
  builder: (context) {
    final replay = useState(0);
    final theme = WiredTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WiredCascade(
          key: ValueKey(replay.value),
          spacing: 12,
          children: [
            for (final (i, plant) in const ['Fern', 'Cactus', 'Basil'].indexed)
              WiredCard(
                height: null,
                color: theme.accentAt(i),
                child: Text(plant),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: WiredOutlinedButton(
            onPressed: () => replay.value++,
            child: const Text('Again!'),
          ),
        ),
      ],
    );
  },
)
```

## Highlight what matters

```dart
// Live example: highlight-marker
Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    // The style comes from outside, so it reaches the marked words too.
    return DefaultTextStyle.merge(
      style: const TextStyle(fontSize: 24),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Ink that '),
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: WiredHighlight(child: Text('pops')),
            ),
            const TextSpan(text: ' off the '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: WiredHighlight(
                style: WiredHighlightStyle.underline,
                color: theme.accentAt(1),
                delay: const Duration(milliseconds: 400),
                child: const Text('page'),
              ),
            ),
          ],
        ),
      ),
    );
  },
)
```

`WiredHighlight` swipes the theme's marker behind its child, or draws an underline in the accent, and draws itself on when it appears. Inside a `WiredEntrance` or `WiredDraw`, pass `animate: false` to follow their timing instead.

## Choose a colourway

| Colourway | Marker      | Accent      | Mood                         |
| --------- | ----------- | ----------- | ---------------------------- |
| `sunny`   | `sunshine`  | `tomato`    | The default: bright and warm |
| `berry`   | `bubblegum` | `grape`     | Sweet and playful            |
| `ocean`   | `aqua`      | `cobalt`    | Fresh and cool               |
| `citrus`  | `lime`      | `tangerine` | Loud and zesty               |
| `quiet`   | `lilac`     | `peach`     | Calm: soft spring pastels    |

Try them all in the [storybook](https://openbudgetfun.github.io/skribble/storybook/): pick your colours on its home page, and every page wears them. The full list of washes is on the [theme system](/core/theme-system#colourways) page. To brand a colourway, start from it and replace what you need: `WiredThemeData.colorway(WiredColorway.ocean).copyWith(accentColor: brand)`. Pick a brand colour that reads with plum ink, or `onAccentColor` switches the label to paper.

### Tints on night paper

A plain mix on night paper greys out, and the warm washes (sunshine, tangerine) turn olive or brown. So on night paper `theme.tintAt(i)` returns `WiredPalette.nightTint(theme.accentAt(i), theme.fillColor)`: it mixes 24% of the wash into the night and lifts its colourfulness, so the panel glows faintly in the wash's own hue. Warm washes would come out grey-mauve or brown, so sunshine takes a deep indigo and tangerine a berry red instead, the colours of an evening sky. Draw the panel's outline or heading in the full wash, so the colour-coding still reads at a glance. The storybook's section panels, the example app's settings sections and tips card, and `WiredMaterialBanner` all do this. On the web, the landing page does the same with `oklch(from color-mix(in oklab, …) l calc(c * 1.8) h)`, and gives its sunshine and tangerine cards the same evening colours (`--sun-night`, `--tangerine-night`). Passing an `amount`, as in `tintAt(i, amount: .5)`, asks for a plain mix of that much instead, by day and by night.

### Set the scene

`WiredMeadow` turns one focal place on a screen into a spring day: hills, flowers, and a rising sun in the colourway's own washes, and a moon with fireflies on night paper. Put a greeting in its sky at the top of a home page, use it for an empty state, or let `WiredMeadow(sky: false)` grow along the foot of a page. When several pages have one, give each a `landmark` of its own, such as a cottage, a windmill, or a pond. Its flowers sway as a pointer brushes past, so there is no need to animate anything around it. One on a screen is a treat; three are wallpaper. Below the banner, let a strip of it grow in one short card at most. A row of cards that lead to pages with scenes of their own can each show theirs as a picture, as on the storybook's home page. See [Flourishes](/widgets/flourishes#set-a-scene). On a Jaspr site, `skribble_jaspr` has [a `WiredMeadow` of its own](/guides/jaspr#open-on-a-spring-day).

## Make it move

The [Ink motion](/core/motion) page covers every motion tool. In short:

| You want                         | Use                                                  |
| -------------------------------- | ---------------------------------------------------- |
| A screen of cards to arrive      | `WiredCascade`                                       |
| A long list to arrive            | `WiredEntrance.staggered(index: i, ...)` per item    |
| One element to arrive            | `WiredEntrance`                                      |
| Ink to draw itself on, in place  | `WiredDraw`                                          |
| A drawing that never sits still  | `WiredBoil`                                          |
| Your own animation to feel alive | `WiredCurves.springy`, `snappy`, `bouncy`, and `pen` |
| A button that redraws on press   | `inkInteraction: WiredInkInteraction.redraw`         |

All of it settles at once when `WiredMotion` is off, `WiredThemeData.motionEnabled` is false, or the platform asks for reduced motion.

## Float controls on glass

Colour-coded content looks best when it scrolls under the controls. Put toolbars, sidebars, tab bars, and floating buttons on [`WiredGlass`](/widgets/glass): the washes behind them show through the frosted pane, brighter, while the ink rim and glint keep the control readable. Make the one loud action `WiredGlassVariant.prominent`, keep glass on the navigation layer only, and never put glass on glass.

## For agents

Agents tend to play safe with colour, and a safe hand-drawn app looks like a photocopy. If you drive skribble with a coding agent, put the rules above into its instructions (`AGENTS.md`, `CLAUDE.md`, or your tool's equivalent) together with a link to this page. The skribble repository's own `AGENTS.md` carries the same rules for the storybook, the example app, and the sites.
