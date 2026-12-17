# Where should the pen go?

**Use Notebook for the first visit, and let it become a timetable when there is a lot to compare.** Give the handwriting to the person speaking, the marker to the current choice and the moving pen to the next step. Keep times, prices, field labels and paragraphs steady. People should be able to tell where they are even if every illustration disappears.

## Try it in two minutes

[Open the local comparison](build/index.html) after [building it](#rebuild-the-comparison). Each column in **Ink test** uses the same server-rendered components. The other views deliberately change several design decisions together.

1. Start on **Homepage → Original**. Look for the install action. Switch to **Notebook** and check “Water the cactus”. Watch where the butterfly lands. Finish the list, then undo a check. Try **Show guides** off. The highlight and progress should still explain the list.
2. In **Planner**, find the host of the next stop. Open the stop, check it off, filter to Sunday and use **Next stop**. Scroll _inside_ the itinerary. Change directions without resetting the trip. Which choices stay clear when the drawing goes away?
3. In **Ink test**, leave the base pen at 2px. Compare the card, rule and two actions. Then drag the slider and tab through the buttons. Select each pen and compare the seams in the enlarged drawing. Toggle night paper. The pause control settles movement while keeping the destination visible.

The four Original homepage images come from a local build of `b0a0d4f5fa`, captured at 390 × 844 and 1280 × 860 in both appearances. Those are stills scaled to fit the comparison. Below 661px the study uses the phone capture. The planner is a new matched example, with real seeded `WiredBox` outlines and the sunny palette in Original. It illustrates what repeating a framed component can produce. The package leaves that choice to the author.

## Where the former page felt heavy

The former page had a useful cue in the instruction “Tap it. Then drag the pen.” Its arrow aimed at a working slider. The [new hero](../../../apps/skribble_site/lib/src/sections/hero.dart) keeps that relationship and moves the hint as a person completes each step.

| Where to look    | What competes for attention                                                                             | Change to try                                                                                                                                |
| ---------------- | ------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| Headline         | Yellow behind the category, another yellow band under the claim, then a coral line under the same claim | Keep the claim in handwriting with one tapered underline. Save yellow for the live task.                                                     |
| Action area      | The install link, demo link, command and copy action all have ink around them                           | One tomato button. Underline the second link. Put the copy affordance directly on the command.                                               |
| Demo             | Phone, checklist, theme switch, pen slider, streak and add button each ask for a decision               | Show a single working loop. Tick the box, update progress, find the new target. Give the other controls their own demonstrations lower down. |
| Lettering        | At small sizes, repeated irregular shapes make the intro, actions and controls harder to scan           | Plain skribble Noto for instructions, numerals and labels. Reserve Sketch for short notes.                                                   |
| Repeated content | A new coloured enclosure around every stop makes the gaps as salient as the trip                        | Start with aligned time, name, host and status. Draw rules from the time column onward. Leave a clear lane for the sequence.                 |

The phone and its pen slider now live in the pen comparison further down the landing page. The opening checklist gives the visitor one thing to try.

## Three viable directions

| Direction     | What makes it distinctive                                                                                                                     | Choose it for                                                                                          | What it costs                                                                                                                    |
| ------------- | --------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------- |
| **Notebook**  | A taped note, an uneven edge and a margin drawing that follows the work. A single side of the composition gets the sun, cactus and butterfly. | Product pages, forms, guided work and small tools. This is the best candidate for the general default. | A guide needs an actual destination and reserved space. A dashboard with ten butterflies would recreate the original problem.    |
| **Cut paper** | Bold Recursive display lettering, pieces of colour, an offset shadow and mostly unoutlined shapes. Day colours group several stops.           | Events, children's tools, onboarding, or a short choice between distinct categories.                   | The broad shapes and vertical gaps hide more of a long list. Repeating shadows on every component would add visual weight again. |
| **Typeset**   | A Fraunces headline, fine straight rules, compact rows and one small mark in the margin. Nearly all the sketching can go.                     | Reports, reading, comparison tables and the middle of a long work session.                             | Strongest density, weakest recognition as skribble. Keep a signature headline or annotation at a meaningful decision.            |

### How much actually fits?

We counted fully visible list items before scrolling in Chromium 157. Each view starts with the same eight stops, two completed, all details closed, default text size, embedded fonts and a 21rem (336 CSS pixel) list. Each appearance gave the same counts. At 1280px the study itself caps its width at 1150px.

| Viewport | Original example | Notebook | Cut paper | Typeset |
| -------- | ---------------: | -------: | --------: | ------: |
| 390px    |                3 |        4 |         3 |       4 |
| 712px    |                3 |        5 |         3 |       6 |
| 1280px   |                3 |        5 |         2 |       6 |

The first Notebook draft also showed three stops at 1280px. Its rows grew to 99px as lettering grew. Giving each row 10px above and below a minimum 44px control made the unexpanded row 64px, with room to grow for longer words. That change and dropping the outer gaps brought the entire Saturday into view. Shrinking the stroke by itself saves no layout space. More rows measure capacity. We have no evidence yet that a person finds a particular stop faster.

## What the research changes

- **Keep the page type familiar.** In two first-impression experiments, [Tuch and colleagues](https://research.google/pubs/the-role-of-visual-complexity-and-prototypicality-regarding-first-impression-of-websites-working-towards-understanding-aesthetic-judgments/) found an advantage for lower visual complexity and recognisable page structures. The landing page keeps a recognisable header, headline, action and demonstration. This evidence concerns initial appeal. It cannot settle a question about task speed.
- **Separate colour from clutter.** [Reinecke and colleagues](https://www.iis.seas.harvard.edu/papers/2013/reinecke13predicting.shtml) collected 548 volunteers' ratings of 450 sites. Colourfulness, complexity and viewer characteristics all mattered. A universally optimal palette would be a poor inference. Keep vivid sunny colours and change how many independent shapes call for attention. Cut paper explores that choice.
- **Organise the work before styling it.** [Linear's redesign account](https://linear.app/now/how-we-redesigned-the-linear-ui) shows how alignment across navigation and page headers can remove competing boundaries. [GOV.UK's task list](https://design-system.service.gov.uk/components/task-list/) makes the task name and succinct status a stable pair. In a flexible list, follow its [guidance for multiple tasks](https://design-system.service.gov.uk/patterns/complete-multiple-tasks/). Let people pick their order. A route through the day has an order. An inbox often does not.
- **Give different states different marks.** [Atlassian's border guidance](https://atlassian.design/foundations/border/) distinguishes a standard edge, a selected state and an independent focus ring. Being selected and having keyboard focus can happen at once. Preserve both, even on a monochrome display.
- **Draw attention with a purpose.** [De Koning and colleagues](https://link.springer.com/article/10.1007/s10648-009-9098-7) distinguish selecting an item, showing structure and connecting related information in instructional animation. The butterfly selects, the rows organise, the trail connects. The review also cautions that directing attention need not improve understanding. This is a hypothesis to test in an interface.
- **Let a character react.** [Duolingo's character work](https://blog.duolingo.com/building-character/) ties reactions to events. [Carbon's motion guidance](https://www.carbondesignsystem.com/building-blocks/foundations/motion/overview) reserves expressive movement for occasional moments. [Rough Notation](https://roughnotation.com/) demonstrates drawing several annotations in order. Combine these ideas by giving the new target a short arrival and keeping the rest still. Never delay a click until the drawing finishes.

## Two different reasons for changing thickness

**Between elements, width explains the interface.** The [Jaspr stylesheet](../../../packages/skribble_jaspr/lib/src/skribble_css.dart) now gives dividers and cards half the pen, secondary controls three quarters, and primary actions the full pen. The study preserves the former uniform stroke for comparison.

| Element                       | Notebook at 2px base                         | Colour or cue                                                    |
| ----------------------------- | -------------------------------------------- | ---------------------------------------------------------------- |
| Ordinary group in the planner | No enclosing stroke                          | Shared alignment. A short, decorative rule if it helps tracking. |
| Jaspr card or divider         | 1px, half the base                           | 46% ink mixed with paper in OKLab                                |
| Secondary button              | 1.5px, three quarters of the base            | 85% ink mixed with paper                                         |
| Primary or pressed button     | 2px, full base                               | Full ink. Primary keeps the tomato fill.                         |
| Visible keyboard focus        | Full base plus an independent solid 2px ring | 4px offset. The ring stays 2px as the base changes.              |
| Free annotation               | Fit to the word or illustration              | Use taper and pressure where they express a gesture              |

**Along one stroke, width explains the hand.** Roughness controls where the centreline goes. Pressure controls how much ink sits on each side. Varying both indiscriminately makes a long rule look damaged. Keep the centreline stable, change the width slowly, let the pen lift near the seam and use a lighter second pass only where it helps. Never reseed geometry on a state change. The user's eye should see the changed state, without a new silhouette jumping into place.

The four specimens are rendered by [the existing pen engine](../../../packages/skribble_rough/lib/src/pen.dart) from the same path, seed 8 and 3.2 design units. The slider controls the upper components independently. The nominal pressure amplitudes are 0, 0.04, 0.14 and 0.28 for uniform, fineliner, ink and brush. The presets also vary the ends and how a loop closes. Compare the almost even fineliner on a small control with the brush under a word. A pronounced seam is distracting on a table rule.

A non-scaling SVG stroke keeps its width when a card changes aspect ratio. A filled pressure outline, as used in `InkStroke` and demonstrated by [perfect-freehand](https://github.com/steveruizok/perfect-freehand), scales with its geometry. Stretch it to an arbitrary rectangle and horizontal and vertical sides can end up with radically different weights. Keep the responsive stroke for generic containers. Use pressure outlines for illustrations with a known aspect ratio. For a future variable-width card, try four fixed corners with straight edge segments that stretch only along their length. Test the seams on long and very short controls before offering it as a default.

## How a flourish earns its place

| Situation                | Visible behaviour                                                                                                                        | What remains without movement                                             |
| ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------- |
| Open a checklist         | A single butterfly flaps three times beside the first open task. Its body stays steady.                                                  | The marker, checkbox and progress count.                                  |
| Complete or undo a step  | Move the cue to the next visible, unfinished item. When the list is complete, the homepage guide returns to the heading.                 | The original input retains focus. A completion count updates.             |
| Scroll the route         | Each segment draws in the gutter as it enters the scrollport. Its arrowhead appears near the end. Reverse scrolling reverses the stroke. | The complete arrow, ordered stops, explicit times and statuses.           |
| Filter to a day          | Select a destination within the visible day. The last visible row has no outgoing arrow.                                                 | A text summary names the next stop, or explains that the day is complete. |
| Request the next stop    | Only the explicit button scrolls and focuses its summary.                                                                                | The summary remains a native disclosure and works with Enter.             |
| Browse unrelated records | Omit the trail. A line implies a relationship.                                                                                           | Column headings, stable alignment and the selected record.                |

A butterfly is a suggestion. Never attach one to a destructive action or use one in place of a validation message. A line should end beside the next heading, checkbox or labelled action, in a reserved gap. Clip it to the section. If a layout cannot spare that gap, drop the line. In a right-to-left layout put the gutter at inline start and check the drawing against the new reading order. The prototype uses English and a left gutter.

### What is native today

- Notebook is now the default in Flutter, Jaspr and Rust. Flutter bundles plain skribble Noto. Jaspr sites self-host the matching font. The earlier captures record the former homepage.
- The butterfly uses the project’s seed 8 contours. A stationary drawing can beat its wings on arrival. The interactive guide takes its previous screen position as the start of each new flight. Reversing a choice mid-flight turns it back immediately. Only the next open item carries the swipe.
- The [study](study.js) owns its tasks, filters, copy command and preview options. The homepage and study share the illustrations and the Jaspr flight helper. The planner and the other two directions remain experiments.
- Flutter’s [WiredGuide.butterfly](../../../packages/skribble/lib/src/motion/wired_guide.dart) follows a vertical position, mirrors its curve in right-to-left layouts and settles immediately when motion is off. The storybook places it beside the sketchbook’s checkbox and idea field.

### How to apply Notebook to another screen

1. **Keep the accent face for short notes.** Set the reading face on paragraphs, controls and data. Keep sketch faces on short display phrases, notes and diagrams. Use tabular figures where the font supplies them, as in [GOV.UK's typography utilities](https://design-system.service.gov.uk/styles/font-override-classes/). Keep the same column widths across filters. Run multilingual text and 200% zoom before adopting a new default.
2. **Design the repetition case first.** Build a row with time, name, owner, status and expandable detail. If two adjacent rows can share a boundary, remove the box. Put a tinted surface around the whole group when that helps establish context. Preserve framed cards for genuinely independent objects. Keep a stable reading baseline even if a hero note tilts.
3. **Make the destination a decision in the app.** The app can distinguish a suggested action from a selected item, a required step or the user's current focus. A library that automatically chases the first unchecked control cannot. Keep the guide purely visual and give every destination a visible label. For a form error, show a text summary linked to the invalid field. Place a short underline at the error only if it improves discovery.
4. **Check real tasks at different sizes.** Test a long editor, a data table and a multi-step form alongside the marketing page. Compare the same layout with guides off, static and animated. Counterbalance the order and change the task data between trials. Ask people to install the package, identify the next host, open Sunday's first stop and undo a mistaken check. Record first click, incorrect actions, completion time and where people lose their place. Separately ask which felt fun, tiring and recognisably skribble on first and repeated use. If movement adds errors, fall back to the static cue. If both perform alike, prefer the simpler version for frequent work.

## Checks and limits

The capture script reads computed CSS in Chromium, converts colours to 8-bit sRGB in a canvas and calculates relative luminance. These are ratios for the specified colours on the default surfaces. They exclude antialiased edge pixels, custom washes and wide-gamut overrides.

| Notebook colours                    |     Day |   Night |
| ----------------------------------- | ------: | ------: |
| Card or divider against paper       |  3.15:1 |  4.05:1 |
| Secondary button edge against paper | 10.66:1 | 12.52:1 |
| Full ink against paper              | 15.91:1 | 17.93:1 |
| Primary label against tomato        |  5.51:1 |  6.21:1 |

The first trial used a 40% mix, which measured 2.64:1 on day paper. The final 46% mix clears 3:1 in both appearances. Decorative hairlines can fade further if grouping remains obvious without them. Keep essential control boundaries and state cues at [3:1 against adjacent colours](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) and normal-size labels at [4.5:1](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html). Check actual backgrounds when embedding a button in a wash. Measure the [focus indicator](https://www.w3.org/WAI/WCAG22/Understanding/focus-appearance.html) independently. A 2px ring is a starting point, especially against uneven ink. Use generous click areas even when the drawing is small. The planner aims for roughly 44px controls, above the [24px WCAG minimum with exceptions](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html).

Motion is optional. Both the system preference and the study's pause control leave the information in place. See [animation from interactions](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html) and [pause, stop, hide](https://www.w3.org/WAI/WCAG22/Understanding/pause-stop-hide.html). The SVGs ignore pointer input, receive no focus and stay outside the accessibility tree. The comparison checks visible focus, native inputs, scroll-linked progress and reduced motion in Chromium. It still needs screen reader sessions, WebKit and Gecko testing, real touch devices, translated strings and observation of people using it. These checks do not establish WCAG conformance.

## Rebuild the comparison

From the workspace root, with dependencies installed, use the repository's [site build](../../../apps/skribble_site/bin/build.dart) and [study generator](../../../apps/skribble_site/tool/ink_study.dart). The latter accepts an optional path to a different site build for the bundled webfonts. Install Playwright and the additional Latin fonts in the ignored scratch folder. For a system Chromium set `CHROMIUM` to its executable and skip the browser download.

```sh
devenv shell -- site:build
npm install --prefix .audit --no-package-lock --ignore-scripts playwright @fontsource-variable/figtree@5.3.1 @fontsource-variable/fraunces@5.3.2
.audit/node_modules/.bin/playwright install chromium
export NODE_PATH="$PWD/.audit/node_modules"
node docs/design/ink-study/capture.cjs --notebook
devenv shell -- dart run apps/skribble_site/tool/ink_study.dart
node docs/design/ink-study/capture.cjs --study
```

Open `docs/design/ink-study/build/index.html` locally. All fonts, their licences, the homepage captures, CSS and interaction code are embedded. Only the outbound resource links need a network. Without the optional captures the page labels the Original homepage as a reconstruction. Without the optional fonts it uses system fallbacks. The build directory and `.screenshots/directions/` are ignored. Regenerating the captures records the current checkout, so keep a separate original build if the site itself changes.

Run `node docs/design/ink-study/capture.cjs --notebook` against the built homepage for light and dark screenshots and a check of keyboard focus, rapid direction changes and reduced motion. To include the former site in the study, pass a pre-Notebook build directory to the capture script before generating the study.
