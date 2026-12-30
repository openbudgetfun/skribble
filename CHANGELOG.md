# Changelog

All notable changes to this project will be documented in this file.

This changelog is managed by [monochange](https://github.com/monochange/monochange).

## [0.5.4](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.4) (2026-12-30)

Grouped release for `main`.

### Features

#### Give checkboxes and radios a shaded edge, a small tick, and options for both

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #376](https://github.com/openbudgetfun/skribble/pull/376)

A checked checkbox now has a small tick, clear of its edge all round. By day its edge is a deeper shade of the fill's own colour instead of dark ink; by night it stays light ink. A selected radio's ring follows the same rule. Empty, disabled, and focused controls keep their colours, sizes, and tap areas. In Rust, an empty checkbox or radio in a theme with its own ink takes the softer outline by day that built-in themes already had.

Choose another look for one control or for a whole theme:

- **Edge**: `shaded` (the default), `solid` for one colour throughout, or `ink` for dark ink by day and light ink by night. With `solid`, a bright fill deepens by day until it reads on the paper.
- **Tick**: `small` (the default) or `full`, the size it was.
- **Fill**: any colour, such as a category's own. The edge and the tick follow it.

In Flutter, `WiredCheckbox` and `WiredCheckboxListTile` take `edge`, `tickSize`, and `activeColor`; `WiredRadio` and `WiredRadioListTile` take `edge` and `activeColor`. `WiredThemeData.choiceEdge` and `WiredThemeData.tickSize` set them for a whole theme. `inkOn(wash)` changes the edge to ink where a shaded or solid one would not reach 3:1 on that wash.

```dart
WiredCheckbox(
  value: done,
  onChanged: onDone,
  activeColor: theme.accentAt(3),
  edge: WiredChoiceEdge.solid,
)
```

In Rust, `ChoiceStyle` holds the three, and `components::checkbox_in` and `components::radio_in` draw with it. A leptoskit app provides one with `provide_context(ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink))`, and `WiredCheckbox` and `WiredRadio` take `edge` and `fill` of their own, with `tick_size` on the checkbox.

To keep the look from before, use the `ink` edge with the `full` tick: `WiredThemeData(choiceEdge: WiredChoiceEdge.ink, tickSize: WiredTickSize.full)`, or `ChoiceStyle::DEFAULT.edge(ChoiceEdge::Ink).tick_size(TickSize::Full)`. An empty control then has a full ink outline, too.

If you draw `InkShape::Check` yourself on a canvas with an inset deeper than the default 3, the tick now shrinks with that inset. It ignored the inset before.

In Flutter, a class that `implements WiredThemeData` needs the new `choiceEdge` and `tickSize` getters. A class that extends it needs no change.

##### Upgrading from leptoskit_skribble 0.5

The new props change how many arguments `WiredCheckbox` and `WiredRadio` take when you call them as functions, with every argument in order. Those calls stop compiling. Pass `None` for the new arguments, which come after `disabled`: `fill`, `edge`, and `tick_size` on a checkbox, `fill` and `edge` on a radio. Or use the builder, which needs no change.

```rust
// Before
WiredCheckbox(label, checked, on_toggle, false, seed, theme, None, None);
WiredRadio(label, selected, on_select, false, seed, theme, None, None);

// After
WiredCheckbox(label, checked, on_toggle, false, None, None, None, seed, theme, None, None);
WiredRadio(label, selected, on_select, false, None, None, seed, theme, None, None);

// Before and after
WiredCheckbox::builder().label(label).checked(checked).on_toggle(on_toggle).build();
```

#### Tint night paper with `nightTint` by default

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #374](https://github.com/openbudgetfun/skribble/pull/374)

On night paper, `WiredThemeData.tintAt(index)` now returns `WiredPalette.nightTint(accentAt(index), fillColor)`, the colour skribble's Rust, Jaspr, and JavaScript themes already use. A dark panel glows faintly in its wash's own hue instead of greying out, and sunshine and tangerine take the deep indigo and berry red of an evening sky instead of turning olive or brown. Light paper is unchanged: 38% of the wash mixed in OKLab.

The paper counts as night when the theme's `textColor` is lighter than its `fillColor`, so custom dark themes and the themes `inkOn` returns follow it too.

`amount` is now nullable. Passing it still mixes exactly that much of the wash into the paper, by day and by night, so `tintAt(i, amount: .5)` is unchanged. For the old night colours, pass `amount: .38`.

If you extend `WiredThemeData` and override `tintAt`, make the parameter nullable: `Color tintAt(int index, {double? amount})`. An override that still takes `double amount` stops compiling.

Widgets that tint with `tintAt(1)` follow it at night: the row under the pointer or the keyboard in every menu skribble opens, such as those of `WiredCombo`, `WiredPopupMenuButton`, `WiredContextMenu`, `WiredAutocomplete`, and `WiredMenuBar`, and the `surfaceContainerHighest` colour and time picker dial of the Material theme built from a `WiredThemeData`.

### Fixes

#### Colour hatched cards in as Flutter does

_Packages:_ 🟢 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #375](https://github.com/openbudgetfun/skribble/pull/375)

A hatched card in `skribble_jaspr`, `skribble_core`, and `leptoskit_skribble` now matches Flutter's `WiredCard`: its lines are 7 px apart on the 320 by 200 card canvas, down from 10, and drawn with the full 2 px pen under the 1 px outline. Jaspr drew them at 1.5 px and the Rust core at 0.75 px. The gap comes from a new `hachureGap.card` entry in `design/tokens.json` (`kSkribbleHachureGapCard` in Flutter and Jaspr), so all three draw with one value. Flutter's card looks the same as before.

Only cards change. Boxes, circles, badges, and other hatched controls keep their gaps and their three-quarter pen.

The web and Rust hatching still stretches with the card. The lines are 7 px apart on a 320 by 200 card, as in Flutter, but about 10 px apart on a 960 by 200 card and about 9 px apart on a 320 by 560 one, where Flutter keeps 7.

##### Upgrading from skribble_core 0.2 and leptoskit_skribble 0.5

`skribble_core`'s `InkFill` has a new public field, `weight`: how wide a sketched pattern's lines are, as a share of the theme's pen. `Ink::sketched(weight)` sets it, and `Ink::filled` keeps the three-quarter weight, so ink built with `Ink::filled` draws as before. `InkFill` is not `#[non_exhaustive]`, so two kinds of code stop compiling:

- A struct literal needs the new field. Write `InkFill { style, tone, weight: 0.75 }` to keep the old look, or let `ink.filled(style, tone)` build the fill and change its weight with `.sketched(...)`.
- A pattern that names every field needs `..` or `weight`. Write `let InkFill { style, tone, .. } = fill;`, and do the same in `match` arms.

```rust
// Before
let fill = InkFill { style, tone };
let InkFill { style, tone } = fill;

// After
let fill = InkFill { style, tone, weight: 0.75 };
let InkFill { style, tone, .. } = fill;
```

Before 1.0, Cargo treats a minor bump as breaking, so this is `skribble_core` 0.3. `leptoskit_skribble` bumps a minor version with it because it re-exports `skribble_core` (`leptoskit_skribble::skribble_core`) and many of its types, including `Theme`, `Tone`, `FillStyle`, and `InkDrawing`. A 0.5.x patch that moved to `skribble_core` 0.3 would break 0.5 apps: those that also depend on `skribble_core` 0.2 would pass it types that no longer match the re-exported ones, and those that name `InkFill` through the re-export would hit the errors above. Upgrade the two crates together.

## [0.5.3](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.3) (2026-12-25)

Grouped release for `main`.

### Features

- **Colour in the rainbow, the comet, the wave, and the confetti.** `WiredDoodle.fillColor` did nothing for a drawing made only of open lines. It now swipes marker under the lines of `rainbow`, `comet`, `wave`, `confetti`, and `scribble`, so every doodle can be colourful. Leave `fillColor` out to keep plain ink. _Packages:_ 🟠 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #349](https://github.com/openbudgetfun/skribble/pull/349)
- **Pencil skeletons in the theme's own colour.** `WiredSkeleton` is now drawn in the theme's `activeColor`, mixed into its paper, instead of grey, so a page that is still arriving already looks like part of the app. By day that is a pale sky blue, and by night a glow on the indigo paper. Pass `color` for an ink of your own, which is drawn at low opacity as before. _Packages:_ 🟠 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #349](https://github.com/openbudgetfun/skribble/pull/349)

#### Give every control the same answer to a mouse, a finger, and the keyboard

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #354](https://github.com/openbudgetfun/skribble/pull/354)

Hovering, holding, tabbing to, or switching off a control now looks the same across the whole library, where it used to be a mix of Material's grey splashes, square outlines, and nothing at all.

- **Under the mouse and when held**, a control colours in: a splash of the theme's `activeColor` on bare paper, a deeper shade of its own colour on a wash. Text fields, chips, segments, rows, sliders, tabs, and calendar days do it too.
- **Reached by keyboard**, every control wears one hand-drawn ring that follows its shape, with a band of the `activeColor` inside it and a sliver of paper round the control, so it reads on a coloured card. The slider, the dropdowns, and the search bar used to have none, or one that was hard to see.
- **Switched off**, a control has no fill, a faded line, and muted words. A chosen one keeps a heavier line and its tick, its dot, or a faint wash of ink.
- **A field with a mistake** blushes, and its icon is as red as its line. The message has 2 more pixels of room above it.
- **With large text**, checkboxes, radios, switches, slider thumbs, navigation pills, and the icons beside words grow along.

New in the API:

- `WiredThemeData.pressedColor([fill])` and `errorPaper`, for controls of your own.
- `WiredCanvas.washColor`, and `wash` and `washColor` on `RoughBoxDecoration`, which colour ink in as a control is used.
- `WiredTextArea.enabled` and `WiredListTile.enabled`.

`WiredCheckbox`, `WiredRadio`, `WiredListTile`, `WiredExpansionTile`, `WiredDataTable`, and `WiredGridTile` no longer build a Material `Checkbox`, `Radio`, or `InkWell`, and work without a `Material` ancestor. If your widget tests look one of those up, look for the skribble widget or its text instead.

#### Say every control's name once, and let the keyboard reach all of them

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #364](https://github.com/openbudgetfun/skribble/pull/364)

A new test presses, measures, and tabs through 38 kinds of control and six kinds of text field. These changed to pass it:

- **Screen readers hear one control where they used to hear two.** `WiredListTile`, `WiredCupertinoListTile`, `WiredExpansionTile`, `WiredExpansionPanelList`, `WiredCarouselView`, `WiredGridTile`, `WiredAboutListTile`, and `WiredUserAccountsDrawerHeader` were announced as a named button with a nameless one inside. `WiredCheckboxListTile`, `WiredRadioListTile`, and `WiredSwitchListTile` are now one control with its name and its state.
- **Text fields know their labels.** `WiredTextArea`'s `labelText` and `WiredCupertinoSearchTextField`'s `semanticLabel` used to sit beside the field instead of naming it.
- **The keyboard reaches menu bars and calendars.** `WiredMenuBar` and the days of `WiredCalendar` are each one stop for the Tab key, and the arrow keys move inside. The menu key and Shift+F10 open a `WiredContextMenu`.
- **Taps land where the ink is.** `WiredSearchBar` and `WiredCupertinoSearchTextField` start typing wherever you tap them, not only on their line of text. Tabs answer down to the bottom of the bar, and colour swatches answer in the gaps between them.
- **Nothing is too small for a finger.** `WiredFloatingActionButton.small` is still drawn 40 pixels wide but takes 48 in a layout; pass the new `tapTargetSize: WiredTapTargetSize.shrinkWrap` for the old size. Segmented controls, `WiredCupertinoSlider`, `WiredCupertinoSearchTextField`, and a tappable `WiredStepper`'s last step are at least 44 pixels tall.
- **`WiredCupertinoTextField` answers like every other field**, with a ring while you write, a splash of colour under the mouse, and no fill when it is switched off, where it used to fade. `WiredCupertinoSearchTextField` has `WiredSearchBar`'s magnifier, text size, and room at the ends.

If your tests look for a row by its `semanticLabel` and its title together, look for the label alone: it now replaces the title and subtitle.

#### Make the first app you build look finished

_Packages:_ 🟠 _skribble_, 🟢 _skribble_icons_, 🟢 _skribble_emoji_, 🟢 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #361](https://github.com/openbudgetfun/skribble/pull/361)

The smallest skribble app now reads by day and at night without any setup, and every example you copy from pub.dev or the docs is a small working app: a garden planner, a price chart, a mood diary, an icon search, and a walk on a map.

- `SkribbleApp` lays the theme's paper under every route, so a page without a scaffold is no longer black.
- `WiredScaffold`, `WiredPageScaffold`, `WiredTabScaffold`, and buttons use the theme's lettering in an app without `WiredMaterialTheme`. Their text used to come out in Material's black Roboto, which can't be read on night paper. Inside a Material `Theme` of your own they still follow that theme.
- `WiredPageScaffold` and `WiredTabScaffold` are solid paper, where they used to be 30% of the fill colour over whatever was behind them.
- Dots in line icons are drawn. About 190 Lucide icons, such as `info`, `circleAlert`, `dice5`, and `calendarDays`, had lost theirs, and the dots of the "more" icon are now round.
- Candles and volume bars too narrow for an ink outline keep their mint and pink instead of going pale, in Flutter and in Rust.
- A mark in the same colour as the card it sits on deepens, so a ticked box shows on a sky-blue card. `WiredThemeData.inkOn` does this for `activeColor`, `markerColor`, and `accentColor`.

**Check your colours if you use `berry`, `ocean`, `citrus`, or `quiet`.** Their accent now comes last in `accents` instead of second, on every platform, so cards coloured with `accentAt(i)` don't match the primary button beside them. The other washes move up, and `citrus` swaps two of them to keep lime and sunshine apart. `sunny` is unchanged. Pass your own `accents` to `copyWith` to keep the old order.

#### Make every colourway as lively as sunny

_Packages:_ 🟠 _skribble_, 🟢 _skribble_emoji_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #353](https://github.com/openbudgetfun/skribble/pull/353)

Berry, ocean, citrus, and quiet now get the care the sunny colourway had.

- **Quiet is a real pastel colourway, by night too.** Its lilac, peach, sage, and butter are fresher, and its primary action is peach instead of the same lilac as its marker. On night paper it keeps those colours, where the marker, the accent, the active colour, and every card used to turn the same dusk violet.
- **Ocean has a sunshine wash** in place of lime, so its meadows have a yellow sun, and its skies are blue instead of aqua.
- **Aqua, lime, and magenta are a little softer**, so they no longer glare beside the other washes.
- `WiredMeadow` and `WiredMeadowFriend` paint by hue: the sun is yellow, the grass is green, and a squirrel is orange in every colourway that has those colours. So is the sun beside `WiredTimePicker`, whose clock face is paler, to stand out on a panel.
- `WiredLogo` draws a dark smile on a bright face at night.
- `WiredPalette.nightTint` and Rust's `night_tint` turn a peach into a rosy berry instead of brown.

The new `WiredThemeData.accentLike` gives your own drawings the same help:

```dart
final sun = theme.accentLike(WiredPalette.sunshine);
```

If you compare colours in tests, `WiredColorway.quiet` no longer uses `WiredPalette.dusk`, and Rust's `COLORWAY_QUIET_WASHES_DARK` has four washes instead of one. `dusk` is still in the palette.

#### Draw ordinary Material widgets with skribble's pen

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #360](https://github.com/openbudgetfun/skribble/pull/360)

An app that is part way through moving to skribble no longer looks like two apps. `WiredMaterialApp`, `WiredMaterialTheme`, and `WiredThemeData.toThemeData()` now give Material's own buttons, fields, chips, switches, sliders, cards, tabs, menus, dialogs, sheets, snack bars, and date and time pickers skribble's outlines, colours, lettering, and focus rings.

Two bugs go with it. Menus and pickers opened white on pale grey when an app only had a dark skribble theme: `toThemeData()` and `toColorScheme()` now follow the paper, and still take a `brightness`. And `IconButton.filled` drew its icon in the colour of the button, which hid it.

Things to check when you upgrade:

- To change a component back, use `copyWith` on the result of `toThemeData()`. Skribble's own widgets ignore these component themes.
- `toThemeData()` and `toColorScheme()` moved from `WiredThemeData` to an extension, `WiredMaterialThemeData`, which `package:skribble/skribble.dart` exports. Code that hides extensions or calls them dynamically has to import it.
- `inputDecorationTheme` now uses `RoughInputBorder` instead of `OutlineInputBorder`.

#### Let a breeze through the meadow

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #345](https://github.com/openbudgetfun/skribble/pull/345)

The flowers of a `WiredMeadow` lean with a pointer that brushes past them, then swing back until they are still. A tap sends a gust out both ways: flowers bow as it passes, the guest rocks on its feet, the butterfly is carried along, and the sails of a windmill turn. The scenery still never takes a tap from its child or from anything behind it, and nothing ticks once the air is still. Pass `breeze: false` to keep a meadow still. It is always still with motion off or the platform's reduced-motion setting.

- No flower hides the face of another, flowers in front of a landmark or a tree stay low, and flowers far away no longer shrink to specks.
- A picket fence stands clear of trees and keeps most of its pickets free of flowers.
- A tree near a rainbow grows under its middle or beside it, never across its foot.
- The butterfly stays away where it would have to settle on something.

#### Give each meadow a landmark of its own

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #343](https://github.com/openbudgetfun/skribble/pull/343)

`WiredMeadow` can hold a cottage, a windmill, a pond, a picket fence, a signposted path, a hot-air balloon, a market stall, or a stand of pines: pass a `WiredMeadowLandmark` as `landmark`, and move it with `landmarkPosition`. Each is drawn in the theme's washes with the scene's own pen, grows in with the flowers, mirrors in right-to-left layouts, and stays clear of the words. Flowers, trees, and clouds leave it room.

- The sun always shows at least half its face, where a far hill used to hide most of it, and a meadow's frame no longer changes its wobble each time the meadow is resized.
- Badges fill with the first of the theme's accents, bubblegum in sunny, instead of `accentColor`, so tomato marks only the primary action. That covers `WiredBadge` and the badges of navigation bars and rails. Pass `backgroundColor: theme.accentColor` to keep the old fill.
- A `WiredRadioListTile` keeps the same gap between its control and its label as the other list tiles.
- The frame of a `WiredForm` is inked like an idle field, so it shows on a coloured panel.

#### Answer a tap in the meadow

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #347](https://github.com/openbudgetfun/skribble/pull/347)

A tap in the flowers of a `WiredMeadow` now has a clear answer. A handful of petals in the theme's washes fly up behind the guest and flutter down, and the guest jumps and lands exactly where it stood. `breeze: false`, motion off, and the platform's reduced-motion setting still keep the meadow at rest.

- With `sky: false`, deep air over the hills fills all the way up: more clouds by day, more stars by night, and a longer wash of colour, so a short page on a tall window no longer ends in bare paper.
- `clouds: false` now holds without a sky too.

#### Make Notebook the default and guide readers between steps

_Packages:_ 🟠 _skribble_, 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #327](https://github.com/openbudgetfun/skribble/pull/327)

Use white paper, fine card and divider lines, medium control outlines and full ink on primary actions and selection. Flutter includes plain skribble Noto automatically. To retain Sketch, keep its package and set `font: WiredFont.notoSketch`. Jaspr sites can self-host `SkribbleNoto-Regular.ttf`.

Use `WiredGuide.butterfly` to follow a changing destination in Flutter or Jaspr. On the web, `skribbleGuideScript` moves a single butterfly between elements and `WiredGuide.trail` connects steps on scroll. The guides respect reduced motion.

#### Open dialogs, menus, sheets, and pickers on the same fresh paper

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #352](https://github.com/openbudgetfun/skribble/pull/352)

Everything that opens over the page now shares one sheet of paper, with a rounded hand-drawn edge in the control pen, and the page behind it dims to a thin veil of the theme's ink instead of Material's grey. It reads by day and by night, also when it is opened from a coloured card.

- `WiredDialog` takes `art`, a `title`, and `actions`, and lays them out as a note. The new `showWiredDialog` springs it in. Its default padding grows from 20 to 24 pixels.
- `showWiredSnackBar` and `WiredSnackBarContent` take a `leading` drawing and a `color`, and a `SnackBarAction` is drawn as a `WiredTextButton`.
- `WiredPopupMenuItem` takes `isDestructive`, which writes it in red under a line of its own.
- `WiredTimePicker` hangs a sun or a moon beside the time. Press it to move the time by twelve hours.
- Calendars and date pickers head their columns with `Sun` to `Sat` instead of initials.
- A finger that selects text gets slim pins instead of heavy handles, and selected words are washed in the ink around them, so they stay readable on coloured cards.
- `WiredThemeData.scrimColor` and `WiredThemeScope.paperOf(context)` are there for overlays of your own.

If your widget tests look up Material's `PopupMenuItem`, `SnackBarAction`, or `TextButton` inside these widgets, look for the text on them instead.

- **Give a slider room for a finger.** In a column, a `WiredSlider` used to be only as tall as its track, 4 pixels. Its thumb hung over whatever stood above and below, its line could run through its own label, and only a touch on the line itself moved it. It is now 48 pixels tall (`kWiredMinTapTarget`), like the other controls. If you had put space round it by hand, take that space out, or wrap the slider in a shorter `SizedBox` in a dense layout. _Packages:_ 🟠 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #349](https://github.com/openbudgetfun/skribble/pull/349)
- **Draw the slim progress ring with a steady hand.** `WiredCircularProgressIndicator` was a jagged line of ink on a track that almost vanished. It is now a smooth ribbon in the theme's `activeColor`, edged in ink, on a thin ink circle, so it matches `WiredSlider` and `WiredProgress`. `color` and `backgroundColor` still choose the ribbon and the track. The faint parts of the `dots` and `ripple` loaders are darker too, so they read on a coloured background. _Packages:_ 🟠 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #349](https://github.com/openbudgetfun/skribble/pull/349)

#### Make every widget feel like a spring day

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

A design council of five reviewers scored skribble round after round, and this is what they asked for.

- `WiredMeadow` draws hills, flowers, and a rising sun in the colourway's washes. At night they turn to a moon and fireflies. Give it a `child` to write in its sky, or `sky: false` to let it grow along the foot of a page.
- Idle controls are white paper. Buttons, chips, fields, unchecked boxes, radios, switches, and steppers fill with `fillColor`, so they stand off a tinted page.
- One marker pill, `kWiredMarkerPill` (60 by 36), marks the selected icon in every navigation bar and rail.
- Tints are richer: `tintAt` mixes 38% of a wash by day instead of 30%. Night tints mix 24% instead of 14%. Sunshine becomes a deep indigo and tangerine a berry red, and coloured cards keep a light rim.
- A focused `WiredInput` or `WiredTextArea` keeps its own line and wears the same ring as a focused button, so nothing beside it moves. A disabled button, icon button, or field has no fill, only its faded outline.
- Buttons are 44 pixels tall (`kWiredButtonHeight`) and chips 40 (`kWiredChipHeight`).
- `WiredCalendarDatePicker` draws its own month and year grids, and `WiredCupertinoDatePicker` lays out its own wheels, so neither wraps the platform's date picker any more. Menus open on rounded paper. `WiredTimePicker` has a clock face you can turn: touch it to move the hand of whichever half is marked.
- `WiredGlass` is frosted by moonlight at night, clear glass stays clear, and prominent glass has a full ink rim. A tooltip is a rounded slip of paper with 14 pixel text.
- `WiredThemeData.secondaryTextColor` writes captions and `idleLabelColor` the labels of unpicked chips and segments. `inkOn` keeps captions at 5:1 and errors red on any wash, and on a dark panel it keeps white ink and lets fields take some of the panel's colour. `washInkColor` is the other ink it can choose.
- `SkribbleGlyphs` has 60 drawings instead of 51, and `WiredIcon` uses its line drawings for arrows, chevrons, and outlined icons.
- `WiredHighlight` lies double along its lower edge, a shade deeper, as a real marker does (`WiredPalette.overlap`).
- `WiredIconButton.bare` is an icon button without a ring, for a quiet action on a coloured card.
- New options: `WiredMeadow.hills`, `WiredReorderableListView.spacing`, `WiredAppBar.contentWidth`, `WiredNavigationRail.showDivider`, `WiredTextArea.labelText`, and `WiredCupertinoTabBar` at 81 pixels by default.
- Fixes: a `WiredInput` that is switched off while on screen no longer redraws forever, a tap in the gaps of a control's drawing no longer reaches what is underneath, an extended `WiredFloatingActionButton` can collapse with motion off, and `WiredCupertinoTimerPicker` says "01 hour".
- `crampedText` skips pages an `IndexedStack` or `Offstage` hides, and lets a pill's limit grow with the text scale.

#### Keep dark emoji in sight on night paper

_Packages:_ 🟠 _skribble_emoji_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #350](https://github.com/openbudgetfun/skribble/pull/350)

Emoji drawn in dark ink, such as 🫥, 🖤, 🕸️, and 🐈‍⬛, no longer vanish on a dark theme. A line drawn straight onto the page takes the theme's light ink, and a dark shape that meets the page keeps its colour and gets a thin light rim. Emoji with colours of their own look the same as before.

`WiredEmoji`, `WiredAnimatedEmoji`, and `WiredEmojiText` do this by themselves. If you paint an `EmojiDrawing` or export an `EmojiVector` for a dark page, pass `palette: EmojiPalette.skribble.on(theme)`, or choose the light pen with the new `EmojiPalette.bareInk`.

#### Add animals for a meadow

_Packages:_ 🟠 _skribble_emoji_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #351](https://github.com/openbudgetfun/skribble/pull/351)

`WiredMeadowFriend` draws one of seventeen animals, or a mailbox, to stand in a `WiredMeadow`:

```dart
const WiredMeadow(
  guest: WiredMeadowFriend(MeadowFriend.rabbit),
)
```

Each is drawn flat in the ink and washes of the flowers around it, so it belongs in the field by day and by night, where an emoji with its own colours and shading can look stuck on. The storybook and the documentation site now use them.

- **Ink skribble Noto with a slightly wider pen.** The Soft level is now drawn with a pen 22% wider than the Sketch level's, so captions and other small text read more easily on white paper and at night. Letter shapes and the family name stay the same; letters are a touch wider, so check any label that only just fitted. _Packages:_ 🟠 _skribble_font_noto_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)
- **Add SkribbleMono Nerd Font builder, release zips, and terminal guide.** Add `bin/nerd_fonts.dart` to download and SHA-256-verify the pinned official Nerd Fonts patcher from `tool/asset_sources.txt`, patch all twelve `SkribbleMono` faces into standard `Nerd Font` and `--mono` `Nerd Font Mono` variants, verify representative icon codepoints and monospace metrics, and package three release zip archives. Wire archive generation into `publish_fonts.sh` / `publish:fonts` for main-group releases and publish a terminal installation and configuration guide at `docs/site/content/guides/nerd-fonts.md`. _Packages:_ 🟠 _skribble_font_roughen_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #332](https://github.com/openbudgetfun/skribble/pull/332)
- **Split an outline's second pass from its first.** `RoughSvg.fromDrawable(drawable, lightRepeats: true)` puts the second pass of a rough outline in the new `RoughSvg.repeat`, and `toPathElements()` strokes it at half the outline's width. Plain SVG strokes then look as light as the ink Flutter paints. Nothing changes unless you ask for it. _Packages:_ 🟠 _dart:skribble_rough_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #341](https://github.com/openbudgetfun/skribble/pull/341)
- **Fill shapes with a steadier hand.** Solid fills drift by hand every 24 pixels and glide in between, so a corner gets a nudge of its own while a curve stays round. Circles and ellipses fill along the new `ellipsePolygon`, whose points stray no more than a tenth of a pixel inside the curve, so the colour reaches the outline all the way round. The pen closes a shape more neatly: `closureDrift` defaults to 0.45 instead of 0.9. The Dart, TypeScript, and Rust engines still draw the same ink from the same seed. _Packages:_ 🟠 _dart:skribble_rough_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

#### Letter the first frame of a Jaspr page

_Packages:_ 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #342](https://github.com/openbudgetfun/skribble/pull/342)

`SkribbleHead` goes in a document's `<head>` and gives the page everything its first frame needs: the stylesheet, the Latin core of skribble Noto embedded in the page, and a fallback font of the same size. Text is never missing or drawn in a system font first, and it doesn't move.

```dart
Document(
  head: [const SkribbleHead(fontUrl: '/fonts/SkribbleNoto-Regular.ttf')],
  body: App(),
)
```

`fontUrl` is optional and serves the characters outside the core. Use `SkribbleFonts` on its own if your site links `skribbleCss` as a file, and `skribbleInlineFontScript` to embed a small font of your own. `skribbleCss` now declares `SkribbleNoto Fallback` and lists it in `--skribble-font`; add it to your own stack if you override that property.

- **Match Flutter's paper controls and evening tints in Jaspr.** Secondary buttons fill with paper, so they stand off a tinted section, and a disabled button gives up its fill and writes its label in the muted ink. Highlights draw an opaque marker swipe with softer ends. Tints mix 38% of a wash by day, and the night tints use the same 24% mix, deep indigo, and berry red as Flutter's `WiredPalette.nightTint`. Outlines are as light as Flutter's: the pen's second pass is a path of its own, `skribble-ink-repeat`, at half the width. Existing markup keeps working; only the drawing changes. _Packages:_ 🟠 _skribble_jaspr_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #340](https://github.com/openbudgetfun/skribble/pull/340)

#### Colour buttons in under the mouse, and ring them in ink and sky

_Packages:_ 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #354](https://github.com/openbudgetfun/skribble/pull/354)

`WiredButton` now answers a visitor the way Flutter's does. Under the mouse it colours in half way to its pressed colour, and all the way when it is held. Keyboard focus draws a ring of ink 4 px outside the button, with a band of `--skribble-active` inside it and a sliver of paper round the button, so the ring stays clear on a coloured card.

Under `forced-colors: active` a button keeps the system's colours and leaves the splash out.

#### Bring the spring meadow to the web, and keep corners round

_Packages:_ 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #356](https://github.com/openbudgetfun/skribble/pull/356)

`WiredMeadow` gives a Jaspr page the focal place Flutter's screens have: rolling hills with flowers, clouds, a sun, and a butterfly behind its header, and a moon, stars, and fireflies by night. `rabbit`, `rainbow`, and `trees` add more to find, and `WiredMeadow.hills` draws the hills alone for the foot of a page. It needs no JavaScript, takes its colours from the page's washes, and keeps still when the reader asks for less motion. Size and recolour it with the new `--skribble-meadow-*` properties.

The frame of a `WiredBox`, `WiredCard`, or `WiredButton` now keeps its corners round and its line 3px inside the element at any size. Wide, low cards used to squash them into flat ovals. The frame is drawn from `<path>` and `<line>` strokes inside a group, so a stylesheet or a script of yours that looks for a single `path.skribble-ink-outline` should look for `.skribble-ink-outline`. Hatching stays inside the frame.

Other fixes:

- A `WiredButton` with an `href` is as tall as one without. It used to be 24px taller.
- A tinted card or box is coloured up to its drawn line, instead of poking out of its round corners.
- A sketch, a button, or a divider on a solid wash keeps dark lines and white paper by night, like Flutter's `inkOn`. `--skribble-wash-paper` is new.
- A `WiredCircle` around one digit is round.
- In loosely set text, a highlight keeps to the words instead of growing with the line height. An underline sits closer to its words, and a boxed word has 0.5em of room at each side.

`example/main.dart` is a garden journal that uses every component, and writes to the file you name.

### Fixes

- **Draw a clean picket fence.** The pickets of `WiredMeadowLandmark.fence` keep crisp corners. Their ink used to clot into dark wedges at the feet and tips. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #363](https://github.com/openbudgetfun/skribble/pull/363)
- **Hold every platform to one component parity fixture.** Record Flutter's real component recipes in `design/component-parity.json` and check Jaspr and Rust against it. Each parity test lists known differences with their current values, so a visual change fails until every platform matches or the difference is documented. _Packages:_ 🟢 _skribble_, 🟢 _skribble_jaspr_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #338](https://github.com/openbudgetfun/skribble/pull/338)
- **Draw disabled radios and switches in muted ink.** A disabled radio or switch that was chosen now draws its outline and mark in skribble's muted ink, with no active wash on the radio or the track. Its enabled styling, stroke widths, and semantics are unchanged. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #331](https://github.com/openbudgetfun/skribble/pull/331)

#### Generate platform design constants from one token file

_Packages:_ 🟢 _skribble_, 🟢 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #337](https://github.com/openbudgetfun/skribble/pull/337)

Add `design/tokens.json` as the single authored source for the shared swatches, colourways, pen widths, outline weights, tint parameters, roughness presets, default font family, corner radii, padding, and motion durations. `tool/sync_design_tokens.dart` validates the file and writes the constants used by `skribble`, `skribble_jaspr`, and `skribble_core`; `fix:tokens` and `lint:tokens` run the generator and its stale-output check through `fix:all` and `lint:all`.

All rendered output stays unchanged in this PR. Values unique to one platform or deliberately different between platforms remain hand-written beside that platform's code.

#### Draw 44 Material icons in place

_Packages:_ 🟢 _skribble_, 🟢 _skribble_icons_material_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #350](https://github.com/openbudgetfun/skribble/pull/350)

`add_call`, `edit_document`, `sunny`, `snowing`, `motorcycle`, `eco`, and the other icons that Flutter takes from Material Symbols were drawn a whole icon above where they belong, over whatever was there. They now sit in their own box like the rest. The icon generator moves any drawing whose `viewBox` doesn't start at zero, so your own sets are drawn in place too.

The pen for an icon's outline and fill no longer depends on the size of its `viewBox`. `WiredIcon` and `WiredSvgIcon` draw a 960-unit icon with the same line as a 24-unit one, where the line used to be too fine to see. The CoreUI brand icons, on a 32-unit grid, get a slightly stronger line that matches the other sets.

#### Colour menu marks, drawers, and the Cupertino slider

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #351](https://github.com/openbudgetfun/skribble/pull/351)

- `WiredCheckboxMenuButton` and `WiredRadioMenuButton` fill their mark with the theme's `activeColor` when chosen, as `WiredCheckbox` and `WiredRadio` do. An idle mark uses the control pen, and a disabled one is muted. The checkbox has tighter corners, so it no longer reads as a radio button, and both marks are 24 pixels wide.
- `WiredDrawer` and `WiredNavigationDrawer` open on the theme's paper instead of Material's grey.
- The chosen part of `WiredCupertinoSlider` fills with the active colour, as thick as `WiredSlider`'s, instead of showing only an outline.

- **See what each package draws on its pub.dev page.** The pages for the widgets, charts, emoji, icons, and Noto lettering open with a picture of what is inside, drawn with the package itself. _Packages:_ 🟢 _skribble_, 🟢 _skribble_icons_, 🟢 _skribble_emoji_, 🟢 _skribble_font_noto_, 🟢 _skribble_font_noto_sketch_, 🟢 _skribble_font_noto_lively_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #362](https://github.com/openbudgetfun/skribble/pull/362)

#### Match Flutter Notebook roughness, radii, and night tints

_Packages:_ 🟢 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #335](https://github.com/openbudgetfun/skribble/pull/335)

Draw Jaspr shapes at Flutter's playful 1.1 roughness and round cards at radius 16. Night tints now follow `WiredPalette.nightTint`, mixing 24% of a wash into night paper, lifting their chroma, and turning warm washes to deep indigo and berry red; washed cards soften their outlines into their own fill.

Button labels are 16px at weight 600 primary and 500 secondary with the 44px tap target, underline highlights default to the accent colour, and draw and highlight swipe timings match Flutter at 650ms and 560ms. Correct the React Native `Sketch` examples to Notebook ink and sunshine colours and the stale roughness and focus-ring docs.

- **Match Flutter underlines, disabled buttons and focus corners.** Fix the remaining cross-platform parity differences: underline highlights draw at twice the theme pen in `skribble_core` and `skribble_jaspr` (4 px at the default 2 px pen) as Flutter's slightly rising, bowed cubic while strikethrough, circle, box and marker highlights keep the base pen. The Rust underline uses a short anchored strip so stretching keeps its hand; Jaspr draws the same cubic in its inline overlay. Jaspr disabled buttons now swap to Flutter's disabled colours instead of fading with opacity, covering both `:disabled` and `aria-disabled="true"` and using `GrayText` under forced colours. Jaspr's button focus ring stands 4 px outside the button. The landing page uses the current Flutter pen presets and night tints, and the JavaScript and Rust guide examples use the sunshine swatch. _Packages:_ 🟢 _skribble_jaspr_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #339](https://github.com/openbudgetfun/skribble/pull/339)

## [0.5.2](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.2) (2026-12-16)

Grouped release for `main`.

### Features

#### Compact Iconify icon catalogs and add tree-shakeable MaterialRoughIcons

_Packages:_ 🟢 _skribble_, 🟢 _skribble_icons_simple_, 🟢 _skribble_icons_lucide_, 🟢 _skribble_icons_bxs_, 🟢 _skribble_icons_cib_, 🟠 _skribble_icons_, 🟠 _skribble_icons_material_, 🟠 _skribble_emoji_gen_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #323](https://github.com/openbudgetfun/skribble/pull/323)

- **Iconify catalog compaction (`skribble_emoji_gen`, `skribble_icons_{simple,cib,lucide,bxs}`, `skribble_core`)**: Added `minBendLength` to `SvgTransform.path` / `extractShapesFromMarkup` so micro-edges shorter than 2 units stay straight lines instead of inflating into 3-decimal cubics, compacted all generated Iconify SVG paths with `compactSvgPath`, and omitted redundant default `fillRule: WiredSvgFillRule.nonZero`. Compressed pub archive sizes dropped by 1.9–3.3× (`skribble_icons_simple` 3.00 → 1.00 MiB, `skribble_icons_cib` 1.00 → 0.30 MiB, `skribble_icons_lucide` 0.33 → 0.17 MiB, `skribble_icons_bxs` 0.18 → 0.08 MiB), and `rust/core/src/icons/lucide.rs` shrank from 1.8 MB to 1.1 MB.
- **Tree-shakeable `MaterialRoughIcons` (`skribble_icons_material`, `skribble_icons`, `skribble` generator)**: Emitted `abstract final class MaterialRoughIcons` with named `static const WiredSvgIconData` entries (including legacy aliases) mirroring Flutter's `Icons`, backed by `kMaterialRoughIcons`, cutting a single-icon release web build from 3.74 MB (1,186 KB gz) to 1.26 MB (420 KB gz). Removed unused `material.dart`/`cupertino.dart` imports from `skribble_icons_material.dart`.
- **Example app & size budgets**: Migrated `apps/skribble_example` off `registerSkribbleIcons()` to `SkribbleGlyphs` + `MaterialRoughIcons.notes`, and tightened compressed package-size budgets for all icon catalog packages in `scripts/package_size_budgets.txt`.

#### Speed up icons and emoji, compact emoji art, and add tree-shakeable emoji constants

_Packages:_ 🟠 _skribble_, 🟠 _skribble_emoji_, 🟠 _skribble_emoji_gen_, 🟠 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #322](https://github.com/openbudgetfun/skribble/pull/322)

- **`skribble_rough`**: Added `InkStroke.fromPoints` to sample polyline contours directly without intermediate `Op`/`PointD` allocations.
- **`skribble`**: Added pure-Dart `waverSvgPath`, `waverOval`, and `WaveredContour.toInkStroke`, bypassing Skia `PathMetric` FFI round-trips; hoisted `_WaverField` boundary trig; cached `WiredSvgIconData.hashCode` and `WiredSvgPathPrimitive.hashCode`; split colour-independent `WiredSvgIconGeometry` from `WiredSvgIconPainter` so ink and marker colour changes reuse prepared geometry; and switched icon hachures to fast rough centrelines.
- **`skribble_emoji` & `skribble_emoji_gen`**: Compacted generated emoji SVG paths with `compactSvgPath`, hoisted repeated path constants, and added tree-shakeable `SkribbleEmojis`, `SkribbleEmojiArt`, `WiredEmoji.entry`, `WiredEmoji.art`, and `emojiDrawingForArt` so apps that name their emoji drop unused catalog entries and artwork in release builds; replaced per-entry `RegExp` calls in `EmojiEntry.identifier` with a single-pass code-unit loop; deduplicated contour wavering and cached per-shape `Paint` objects in `EmojiDrawing`; and tightened the `skribble_emoji` compressed package-size budget.

#### Simplify rough ink outlines and cache decorations, glass, and boil frames

_Packages:_ 🟠 _skribble_, 🟠 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #320](https://github.com/openbudgetfun/skribble/pull/320)

Rough pen outlines now simplify collinear points within a sub-pixel tolerance (cutting quadratic curves on a card by over 12x), `CompactSvgInkOutline` adds compact RDP-simplified SVG export to Dart, and number formatting and scanline hatching avoid per-coordinate `RegExp` and per-scanline list allocations.

In Flutter, `RoughDrawing` defaults sketched fills to fast rough centrelines (with `inkSketch: true` available when variable-width hatch strokes are wanted), adds `RoughDrawing.layers` for multi-layer cached painters (`WiredGlassInkBase` and the search magnifier), compares `RoughBoxDecoration.filler` by value with a shared bounded LRU cache, and gives `WiredCanvas` a per-element LRU cache so `WiredBoil` recycles prepared drawings with zero steady-state regenerations.

### Fixes

- **Compact TrueType glyf outlines in Recursive fonts and tree-shake docs icons.** `TrueTypeFont` now encodes simple glyph coordinates losslessly with OpenType short-vector deltas, repeated-coordinate flags, and run-length-encoded flag runs, shrinking static Recursive faces by ~33% (saving 16.6 MB uncompressed and 3 MiB compressed across `skribble_font_recursive` with zero pixel changes). The documentation site also registers only the Material icons its live examples and map demos render, tree-shaking the rest of the 8,600+ icon catalog from its deferred web bundle. _Packages:_ 🟢 _skribble_font_recursive_, 🟢 _skribble_font_roughen_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #325](https://github.com/openbudgetfun/skribble/pull/325)

## [0.5.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.1) (2026-12-12)

Grouped release for `main`.

### Features

#### Soften outlines so focus and selection stand out

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #315](https://github.com/openbudgetfun/skribble/pull/315)

Card outlines pick up the colour of their wash. Dividers, app bar lines and disabled outlines use quiet ink. Idle controls use a stronger outline, and focus rings and selected chips keep full ink.

Use `theme.copyWith(softenBorders: false)` to restore uniform outlines. Setting `borderColor` also turns softening off unless you pass `softenBorders: true`.

## [0.5.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.5.0) (2026-12-10)

Grouped release for `main`.

### Breaking changes

#### Apps declare the Recursive faces they use

_Packages:_ 🔴 _skribble_, 🔴 _skribble_font_recursive_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #302](https://github.com/openbudgetfun/skribble/pull/302)

`skribble_font_recursive` no longer registers its 129 faces. Before, every app that depended on `skribble` bundled all of them, about 57 MiB, even with the default Skribble Noto Sketch lettering, because `skribble` depends on the package. The faces now live in `lib/fonts/`, and an app lists the ones it uses in its own pubspec, so it bundles only those.

An app that selects `WiredFont.casual`, `WiredFont.linear`, or `WiredFont.mono` adds the faces for its typeface and level. The new `pubspec_fonts` command prints the entries. By default it prints the four weights skribble's widgets use, upright, about 1.4 MiB:

```bash
dart run skribble_font_recursive:pubspec_fonts --font casual --level playful
```

```yaml
flutter:
  fonts:
    - family: SkribblePlayful
      fonts:
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Regular.ttf
          weight: 400
        # ...Medium 500, SemiBold 600, Bold 700
```

The families register under their plain names, so `WiredThemeData.fontPackage` and `WiredFont.package` are now null for them, and `qualifiedFontFamily` is the plain family name, such as `SkribblePlayful`. A `TextStyle` of your own drops `package: 'skribble_font_recursive'`:

```dart
// Before
TextStyle(fontFamily: 'SkribbleMonoPlayful', package: 'skribble_font_recursive')
// After
TextStyle(fontFamily: 'SkribbleMonoPlayful')
```

A `DefaultTextStyle` of your own that sets `package: theme.fontPackage` makes Flutter prefix a child's plain family with that package, so set it with `fontFamily: theme.qualifiedFontFamily` and no `package`, as `WiredTheme` does.

`WiredFont.package` is now `String?`. `WiredFont.assetPackage` and `WiredFont.assetPackageFor(family)` still name `skribble_font_recursive` as the package that ships the files. `skribble_font_recursive` exports `skribbleRecursiveFaces`, `selectRecursiveFaces`, and `recursivePubspecFonts` for building the entries from Dart.

### Features

#### Brighter, more colourful skribble in light and dark

_Packages:_ 🟠 _skribble_, 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #303](https://github.com/openbudgetfun/skribble/pull/303)

skribble looked faded: everything sat on cream paper, every selected or switched-on control was the same sunshine yellow, and dark mode was a grey plum. The palette and how the widgets use it are revamped so a screen is bright and multi-coloured by default.

- **Clean paper and a deep night.** `WiredPalette.paper` is clean white with a whisper of pink (`#fffafe`) instead of cream, `ink` is a deeper indigo (`#2a1a40`), and `night` is a deep indigo (`#181232`) instead of grey plum. `paperBackgroundColor` no longer lifts dark paper toward white, which greyed it out.
- **Vivid colours at the edge of the gamut.** Every vivid swatch is defined in OKLCH and sits at the edge of sRGB for its lightness. `WiredPalette.magenta` is new. Each still reads with indigo or night lettering at 4.5:1 or better.
- **Each role has its own colour.** `WiredThemeData.activeColor` (sky blue in sunny) fills switched-on switches, checked checkboxes, selected radios, slider and progress fills, and completed steps; `markerColor` stays the highlighter for selection, and `accentColor` the primary action. Every `WiredColorway` gains `active` and `activeFor`, and `onActiveColor` gives the ink for marks on it. The sunny washes now start with bubblegum, so the first card is no longer yellow.
- **Tints.** `theme.tintAt(index)` mixes a wash into the paper for big surfaces, and `WiredPalette.mix` blends any two colours in OKLab, the same as CSS `color-mix(in oklab, …)`.

`skribble_jaspr`'s stylesheet uses modern CSS colour: hex values that upgrade to wider-gamut `oklch()` on Display P3 screens, `light-dark()` pairs that follow `color-scheme` (so `color-scheme: dark` pins a subtree to night paper), `--skribble-active` and `--skribble-on-wash`, text on solid washes that stays readable in dark mode, and `skribble-tint-1` to `skribble-tint-6` classes mixed with `color-mix(in oklab, …)`. Highlights draw at full strength instead of 90% opacity, which turned muddy on night paper.

`skribble_core` follows the same values. `Colorway::active`, `Theme::active`, and `Theme::on_active` are new, and switches and progress bars fill with the active colour. `Palette` gains a public `active` field, so code that builds a `Palette` with a struct literal must set it.

Apps that relied on the old values can pin them: pass `fillColor`, `textColor`, `borderColor`, and `activeColor: theme.markerColor` to `WiredThemeData`, or pick `WiredColorway.quiet` for the calm look.

#### A design pass: clearer selection, readable controls, and glowing night panels

_Packages:_ 🟠 _skribble_, 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #306](https://github.com/openbudgetfun/skribble/pull/306)

A council of five design reviewers (visual, accessibility, typography, system, and craft) scored skribble's storybook, example app, and landing page from screenshots over several rounds. These are the widget changes that came out of it.

- **Night tints.** `WiredPalette.nightTint(wash, night)` mixes a wash into night paper in OKLab and lifts its colourfulness, so dark panels glow in the wash's own hue instead of turning grey, olive, or brown. `WiredMaterialBanner` uses it on night paper, with the marker drawing the outline.
- **One selection mark.** `WiredCupertinoTabBar` puts the selected icon on a marker pill, like the other navigation controls. It gains `indicatorColor`, `activeColor` and `inactiveColor` now default to the theme, and its least `height` is 70 (was 50) so the pill keeps the ink padding around the icon. A selected `WiredInputChip` fills with the `markerColor` and writes in `onMarkerColor`, like choice and filter chips.
- **Switched-on colour.** `WiredRangeSlider` washes the chosen range in the `activeColor`, and `WiredCircularProgress` draws a broad arc in it (`strokeWidth` now defaults to 6).
- **Readable labels.** Chip labels are 14 pixels. `WiredFilledButton` sets its label at weight 600, and a disabled one keeps a pale trace of its wash. `WiredTextButton` draws a hand-drawn underline. Label badges sit on the child's corner instead of covering the icon, and `WiredBottomNavigationBar` labels share a baseline.
- **Icons.** `WiredIcon` and `WiredSvgIcon` take a `markerColor` for the `marker` fill style.
- **Time picker.** The clock face is a soft sky tint with hour ticks, and the minute hand is the accent colour.
- **Glass labels.** Each `WiredGlass` variant picks its label ink and halo for what shows through it, so tinted and clear panes keep their contrast.

`skribble_charts`: when hand-drawn, falling candles are solid and rising ones hatched, volume bars follow the same rule with rough sides, and indicator lines are 2.2 pixels wide with round caps.

`skribble_jaspr`: `WiredButton`, `WiredBox`, and `WiredCard` draw rounded rectangles like the Flutter widgets (`InkShape.roundedRectangle` with `InkCanvas.radius`), and `WiredBox` pads `0.8rem 1.25rem` so content keeps 8 pixels from the ink.

#### Glowing warm panels at night, a marker tab bar, and readable badges

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #308](https://github.com/openbudgetfun/skribble/pull/308)

Round 6 of the design council.

- **Warm night tints.** `WiredPalette.nightTint` turns sunshine and tangerine into a raspberry plum and a wine on night paper, instead of a grey-mauve or brown, so every dark panel glows.
- **One selection mark.** `WiredTabBar`'s selected tab sits on a marker pill with its label in `onMarkerColor`, in place of a heavier underline stroke.
- **Badges.** Badge labels on `WiredBadge` and the navigation icons are 11 pixels, with a little more room inside the pill.
- **Date picker.** `WiredCalendarDatePicker` sets its month name in full ink, tighter, and with narrower side padding, so "December 2026" fits on a phone.
- **Charts.** `WiredChartStyle.fromTheme` uses a berry for falling candles in place of a ticker red, and grape as the first indicator colour.

#### Bigger tap targets, larger button labels, and one calendar look

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #309](https://github.com/openbudgetfun/skribble/pull/309)

Round 7 of the design council.

- **48 pixel tap targets.** `WiredChoiceChip`, `WiredFilterChip`, `WiredInputChip`, `WiredActionChip`, and `WiredIconButton` take taps across at least 48x48 (`kWiredMinTapTarget`) through `WiredTapTarget`, with the drawing unchanged and centred. Chips therefore lay out 48 pixels tall while drawing 36, and their semantics cover the whole target. The input chip's close button draws an 18-pixel cross in a 32x32 target.
- **Button labels.** Rectangular buttons set their label at 16 pixels, medium weight, where they inherited 14. A label's own `TextStyle` still wins, and `labelWeight` still sets the weight.
- **One calendar look.** `WiredCalendarDatePicker` marks the picked day and year with the same highlighter swipe as `WiredCalendar`, in place of a filled circle, sets the month, arrows, and weekday initials in full ink, and no longer rings today.

#### Give small controls a 48 pixel tap target

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #297](https://github.com/openbudgetfun/skribble/pull/297)

`WiredSwitch`, `WiredCheckbox`, `WiredToggle`, and `WiredCupertinoSwitch` drew small and took taps only on their ink: the checkbox on 27x27 logical pixels, the switch on 60x24. That is under the 48 dp minimum touch target in Material's accessibility guidance and Apple's 44 pt. Each now takes taps across at least 48x48, with the drawing unchanged and centred, and a tap in the padding counts as a tap on the control. The checkbox therefore lays out 48x48, the switch 60x48, and the Cupertino switch 52x48.

Pass `tapTargetSize: WiredTapTargetSize.shrinkWrap` to claim only the drawing, for example where a list tile already takes the tap. `WiredTapTarget` gives a small control of your own the same padded target, and `kWiredMinTapTarget` is the 48 pixel minimum.

- **Add WiredGlass, hand-drawn glass for bars, sidebars, and floating controls.** `WiredGlass` draws a pane of frosted glass with skribble's ink: it blurs and brightens whatever scrolls behind it, edges it with a rough rim, and catches the light with two brush-stroke glints, in the spirit of Apple's Liquid Glass. Pick a `WiredGlassVariant` (`regular`, `clear`, `tinted`, or `prominent` for the one loud action), group neighbouring panes in a `WiredGlassGroup` so they share one backdrop read, and tune every pane below a `WiredGlassTheme` with a `WiredGlassStyle`. `reduceTransparency` swaps the blur for an almost-opaque frosted fill, and high-contrast mode draws a solid, heavier rim. Keep glass on the navigation layer (toolbars, sidebars, tab bars, floating buttons) and never stack glass on glass. The storybook has a Glass page and the docs a Glass widget page. _Packages:_ 🟠 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #304](https://github.com/openbudgetfun/skribble/pull/304)

#### Name every icon as a constant so builds ship only the icons they use

_Packages:_ 🟠 _skribble_icons_simple_, 🟠 _skribble_icons_lucide_, 🟠 _skribble_icons_bxs_, 🟠 _skribble_icons_cib_, 🟠 _skribble_emoji_gen_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #296](https://github.com/openbudgetfun/skribble/pull/296)

Each Iconify set now has a class with one constant per icon: `LucideIcons`, `BxsIcons`, `CibIcons`, and `SimpleIcons`. Draw `WiredSvgIcon(data: LucideIcons.house)` and a release build keeps only the icons the app names, because the compiler drops every constant nothing references. Before, the only way in was a lookup by string, which kept the whole set: a web app that draws one Lucide icon by name builds to a 1.07 MB `main.dart.js`, and 2.33 MB when it looks the same icon up by string. Apps that copied the icons they use into their own constants with a script can name them here instead.

Members are the icon's name in lowerCamelCase (`a-arrow-down` is `aArrowDown`). A name that would start with a digit gets a leading `$` (`SimpleIcons.$1password`), a Dart reserved word gets a trailing `_`, and `_` keeps two numbers apart (`arrow-down-0-1` is `arrowDown0_1`). The `k…Icons` maps and the `lookup…ByIdentifier` functions are unchanged; the maps now point at the named constants. `skribble_emoji_gen` gains `iconMemberName` and `iconMemberNames`, which fail on a name clash rather than drop an icon.

#### Draw Lucide icons from Rust

_Packages:_ 🟠 _skribble_emoji_gen_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #298](https://github.com/openbudgetfun/skribble/pull/298)

`skribble_core` gains an `icons` module and an `icons-lucide` feature with the 2,056 Lucide outline icons as hand-drawn path data, the same geometry as the Flutter `skribble_icons_lucide` package. Each icon is a constant (`icons::lucide::HOUSE`), so the linker keeps only the icons an app names, and `Icon::drawing(tone)` turns one into an `InkDrawing` any renderer can paint. `lucide::by_name` and `lucide::NAMES` cover names chosen at runtime. Rust apps no longer need to parse the Dart catalog to vendor icon paths.

The module is generated from the Dart catalog by the new `generate_rust_icon_set.dart` in `skribble_emoji_gen`, and `scripts/generate_iconify_sets.sh --check` fails when the two differ.

- **Draw multi-colour scenes with `WiredSketch.layers`.** Sites built with `skribble_jaspr` drew each doodle as its own `WiredSketch`, one shape and one ink colour per `<svg>`, so a small illustration meant stacking positioned sketches or hand-writing SVG paths. `WiredSketch.layers` draws several `SketchLayer` shapes (rectangle, ellipse, line, polygon, curve) in one `<svg>`, bottom first. Each layer is a `<g class="skribble-sketch-layer">` with its own `color`, `fill`, `fillStyle`, `seed`, `roughness`, and `classes`, so `skribble-wash-1` to `skribble-wash-6` colour-code it from the stylesheet. _Packages:_ 🟠 _skribble_jaspr_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #299](https://github.com/openbudgetfun/skribble/pull/299)

### Fixes

- **WiredCalendar marks the selected day with the highlighter.** `WiredCalendar` marked the selected day with a circle that left too little room around a two-digit day in a phone-width cell, so from the 10th of any month its ink crowded the number. The selected day now sits on a highlighter swipe in the theme's `markerColor` that hugs the number, like every skribble selection. The month arrows in `WiredCalendar` and `WiredDateRangePickerDialog` are pen-drawn chevrons in 48-pixel tap targets instead of `<<` and `>>` text. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #307](https://github.com/openbudgetfun/skribble/pull/307)

## [0.4.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.1) (2026-11-25)

Grouped release for `main`.

### Features

#### Shrink long labels to fit on one line

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #286](https://github.com/openbudgetfun/skribble/pull/286)

`WiredFitText` draws one line of text that shrinks to fit the width it is given, instead of clipping, wrapping, or overflowing. A label that fits is drawn at full size. A longer one is scaled down until it fits, but never below `minScale` (`kWiredFitTextMinScale`, three quarters of its size) or `minFontSize` (`kWiredFitTextMinFontSize`, 9 px), whichever is larger, and only past that floor does it end in an ellipsis. It scales the laid-out line, so it works with any font, including the default Noto Sketch, keeps the reader's text scale, and adds no dependency. `WiredFitText.wrap` fits a label widget you already have.

Chip labels (`WiredChip`, `WiredChoiceChip`, `WiredFilterChip`, `WiredInputChip`) and navigation item labels (`WiredBottomNavigationBar`, `WiredNavigationBar`, `WiredNavigationRail`, `WiredTabBar`) now fit this way: a label such as "Notifications" in a 72 px navigation item shrinks a little rather than reading "Notifica…". A `WiredChoiceChip` label also stays on one line now instead of wrapping. Buttons keep wrapping by default; pass `WiredFitText` as a button's `child` to keep its label on one line.

#### Navigation bar, rail, and action button parity with Material

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #288](https://github.com/openbudgetfun/skribble/pull/288)

`WiredNavigationBar`, `WiredNavigationRail`, `WiredFloatingActionButton`, and `WiredIconButton` now cover the parts of Material's `NavigationBar`, `NavigationRail`, `FloatingActionButton`, and `IconButton` that apps reach for, so a Material screen ports without a hand-rolled replacement.

**Navigation bar.** `labelBehavior` (`WiredNavigationDestinationLabelBehavior.alwaysShow`, `onlyShowSelected`, `alwaysHide`), `height`, `backgroundColor`, `indicatorColor`, `colorCoded` (each destination takes `theme.accentAt(index)`), and `animationDuration`. Destinations gain `tooltip`, `enabled`, `badge` (`'3'` for a count, `''` for a dot), `color`, and `isPrimaryAction`, which keeps one destination washed with the accent as the bar's loud action. Destinations now share the bar's width equally instead of sitting 72 pixels apart.

**Navigation rail.** `extended` springs the rail between `minWidth` (72) and `minExtendedWidth` (256) with each label beside its icon. Also `labelType` (`WiredNavigationRailLabelType.none`, `selected`, `all`), `groupAlignment`, `backgroundColor`, `indicatorColor`, `useIndicator`, `colorCoded`, `animationDuration`, `scrollable`, `semanticLabel`, and a nullable `selectedIndex`. Destinations gain `tooltip`, `disabled`, `badge`, and `color`.

Both pop the selected destination's wash in on a spring while its ink draws on, and settle at once when motion is off. Hidden labels are still read by screen readers, with the label as the tooltip.

**Floating action button.** `WiredFloatingActionButton.small` (40), `.large` (96), and `.extended`, a hand-drawn pill with an optional icon and a label that springs back to a circle when `isExtended` turns off. Every form takes `backgroundColor`, `foregroundColor`, `iconSize`, `tooltip`, `heroTag`, `inkInteraction`, `autofocus`, and `focusNode`.

**Icon button.** `WiredIconButton.filled` (accent wash), `.filledTonal` (marker wash), and `.outlined`, plus Material's toggle behaviour through `isSelected` and `selectedIcon`, `fillColor` for colour-coding, `tooltip`, `autofocus`, and `focusNode`. A disabled filled button keeps a faded wash.

`WiredIconButton` no longer wraps Material's `IconButton`, and the navigation bar and rail no longer import Material, so three files leave the Material dependency audit.

#### Vivid colourways and lively motion by default

_Packages:_ 🟠 _skribble_, 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #283](https://github.com/openbudgetfun/skribble/pull/283)

skribble now looks like a sticker book out of the box instead of a pencil sketch on grey paper, and the docs and agent instructions steer people and coding agents toward colour and motion rather than safe, muted designs.

**Colour.** `WiredColorway` (`sunny`, `berry`, `ocean`, `citrus`, and the calm `quiet`) and `WiredThemeData.colorway(...)` build light and dark themes from a set of vivid washes added to `WiredPalette` (`sunshine`, `tomato`, `tangerine`, `sky`, `aqua`, `mint`, `lime`, `bubblegum`, `grape`, `cobalt`, `cherry`, `cherryGlow`). Every wash keeps 4.5:1 contrast with plum ink and night text. `WiredThemeData` gains `accentColor` and `accents`, with `accentAt(index)` for colour-coding content, and `onColor`, `onMarkerColor`, `onAccentColor`, and `inkOn` for labels on a wash. `cuddly()` is the sunny colourway.

The defaults change: the marker is `sunshine` (was `lilac`), errors use `cherry`, `WiredFilledButton`, `WiredFloatingActionButton`, and `WiredBadge` fill with the accent (tomato), and selected choice and filter chips are coloured in with the marker instead of solid ink. Selected navigation, segmented, toggle, and stepper items use `onMarkerColor`. Pass `WiredThemeData.colorway(WiredColorway.quiet)` to keep the earlier lilac look. `WiredCard` takes a `color` and inks its content to match. The Material bridge maps `accentColor` to and from `ColorScheme.tertiary`.

**Motion.** `WiredEntrance` springs a child in while its ink draws on, `WiredEntrance.staggered` and `WiredCascade` bring lists and columns in one after another, `WiredBoil` gives focal drawings the wriggle of hand-drawn animation, `WiredHighlight` swipes a marker or underline behind words, and `WiredCurves` (`springy`, `snappy`, `bouncy`, `pen`) and `WiredSpringCurve` time your own animations. All of it settles at once when `WiredMotion` is off or the platform asks for reduced motion.

**Web.** `skribble_jaspr`'s stylesheet uses the sunny colours, adds `--skribble-marker`, `--skribble-on-marker`, and six `--skribble-wash-*` properties with matching `skribble-wash-1` to `skribble-wash-6` classes, and adds the `skribble-draw`, `skribble-pop`, and `skribble-lift` motion classes, all behind `prefers-reduced-motion: no-preference`. Stroked paths carry `pathLength="1"` so they can draw on.

The new [Vivid and alive](https://openbudgetfun.github.io/skribble/guides/vivid-design) guide holds the design rules, shared with `AGENTS.md` and the agents reference page.

#### Smaller SVG path data for server-rendered sketches

_Packages:_ 🟠 _dart:skribble_rough_, 🟢 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #290](https://github.com/openbudgetfun/skribble/pull/290)

`compactSvgPath` rewrites SVG path data in its smallest equivalent form: relative commands, implicit command repeats, no leading zeros, and no separator where a minus sign or second decimal point already starts the next number. It rounds absolute coordinates to the precision you ask for (one decimal by default) and writes the deltas in whole units of that precision, so a long path never drifts. Every path command is understood, including arcs with packed flags; data it cannot parse comes back unchanged.

`RoughSvg.compact()` applies it to all three groups. At its default of two decimals it draws exactly the shape `RoughSvg.fromDrawable` writes, in about a fifth fewer bytes.

`skribble_jaspr` components now write compact path data in every ink overlay, with no change to what they draw.

### Fixes

#### Keep rough icon font lookups constant

_Packages:_ 🟢 _skribble_, 🟢 _skribble_icons_material_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #281](https://github.com/openbudgetfun/skribble/pull/281) · _Closed issues:_ [#198](https://github.com/openbudgetfun/skribble/issues/198)

`flutter build web --release` rejects an app that depends on `skribble_icons_material` (including through `skribble_icons`) because `lookupMaterialRoughIconsIconData` constructed `IconData` from a code point read at runtime. Icon tree-shaking requires every `IconData` it can see to be a constant, and it aborts rather than guessing which glyphs to keep.

The generator now emits `kMaterialRoughIconsByIdentifier`, a const map of `IconData`, and the lookup indexes that map. Apps that register the Material catalog still ship the whole rough icon font, because a const map keeps every entry alive. Named `static const` fields would let unused glyphs drop out, and that remains a follow-up. The storybook icon gallery still builds `IconData` from a runtime code point on purpose, so its web release build keeps `--no-tree-shake-icons`.

## [0.4.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.4.0) (2026-11-07)

Grouped release for `main`.

### Breaking changes

#### Skribble Noto Sketch is the default typeface

_Packages:_ 🔴 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #259](https://github.com/openbudgetfun/skribble/pull/259)

`WiredThemeData.font` now defaults to `WiredFont.notoSketch`, and `skribbleFontFamily` is `'SkribbleNotoSketch'`, registered by the `skribble_font_noto_sketch` package. Noto Sketch keeps the same lettering at every roughness level and draws each Latin letter three ways so repeated letters never look stamped. An app that only installed `skribble_font_recursive` would fall back to the platform font, so install the new package, or keep the Recursive lettering explicitly:

```dart
// Install the new default:
//   flutter pub add skribble_font_noto_sketch

// Or keep the previous Recursive Casual lettering, which follows roughness:
WiredThemeData(font: WiredFont.casual)

// A bare TextStyle using skribbleFontFamily now needs the Noto Sketch package:
TextStyle(fontFamily: skribbleFontFamily, package: 'skribble_font_noto_sketch')
```

### Features

#### `SkribbleApp` sets up icons, selection, and scrolling, and rebuilds less

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- `WiredThemeScope`, which `SkribbleApp` and `WiredTheme` install, now sets the icon colour to the theme's `textColor`, as it already did for text. An `Icon` or `WiredIcon` with no colour of its own was drawn in `IconThemeData.fallback`'s black, which vanished on dark paper.
- `SkribbleApp` installs a `DefaultSelectionStyle` from the theme: the cursor in `borderColor` and the highlight in a translucent wash of `textColor`.
- New `SkribbleApp.scrollBehavior`, defaulting to the new `SkribbleScrollBehavior`: overscroll stretches on Android instead of Flutter's white glow, and the desktop scrollbar thumb is a wash of the theme's `textColor`. Pass `null` for Flutter's plain `ScrollBehavior`.
- New `SkribbleApp.onNavigationNotification`, forwarded to `WidgetsApp`.
- `SkribbleApp` and `WiredMaterialApp` depend only on the platform brightness and high-contrast setting from `MediaQuery`. Before, they depended on the whole `MediaQueryData`, so every frame of a keyboard animation or window resize rebuilt the app shell.
- `WiredMaterialApp` with no `darkWiredTheme` keeps a light Material `ThemeData` on a dark platform, as `MaterialApp` does without a `darkTheme`. Before, it converted the light palette with a dark brightness, giving Material widgets dark menus and fields on light paper. Its high-contrast dark theme now falls back to `highContrastWiredTheme` before `wiredTheme`, matching `SkribbleApp` and `MaterialApp`.
- The `SkribbleApp` docs now describe the high-contrast dark fallback correctly and state the text-scaling policy: the shell does not clamp the platform's text scale.

#### Calm the Recursive lettering and protect the Noto Sketch default

_Packages:_ 🟢 _skribble_, 🟠 _skribble_font_recursive_, 🟠 _skribble_font_roughen_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #273](https://github.com/openbudgetfun/skribble/pull/273)

Regenerate all Recursive Casual, Linear, and Mono faces with broader outline waves, no independent letter tilt, and smaller vertical movement that keeps base-outline extrema steady. Gentle, Playful, and Expressive now use strengths 6, 10, and 14 instead of 18, 27, and 36. Font names, coverage, advance widths, shaping features, and variable axes stay compatible.

The roughener CLI and `FontRoughener` now default to strength 14. Noto Sketch remains the default across light and dark themes and all roughness levels, with regression coverage for app startup and explicit Recursive selection. A reproducible specimen harness captures the bundled faces at reading sizes in both themes and narrow and wide layouts.

#### WiredCard keeps its content the ink padding from its outline

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`WiredCard` has a new `padding` parameter, `kWiredInkPadding` by default, and no longer adds Material's 4-pixel card margin. Before, `WiredCard(child: Text('Hello'))` put the text 4 pixels from the hand-drawn line; it now sits 12 pixels in from the sides and 8 from the top and bottom. `height` is now a minimum, so taller content grows the card instead of being squeezed into 130 pixels. A card with a `height` still spans the width it is given, and inside a horizontal scroll view it wraps its content.

If your card's child already adds its own padding, pass `padding: EdgeInsets.zero` to keep the old spacing.

#### `crampedText` can check lines and icons too

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`crampedText` takes two new switches, both off by default:

- `lines: true` reports a hand-drawn line (a `WiredLineBase` divider, underline, or tab indicator) whose ink crosses or touches a text's glyph box.
- `icons: true` reports a hand-drawn icon whose ink comes within `iconGap` pixels (4 by default) of the shape around it, such as an icon button's circle. Circles are measured along their curve, so a round icon is not penalised for its bounding box.

Each `CrampedText` now carries an `ink` field, a new `CrampedInk` value, saying which check found it.

#### Cached rough geometry, per-widget seeds, a shipped refresh indicator

_Packages:_ 🟠 _skribble_, 🟠 _dart:skribble_rough_, 🟢 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #271](https://github.com/openbudgetfun/skribble/pull/271)

##### Performance, held by regression gates

Every shape painter (`WiredRectangleBase`, `WiredCircleBase`, `WiredLineBase`, `WiredRoundedRectangleBase`, `WiredInvertedTriangleBase`) now has a const constructor and value equality, so the 128 call sites that build painters inline in `build` reuse their prepared rough geometry across ancestor rebuilds instead of re-running the generator, filler, and ink sampler. `WiredToggle`'s 250 ms thumb travel animates inside an `AnimatedBuilder` around a prebuilt child: a tick repositions the thumb and regenerates nothing. Icons whose `WiredSvgIconData` is built at runtime compare structurally, so they hit the icon painter cache that only const glyphs hit before. Loaders and skeletons stopped allocating `Paint` objects on every frame.

`package:skribble/testing.dart` ships `RoughGenerationCounter` and icon-cache stats so widget tests can pin all of this: rebuilding with an equal painter, a stable seed, or a runtime-equal icon must not move the counter, and a toggle animation must hold it flat. Those gates live in `test/perf/`.

##### Per-widget seeds

Same-sized shapes of the same kind drew identical wobbles — a column of cards read as photocopies. `WiredCard`, `WiredChip`, `WiredChoiceChip`, `WiredBadge`, `WiredInput`, `WiredToggle`, `WiredRadio`, and `WiredOutlinedButton` now take a `seed` (null keeps the theme's), and `WiredCanvas` derives a memoised seeded config from it.

##### WiredInput grows the common TextField surface

`enabled`, `keyboardType`, `textInputAction`, `inputFormatters`, `onSubmitted`, `maxLength`, `autofocus`, `prefix`/`suffix`, `prefixIcon`/`suffixIcon`, and `errorText` (which draws the ink and the message in the new `WiredThemeData.errorColor`); the doc comment no longer overstates the surface.

##### Callbacks follow the framework convention

`WiredRadio.onChanged` is now an optional `ValueChanged<T?>` — null disables the radio — and `WiredToggle` takes `onChanged`; the boolean-returning `onChange` is deprecated but keeps its veto semantics for one migration window.

##### WiredRefreshIndicator ships

Exported, tested, and documented. `WiredCustomRefreshIndicator` clears its spinner when a refresh fails (it wedged forever before), no longer announces its label twice, and `WiredContextMenu` ignores a long press that arrives after unmounting instead of throwing.

##### Engine types stop lying about null

`OpSet`, `Drawable`, `EllipseParams`, `EllipseResult`, `ComputedEllipsePoints`, and `Edge` have required, non-nullable fields (breaking in the pre-1.0 sense), and a filler built without a configuration owns a fresh default random stream instead of advancing one shared global stream — identical calls now draw identically regardless of construction order. The Dart-to-JS parity fixtures are unchanged.

#### Give the Recursive lettering a gentle lean

_Packages:_ 🟢 _skribble_, 🟠 _skribble_font_recursive_, 🟠 _skribble_font_roughen_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #274](https://github.com/openbudgetfun/skribble/pull/274)

Regenerate all 126 static faces and three variable faces with shorter, smooth waves and a deterministic per-glyph lean of at most 0.045 degrees per strength unit. Gentle, Playful, and Expressive now use strengths 12, 20, and 28, with maximum leans of 0.54, 0.9, and 1.26 degrees. Vertical movement is 0.3 of the strength, fades to zero at the base outline's top and bottom, and is reduced for short punctuation; there is no baseline bounce. Font names, coverage, advance widths, shaping, and variation axes stay compatible.

`FontRoughener` and the standalone CLI now default to strength 20 (Playful). The legacy Expressive tool and storybook copies are synchronized with the regenerated faces. Noto Sketch remains the system default, and no Noto font changed.

#### Noto Sketch is the default lettering outside Flutter too

_Packages:_ 🟢 _skribble_, 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #263](https://github.com/openbudgetfun/skribble/pull/263)

`skribbleCss` now lists `SkribbleNotoSketch` first in `--skribble-font`, then a locally installed "Skribble Noto Sketch", then the previous Recursive `Skribble` family, so pages that self-host only the old font keep working. Self-host `SkribbleNotoSketch-Regular.ttf` from `skribble_font_noto_sketch` to use the default.

`WiredLoadingScreen`, `WiredCupertinoPicker`, and `WiredCupertinoDatePicker` now pass the theme's `fontFamilyFallback` through with the qualified family, so kit scripts such as Japanese or Korean render in Noto Sketch there as well. The design kit exported by `packages/skribble/tool/design_kit.dart` includes the three Skribble Noto faces, with Noto Sketch marked as the default.

#### `RoughBoxDecoration` fills, clips, animates, and keeps its drawing across rebuilds

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #252](https://github.com/openbudgetfun/skribble/pull/252) · _Related issues:_ [#226](https://github.com/openbudgetfun/skribble/issues/226)

`RoughBoxDecoration` can now replace a `BoxDecoration` that has a colour, a rounded corner, and a border, without app-side wrappers:

- **`color`** paints a level fill under the hand-drawn outline. It stops at the centre of the pen line, so it never pokes out past the wobble. `fillStyle` and `filler` still draw sketched fills.
- **`inkInset`** reports how far inside the box the outline's centre lands. The outline, the level fill, and the clip all use it.
- **`getClipPath`** returns the shape at that inset, so `Container(clipBehavior: Clip.antiAlias)` clips a child to the outline instead of throwing.
- **Value equality.** Equal decorations compare equal, so a parent that rebuilds with an equal decoration keeps the prepared drawing instead of generating the outline again. `drawConfig`, `filler`, `progress`, and `pressure` compare by identity.
- **Interpolation.** `RoughBoxDecoration.lerp` and `RoughDrawingStyle.lerp` interpolate colours, pen widths, and corner radii between decorations of the same shape, so `AnimatedContainer` can move between hand-drawn states. The seed switches at the midpoint.

Nothing changes for existing decorations: without `color`, the outline, padding, and hit testing draw and behave as before.

#### Move the rough engine into the pure-Dart skribble_rough package

_Packages:_ 🟢 _skribble_, 🟠 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #247](https://github.com/openbudgetfun/skribble/pull/247)

The Flutter-free half of the rough engine (`DrawConfig`, `Generator`, the fillers, `RoughPen`, `InkStroke`, `DrawableInk`, geometry, and the op-set data structures) now lives in the new `skribble_rough` package, which depends on nothing but the Dart SDK. Command-line tools, servers, and web frameworks can draw the same seeded shapes as the Flutter widgets without pulling in Flutter.

`skribble` depends on `skribble_rough` and re-exports exactly the names it exported before, so `import 'package:skribble/skribble.dart'` keeps working unchanged. The `dart:ui` painting layer (`RoughDrawing`, the `Rough` canvas extension, and `RoughBoxDecoration`) stays in `skribble`. Code that imported the engine's private `package:skribble/src/rough/...` files should import `package:skribble_rough/skribble_rough.dart` instead.

#### Hand-drawn borders for Material controls and text fields

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #252](https://github.com/openbudgetfun/skribble/pull/252) · _Related issues:_ [#226](https://github.com/openbudgetfun/skribble/issues/226)

Apps that still render Material widgets can now give them skribble's rough edge from their `ThemeData` instead of writing their own `ShapeBorder`:

- **`RoughOutlinedBorder`** is an `OutlinedBorder` that inks its `side` as a rough rounded rectangle. Use it as the `shape` of cards, buttons, chips, dialogs, and sheets, or in a `ShapeDecoration`. It lives in the core and imports only `flutter/painting.dart`.
- **`RoughInputBorder`** is the `InputBorder` for text fields, in the compatibility layer. It reports `isOutline: false`, so Material floats the label inside the field instead of cutting a gap the rough line cannot leave.

Both keep a fixed `seed`, so a control keeps its wobble while it is pressed, focused, or rebuilt. Their fill stops at the centre of the pen line, they compare by value, and they interpolate their side and corners. Prepared outlines are shared through one bounded cache (256 entries, least recently used evicted), so many equal-sized controls prepare their outline once.

`RoughBoxDecoration.inkInset` now uses the same inset helper, with no change in value. The compatibility layer grows from four files to five for `RoughInputBorder`, and the Material debt baseline records that.

#### Skribble Noto: hand-drawn Google Noto in three packages, plus an all-scripts kit

_Packages:_ 🟠 _skribble_, 🟠 _skribble_font_noto_, 🟠 _skribble_font_noto_sketch_, 🟠 _skribble_font_noto_lively_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #256](https://github.com/openbudgetfun/skribble/pull/256)

Three new font packages redraw [Google Noto Sans](https://fonts.google.com/noto/specimen/Noto+Sans) with a round pen at three levels of hand-drawn character: `skribble_font_noto` (Soft, the calmest), `skribble_font_noto_sketch` (Sketch, with alternating letter drawings and a slight bounce), and `skribble_font_noto_lively` (Lively, with a wider pen and the strongest wobble). Each bundles Latin, Greek and Cyrillic. Every other Noto script, from Arabic and Devanagari to Chinese, Japanese and Korean, ships in a per-level font kit attached to the GitHub release by `scripts/release/publish_noto_kit.sh`.

`WiredFont` gains `noto`, `notoSketch` and `notoLively`. Unlike the Recursive families they are fixed levels, so `familyFor` ignores the roughness. `WiredFont.package`, `WiredFont.packageFor` and the `recursiveFonts` and `notoFonts` lists say which package ships a family, and `WiredThemeData.fontPackage` now resolves each family to its own package instead of always `skribble_font_recursive`. The default font is unchanged.

`WiredThemeData.fontFamilyFallback` lists app fonts, such as kit scripts, tried after the main family. The theme scope and the Material and Cupertino text themes now apply the bundled family by its full asset name, `WiredThemeData.qualifiedFontFamily` (for example `packages/skribble_font_recursive/SkribblePlayful`), with no `package` on the style, so app fallbacks are no longer prefixed with the font package and keep resolving. Code that compares a themed `TextStyle.fontFamily` with the bare family name should compare with `qualifiedFontFamily` instead.

An exhaustive `switch` over `WiredFont` in app code needs cases for the three new values.

The generator lives in `tool/skribble_noto/` (Python: fontTools, pyclipper, scikit-image) and rebuilds byte-identical fonts from pinned Noto sources.

#### Softer, lighter ink by default

_Packages:_ 🟠 _skribble_, 🟠 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #255](https://github.com/openbudgetfun/skribble/pull/255)

skribble now draws like a careful notebook drawing instead of a heavy marker sketch. Apps that keep the default theme see the change without touching their code:

- **A finer pen.** `WiredThemeData.strokeWidth` defaults to the new `kWiredStrokeWidth`, 1.6 logical pixels instead of 2.4. Icons follow the theme pen, so they lighten in proportion.
- **Neater lines.** Playful, the default level, wavers less: roughness 1.1, offset 1.2, and line wobble 0.35 (was 1.5, 1.6, and 0.65). Gentle is tidier still at roughness 0.9 and offset 1. `DrawConfig.defaultValues` uses the playful geometry, so fills and standalone drawings match the borders around them.
- **A lighter second pass.** `RoughPen.ink` retraces less of each shape (`repeatWidth` 0.5 and `repeatCoverage` 0.45, was 0.6 and 0.7), so outlines read as one confident line with an occasional retrace.
- **Rounder corners.** Buttons default to 10 px corners (was 6), cards 16 (was 12), text fields 12 (was 8), checkboxes 6 (was 4), and `WiredTextArea` now has the same rounded corners as `WiredInput`.
- **Colour instead of ink slabs.** `WiredFilledButton`, `WiredFloatingActionButton`, and `WiredBadge` are washed with `markerColor` under ink text instead of being filled with `borderColor`. Pass `fillColor` or `backgroundColor` to keep a darker fill. A selected `WiredRadio` shows a neat solid dot, and `WiredElevatedButton` has a paper face over a light pencil shadow.
- **Colouring stays inside the lines.** Hachure no longer spills past rounded corners: the scanline fill in `skribble_rough` now starts a shallow edge at the scanline it joins. `WiredCanvas` draws fills with the theme's hand unless a `fillerConfig` says otherwise, and `WiredCard(fill: true)` colours in with even strokes 7 px apart.
- **Labelled badges fit their text.** A `WiredBadge` with a label draws a pill that grows with it, so "new" no longer spills past a 16 px circle.

To return to the heavier look, set `strokeWidth: 2.4` and `roughnessLevel: WiredRoughness.expressive` on `WiredThemeData`, or pass explicit `roughness` and `pen` values.

Icons look drawn, too. Filled icons (Material, Boxicons and brand marks such as GitHub, Dart, Flutter and Figma) used to paint as smooth stock silhouettes. They now default to the new `WiredIconFillStyle.marker`: coloured in with broad, overlapping marker strokes that darken where they cross, then outlined with the theme pen along an edge that wavers visibly. Brand marks that fill with `currentColor` now follow `fillStyle` like every other silhouette, so `hachure` and `none` work on them as well. Pass `fillStyle: WiredIconFillStyle.solid` for the previous flat fill.

#### Serialize rough drawables to scalable SVG path data

_Packages:_ 🟠 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #247](https://github.com/openbudgetfun/skribble/pull/247)

`skribble_rough` adds `opSetToSvgPath`, which writes one `OpSet` as an SVG `d` attribute, and `RoughSvg.fromDrawable`, which splits a `Drawable` into the three groups the Flutter painter uses: the stroked outline, the stroked sketch fill, and the filled solid polygon. `RoughSvg.toPathElements` renders them as `<path>` elements, optionally with `vector-effect="non-scaling-stroke"` so strokes stay crisp when the SVG stretches. The new `RoughFillStyle` enum names each fill pattern and builds its `Filler` from a seeded `FillerConfig`.

Coordinates are rounded to two decimals, so the same seed always produces the same markup and server-rendered pages stay byte-stable between builds.

#### Add hand-drawn Jaspr components that render with zero client JavaScript

_Packages:_ 🟠 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #247](https://github.com/openbudgetfun/skribble/pull/247)

The new `skribble_jaspr` package brings skribble to Jaspr sites. `WiredBox`, `WiredCard`, `WiredCircle`, `WiredButton`, `WiredHighlight`, `WiredDivider`, and `WiredSketch` draw their rough ink on the server into inline SVG, so static and server-rendered pages ship no drawing JavaScript and the same `seed` always produces the same markup.

Each overlay stretches to its element with `preserveAspectRatio="none"` and keeps strokes crisp with `vector-effect="non-scaling-stroke"`. The `skribbleCss` stylesheet themes everything through CSS custom properties (`--skribble-ink`, `--skribble-paper`, `--skribble-accent`, `--skribble-stroke-width`, `--skribble-font`), switches palettes for dark mode, draws a dashed keyboard focus ring, and adds a hover tilt and two-frame "line boil" on buttons that stop under `prefers-reduced-motion`. Ink is decorative and hidden from assistive technology; buttons and links keep native semantics.

### Fixes

- **About dialog fits phones and dark themes.** `WiredAboutDialog` covered its paper with a hard-coded white sheet, which hid the pale text of dark themes, and its two actions overflowed on 320 and 360 pixel screens and with larger text. The dialog now uses the theme's `fillColor`, stacks its actions when they do not fit side by side, and scrolls on short screens. **VIEW LICENSES** opens `WiredLicensePage` instead of Material's `LicensePage`, the actions are `WiredTextButton`s, and the fallback name comes from any app's title, including `SkribbleApp`. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **Avatar outlines stay visible over photos.** `WiredAvatar` painted its photo on top of its hand-drawn circle, hiding most of the ink. The outline is now drawn over background and foreground images, and the fallback icon follows the radius after `minRadius` and `maxRadius` clamp it. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

#### Bars keep their content clear of the hand-drawn line

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`WiredBottomAppBar` centres its content inside 8 pixels of ink padding, so plain text no longer sits on its top line. Its `height` is now a minimum, so the bar grows with large text, and it stays above the home indicator on notched phones. A bar holding 48-pixel buttons is now 64 pixels tall instead of 56. `WiredGridTileBar` uses `kWiredInkPadding`, so a subtitle no longer touches its bottom line at large text sizes. The selected item in `WiredBottomNavigationBar` has a slightly larger ring, so the ring keeps clear of the icon's corners.

`crampedText(root, lines: true, icons: true)` now runs on every storybook page, example app screen, and docs example.

- **Calendar day numbers fit inside the selection circle.** `WiredCalendar` draws its day numbers at 18 pixels instead of 20, so the circle around the selected day keeps its ink padding with taller typefaces such as the new default, Noto Sketch. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #259](https://github.com/openbudgetfun/skribble/pull/259)

#### Calendars count days correctly across clock changes

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`WiredCalendar` and `WiredDateRangePickerDialog` built their grids by adding 24-hour steps, so in time zones with daylight saving a month that crossed a clock change showed one day twice, lost its last day, or stopped circling the selected date. Days are now counted on the calendar.

`WiredCalendar` also follows a new `selected` value from its parent, names every day for screen readers (`Monday, June 15, 2026`, with its selected state), announces its `<<` and `>>` controls, inks its titles and circle with the theme, shrinks weekday names and the month title to one line instead of wrapping them, and no longer needs a Material ancestor. The range picker inks its selection with the theme's `borderColor`, so it shows in dark themes, makes the hatching between the endpoints visible, marks the endpoints as selected for screen readers, and stacks Cancel and OK when they do not fit.

- **WiredCheckbox shows the value it is given.** `WiredCheckbox` no longer keeps its own copy of `value`. Before, a tap checked the box even when the parent ignored `onChanged`, so the box could disagree with the app's state. It now behaves like Material's `Checkbox`: a tap reports the new value, and the box changes when the parent rebuilds it. A disabled checkbox is now drawn in the theme's disabled color instead of looking enabled. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **Circular progress stops spinning once it has a value.** `WiredCircularProgress` and `WiredCircularProgressIndicator` kept their animation controllers repeating after `value` went from null to a number, scheduling a frame every tick for an indicator that no longer moves and making `pumpAndSettle` time out. They now stop when determinate and restart when the value goes back to null. Both take a new `semanticLabel` and announce the percentage, like `WiredProgress`. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **Context menus stay on screen and close like menus.** `WiredContextMenu` now opens as a modal route. The menu stays inside the screen's safe area, opens above its anchor when there is no room below, traps focus, and closes on a tap outside, the Escape key, or the back gesture. Enter and Space activate the focused item, a right-click opens the menu on desktop, and screen readers hear it named by the new `semanticLabel`, which defaults to `Menu`. It is drawn on the theme's paper instead of a hard-coded white sheet that hid its border and dark-theme text, destructive items use the theme's `errorColor`, and the widget no longer imports Material. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **crampedText ignores the clipped side of an icon's shape.** `crampedText(root, icons: true)` no longer reports an icon whose shape is partly scrolled out of view or clipped, such as a chip half under an app bar. As with text, a side that a clip has cut off shows nothing to crowd. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **`crampedText` measures a label against the border painted over it.** When two hand-drawn borders of the same size surround a label, `crampedText` now measures against the later one, which paints over the first. An elevated button's label is measured from its paper face instead of the offset shadow underneath, so it no longer reports a 2-pixel shortfall that nobody can see. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #259](https://github.com/openbudgetfun/skribble/pull/259)

#### Cupertino slider semantics and search field fixes

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`WiredCupertinoSlider` now reports a slider with its value and increase and decrease actions, and accepts `semanticLabel`. It no longer fails to lay out when `min` equals `max`, snaps divisions from `min` rather than from zero (a 1–4 range in two steps lands on 1, 2.5, and 4), and puts the minimum at the right under right-to-left text.

`WiredCupertinoSearchTextField` no longer throws when a `focusNode` is supplied after the first build, keeps its placeholder at the start of the line under right-to-left text, and leaves focus traversal while disabled. `WiredCupertinoTextField` and the section headers of `WiredCupertinoListSection` and `WiredCupertinoFormSection` mirror their start and end spacing under right-to-left text.

- **Pull to refresh works with a real drag.** `WiredCustomRefreshIndicator` only refreshed when a single overscroll step passed 50 pixels, which a real drag almost never does, and never on iOS, where lists bounce instead of reporting overscroll. It now adds up the pull across the drag, handles clamping and bouncing physics, refreshes once per pull, and no longer writes to its state when a refresh finishes after the widget is gone. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **Dialogs hug their content.** `WiredDialog` drew its border as a sizing child, and a canvas takes all the room it is offered, so every dialog stretched to the full height of the screen. The border now follows the content, and the dialog also lays out inside unbounded height. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **`WiredDoodle` keeps its ink when its parent rebuilds.** `WiredDoodle`'s painter now compares by value, like the painter bases and `WiredLogo`. Before, every parent rebuild handed `WiredCanvas` a new painter, which regenerated the doodle's curves and pen strokes and repainted it. The doodle geometry is also generated only when the canvas prepares its ink, not on every build. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **The example app runs on SkribbleApp.** Sketch Notes, the example app, now uses `SkribbleApp` with a `WiredMaterialTheme` builder, the setup the getting-started guide teaches, instead of the `WiredMaterialApp` bridge. Its tests cover every screen in that shell. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

#### Icons centre and label like Icon, and short progress bars stay visible

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #248](https://github.com/openbudgetfun/skribble/pull/248) · _Closed issues:_ [#246](https://github.com/openbudgetfun/skribble/issues/246)

`WiredSvgIcon`, and so `SkribbleIcon` and `WiredIcon`, drew its glyph in the top-left corner whenever a parent forced a box larger than its size, as an input decoration's prefix and suffix slots and fixed-size badges do. The drawing is now centred, as Flutter's `Icon` centres its glyph.

An icon's `semanticLabel` also carried an image flag. Inside a parent that merges its descendants, such as a card, that flag spread to the whole merged node, so assistive technology announced the card as one image and lost its group and name. The label is now plain, as `Icon`'s is, and joins the parent's label as text.

`WiredProgress` inset its marker by the pen's ink inside a box that had already been inset by the same amount. At a 12- or 14-pixel height the bar became a hairline, and a small value painted nothing. The marker is now laid out against the track's interior, so its painted edge lands exactly on the value, and a bar shorter than its ink plus a 6-pixel band is raised to that height.

#### Hatched icons draw the same strokes wherever they appear

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`WiredSvgIconPainter` jitters its hachure and cross-hatch lines from a private copy of its `DrawConfig`'s random stream. Icons that share one `DrawConfig`, such as an app passing the same `drawConfig` to every `WiredSvgIcon`, used to continue each other's stream, so an icon's strokes changed with whichever icon happened to paint first. Icons with the theme's own config draw exactly as before.

A `hachureGap` of zero or less no longer throws `UnsupportedError`; gaps below half a pixel draw at half a pixel.

#### Icons reuse prepared ink, so scrolling lists of them stop dropping frames

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #251](https://github.com/openbudgetfun/skribble/pull/251)

Every `WiredSvgIcon` that appeared — including a list item scrolling back into view seconds after it was first drawn — re-parsed its SVG paths, re-wavered every contour, and re-inked every pen outline before it could paint. The benchmark app measured a 200-item icon list at 34 ms per frame, more than twice the frame budget and 3.6 times the cost of drawing precomputed paths.

Icons with the same geometry, size, colour, weight, fill style, and draw config now share one painter through a bounded cache (256 entries, least-recently-used evicted), so a revisited icon paints at precomputed-path cost and no visible detail changes: the shared painter holds exactly the ink the fresh one would have rebuilt from the same seed. Each path primitive's SVG data is also parsed once per primitive instead of once per appearance, which helps beyond the cache's horizon in the large Material and Simple Icons catalogs. A probe of the 200-item scroll found all 51 distinct icons prepared exactly once, and zero preparations on the return scroll.

`RoughDrawing` and the icon painter also stopped allocating `Paint` objects on every frame while animating progress or pressure; every constant paint is prepared once with the ink it belongs to.

#### Layout widgets make room for their content

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- `WiredDataTable` honours `WiredDataColumn.width`, which it used to ignore, gives other columns at least the new `minColumnWidth` (96 by default), and scrolls sideways on narrow screens instead of squeezing each column into a thin stack of lines. Column labels are announced as headers.
- `WiredDivider` draws its line in the middle of its 16 pixels instead of along the top, and no longer needs Material.
- `WiredGridTileBar.height` and `WiredReorderableListView.itemHeight` are minimums: the bar and the items grow with large text instead of overflowing or clipping, and list items keep 8 pixels above and below their content.
- `WiredStepper` circles grow enough to keep the ink's breathing room around the step number at large text, and the connecting line stays under the middle of the circle.
- `WiredColorPicker` honours `crossAxisCount`, which it used to ignore, and its swatches take keyboard focus and are announced as buttons named by their hex value with their selected state.
- `WiredBottomSheet` keeps its content above the home indicator.
- `WiredExpansionPanelList` headers and `WiredExpansionTile` report themselves as buttons with their expanded state.

#### Buttons are one labelled node and keep their padding everywhere

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`WiredButton`, `WiredElevatedButton`, `WiredFilledButton`, `WiredOutlinedButton`, `WiredTextButton`, and `WiredIconButton` now expose a single semantics node: a button with its enabled state, tap and focus actions, and its label. They used to add an empty button node around the real one, and `semanticLabel` left the inner node unlabelled. A `semanticLabel` now replaces the label text instead of being read alongside it.

A disabled `WiredElevatedButton`, `WiredOutlinedButton`, or `WiredTextButton` writes its label in `theme.disabledTextColor`, as the docs already promised. It used Material's default disabled grey, which vanished on dark paper. A disabled `WiredIconButton` dims its default glyph the same way.

The rectangular buttons keep `kWiredButtonPadding` on macOS, Windows, and Linux, where Material's compact desktop density took 8 pixels off it and left large text touching the ink. `WiredTextButton` keeps `kWiredInkPadding` at every text scale, so its underline never touches the label.

`WiredButton`, `WiredElevatedButton`, and `WiredFilledButton` accept `seed`, as `WiredOutlinedButton` already did.

#### Keyboard focus and Enter/Space for every leaf control

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

Chips (`WiredChoiceChip`, `WiredFilterChip`, `WiredInputChip`, `WiredActionChip`), `WiredToggleButtons`, `WiredSegmentedButton`, `WiredCupertinoButton`, `WiredCupertinoSwitch`, the segments of `WiredCupertinoSegmentedControl` and `WiredSlidingSegmentedControl`, the tabs of `WiredCupertinoTabBar`, Cupertino dialog and action sheet actions, and the back buttons of `WiredCupertinoNavigationBar` and `WiredSearchAnchor` can now be reached with Tab and activated with Enter or Space. Each reports its role and enabled state, and selected or toggled state where it has one.

The focus outline is drawn by hand in the theme's `borderColor`, a few pixels outside the control. It was a straight, fixed dark ring that disappeared on dark paper.

Disabled controls no longer take focus or offer a tap action: a `WiredRadio` without `onChanged` kept its inner control enabled and focusable, chips without a callback still offered a tap, and `WiredRadioListTile` and `WiredSwitchListTile` stayed tappable when disabled.

`WiredChip` is no longer announced as a button; its close icon is a separate, labelled button. `WiredChip` and `WiredInputChip` gain `deleteButtonSemanticLabel` to change that label from `Delete`.

#### Leaf controls stay readable in dark themes and at large text

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- A selected `WiredInputChip` is filled with ink and writes its label in the paper colour, like the other chips. It wrote white text on a paper fill.
- Every chip keeps `kWiredButtonPadding` around its label.
- A selected `WiredSegmentedButton` segment is washed with `markerColor`; its hachure lines ran through the label. Segment labels use `theme.textColor`.
- `WiredInput` writes `errorText` and the `maxLength` counter below the ink, where they no longer touch the border, and writes its value in `theme.textColor`. `WiredTextArea` and `WiredAutocomplete` also write in the theme's colours, and the autocomplete suggestions sit on the theme's paper instead of showing the page through them.
- `WiredCupertinoAlertDialog` and `WiredCupertinoActionSheet` sit on the theme's `fillColor` with the ink drawn over it. They painted a white box over the outline, which hid half the line and made light text unreadable in dark themes. The dialog stacks its actions one per row when there are more than two or the text is scaled past 1.5×, so labels no longer break mid-word.
- `WiredToggleButtons.height` and `WiredCupertinoTabBar.height` are minimums, so larger text grows the control instead of clipping or overflowing it.
- `WiredSwitch` paints `inactiveColor` when it is set; it was ignored.

- **showWiredMaterialBanner shows your banner.** `showWiredMaterialBanner` ignored its arguments and showed an empty strip with a Material divider. It now shows a `WiredMaterialBanner` with the given `content`, `leading`, `actions`, and `backgroundColor`, and calls `onVisible` once the banner has slid in. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **`WiredMaterialTheme` keeps its Material theme across rebuilds.** `WiredMaterialTheme` converts its Wired theme to a Material `ThemeData` once per distinct theme and brightness, instead of on every build. Used as a `SkribbleApp` builder it rebuilt with the app, each time running `ColorScheme.fromSeed` and handing every Material descendant a new theme. `WiredThemeData` also gains dartdoc for its colours, stroke width, constructor, `defaultTheme`, and `copyWith`. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

#### Popup menus, Cupertino navigation bars, and swipe-to-delete follow the theme

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- `WiredPopupMenuButton` items keep `kWiredInkPadding` inside their hand-drawn boxes, instead of 4 pixels above and below. The menu outline uses the theme's `strokeWidth` instead of a fixed 1.5.
- `WiredCupertinoNavigationBar` no longer shows the route's name, such as `/` or `/settings`, as its title. Like `CupertinoNavigationBar`, it implies the title from a `CupertinoPageRoute`'s `title`.
- `WiredDismissible`'s default delete background uses the theme's `errorColor` instead of Material red, and its icon is drawn in whichever of the theme's ink or paper stands out more. `deleteColor` is now nullable, and null means the theme's error color.

#### Navigation fits narrow phones, notches, and keyboards

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- `WiredAppBar` keeps its title on one line with an ellipsis, follows text scaling up to 1.34 times like Material's app bar, and marks the title as a header. Long titles used to wrap and be cut off.
- `WiredTabBar` keeps each label on one line with an ellipsis and a little side padding, so neighbouring labels no longer run together or get cut mid-word, and its underline stays below the letters. The bar is now exactly its `height`, which an app bar's `bottom` slot requires.
- `WiredBottomNavigationBar` and `WiredNavigationBar` pad themselves above the home indicator of notched phones, and grow with large text instead of overflowing.
- Tabs, bottom navigation items, navigation bar and rail destinations, and navigation drawer destinations take keyboard focus, activate with Enter or Space, and are announced as selectable buttons with their selected state. Tabs also announce their position, such as `Reviews, tab 3 of 4`.

#### Every public member is documented

_Packages:_ 🟢 _skribble_, 🟢 _skribble_font_roughen_, 🟢 _skribble_lints_, 🟢 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

Every public class, member, and parameter in `skribble`, `skribble_rough`, and `skribble_font_roughen` now has a `///` doc comment that says what it does, its default, and its units. Parameters that pass straight through to Flutter, such as the `MaterialApp` options on `WiredMaterialApp`, link to the Flutter member they mirror.

`skribble_lints` now turns on `public_member_api_docs`, so `dart analyze --fatal-infos` fails on any undocumented public member in a package that includes it. It also drops the dead `missing_return` entry; the analyzer reports a missing return as the `body_might_complete_normally` compile error.

#### The package READMEs start with a working app

_Packages:_ 🟢 _skribble_, 🟢 _skribble_font_noto_, 🟢 _skribble_font_noto_sketch_, 🟢 _skribble_font_noto_lively_, 🟢 _skribble_font_recursive_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

The `skribble` README on pub.dev now opens with the Flutter and Dart minimums, one `flutter pub add skribble skribble_font_noto_sketch` command, and the same minimal `SkribbleApp` the docs use, including the `WiredMaterialTheme` builder that `WiredInput` and the other Material-wrapping widgets need. It adds the typeface table and the package catalog, drops the contributor-only rough icon pipeline flags (they live in `docs/rough-icon-pipeline.md`), and fixes links that pointed at files outside the package.

The font package READMEs install with `flutter pub add` instead of a pinned version; `skribble_font_recursive` still asked for `^0.1.1`.

#### Empty arcs and negative boxes no longer hang or throw

_Packages:_ 🟢 _skribble_, 🟢 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

`Generator.arc`, `OpSetBuilder.arc`, and `OpSetBuilder.arcPolygon` return empty ink for a sweep that is empty (`start == stop`), reversed, or not finite. Before, the arc samplers stepped by half the sweep, so a zero sweep never advanced and a reversed one walked away from its stop, hanging the isolate while it ran out of memory. A start angle far below zero is also normalised in one step instead of a turn at a time. Ordinary arcs draw exactly as before; the JavaScript parity fixtures are unchanged.

`Generator.roundedRectangle` no longer throws `ArgumentError` for a negative width or height.

- **`RoughBoxDecoration` hatches the same way with a shared filler.** A `RoughBoxDecoration` now replays its filler's random stream before it prepares a shape, as `WiredCanvas` already did. A `filler` instance shared between decorations, or kept in a constant, used to carry on from wherever the previous box stopped, so two equal boxes hatched differently and a box re-hatched itself whenever it was resized. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **Rough borders reuse their outline through color animations.** `RoughOutlinedBorder` and the rough input border cached a prepared outline for every color they were painted in, so Material's focus and hover color fades regenerated the hand-drawn outline on every frame and filled the shared cache. The cache now keys outlines by their geometry only, and the color is applied as the outline is painted: a 20-step fade prepares one outline instead of 21. `RoughDrawing.paint` takes a new optional `outlineColor` for the same purpose. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **Material-backed widgets work in a SkribbleApp.** `WiredMaterialTheme` now adds a transparent `Material` and a `ScaffoldMessenger` when there are none above it, and adds Cupertino localizations next to the Material ones. Used as `SkribbleApp(builder: (context, child) => WiredMaterialTheme(child: child!))`, it lets every skribble widget that still wraps Material run without a `MaterialApp`. Before, `WiredInput`, `WiredCheckbox`, `WiredSlider`, list tiles, drawers, menus, data tables, `showWiredSnackBar`, and the Cupertino date picker threw "No Material widget found" or a missing-localizations error. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

#### Fields, tab bars, and app bars keep text clear of the ink

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- `WiredInput`, `WiredTextArea`, `WiredAutocomplete`, `WiredSearchBar`, and `WiredCupertinoTextField` keep the standard density on desktop. Material's compact density had taken 4 pixels off each side, so on macOS a text area's hint sat 6 pixels from its border.
- `WiredTabBar`'s `height` is now a minimum. The bar grows with large text and keeps 8 pixels between each label and its underline, and it stays exactly `height` tall in an app bar's `bottom` slot.
- `WiredAppBar` applies its 1.34× text-scale limit to `leading` and `actions` as well as the title, so a text button in the fixed-height bar no longer presses against its line at 2× text.

- **Material themes keep skribble's error and marker colors.** `WiredThemeData.toColorScheme` (and so `toThemeData`, `WiredMaterialTheme`, and `WiredMaterialApp`) now sets Material's `error` to the theme's `errorColor`, so Material error text and outlines match skribble's instead of a red derived from the seed color. `WiredThemeInterop.fromThemeData` and `fromColorScheme` read `errorColor` from `colorScheme.error` and `markerColor` from `colorScheme.primaryContainer`, so a round trip keeps both. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **Time picker works from the keyboard and screen readers.** `WiredTimePicker` could only be changed by dragging. Its hour and minute fields now take focus, step with the up and down arrow keys, and are announced as `Hour` and `Minute` with values screen readers can raise and lower. With large text the fields shrink to fit the picker instead of overflowing it, and the digits keep `kWiredInkPadding` from the ink. `WiredTimePicker` and `WiredDatePicker` are no longer announced as buttons. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

#### Decorative emoji can stay out of semantics, and both packages ship an example

_Packages:_ 🟢 _skribble_icons_, 🟢 _skribble_emoji_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- `WiredEmoji` and `WiredAnimatedEmoji` treat `semanticLabel: ''` as decorative and leave the emoji out of semantics. Before, an empty label still added an unlabelled image node, so an emoji beside text that already said the same thing was announced as a blank image.
- Text that is not a known emoji now keeps a custom `semanticLabel`, which the plain-text fallback used to drop.
- `skribble_emoji` and `skribble_icons` add a runnable `example/example.dart`, each covered by a smoke test.

#### Bullets keep their round shape in Skribble Noto

_Packages:_ 🟢 _skribble_font_noto_, 🟢 _skribble_font_noto_sketch_, 🟢 _skribble_font_noto_lively_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #263](https://github.com/openbudgetfun/skribble/pull/263)

The generator re-stroked every large solid shape into a pen-width line, so a bullet (•), the triangular bullet (‣), and the Latin sinological dot (ꞏ) came out as tiny dots. Solid round shapes now keep their Noto outline, like the dots on i and j. No other letters change.

The all-scripts font kit also gains Mende Kikakui and Znamenny Musical Notation, the two Noto scripts it was missing, so it now has 169 files per level. `tool/skribble_noto/coverage.py` checks a built level against every Noto source.

- **The Recursive README names the right licence file and version.** The install snippet asked for `skribble_font_recursive: ^0.1.1`, which never resolves to a current release, and the licence row named a `RECURSIVE-OFL.txt` that the package does not ship. It now asks for `^0.3.1` and points at `assets/fonts/OFL.txt`. _Packages:_ 🟢 _skribble_font_recursive_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)
- **skribble_font_roughen lists pub.dev topics.** The package now declares `fonts`, `typography`, `hand-drawn`, `cli`, and `tooling` topics, like the other skribble packages, so it shows up in pub.dev topic searches. _Packages:_ 🟢 _skribble_font_roughen_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

#### The rough engine finishes on tiny arcs, empty dash patterns, and infinite edges

_Packages:_ 🟢 _dart:skribble_rough_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

These inputs used to hang the Dart engine or run it out of memory, and now finish the same way the JavaScript and Rust engines do:

- An arc with a sweep a hair above zero, such as a progress ring at 1e-12, or a `curveStepCount` of zero or less. Each arc pass now stops at 4,096 samples.
- A dashed fill whose `dashOffset` plus `dashGap` is under 0.1, or not finite. It now draws plain hachure lines.
- Shapes with an infinite side, lines to infinity, and ellipses of infinite size. A filled shape with an infinite side is drawn unfilled.

Output for ordinary input is unchanged; the cross-engine parity fixtures are byte-identical.

- **Circle and marker highlights cover their whole word under an `svg` reset.** Many sites reset `svg { max-width: 100% }`. That capped the ink of a `WiredHighlight` at the width of its text, so a circle was drawn to the left of its word and a marker stopped short of the last letter. `skribbleCss` now gives every ink overlay `max-width: none`, so highlights keep their margin around the text whatever the page's own resets. _Packages:_ 🟢 _skribble_jaspr_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #257](https://github.com/openbudgetfun/skribble/pull/257)

#### Jaspr components keep their attributes, respect reduced motion, and give content room

_Packages:_ 🟢 _skribble_jaspr_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #276](https://github.com/openbudgetfun/skribble/pull/276)

- **Reduced motion is honoured.** The button's line boil kept running under `prefers-reduced-motion: reduce`, because the reduce rule had lower specificity than the hover rule. All hover and press motion now sits behind `prefers-reduced-motion: no-preference`, and disabled or `aria-disabled="true"` buttons and links stay still.
- **No repeated attributes.** A `class` or `style` entry in `WiredBox`, `WiredCircle`, or `WiredButton` `attributes` rendered a second `class` or `style` attribute, which browsers ignore, so the caller's classes and styles were lost. They are now merged with the component's own.
- **CSS values cannot inject declarations.** `fill` and `color` values containing `;`, `{`, or `}` now fail the build with an `ArgumentError` instead of adding declarations to the inline style.
- **Room for the ink.** `WiredBox` now pads its content `0.75rem 1.25rem` through a zero-specificity `:where(.skribble-box)` rule, and `WiredButton` pads `0.7em 1.3em` (was `0.55em`), so content keeps at least 8px above and below and 12px beside the drawn line.
- **Forced colours.** Under `forced-colors: active` the ink uses system colours and solid fills are dropped, so forced text never lands on the accent fill.
- Adds a runnable `example/main.dart`.

### Other

- **Add parity fixtures for the npm rough engine.** `tool/js_parity_fixtures.dart` writes hashed SVG output for every shape, fill style, and pen, plus Dart's `Random(seed)` stream. The new `@skribble.dev/rough` npm package replays these fixtures in its tests and must draw byte-identical SVG, so the JavaScript port and this engine stay in step. The package's public API is unchanged. _Packages:_ ⚪ _dart:skribble_rough_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #254](https://github.com/openbudgetfun/skribble/pull/254)

## [0.3.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.1) (2026-10-08)

Grouped release for `main`.

### Fixes

#### Disabled switches, toggles, and action buttons settle again

_Packages:_ 🟢 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #242](https://github.com/openbudgetfun/skribble/pull/242)

A switch, toggle, or floating action button that could not be activated changed its focus node every time it rebuilt: the hook that created the node made it focusable again, and the keyboard layer added in 0.3.0 made it unfocusable. Each flip notified the node's listeners and scheduled another frame, so a screen that rebuilt in response, such as one locking a settings switch while it records, never settled and `pumpAndSettle` timed out in its tests.

The keyboard layer now owns whether the node can take focus, and rebuilding a control that cannot be activated leaves its focus node untouched.

## [0.3.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.3.0) (2026-10-08)

Grouped release for `main`.

### Breaking changes

#### Ink every line with a pressure-sensitive pen

_Packages:_ 🔴 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #228](https://github.com/openbudgetfun/skribble/pull/228)

The rough engine now separates where a line goes from how its ink lands. A new `RoughPen` turns each rough centreline into a variable-width stroke: a light touchdown that swells to full width, slow pressure changes, a thinner lift, lighter and partial repeat passes, and closed loops that overshoot their start and curl inward. Each `WiredRoughness` level brings a pen (`fineliner`, `ink`, `brush`), and `WiredThemeData(pen: RoughPen.uniform)` restores constant-width lines.

`DrawConfig`, `FillerConfig`, `Filler.config`, and `Generator` lost their nullable fields, `Op.move` records the pen pass, and `Canvas.drawRough` paints through `RoughDrawing` so it inks with the drawable's pen:

```dart
// Before
final amplitude = config.roughness! * (config.maxRandomnessOffset ?? 1);

// After
final amplitude = config.roughness * config.maxRandomnessOffset;
final theme = WiredThemeData(pen: RoughPen.brush);
```

The pen is pure Dart: `InkStroke` and `DrawableInk` export the painted ink as SVG path data, and the design kit now hands Figma filled ink outlines. Long-edge bowing is capped at `maxRandomnessOffset` so wide cards stay inside their reserved bleed.

#### Mark selections with a marker wash, and give progress a value

_Packages:_ 🔴 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #232](https://github.com/openbudgetfun/skribble/pull/232)

`WiredThemeData` gains `markerColor`, a highlighter wash under selected and active things with ink still drawing the shape and label on top. It defaults to `WiredPalette.lilac`, and `WiredThemeData.cuddly(brightness: Brightness.dark)` uses the new `WiredPalette.dusk`. The Material bridge maps it to the primary and secondary container colours.

Navigation bar and rail indicators, navigation drawer selections, progress and slider fills, switch tracks, toggle buttons, and stepper circles now use the marker instead of dense ink hatching, which buried icons and hid white or paper labels. Selected toggle-button labels were invisible before; they now stay in ink. The Cupertino segmented control, switch, and slider take their colours from the theme instead of iOS system blue and green, and `WiredCupertinoSlider.thumbColor` is now nullable.

`WiredProgress` is driven by a value and no longer wraps a Material `LinearProgressIndicator`:

```dart
// Before
WiredProgress(controller: controller, value: 0.3);

// After
WiredProgress(value: uploaded / total, semanticLabel: 'Uploading');
const WiredProgress(); // indeterminate
```

The fill glides to each new value (settling at once when motion is off), an absent value sweeps, values are clamped, right-to-left text fills from the right, and the percentage is reported to screen readers.

#### Draw icons with the pen and give them a weight

_Packages:_ 🔴 _skribble_, 🔴 _skribble_icons_, 🔴 _skribble_emoji_gen_, 🟢 _skribble_icons_simple_, 🟢 _skribble_icons_material_, 🟢 _skribble_icons_lucide_, 🟢 _skribble_icons_bxs_, 🟢 _skribble_icons_cib_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #229](https://github.com/openbudgetfun/skribble/pull/229) · _Related issues:_ [#130](https://github.com/openbudgetfun/skribble/issues/130)

Icons now honour a `weight` from 100 to 700 on Flutter's icon weight scale, falling back to `IconTheme.weight`, and scale with the theme's `strokeWidth`. Stroke artwork is inked by the theme's `RoughPen`; silhouettes grow or shrink evenly, and `WiredIconFillStyle.none` draws them as inked outlines. `strokeWidth` and `sampleDistance` are removed from `WiredIcon` and `WiredSvgIcon`:

```dart
// Before
WiredIcon(icon: Icons.search, strokeWidth: 1.2);

// After
WiredIcon(icon: Icons.search, weight: 300);
SkribbleIcon(data: SkribbleGlyphs.sparkle, weight: 600);
```

The core package ships `SkribbleGlyphs`, 51 stroke drawings made for skribble, generated from SVGs in `packages/skribble/tool/glyphs` by `generate_glyphs.dart`, which replaces `generate_icons.dart`. They replace `skribble_icons_curated`, which is retired; `SkribbleIconSet.curated` becomes `SkribbleIconSet.glyphs`. Wired widgets draw their own chrome with the glyphs, and without a registered catalog `WiredIcon` draws the matching glyph for about sixty common Material icons instead of the font glyph.

#### skribble draws its own emoji

_Packages:_ 🟠 _skribble_, 🔴 _skribble_emoji_, 🔴 _skribble_emoji_gen_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #230](https://github.com/openbudgetfun/skribble/pull/230)

`skribble_emoji` no longer converts OpenMoji. Every fully-qualified emoji in Unicode Emoji 18.0 (3,963, including skin tones, gendered variants, families, keycaps, and flags) is drawn for skribble as SVG art in one style and inked at runtime by the theme pen, so emoji follow the theme's roughness, pen, and `weight`. The art is MIT.

```dart
// Before
WiredEmoji.fromName('grinning_face', size: 32);
PrecomputedEmoji.fromSequence('🇬🇧', size: 32);
lookupSkribbleEmojiByName('red_heart');
EmojiSearch.search('cat');

// After
const WiredEmoji('😀', size: 32);
const WiredEmoji('🇬🇧', size: 32);
SkribbleEmoji.named('red_heart');
SkribbleEmoji.search('cat');
```

`SkribbleEmoji` is the catalog (`all`, `defaults`, `lookup`, `named`, `inGroup`, `search`, `withTone`), and `EmojiEntry` carries each emoji's name, group, subgroup, and art. `WiredEmojiText` draws emoji inside text. `EmojiPalette` restyles every emoji by colour role and compares by value; `EmojiDrawing` prepares an emoji for custom painters with named parts that a pose can move. `PrecomputedEmoji`, `EmojiSearch`, `EmojiSearchResult`, the `kSkribbleEmoji*` maps, the `lookupSkribbleEmojiBy*` functions, and the `WiredSvgIconData` re-exports are removed.

`skribble_emoji_gen` replaces the OpenMoji conversion with `EmojiArtCompiler`, which enforces the authoring rules in `art/STYLE.md`, and `parseEmojiTest` and `planEmoji`, which plan the pinned Unicode list onto art. `generate_emoji.dart` takes `--art`, `--output`, `--unicode`, `--report`, `--allow-missing`, and `--check`, and `update_assets.dart` no longer downloads OpenMoji.

`skribble` exports `waverPath`, `waveredPolygons`, and `WaveredContour`, the smooth wavering that icons and emoji share.

### Features

#### Brand-aligned defaults, keyboard-accessible controls, and clearer first-run setup

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #227](https://github.com/openbudgetfun/skribble/pull/227) · _Related issues:_ [#226](https://github.com/openbudgetfun/skribble/issues/226)

Make the default `WiredThemeData` use the branded warm-paper / plum-ink palette (`WiredPalette.paper` / `ink` / `mutedInk`) instead of the generic navy-on-white, so a default `SkribbleApp` matches the documented identity, and add a `WiredPalette.coral` accent token. `WiredThemeData.cuddly()` remains the light/dark switcher.

Give `WiredFloatingActionButton`, `WiredSwitch`, and `WiredToggle` real keyboard, focus, and hover support via a new internal `WiredActivatable` wrapper: Space/Enter now activate them and focus traversal reaches them, which they previously lacked because they were built on a bare `GestureDetector`.

Fix inaccurate consumer docs: correct the bundled-font package references to `skribble_font_recursive` (was wrongly `skribble`), make the hand-drawn-font install step explicit, fix migration-guide widget names (`WiredFloatingActionButton`, `WiredBottomNavigationBar`, `showWiredSnackBar()`), and lead the README with `SkribbleApp` plus the live storybook link.

Memoize the filler and painter in `WiredCanvas` and give `FillerConfig` value equality, so ancestor rebuilds reuse the cached drawing geometry instead of repainting the rough paths every frame.

#### The ink gets room to breathe

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #236](https://github.com/openbudgetfun/skribble/pull/236)

Hand-drawn lines wobble and have width, so text that fits a straight border can look crushed against a sketched one. Every control now keeps at least 8 pixels above and below its content and 12 at the sides, and grows with its text instead of squeezing it.

- New constants: `kWiredInkPadding` (8 above and below, 12 at the sides), `kWiredButtonPadding` (16 at the sides), and `kWiredChipHeight` (36). `kWiredButtonHeight` is now a minimum.
- Buttons, segmented buttons, chips, autocomplete and search fields, Cupertino search fields, time-picker cells, stepper circles, and drawer and rail destinations grow with larger fonts and the platform's text scaling instead of clipping or crowding their labels.
- Chips are 36 pixels tall (were 32). Cupertino date and timer picker rows default to 40 pixels (were 32), and the Cupertino search field defaults to 40 (was 36).
- `WiredCupertinoDatePicker` writes its wheels in the theme's typeface under a single hand-drawn band, and on a narrow screen scales its wheels down instead of throwing.
- `WiredMaterialBanner` moves its actions below the message when it is under 480 pixels wide.
- Fixed: `WiredNavigationDrawer` destinations and `WiredReorderableListView` items now centre their content instead of pinning it to the top edge. `WiredCupertinoFormSection` pads its rows, and `WiredAvatar` initials shrink to stay inside the circle.
- New `package:skribble/testing.dart`: `crampedText` and `squeezedText` check a laid-out screen for text that crowds the ink or wraps into a narrow column, with no extra dependencies.

#### The logo is the inked brackets

_Packages:_ 🟠 _skribble_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #234](https://github.com/openbudgetfun/skribble/pull/234)

`WiredLogo` keeps the smile in square brackets and gives it colour: a fineliner inks the outlines over a marker-filled face with rosy cheeks. The ink follows the theme's text colour and the face its marker colour, so the mark reads on day and night paper, and it now draws itself in under `WiredDrawTransition`.

- `WiredLogo.faceColor` (default: the theme's marker colour) and `WiredLogo.cheekColor` (default: the new `WiredPalette.blush`) set the fills. Make both transparent for a single-colour mark.
- The outlines are bolder, so the `mark` loader style's pen grew to match and still hands over to `WiredLogo` without the mark jumping.
- The brand SVGs in `assets/brand`, the docs and storybook favicons, and the storybook's web app icons are regenerated from the same paths.

#### Animated emoji, and emoji outside Flutter

_Packages:_ 🟠 _skribble_emoji_

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #231](https://github.com/openbudgetfun/skribble/pull/231)

`WiredAnimatedEmoji` brings an emoji to life: its parts move and its lines boil, retraced eight times a second by a fresh hand like a hand-drawn cartoon. The most-used emoji have their own choreography (a heart beats, a hand waves around its wrist, a flame flickers, tears fall and fade), and every other emoji moves with its family. Motion follows `WiredMotion`, the platform's reduced-motion setting, and `TickerMode`, showing the emoji at rest when motion is off, and `loops` plays a reaction a set number of times before it rests.

```dart
const WiredAnimatedEmoji('❤️', size: 48);

const wave = EmojiMotion([
  EmojiTrack('hand', EmojiMove.wave(swings: 3), pivot: Alignment(0, .8)),
]);
const WiredAnimatedEmoji('👋', motion: wave);
```

`EmojiMotion`, `EmojiTrack`, `EmojiMove`, and `EmojiPose` describe motion, and `EmojiMotions.of` gives skribble's own. `EmojiDrawing` gains `inking` (a retraced inking of the same shapes), `boundsOf(part)`, and per-part `opacity` when painting.

`EmojiVector` exposes the same inked geometry as SVG path data, with `toSvg()`, and `package:skribble_emoji/lottie.dart` exports `emojiLottie`, which builds a Lottie animation of an emoji's motion and boil for lottie-web and the iOS and Android players. Releases attach the choreographed emoji as `skribble-emoji-lottie.zip`.

### Fixes

- **Search bars and text fields draw only their ink border.** Under `WiredMaterialApp`, the Material bridge theme gives inputs an outlined, filled decoration. `WiredSearchBar`, `WiredAutocomplete`, `WiredCupertinoTextField`, and `WiredMenuBar`'s field hid only the default border, so the theme's enabled and focused borders and its fill drew a second box inside the hand-drawn one. They now clear every border and the fill, as `WiredInput` and `WiredTextArea` already did. _Packages:_ 🟢 _skribble_ _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #233](https://github.com/openbudgetfun/skribble/pull/233) · _Related issues:_ [#175](https://github.com/openbudgetfun/skribble/issues/175), [#224](https://github.com/openbudgetfun/skribble/issues/224)

## [0.2.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.1) (2026-09-22)

Grouped release for `main`.

### Features

#### Coordinate icon roughness across every catalog

_Packages:_ _skribble_

Give filled and outline icons distinct Gentle, Playful, and Expressive treatments through the existing theme. Make SkribbleIcon use the shared cached SVG renderer, preserving source stroke metadata and supporting an explicit drawConfig override.

The storybook applies the selected level to all six icon catalogs and compares all three levels at 24, 48, and 96 pixels in each icon preview.

_Owner:_ Ifiok Jr. · _Introduced in:_ [c9b137d](https://github.com/openbudgetfun/skribble/commit/c9b137da11973f4b00f9bd59d3b30d75e30f6046)

### Fixes

- **skribble**: **Fix loading message typography during startup.** Prevent startup loading messages from inheriting yellow underlines and bold fallback text styles. _Owner:_ Ifiok Jr. · _Introduced in:_ [ec8413d](https://github.com/openbudgetfun/skribble/commit/ec8413d791692b9e8fc6a724e6a627b7df6f6196)

#### Keep hand-drawn icons upright and rounded borders visibly irregular

_Packages:_ _skribble_, _skribble_icons_curated_, _skribble_icons_simple_, _skribble_icons_lucide_, _skribble_icons_bxs_, _skribble_icons_cib_, _skribble_emoji_, _skribble_emoji_gen_

Preserve authored icon endpoints while adding small bends along each stroke. Remove the shared displacement that made unrelated icon sets lean to the right, and regenerate the icon and emoji catalogs. Runtime icon drawing removes overall tilt, while wide rounded borders gain local variation with smooth corner joins.

Normalize insignificant floating-point drift so ARM and x64 generate identical icon and emoji coordinates.

The documentation and storybook activate the rough icon catalog at startup. The storybook bundles the current font package, exposes all six icon catalogs, and adds the missing loading, doodle, fill, typography, and table demonstrations.

_Owner:_ Ifiok Jr. · _Introduced in:_ [26f116a](https://github.com/openbudgetfun/skribble/commit/26f116ae5da5dcdfc1b29b90c341b62ba1fb17f4)

## [0.2.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.2.0) (2026-09-14)

Grouped release for `main`.

### Breaking changes

#### Split the icon catalog into per-set packages

_Packages:_ _skribble_, _skribble_icons_

Icon data used to live in two places: the full Material catalog sat inside `skribble` itself, and `skribble_icons` bundled the 30 curated icons together with re-exports of that Material catalog. Every app paid for 8,600 Material codepoints whether or not it rendered one.

Each set now ships as its own package:

| Package                   | Names  | Style                   | License    |
| ------------------------- | ------ | ----------------------- | ---------- |
| `skribble_icons_simple`   | 3,472  | brand marks             | CC0-1.0    |
| `skribble_icons_curated`  | 30     | curated app vocabulary  | Apache-2.0 |
| `skribble_icons_material` | 8,600+ | Flutter's `Icons`       | Apache-2.0 |
| `skribble_icons_lucide`   | 2,056  | 2px open outlines       | ISC        |
| `skribble_icons_bxs`      | 665    | filled silhouettes      | MIT        |
| `skribble_icons_cib`      | 831    | brand and product marks | CC0-1.0    |

`skribble_icons` keeps its name but becomes the umbrella over all of them.

##### Breaking changes

**The Material catalog moved out of `skribble`.** `material_rough_icons.g.dart` and `material_rough_icon_font.g.dart` now live in `skribble_icons_material`, and `skribble` shrank from a ~31 MiB compressed archive to roughly 1.5 MiB. The catalog's identifier accessors (`materialRoughFontFamily`, `materialRoughFontCodePoints`, `materialRoughIconIdentifiers`, `materialRoughIconCodePoints`, `lookupMaterialRoughFontIcon`) moved with it.

**`WiredIcon` needs a one-time registration.** `WiredIcon(icon: Icons.search)` resolves `IconData` through a catalog that the core library no longer owns. An icon-set package registers it:

```dart
import 'package:skribble_icons/skribble_icons.dart';

void main() {
  registerSkribbleIcons(); // or registerSkribbleMaterialIcons() directly
  runApp(const MyApp());
}
```

Without the call, `WiredIcon` falls back to Flutter's plain `Icon` widget, which renders the Material font glyph. Nothing throws, so this degrades quietly rather than crashing.

##### The typefaces moved to `skribble_font_recursive`

`skribble` was 26 MiB compressed, and 25 of those megabytes were font files. All 129 Recursive-derived faces plus `OFL.txt` now ship from `skribble_font_recursive`; and the `ArchitectsDaughter` placeholder font is deleted outright. Core drops from 26 MB compressed to 432 KB and declares no font families.

Unlike the icon catalogs, no code change is needed to keep the look: declare the package and Flutter registers the families from its pubspec.

```yaml
dependencies:
  skribble_font_recursive: ^0.1.1
```

Apps that skip it fall back to the platform font, which is the point — text-only consumers stop downloading 25 MB of outlines. `WiredFont`, `WiredRoughness`, and `WiredTheme` stay in core and still own the family names; `WiredTheme.fontPackage` now resolves bundled families to `skribble_font_recursive`. Any TextStyle that pinned these faces with `package: 'skribble'` must switch to `package: 'skribble_font_recursive'`.

##### Other changes

**The 30 curated icons are generated once, not twice.** They were previously emitted by both the `svg2roughjs` browser pipeline and the pure-Dart warper, with the runtime reading only the Dart output. The duplicate `skribble_icons.g.dart` is gone, along with the `rough-icons-skribble` and `rough-icons-custom` melos scripts.

**Codepoint bands are allocated per set** so a future merged catalog cannot collide: simple `0xF001–0xF0FF`, lucide `0xE000–0xEFFF`, bxs `0xF100–0xF3FF`, cib `0xF400–0xF7FF`. Material keeps its upstream codepoints.

**The generators emit the identifier map too.** It used to be hand-maintained alongside generated geometry, so the two could drift. Both now come from one run, and `melos run icons-check` re-derives every catalog and fails on a diff.

**SVG `currentColor` renders correctly.** `WiredSvgIcon` treated any parsed colour as "this primitive paints itself", so a `currentColor` stroke resolved to no colour at all and the icon drew nothing. It now maps `currentColor` to the ambient icon colour, which is what makes the Lucide outline set themeable.

##### Provenance and determinism

Every icon and font catalog now records exactly what it was built from. Each package README carries a provenance table, and `tool/asset_sources.txt` is the single registry those tables come from — upstream version, SHA-256, license, and codepoint band.

Regeneration is byte-for-byte deterministic, which is what makes the pinning meaningful: without it, a rebuild would shimmer and review would be meaningless. There is no `Random` in the pipeline. Icon and emoji outlines warp through a fixed sum of sine terms evaluated at each coordinate; font glyphs use an integer hash of a seed and a point index; Material icons derive each seed from `1337 + codePoint`; and every generator sorts entries before assigning codepoints. Verified empirically: regenerating all four icon catalogs twice yields identical digests, and `roughen_fonts.dart --check` rebuilds all 130 font files with zero byte differences.

`dart run packages/skribble_emoji_gen/bin/update_assets.dart` now rebuilds the Iconify catalogs too, so one command refreshes every visual asset. See `docs/asset-provenance.md`.

##### Removals

- `skribble_icons_custom` (5-icon example package, zero dependents)
- `packages/skribble_icons/lib/src/skribble_icon_font.dart`, which documented a `SkribbleIcons.ttf` asset that was never shipped, and `wired_cupertino_icons.dart`, which imported a path that no longer resolved
- `packages/skribble_emoji/tool/download_openmoji.sh`, which pinned OpenMoji 15.1.0 while `update_assets.dart` pinned 17.0.0

_Owner:_ Ifiok Jr. · _Introduced in:_ [77bb664](https://github.com/openbudgetfun/skribble/commit/77bb6649c58d5be1876aec0eb1cc3a2389c7dc89)

### Features

#### Remove internal machinery from the public barrel

_Packages:_ _skribble_

The `package:skribble/skribble.dart` barrel is now grouped (canvas/motion/rough engine extension points, then widgets & theme) and only exports the surface the documentation promises.

Symbols removed from the public barrel:

- `WiredPainter` (in `src/canvas/wired_painter.dart`) — the internal `CustomPainter` adapter that `WiredCanvas` creates. Custom painters extend `WiredPainterBase`, which remains exported.
- `Line`, `IntersectionInfo`, `FillStyle`, `RoughDecorationPainter`, and the rough engine's free geometry/filler helper functions (`src/rough/core.dart`, `src/rough/filler.dart`, `src/rough/decoration.dart`) — pure engine plumbing that no guide, example, or custom painter needs.

All documented engine symbols stay exported: `DrawConfig`, `Randomizer`, `Generator`, `Drawable`, `PointD`, `Filler`, `FillerConfig`, the seven concrete fillers, `Op`/`OpSet`/`OpType`/`OpSetType`, the `drawRough` extension, `RoughDrawing`, and the rough decoration types. `WiredSvgIconData` and `WiredSvgPrimitive` remain exported and unchanged.

This is breaking only for code that imported the removed internals through the barrel. Tests or tools that genuinely need them should import the defining `package:skribble/src/…` library directly.

_Owner:_ Ifiok Jr. · _Introduced in:_ [e248129](https://github.com/openbudgetfun/skribble/commit/e248129304eadb1bc9be97c902ee422a85479fe6)

- **skribble**: **Add WiredLoadingScreen and the brand mark loader rhythm.** WiredLoadingScreen fills the viewport with themed paper, centers one loader, and announces an optional status message as a single live region. WiredLoaderStyle.mark sketches the shipped logo outlines at the logo's pen weight, so a splash can hand over to WiredLogo without the mark jumping. The documentation site now opens with the same mark: an HTML shell sketches it before Flutter starts, then the app keeps it drawing while the page catalog resolves. _Owner:_ Ifiok Jr. · _Introduced in:_ [5b5d1a1](https://github.com/openbudgetfun/skribble/commit/5b5d1a198aff9f3b43d927c994c38d47c51138b4)

#### Add a quarantined Material/Cupertino compatibility layer

_Packages:_ _skribble_

Material and Cupertino interop now lives in one clearly-labelled group, exported from `package:skribble/skribble.dart` and sourced from `lib/src/compat/`. It is the single sanctioned exception to the rule that Skribble core imports only `flutter/widgets.dart` and below.

What it exposes:

- `WiredThemeInterop` converts theme objects both ways: `fromThemeData`, `fromColorScheme`, and `fromCupertinoTheme` derive Skribble tokens (colors, disabled state, stroke width from the shape language, font family), while the existing `toThemeData`/`toColorScheme` gain `toCupertinoThemeData`. `WiredThemeModeInterop` converts `SkribbleThemeMode` to and from Material's `ThemeMode`.
- `WiredMaterialTheme` installs the Material theme and English Material localizations a `SkribbleApp` cannot provide, so Material widgets keep working inside a Skribble app.
- `WiredThemeFromMaterial` and `WiredThemeFromCupertino` let existing Material and Cupertino apps give Wired widgets the host app's palette a screen at a time.
- `WiredMaterialApp` remains for apps that keep `MaterialApp` while migrating.

The compatibility group's job is interop and migration, not Material parity: it does not add new `MaterialApp` passthroughs to `WiredMaterialApp`.

_Owner:_ Ifiok Jr. · _Introduced in:_ [01c60f1](https://github.com/openbudgetfun/skribble/commit/01c60f1043e5db81e893ded768d3ab12367ee95c)

#### Add `SkribbleApp`, a widgets-based app shell

_Packages:_ _skribble_

`SkribbleApp` (and `SkribbleApp.router`) is a new application shell built on Flutter's widgets-layer `WidgetsApp` instead of `MaterialApp`. A Skribble app no longer needs a Material ancestor to run, and the shell installs the Skribble theme by default so `WiredTheme.of(context)` works inside it.

The shell exposes the app-level capability a real app needs using Flutter's own widgets-layer types: `home`, `routes`, `initialRoute`, `onGenerateRoute`, `onGenerateInitialRoutes`, `onUnknownRoute`, `navigatorKey`, `navigatorObservers`, `routerConfig` and the other `Router` hooks, `title`, `onGenerateTitle`, `color`, `builder`, `locale`, `localizationsDelegates`, `supportedLocales`, locale resolution callbacks, `shortcuts`, `actions`, `restorationScopeId`, `pageRouteBuilder`, and the debug switches. `themeMode` uses the new `SkribbleThemeMode` because `ThemeMode` lives in Material; the compatibility layer converts between them.

Two supporting additions:

- `WiredThemeScope` is the Material-free theme boundary behind `WiredTheme`. `WiredTheme.of(context)` now finds either boundary, and `WiredTheme` builds on the scope. Existing behaviour is unchanged.
- `SkribbleLocalizations` and `SkribbleLocalizationsDelegate` provide a widgets-only default localization delegate with correct right-to-left text direction. The shell appends it after any callers' delegates, so apps that pass `flutter_localizations` delegates keep full per-locale strings; the core still does not depend on `flutter_localizations`.

`WiredMaterialApp` remains available with an unchanged public API and is now documented as the transitional Material bridge. It shares the new theme-resolution code path and moved to `lib/src/compat/wired_material_app.dart` (the export from `package:skribble/skribble.dart` is unchanged).

_Owner:_ Ifiok Jr. · _Introduced in:_ [01c60f1](https://github.com/openbudgetfun/skribble/commit/01c60f1043e5db81e893ded768d3ab12367ee95c)

- **skribble**: **Let `WiredButton` render a disabled state.** `WiredButton.onPressed` is now nullable, matching `WiredFilledButton`, `WiredElevatedButton`, `WiredOutlinedButton`, `WiredTextButton`, and `WiredIconButton`. Passing null disables the button: taps are ignored and the label renders with the theme's `disabledTextColor`. Existing callers that pass a non-null callback are unaffected. _Owner:_ Ifiok Jr. · _Introduced in:_ [21befe1](https://github.com/openbudgetfun/skribble/commit/21befe1766f46d939034dd0aa90722d5567d0fbb)

#### Align the button and boolean-input APIs with Material where it is additive

_Packages:_ _skribble_

Auditing the public `Wired*` constructor surfaces against their Material counterparts found places where a migration needed manual edits because the Wired parameter was required or named differently. The additive, source-compatible fixes:

- `WiredCheckbox.onChanged` and `WiredCheckboxListTile.onChanged` are now optional `ValueChanged<bool?>?` instead of required. Passing null disables the control the Material way: the box renders disabled, the tile's tap action is dropped, and neither advertises a tap to assistive technology. Existing callers are unaffected.
- `WiredSlider.onChanged` and `WiredRangeSlider.onChanged` are now optional. Omitting them disables the slider; previously you had to pass `null` explicitly because the parameter was `required`.
- `WiredIconButton` accepts `iconSize` and `color`, mirroring `IconButton.iconSize` and `IconButton.color`. `iconSize` defaults to half of `size`, and `color` takes precedence over the existing `iconColor`, so existing callers are unaffected.

The changeset does not change the bool-returning change callbacks (`WiredToggle.onChange`, `WiredRadio.onChanged`, `WiredRadioListTile.onChanged`, `WiredSlider.onChanged`, `WiredRangeSlider.onChanged`), the `WiredToggle.onChange` name, or the `WiredIconButton.size`/`iconColor` names: those match Material's types and names only with a source-breaking change. They are documented as known deviations in the widget catalog instead.

_Owner:_ Ifiok Jr. · _Introduced in:_ [01c60f1](https://github.com/openbudgetfun/skribble/commit/01c60f1043e5db81e893ded768d3ab12367ee95c)

#### Split the icon catalog into per-set packages

_Packages:_ _skribble_icons_curated_, _skribble_icons_material_, _skribble_icons_lucide_, _skribble_icons_bxs_, _skribble_icons_cib_, _skribble_emoji_gen_, _skribble_font_recursive_

Icon data used to live in two places: the full Material catalog sat inside `skribble` itself, and `skribble_icons` bundled the 30 curated icons together with re-exports of that Material catalog. Every app paid for 8,600 Material codepoints whether or not it rendered one.

Each set now ships as its own package:

| Package                   | Names  | Style                   | License    |
| ------------------------- | ------ | ----------------------- | ---------- |
| `skribble_icons_simple`   | 3,472  | brand marks             | CC0-1.0    |
| `skribble_icons_curated`  | 30     | curated app vocabulary  | Apache-2.0 |
| `skribble_icons_material` | 8,600+ | Flutter's `Icons`       | Apache-2.0 |
| `skribble_icons_lucide`   | 2,056  | 2px open outlines       | ISC        |
| `skribble_icons_bxs`      | 665    | filled silhouettes      | MIT        |
| `skribble_icons_cib`      | 831    | brand and product marks | CC0-1.0    |

`skribble_icons` keeps its name but becomes the umbrella over all of them.

##### Breaking changes

**The Material catalog moved out of `skribble`.** `material_rough_icons.g.dart` and `material_rough_icon_font.g.dart` now live in `skribble_icons_material`, and `skribble` shrank from a ~31 MiB compressed archive to roughly 1.5 MiB. The catalog's identifier accessors (`materialRoughFontFamily`, `materialRoughFontCodePoints`, `materialRoughIconIdentifiers`, `materialRoughIconCodePoints`, `lookupMaterialRoughFontIcon`) moved with it.

**`WiredIcon` needs a one-time registration.** `WiredIcon(icon: Icons.search)` resolves `IconData` through a catalog that the core library no longer owns. An icon-set package registers it:

```dart
import 'package:skribble_icons/skribble_icons.dart';

void main() {
  registerSkribbleIcons(); // or registerSkribbleMaterialIcons() directly
  runApp(const MyApp());
}
```

Without the call, `WiredIcon` falls back to Flutter's plain `Icon` widget, which renders the Material font glyph. Nothing throws, so this degrades quietly rather than crashing.

##### The typefaces moved to `skribble_font_recursive`

`skribble` was 26 MiB compressed, and 25 of those megabytes were font files. All 129 Recursive-derived faces plus `OFL.txt` now ship from `skribble_font_recursive`; and the `ArchitectsDaughter` placeholder font is deleted outright. Core drops from 26 MB compressed to 432 KB and declares no font families.

Unlike the icon catalogs, no code change is needed to keep the look: declare the package and Flutter registers the families from its pubspec.

```yaml
dependencies:
  skribble_font_recursive: ^0.1.1
```

Apps that skip it fall back to the platform font, which is the point — text-only consumers stop downloading 25 MB of outlines. `WiredFont`, `WiredRoughness`, and `WiredTheme` stay in core and still own the family names; `WiredTheme.fontPackage` now resolves bundled families to `skribble_font_recursive`. Any TextStyle that pinned these faces with `package: 'skribble'` must switch to `package: 'skribble_font_recursive'`.

##### Other changes

**The 30 curated icons are generated once, not twice.** They were previously emitted by both the `svg2roughjs` browser pipeline and the pure-Dart warper, with the runtime reading only the Dart output. The duplicate `skribble_icons.g.dart` is gone, along with the `rough-icons-skribble` and `rough-icons-custom` melos scripts.

**Codepoint bands are allocated per set** so a future merged catalog cannot collide: simple `0xF001–0xF0FF`, lucide `0xE000–0xEFFF`, bxs `0xF100–0xF3FF`, cib `0xF400–0xF7FF`. Material keeps its upstream codepoints.

**The generators emit the identifier map too.** It used to be hand-maintained alongside generated geometry, so the two could drift. Both now come from one run, and `melos run icons-check` re-derives every catalog and fails on a diff.

**SVG `currentColor` renders correctly.** `WiredSvgIcon` treated any parsed colour as "this primitive paints itself", so a `currentColor` stroke resolved to no colour at all and the icon drew nothing. It now maps `currentColor` to the ambient icon colour, which is what makes the Lucide outline set themeable.

##### Provenance and determinism

Every icon and font catalog now records exactly what it was built from. Each package README carries a provenance table, and `tool/asset_sources.txt` is the single registry those tables come from — upstream version, SHA-256, license, and codepoint band.

Regeneration is byte-for-byte deterministic, which is what makes the pinning meaningful: without it, a rebuild would shimmer and review would be meaningless. There is no `Random` in the pipeline. Icon and emoji outlines warp through a fixed sum of sine terms evaluated at each coordinate; font glyphs use an integer hash of a seed and a point index; Material icons derive each seed from `1337 + codePoint`; and every generator sorts entries before assigning codepoints. Verified empirically: regenerating all four icon catalogs twice yields identical digests, and `roughen_fonts.dart --check` rebuilds all 130 font files with zero byte differences.

`dart run packages/skribble_emoji_gen/bin/update_assets.dart` now rebuilds the Iconify catalogs too, so one command refreshes every visual asset. See `docs/asset-provenance.md`.

##### Removals

- `skribble_icons_custom` (5-icon example package, zero dependents)
- `packages/skribble_icons/lib/src/skribble_icon_font.dart`, which documented a `SkribbleIcons.ttf` asset that was never shipped, and `wired_cupertino_icons.dart`, which imported a path that no longer resolved
- `packages/skribble_emoji/tool/download_openmoji.sh`, which pinned OpenMoji 15.1.0 while `update_assets.dart` pinned 17.0.0

_Owner:_ Ifiok Jr. · _Introduced in:_ [77bb664](https://github.com/openbudgetfun/skribble/commit/77bb6649c58d5be1876aec0eb1cc3a2389c7dc89)

### Fixes

- **skribble**: **Fix disabled, RTL, and controlled-value behaviour in input widgets.** Button-family widgets now expose `enabled: false` to assistive technology when their callback is null, `WiredSwitch`, `WiredToggle`, and `WiredRadio` no longer advertise a tap action while disabled, `WiredSwitch` and `WiredToggle` mirror their thumb travel in right-to-left layouts, `WiredToggle` follows external value changes, and `WiredSlider` no longer asserts when laid out at zero width. Widget tests for the button, boolean-input, and value-input families were rewritten against Skribble's public API and semantics, with a new guard that blocks reintroducing Material type coupling. _Owner:_ Ifiok Jr. · _Introduced in:_ [a240845](https://github.com/openbudgetfun/skribble/commit/a240845de52e640e6aaa8d40ee66e85398f318f5)

#### Narrow Material imports in files that only needed widgets-layer APIs

_Packages:_ _skribble_

Several files in `packages/skribble/lib` imported `package:flutter/material.dart` (or `flutter/cupertino.dart`) only for APIs that also exist in `flutter/widgets.dart` or `dart:ui`. They now import the narrowest correct dependency, and the Material dependency audit tool classifies `lib/src/compat/` as the sanctioned compatibility layer instead of counting it as rewrite debt.

No public API or rendering behaviour changes.

_Owner:_ Ifiok Jr. · _Introduced in:_ [01c60f1](https://github.com/openbudgetfun/skribble/commit/01c60f1043e5db81e893ded768d3ab12367ee95c)

#### Deduplicate wired base, button, tile, and doodle internals

_Packages:_ _skribble_

Internal-only refactor with no behaviour or API change:

- `wired_base.dart` is split into `wired_paint.dart` (paint factories), `wired_element.dart` (repaint isolation), and `wired_painter_bases.dart` (shape painter bases); `wired_base.dart` re-exports them so existing imports keep working.
- The button family shares one internal `WiredButtonBase`; the checkbox, switch, and radio list tiles share an internal `WiredControlListTile`; both switches share the `useWiredThumbOffset` hook (with new RTL thumb-travel regression tests).
- The logo, loader, and doodle widgets rasterize `DoodleStroke` geometry through one shared `walkDoodleStroke`/`doodleStrokePath` implementation in `doodles/doodle_raster.dart`.

_Owner:_ Ifiok Jr. · _Introduced in:_ [e248129](https://github.com/openbudgetfun/skribble/commit/e248129304eadb1bc9be97c902ee422a85479fe6)

### Documentation

- _Packages:_ _skribble_, _skribble_icons_, _skribble_icons_curated_, _skribble_emoji_, _skribble_emoji_gen_, _skribble_font_roughen_, _skribble_lints_ **Lowercase the skribble brand word across documentation.** READMEs, docs site pages and titles, package descriptions, and source comments now write the brand word as lowercase skribble. Dart identifiers, bundled font families such as SkribbleGentle, asset names, and runtime strings keep their casing, so no API or behaviour changes. _Owner:_ Ifiok Jr. · _Introduced in:_ [5e3937c](https://github.com/openbudgetfun/skribble/commit/5e3937ccb6db77bc38e9ac95d273e018def98843) · _Last updated in:_ [77bb664](https://github.com/openbudgetfun/skribble/commit/77bb6649c58d5be1876aec0eb1cc3a2389c7dc89)

## [0.1.1](https://github.com/openbudgetfun/skribble/releases/tag/v0.1.1) (2026-09-13)

Grouped release for `main`.

### Features

#### Add a shared design kit, bracketed smile, and seeded flourishes

_Packages:_ _skribble_

Add WiredDoodle, WiredDoodleKind, WiredLogo, WiredPalette, and the light/dark WiredThemeData.cuddly factory. The pure Dart flourish and logo geometry also produces the downloadable SVG assets used by Figma and the documentation site.

Rounded outlines now follow two continuous pen passes to avoid tangled corner joins at small sizes. Inputs, cards, and checkboxes have configurable soft corners. Choice, filter, and input chips use solid selected fills to keep small labels readable.

_Owner:_ test · _Introduced in:_ [ea5297d](https://github.com/openbudgetfun/skribble/commit/ea5297df5b179c8cb3acb51c7ab6772a374b78f7)

- **skribble**: **Add animated ink loaders and pencil skeletons.** Add six WiredLoader rhythms, including animated flower and scribble doodles, with reduced-motion support and borrowed animation control. Add hatched skeleton blocks and layout-preserving overlays that hide and disable loading content. Update the original loading indicator to use the orbit renderer and add an interactive loading catalog. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #192](https://github.com/openbudgetfun/skribble/pull/192)
- _Packages:_ _skribble_, _skribble_font_roughen_**Add variable lettering and dedicated weights 300–900.** Ship shared variable fonts for all three roughness levels, with continuous weight, casualness, monospace, and slant axes plus cursive letterform selection. Generate matching upright and italic static weights for every bundled family. Add an interactive comparison, preserve expanded variation deltas while roughening, validate intermediate outlines and shaping, and expose variable family lookup through WiredFont. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #191](https://github.com/openbudgetfun/skribble/pull/191)

### Fixes

- **skribble**: **Reuse displaced icon contours between repaints.** `WiredSvgIcon` sampled every contour and rebuilt its displaced path on each repaint. Sampling runs a tangent evaluation roughly every 0.6 logical pixels, so a 96 px icon re-did thousands of them per frame. The contours are now displaced once per painter and reused, which roughly halves the cost of painting a filled icon. Rendering is unchanged: a fresh painter and a cached one produce identical pixels. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #181](https://github.com/openbudgetfun/skribble/pull/181)
- **skribble**: **Give combo fields consistent spacing and a legible indicator.** Separate the field border from menu rows, inset and center the selected label, and replace the cramped hatched arrow with an outlined triangle. Field and menu height grow with text scaling. Long selections keep space for the indicator, right-to-left layouts place it on the trailing edge, and empty fields retain their border. Wrapped menu items preserve their enabled state and callbacks. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #190](https://github.com/openbudgetfun/skribble/pull/190)
- **skribble**: **Tighten three rough-engine edge cases.** `DrawConfig.copyWith` accepted `fillWeight` and `combineNestedSvgPaths` and dropped both on the floor, so a caller could pass them and silently get nothing; the parameters are gone and passing them is now a compile error. `Filler.buildFillLines` closed the polygon ring by appending to the caller's point list, which corrupted the polygon for the connecting-line pass whenever the hachure angle skipped rotation. `OpSetBuilder.linearPath` copied its accumulated operation list once per edge, making a polygon quadratic in its vertex count; it now appends in place. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #181](https://github.com/openbudgetfun/skribble/pull/181)
- **skribble**: **Export the widgets the API reference already documents.** `WiredLoadingIndicator` and `WiredCircularProgressIndicator` were documented in the API reference but missing from `skribble.dart`, so the only way to reach them was a `package:skribble/src/...` import. `WiredExpansionPanelList`, `WiredExpansionPanel`, and `WiredPaginatedDataTable` had widget tests that imported them the same way. All five are now exported, and the tests import the public library. The unused `wired_transitions.dart` and the `utils/` icon helpers, which nothing imported or documented, are gone. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #181](https://github.com/openbudgetfun/skribble/pull/181)
- **skribble**: **Fix picker dragging and hand-drawn typography.** Enable mouse dragging on WiredCupertinoPicker and the timer wheels built from it. Apply the Wired theme's font family and bundled font package to wheel labels so roughness and typeface choices appear correctly. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #193](https://github.com/openbudgetfun/skribble/pull/193)
- **skribble**: **Keep the hand-drawn fill pattern stable across repaints.** The filler carried its own random stream, separate from the painter's, and nothing replayed it. A card, switch, or slider could hatch differently after a rebuild than it did on first paint, and its pattern depended on which other filled widgets had painted before it. Both streams now reset before each shape is prepared, so a shape reproduces its ink exactly. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #181](https://github.com/openbudgetfun/skribble/pull/181)
- **skribble**: **Stop rebuilding a themed subtree when the theme has not changed.** `WiredThemeData` had no value equality, so the inherited theme compared object identity and notified every descendant on each rebuild — the documented `copyWith`-per-build pattern rebuilt the whole subtree every frame. Theme data now compares by value and builds its `DrawConfig` once per instance, and `WiredMaterialApp` caches its four `ThemeData` conversions instead of re-running `ColorScheme.fromSeed` on each frame. System dark mode and high contrast are read through `MediaQuery`, so toggling either repaints the app rather than waiting for an unrelated rebuild. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #181](https://github.com/openbudgetfun/skribble/pull/181)

### Other

- _Packages:_ _skribble_, _skribble_font_roughen_**Compare experimental Casual and coding fonts.** Add a repository-only font experiment with real text ligatures, optional Casual swashes, a hand-drawn Recursive Code Casual family, and an interactive comparison. The CI job checks shaping, font metadata, character coverage and monospace advances. Published font assets and package font choices are unchanged. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #185](https://github.com/openbudgetfun/skribble/pull/185)

## [0.1.0](https://github.com/openbudgetfun/skribble/releases/tag/v0.1.0) (2026-09-11)

Grouped release for `main`.

### Features

- **skribble**: **Add the hand-drawn emoji package with the complete OpenMoji set.** The `skribble_emoji` package ships 1,827 emoji generated from OpenMoji artwork — early scaffolds served 50 — with lookup by name and Unicode codepoint, a generation pipeline and download helper, complete OpenMoji 17 sequences, and source colour palettes preserved through the rough pipeline. `PrecomputedEmoji` draws the same API (fromName, fromUnicode, placeholder fallback) directly via `canvas.drawPath` for performance-critical screens, and the `skribble_emoji_gen` package hosts the asset generation in the workspace. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #123](https://github.com/openbudgetfun/skribble/pull/123) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

#### Add ink interaction styles and rich-text selection

_Packages:_ _skribble_

Default to Gentle roughness and its bundled font. Add WiredSelectionArea for native rich-text selection with Wired handles and a localized copy toolbar. Add cascading WiredInkInteraction styles for still ink, pressure feedback, and optional button redraws, while preserving reduced motion and consumer-owned animations.

Preserve slightly uneven solid polygon fills without the large spline bulge on wide buttons.

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #159](https://github.com/openbudgetfun/skribble/pull/159) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

- _Packages:_ _skribble_, _skribble_font_roughen_**Generate the skribble fonts from Recursive Casual outlines.** All skribble typefaces are generated from Recursive Casual outlines via the FontForge `roughen_font.py` script, replacing the earlier Architects Daughter bundling and the `google_fonts` runtime dependency. Each family ships genuine regular, bold, italic, and bold-italic styles, produced with aggressive contour displacement applied to on-curve and off-curve Bezier control points. `WiredFont.casual`, `linear`, and `mono` are theme-level font choices, each following the Gentle, Playful, and Expressive roughness levels with matching four-style families, while `WiredThemeData.fontFamily` overrides and the Casual default are preserved. Themed pen widths, typography inheritance, clipping, and repaint stability were reworked, font spacing and shaping are preserved, the numeric roughening tool accepts named custom font families, and asset generation is reproducible with pixel regressions and a responsive notebook exercised by Patrol in Chromium. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #148](https://github.com/openbudgetfun/skribble/pull/148) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Add ink borders and hatch drawing with WiredDraw.** Add opt-in border and hatch drawing with WiredDraw and WiredDrawTransition, using standard Flutter animations. Motion settings cascade from the theme and respect reduced motion. Buttons reinforce their ink on hover, focus, and press. Cache prepared geometry for paint-only updates and preserve legacy custom painters. Let naturally sized cards contain responsive LayoutBuilder content. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #152](https://github.com/openbudgetfun/skribble/pull/152) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Add the Material long-tail parity widgets.** The final Material parity audit batches add hand-drawn widgets mirroring the M3 APIs: `WiredCarouselView` (itemExtent/height/children/shrinkWrap with optional hachure fill), `WiredSearchAnchor` and `WiredSearchController` pairing a collapsible `WiredSearchBar` (with `onTap` and `autoFocus`) with an in-place suggestions view, `WiredDateRangePickerDialog` plus `showWiredDateRangePicker` reusing the calendar's month-grid language, `WiredLicensePage` plus `showWiredLicensePage` rendered from `LicenseRegistry`, `WiredGridTile` and `WiredGridTileBar` with rough borders and the publicly exported `WiredInkSplashFactory`, `WiredMergeableMaterial` with its slice/gap API family and animated merging, `WiredCheckboxMenuButton` and `WiredRadioMenuButton` wired into menu anchoring with tristate and toggleable semantics, `WiredAboutListTile`, and the top-level `showWiredTimePicker` dialog helper. Storybook showcases, widget catalog entries, and widget tests cover every widget. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #136](https://github.com/openbudgetfun/skribble/pull/136) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

#### Add hand-drawn Cupertino parity widgets

_Packages:_ _skribble_

Add a batch of hand-drawn Cupertino parity widgets, completing the highest priority cupertino gaps from the planning audit:

- `WiredCupertinoActivityIndicator` — iOS-style sunburst spinner drawn with jittered rough strokes; `animating` toggles the continuous rotation (idle-safe for `pumpAndSettle` tests) and supports semantic labels.
- `WiredCupertinoListSection` — inset-grouped list section with a hand-drawn card, sketchy separators between rows, and header/footer support.
- `WiredCupertinoListTile` — iOS list tile with leading/title/subtitle/ trailing/`additionalTrailingText` API, optional hand-drawn background fill, button semantics, and full-width tappable behavior.
- `WiredCupertinoSearchTextField` — stadium-shaped search input with a rough magnifier glyph, placeholder support, submit handling, and text-field semantics. Built on `EditableText` (widgets only).
- `WiredCupertinoTimerPicker` — hour/minute/second wheels composed on the `WiredCupertinoPicker` internals; `hm`/`hms`/`ms` modes with `minuteInterval`/`secondInterval` granularity.
- `WiredCupertinoFormSection` — grouped form rows with hand-drawn dividers plus header/footer support.

All new widgets are `HookWidget`s built exclusively on `flutter/widgets` and the rough engine (`WiredCanvas`/`WiredPainterBase`), keeping the new code free of material/cupertino imports. Includes 79 widget tests across six test files, five new storybook page tests, storybook demos for every new widget, a new `cupertino.md` catalog page (plus sidebar and API overview updates), and a minor bump.

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #138](https://github.com/openbudgetfun/skribble/pull/138) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

#### Make Playful the default roughness with executable docs

_Packages:_ _skribble_

Make Playful the default roughness and lettering, with Gentle and Expressive still available through `WiredThemeData`. Add executable documentation examples with matching highlighted source, editable parameters, persistent roughness choices, and a comparison of roughened Recursive Casual and Sans Linear.

Fix long chip and grid-tile labels on narrow layouts and calendar headers and weekday columns on mobile. Range-slider thumbs now use the rough painter; disabled sliders ignore input and external endpoint changes update the displayed range.

Add `WiredRangeSlider.between`, `WiredCombo.options`, `WiredCupertinoTabBar.destinations`, and `WiredAnimatedIcon.menuClose` convenience constructors so those examples do not require Material types in consumer code.

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #161](https://github.com/openbudgetfun/skribble/pull/161) · _Related issues:_ [#160](https://github.com/openbudgetfun/skribble/issues/160), [#174](https://github.com/openbudgetfun/skribble/issues/174)

- **skribble**: **Add rough icon rendering and the generation pipeline.** `WiredIcon` and `WiredSvgIcon` render sketch-style icons and wire into `WiredIconButton` and `WiredFloatingActionButton`. The kit-agnostic CLI (keeping `generate_material_rough_icons.dart` as a compatibility alias, with `--list-kits` for discoverability) converts icon kits through a pluggable provider seam with a Deno conversion script and an optional SVG-to-TTF rough icon font step. `--font-dart-output` emits a Dart helper containing the font family constant, codepoint map, and lookup function, including every resolved Flutter identifier that shares a codepoint so legacy aliases such as `trending_neutral` resolve. Public catalog helpers expose identifier-based rough SVG and font `IconData` lookup plus font family and codepoint accessors, and generated Dart uses single-quoted string literals so output passes `dart analyze --fatal-infos`. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #14](https://github.com/openbudgetfun/skribble/pull/14) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Build the storybook, example app, and documentation experience.** The storybook renders every gallery with lazy grids, search, and per-item detail popups — covering the full Material rough icon catalog (with `materialRoughIconCodePoints` exposed for tooling and showcase use), the emoji set, and companion icon, emoji, and font documentation pages. A "Sketch Notes" example app demonstrates `WiredMaterialApp`, `WiredScaffold`, navigation drawer, search, forms, dismissible cards, settings, and the about dialog using only Wired widgets. A font specimen page shows every glyph of the bundled typeface across weights, styles, and sizes; the storybook deploys as a live web preview beside the docs site on GitHub Pages with a Live Showcase section; and the documentation adds the Jaspr usage guide plus the Iconify and simple-icons expansion roadmap. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #119](https://github.com/openbudgetfun/skribble/pull/119) · _Closed issues:_ [#114](https://github.com/openbudgetfun/skribble/issues/114), [#115](https://github.com/openbudgetfun/skribble/issues/115) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Preserve source colours through the roughened rendering pipeline.** `WiredSvgPrimitive` carries `fillColor`, `strokeColor`, and `strokeWidth`, SVG paint attributes parse with group inheritance, and every primitive paints with its own colour — rough solid fill for enclosed areas (now the icon default, replacing hachure) and wobbled outlines for strokes. Rough engine parameters were amplified for a clearly hand-drawn look at any size: maxRandomnessOffset 3x, roughness 2.4, bowing 2.2, curveFitting 0 for jagged polylines, fill wobble amplitude up to shortestSide/8, and a double-pass canvas translate that layers pen strokes on per-colour primitives while keeping visible centres in small circular controls. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #141](https://github.com/openbudgetfun/skribble/pull/141) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble_icons_custom**: **Add the skribble_icons and skribble_icons_custom icon packages.** `skribble_icons` makes the full Material icon catalogue available as rough icons — more than 8,600 codepoints alongside a curated custom set — with roughened paths baked in at build time for 10-18x faster rendering and a unified `lookupSkribbleIconByIdentifier()` that searches custom artwork before falling back to Material. A runtime-roughening `skribble_icons_dynamic` variant was evaluated and removed again as deprioritized with zero dependents. `skribble_icons_custom` is the standalone icon-set package (hand-drawn home, search, settings, star, and favorite) generated through the `svg-manifest` kit workflow, exposing `kCustomRoughIcons`, codepoint and identifier lookups, and a `melos run rough-icons-custom` regeneration script. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #116](https://github.com/openbudgetfun/skribble/pull/116) · _Closed issues:_ [#111](https://github.com/openbudgetfun/skribble/issues/111) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

### Fixes

- **skribble**: **Add a hand-drawn corner radius to the button widgets.** Give `WiredButton`, `WiredElevatedButton`, `WiredFilledButton`, and `WiredOutlinedButton` a small, hand-drawn 6 px corner radius. Set `borderRadius: BorderRadius.zero` for square corners or use `BorderRadius.only` for different corners. Both straight edges and corner arcs inherit the theme's roughness. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #131](https://github.com/openbudgetfun/skribble/pull/131) · _Related issues:_ [#130](https://github.com/openbudgetfun/skribble/issues/130), [#174](https://github.com/openbudgetfun/skribble/issues/174)
- _Packages:_ _skribble_, _skribble_font_roughen_**Correct the font notice and add a portable design kit.** Correct the Recursive-derived font notice and preserve it beside distributed font copies. Add a reproducible design kit with all bundled fonts, editable SVG pen specimens, layout metadata, and static motion references. Document Figma font upload and separate verified font and SVG icon export commands. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #164](https://github.com/openbudgetfun/skribble/pull/164) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Add Patrol end-to-end journeys to the storybook.** Add Patrol + integration test configuration and journeys for the storybook: a `patrol:` pubspec block, cross-page journey tests (icons, emoji, font specimen, long-tail widgets), gitignored patrol artifacts, and a new "E2E Testing" guide documenting the three testing tiers. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #139](https://github.com/openbudgetfun/skribble/pull/139) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

#### Upgrade the workspace to Flutter 3.47 / Dart 3.13

_Packages:_ _skribble_

- Bump the pinned SDK in `.fvmrc` from 3.41.1 to 3.47.0
- Raise Dart SDK constraints to `^3.13.0` and Flutter constraints to `^3.47.0`
- Regenerate rough-icon catalogs with the Dart 3.13 formatter (canonical output shape changes for long single-argument calls)
- Resolve new analyzer diagnostics (`unnecessary_unawaited`, `prefer_initializing_formals`, `prefer_if_elements_to_conditional_expressions`, deprecated `one_member_abstracts`, `strict_top_level_inference` batch)

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #130](https://github.com/openbudgetfun/skribble/pull/130) · _Related issues:_ [#130](https://github.com/openbudgetfun/skribble/issues/130), [#174](https://github.com/openbudgetfun/skribble/issues/174)

- **skribble**: **Accept flexible key and format spellings in unresolved baselines.** Baseline files load as unresolved reports (`unresolved[]`), supplemental manifests (`icons[]`), or minimal top-level codepoint lists, with the list key accepted in every common spelling: `unresolvedCodePoints`, `unresolvedCodepoint`, `unresolved_code_points`, `unresolved_codepoint`, `unresolved-code-points`, `unresolved-codepoints`, `codePoints`, `codePoint`, `codepoints`, `codepoint`, `code_points`, and `code-points`, including the singular forms of each family. Object entries accept `codePoint`, `codepoint`, `code_point`, and `code-point` field aliases. Parser diagnostics name the keys found in unrecognized JSON objects, report recognized keys carrying non-list values, and raise a targeted `FormatException` when an entry lacks any codepoint field; every spelling and failure mode has parser test coverage. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #48](https://github.com/openbudgetfun/skribble/pull/48) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Gate rough icon regressions in CI with a committed baseline.** `melos run rough-icons` and `rough-icons-font` generate against the committed baseline `material_rough_icons.unresolved-baseline.json` with `--max-new-unresolved 0`, and `melos run rough-icons-baseline` refreshes it from normalized output (`--unresolved-baseline-output`, with `--unresolved-baseline-output-format codepoints` as the default shape). `scripts/check_rough_icons_ci.sh` drives `regression`, `baseline-sync`, and `generated-sync` modes (workspace shortcut `melos run rough-icons-ci-check`) with optional `ROUGH_ICONS_MAX_UNRESOLVED` and `ROUGH_ICONS_MAX_NEW_UNRESOLVED` thresholds that default to zero, prints and saves sync diffs, and cleans up report files on success. CI runs the same checks, uploads the unresolved report plus baseline and generated sync-diff artifacts on failure, and verifies the committed generated catalogs stay in sync with the current generator. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #39](https://github.com/openbudgetfun/skribble/pull/39) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Complete rough icon coverage with fallback sources and supplemental manifests.** Resolution falls back from Material SVG sources to a best-effort `simple-icons` source (`--brand-icons-source`, with slug mappings such as `woo_commerce` to `woocommerce`) and then to a user-supplied supplemental manifest (`--supplemental-manifest`) whose identifier, codePoint, and svgPath entries close remaining gaps; committed supplemental assets cover the `face_unlock*` and `adobe*` families and are passed by default in workspace scripts and CI. `--supplemental-manifest-output` emits an editable starter manifest from unresolved results, `--kit svg-manifest --manifest <path>` processes arbitrary SVG sets with `--map-name` naming the generated constant, alias mappings recover `label_outline` and `wifi_tethering_error` variants, codepoint strings parse as bare hex, `U+`-prefixed, `0x`, and decimal forms, and duplicate manifest codepoints fail fast with a clear `FormatException`. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #29](https://github.com/openbudgetfun/skribble/pull/29) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Report unresolved icons and gate generation on thresholds.** `--unresolved-output` writes a JSON report containing `resolvedCount`, `unresolvedCount`, unresolved entries with identifiers, hex summaries (`unresolvedCodePoints[]` and, with a baseline, `newUnresolvedCodePoints[]`), gate configuration and outcomes (`activeGates[]`, `failedGates[]`, per-gate failure booleans, and the aggregate `wouldFail`), and threshold metadata including each gate's mode (`disabled`, `strict`, or `threshold`) and configured maxima. Gating comes in strict and threshold forms for both total unresolved icons (`--fail-on-unresolved` / `--max-unresolved`) and baseline regressions (`--fail-on-new-unresolved` / `--max-new-unresolved` against `--unresolved-baseline`, reporting `baselineUnresolvedCount`, `resolvedSinceBaseline*`, and `newUnresolved*` diff fields). Mutually exclusive flag combinations, negative thresholds, and thresholds without a baseline fail fast. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #30](https://github.com/openbudgetfun/skribble/pull/30) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Add the skribble_icons and skribble_icons_custom icon packages.** `skribble_icons` makes the full Material icon catalogue available as rough icons — more than 8,600 codepoints alongside a curated custom set — with roughened paths baked in at build time for 10-18x faster rendering and a unified `lookupSkribbleIconByIdentifier()` that searches custom artwork before falling back to Material. A runtime-roughening `skribble_icons_dynamic` variant was evaluated and removed again as deprioritized with zero dependents. `skribble_icons_custom` is the standalone icon-set package (hand-drawn home, search, settings, star, and favorite) generated through the `svg-manifest` kit workflow, exposing `kCustomRoughIcons`, codepoint and identifier lookups, and a `melos run rough-icons-custom` regeneration script. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #116](https://github.com/openbudgetfun/skribble/pull/116) · _Closed issues:_ [#111](https://github.com/openbudgetfun/skribble/issues/111) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Build the WiredMaterialApp shell and Material theme bridge.** `WiredMaterialApp` syncs `MaterialApp` with `WiredTheme`, including a `.router` constructor that keeps `MaterialApp.router` configuration and the hand-drawn theme synchronized. The bootstrapping surface covers locale resolution, restoration, scroll behaviour, shortcuts and actions, generated titles, `onGenerateInitialRoutes`, theme animation style, navigation notifications, performance and semantics debug flags, and checkerboard overlays for near drop-in parity with `MaterialApp`. `WiredThemeData` gains `paperBackgroundColor`, `toColorScheme()`, and `toThemeData()` helpers for aligning app-level `ThemeData` with the hand-drawn palette, and `WiredScaffold` provides the hand-drawn scaffold. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #86](https://github.com/openbudgetfun/skribble/pull/86) · _Closed issues:_ [#85](https://github.com/openbudgetfun/skribble/issues/85) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
- **skribble**: **Adopt rough icons across wired widgets.** `WiredIcon` replaces `Icon` for destination and action icons across the library so icon visuals stay consistently hand-drawn: navigation bars, bottom navigation, and navigation rail; combo boxes, expansion tiles, segmented buttons, and input chips; search bars, filter chips, popup menus, and steppers; and context menus, the colour picker, avatar fallbacks, the navigation drawer, dismissible, and reorderable list views — with fallback behaviour preserved for unsupported glyphs. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #17](https://github.com/openbudgetfun/skribble/pull/17) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

### Other

- **skribble**: **Harden release and CI infrastructure.** Release automation attaches versioned font zips to every GitHub release: the release tag job creates a draft release, the publish workflow packages each font family (`SkribbleRecursive`, `SkribbleGentle`, `SkribblePlayful`, `ArchitectsDaughter`) via `scripts/release/package_fonts.sh`, and the release publishes only after the packages exist on pub.dev and the assets are attached. CI gains `publish-check` and `publish-check-release` jobs that dry-run pub.dev publishing for every package as-is and on the would-be release commit, and the devenv git-hooks inputs were fixed so the lint, test, and coverage jobs run. Changeset and manifest lint rules are enforced by `monochange check` on every pull request, and the release PR branch prefix stays at `chore/release` — renaming it while a release PR is open orphans the long-running request, and recreating it exceeds GitHub's 65536-character body limit. _Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #168](https://github.com/openbudgetfun/skribble/pull/168) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)

### Changed

#### Publish the full skribble package family

Make all seven workspace packages publicly publishable through a grouped Monochange release PR. Releases now use the shared `publisher` trusted-publishing environment, verify readiness, and run package dry-runs before publishing the complete package group.

```text
monochange step tag-release --from HEAD --push=true
monochange step publish-packages --all
```

_Owner:_ [@ifiokjr](https://github.com/ifiokjr) · _Review:_ [PR #150](https://github.com/openbudgetfun/skribble/pull/150) · _Related issues:_ [#174](https://github.com/openbudgetfun/skribble/issues/174)
