---
title: Layout
description: Hand-drawn cards, dividers, list tiles, scaffolds, and other layout widgets in the skribble design system.
---

# Layout

Cards, dividers and table rules use the 1px Notebook surface pen by default. A card blends the outline into its own wash. Controls inside keep their stronger pen.

skribble provides layout and structural widgets that form the scaffolding of your app's UI. These replace Material and Cupertino containers with sketchy hand-drawn borders and paper-like backgrounds. All layout widgets read their palette from `WiredTheme.of(context)`.

---

## WiredCard

Card outlines use 16 px corners by default. The `borderRadius` parameter accepts custom or square corners. Two continuous pen passes keep the corners soft while retaining the selected roughness.

A card with a hand-drawn rectangle border. Give it a `color` to wash it in a colour, and colour-code a set of cards with `theme.accentAt(index)`; `fill: true` colours it in with hachure strokes instead.

```dart
// Live example: card
WiredCard(
  color: const Color(0xffff6b4a),
  child: Center(child: Text('Make something lovely')),
)
```

### Constructor parameters

| Parameter      | Type                 | Default            | Description                                                                           |
| -------------- | -------------------- | ------------------ | ------------------------------------------------------------------------------------- |
| `child`        | `Widget?`            | `null`             | The card content.                                                                     |
| `color`        | `Color?`             | `null`             | Washes the card in this colour; with `fill: true`, the hachure strokes use it.        |
| `fill`         | `bool`               | `false`            | Whether to colour the card in with close pencil strokes of `color` or `fillColor`.    |
| `height`       | `double?`            | `130.0`            | Least card height; the card grows with its content. Set to `null` to fit `child`.     |
| `padding`      | `EdgeInsetsGeometry` | `kWiredInkPadding` | Space between the outline and `child`. Pass `EdgeInsets.zero` if `child` pads itself. |
| `borderRadius` | `BorderRadius`       | 16 px corners      | Soft corners for the outline; `BorderRadius.zero` for square ink.                     |
| `seed`         | `int?`               | `null`             | Varies the hand behind the outline; null keeps the theme's seed.                      |

### Notes

- The outline uses `theme.surfaceBorderColor(color)` to pick up the card's wash or the paper colour on a plain card. On night paper the rim stays light, so a coloured card glows on the page.
- When `fill` is `true`, the card is coloured in with even hachure strokes 7 px apart, drawn with the 2 px pen and the theme's hand so they stay inside the outline. Pass `color` to tint them. The gap is `hachureGap.card` in `design/tokens.json`, which `skribble_jaspr` and `skribble_core` cards draw with too.
- A card with a solid `color` inks its content with `theme.inkOn(color)`, so text and icons switch to paper when ink would not reach 4.5:1 contrast on the wash. Every card sets its own ink, so a paper card inside a coloured one reads in light and dark themes.
- `child` sits `kWiredInkPadding` (8 pixels above and below, 12 at the sides) inside the outline, so plain text never touches the ink. Taller content grows the card past `height` instead of being squeezed; with `height: null`, the card is exactly as tall as its padded content. A card with a `height` spans the width it is given; with `height: null` it wraps its child's width, and in a horizontally scrolling list it always does.
- The internal `Card` has transparent color and shadow so the hand-drawn border is the only visible chrome.

---

## WiredCarouselView

A horizontally scrolling hand-drawn carousel of rough-bordered cards, analogous to Material 3's `CarouselView`. Each item is drawn with a sketchy rough rounded-rectangle border reading `theme.fillColor` / `theme.borderColor`, with optional hachure fill.

```dart
// Live example: carousel-view
WiredCarouselView(
  borderRadius: BorderRadius.circular(8),
  children: [
    for (final label in ['Little plans', 'Bright ideas', 'Happy accidents'])
      Center(child: Text(label)),
  ],
)
```

### Constructor parameters

| Parameter       | Type                 | Default                     | Description                                                     |
| --------------- | -------------------- | --------------------------- | --------------------------------------------------------------- |
| `children`      | `List<Widget>`       | required                    | The widgets displayed as carousel items.                        |
| `itemExtent`    | `double?`            | `220.0`                     | Width of each item. `null` sizes items to intrinsic width.      |
| `height`        | `double`             | `200.0`                     | Cross-axis height of the carousel.                              |
| `shrinkWrap`    | `bool`               | `true`                      | Size the carousel to its content instead of filling its parent. |
| `fill`          | `bool`               | `false`                     | Hachure (sketchy) background fill for each item card.           |
| `borderRadius`  | `BorderRadius`       | `BorderRadius.circular(12)` | Corner rounding of each item's rough border.                    |
| `padding`       | `EdgeInsetsGeometry` | `EdgeInsets.zero`           | Padding around the scrollable content.                          |
| `reverse`       | `bool`               | `false`                     | Scroll in the reading direction's reverse.                      |
| `onTap`         | `ValueChanged<int>?` | `null`                      | Called with the tapped item's index.                            |
| `semanticLabel` | `String?`            | `null`                      | Semantic label describing the carousel.                         |

### Notes

- Mirrors the Material 3 `itemExtent` / `height` / `children` / `shrinkWrap` API surface for easy migration; per-item material chrome (`elevation`, `shape`, `overlayColor`) is intentionally replaced by the wired card look.
- With `shrinkWrap: true` the underlying list uses a `ListView` with all children; with a fixed `itemExtent` and `shrinkWrap: false` it lazily builds items via `ListView.builder`.
- Items are wrapped in `Semantics` and report as buttons when `onTap` is set.

---

## WiredDivider

A hand-drawn horizontal divider line. Renders a sketchy line spanning the full width of its parent.

```dart
// Live example: divider
const WiredDivider()
```

### Constructor parameters

None. `WiredDivider` has no configurable parameters beyond the inherited `key`.

### Notes

- The line is drawn with `WiredLineBase` using `theme.surfaceBorderColor()`.
- The divider takes 16 logical pixels of height, like Material's `Divider`, with the line in the middle, so the space above and below it is even.
- It needs no Material ancestor.

---

## WiredListTile

A list tile with a hand-drawn separator line at the bottom. Supports leading, title, subtitle, and trailing widgets.

```dart
// Live example: list-tile
WiredListTile(
  title: Text('Make something lovely'),
  subtitle: const Text('A little note for later'),
  showDivider: false,
  onTap: true ? () {} : null,
)
```

### Constructor parameters

| Parameter            | Type            | Default | Description                                                                                                   |
| -------------------- | --------------- | ------- | ------------------------------------------------------------------------------------------------------------- |
| `leading`            | `Widget?`       | `null`  | Widget before the title (e.g., avatar or icon).                                                               |
| `title`              | `Widget?`       | `null`  | Primary text. Rendered at 16px with `theme.textColor`.                                                        |
| `subtitle`           | `Widget?`       | `null`  | Secondary text. Rendered at 14px with `theme.secondaryTextColor`.                                             |
| `trailing`           | `Widget?`       | `null`  | Widget at the trailing edge.                                                                                  |
| `onTap`              | `VoidCallback?` | `null`  | Called when the tile is tapped.                                                                               |
| `showDivider`        | `bool`          | `true`  | Whether to show the bottom divider line.                                                                      |
| `minVerticalPadding` | `double`        | `12`    | Room above and below the content. A tile holding a control with room of its own, such as a radio, needs less. |

### Notes

- Horizontal padding is 16px; vertical padding is `minVerticalPadding`, 12px.
- With `onTap`, the row colours in under the mouse and when it is held, on a slip of paper with rounded corners, and wears the [focus ring](../core/theme-system#how-controls-answer) along its edge.
- With `onTap`, a screen reader hears the whole row as one button. A `semanticLabel` replaces the title and subtitle; leave it out to have them read. Without `onTap`, the row is only words.
- `enabled: false` mutes the title, the subtitle, and any icon that takes the ambient colour, and drops the tap.
- With large text the icons grow up to 1.6 times, and the room above and below the words grows, too.
- The divider uses the surface pen, and starts and ends with the content.

---

## WiredExpansionTile

An expansion tile that opens to reveal its children under a bold title. The arrow turns on tap. A hand-drawn rule under the tile starts and ends with the title; pass `showDivider: false` to the last tile of a card or a list, where the frame already closes the group.

The title is a button that says whether the tile is open. The children answer for themselves, so a control inside is still found on its own.

```dart
// Live example: expansion-tile
WiredExpansionTile(
  title: Text('Make something lovely'),
  children: const [
    Padding(
      padding: EdgeInsets.all(20),
      child: Text('A small surprise tucked inside.'),
    ),
  ],
)
```

---

## WiredDataTable

A data table on a sheet of paper with a hand-drawn, rounded outline. Its headers and rows are separated by sketchy lines.

```dart
// Live example: data-table
const WiredDataTable(
  columns: [
    WiredDataColumn(label: Text('Sketch')),
    WiredDataColumn(label: Text('Status')),
  ],
  rows: [
    WiredDataRow(cells: [Text('Paper boats'), Text('Ready')]),
    WiredDataRow(cells: [Text('Tiny gardens'), Text('Growing')]),
  ],
)
```

### Notes

- A column with `WiredDataColumn.width` keeps that width; the others share the rest, each at least `minColumnWidth` (96 by default).
- When the columns need more room than the table has, as on a narrow phone, the table scrolls sideways instead of squeezing each column's text into a thin stack of lines.
- Column labels are announced as headers by screen readers.

---

## WiredPaginatedDataTable

Use a paginated table when readers need to compare a few rows at a time. Its outline uses the same fine surface pen as a card, including on night paper. A custom base width scales the outline. Setting an explicit border colour requests the uniform pen unless you also set `softenBorders: true`.

Set `rowsPerPage` to control page size. The `onPageChanged` callback receives the first row index, so a two-row page advances from 0 to 2. Set `semanticLabel` to describe the data. Page controls stay usable while the outline draws.

---

## WiredStepper

A step-by-step wizard with hand-drawn circles for step indicators and sketchy connecting lines.

Step circles are at least 36 pixels and grow with the text scale, keeping the ink's breathing room around the step number; one pen line joins each circle to the next, however tall a step's content makes the gap. Finished and current circles fill with the theme's `activeColor`; the steps to come are bare paper, with labels in `theme.secondaryTextColor`.

```dart
// Live example: stepper
HookBuilder(
  builder: (context) {
    final current = useState(0);
    return WiredStepper(
      currentStep: current.value,
      onStepTapped: (index) => current.value = index,
      steps: const [
        WiredStep(
          title: Text('Imagine'),
          content: Text('Start with a small idea.'),
        ),
        WiredStep(title: Text('Make'), content: Text('Give it a little ink.')),
        WiredStep(title: Text('Share'), content: Text('Let someone try it.')),
      ],
    );
  },
)
```

---

## WiredCalendar

A standalone calendar widget with hand-drawn day cells and month navigation. Today is underlined. The selected day is marked with a highlighter swipe in the theme's `markerColor`, like every skribble selection; the swipe hugs the number, so a two-digit day still fits a phone-width cell. Day numbers are 18 pixels. The month arrows are pen-drawn chevrons in 48-pixel tap targets, shared with `WiredDateRangePickerDialog` and `WiredCalendarDatePicker`, which adds bounds and a choice of years.

```dart
// Live example: calendar
HookBuilder(
  builder: (context) {
    final selected = useState('2026-09-09');
    return SizedBox(
      height: 360,
      child: WiredCalendar(
        selected: selected.value,
        onSelected: (date) => selected.value = date,
      ),
    );
  },
)
```

### Notes

- `selected` accepts any date `DateTime.tryParse` reads, such as `20260909` or `2026-09-09`; `onSelected` reports `YYYYMMDD`.
- The calendar follows `selected`: a new value from the parent moves the mark and shows that date's month.
- Every day is a button for screen readers, named by its full date (`Wednesday, September 9, 2026`) and reporting whether it is selected. The `<<` and `>>` controls are announced as `Previous month` and `Next month`.
- The days are one stop for the Tab key. The arrow keys move between them and across months, and Enter or Space picks one, as in `WiredCalendarDatePicker`.
- Days are counted on the calendar, not in 24-hour steps, so months that cross a daylight-saving change list every day once and keep their selection marked.
- Text and the selection circle use the theme's `textColor` and `borderColor`, and the widget no longer needs a Material ancestor.

---

## WiredScrollbar

A scrollbar with a hand-drawn track and thumb. Wraps Flutter's `Scrollbar` with sketchy styling.

```dart
// Live example: scrollbar
HookBuilder(
  builder: (context) {
    final controller = useScrollController();
    return SizedBox(
      height: 180,
      child: WiredScrollbar(
        controller: controller,
        thumbVisibility: true,
        child: ListView(
          controller: controller,
          children: [
            for (var index = 0; index < 15; index++)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Little idea ${index + 1}'),
              ),
          ],
        ),
      ),
    );
  },
)
```

---

## WiredScaffold

A Material `Scaffold` wrapper tuned for skribble's paper-like palette. Provides the familiar scaffold API with hand-drawn theme integration.

```dart
// Live example: scaffold
SizedBox(
  height: 240,
  child: WiredScaffold(
    appBar: const WiredAppBar(title: Text('A little sketchbook')),
    body: Center(child: Text('Make something lovely')),
  ),
)
```

### Constructor parameters

| Parameter                      | Type                            | Default | Description                                                          |
| ------------------------------ | ------------------------------- | ------- | -------------------------------------------------------------------- |
| `appBar`                       | `PreferredSizeWidget?`          | `null`  | App bar (typically `WiredAppBar`).                                   |
| `body`                         | `Widget?`                       | `null`  | Main body content.                                                   |
| `backgroundColor`              | `Color?`                        | `null`  | Background. Defaults to `theme.paperBackgroundColor`.                |
| `bodyPadding`                  | `EdgeInsetsGeometry?`           | `null`  | Padding applied around the body.                                     |
| `applySafeArea`                | `bool`                          | `false` | Wrap the body in a `SafeArea`.                                       |
| `floatingActionButton`         | `Widget?`                       | `null`  | FAB widget.                                                          |
| `floatingActionButtonAnimator` | `FloatingActionButtonAnimator?` | `null`  | FAB animation.                                                       |
| `floatingActionButtonLocation` | `FloatingActionButtonLocation?` | `null`  | FAB position.                                                        |
| `drawer`                       | `Widget?`                       | `null`  | Side drawer.                                                         |
| `endDrawer`                    | `Widget?`                       | `null`  | End drawer.                                                          |
| `drawerScrimColor`             | `Color?`                        | `null`  | Scrim overlay color. Defaults to `theme.borderColor` at 12% opacity. |
| `bottomNavigationBar`          | `Widget?`                       | `null`  | Bottom navigation bar.                                               |
| `bottomSheet`                  | `Widget?`                       | `null`  | Persistent bottom sheet.                                             |
| `persistentFooterButtons`      | `List<Widget>?`                 | `null`  | Footer buttons.                                                      |
| `resizeToAvoidBottomInset`     | `bool?`                         | `null`  | Whether body resizes for the keyboard.                               |
| `extendBody`                   | `bool`                          | `false` | Extend body behind bottom navigation.                                |
| `extendBodyBehindAppBar`       | `bool`                          | `false` | Extend body behind app bar.                                          |
| `primary`                      | `bool`                          | `true`  | Whether this is the primary scaffold.                                |

### Notes

- The background defaults to `theme.paperBackgroundColor`, a softly lifted paper tone.
- Delegates to Flutter's `Scaffold` internally, so all standard scaffold behaviors work.
- Scrim color for drawers is automatically derived from `theme.borderColor`.

---

## WiredReorderableListView

A reorderable list with hand-drawn drag handles. Each item is a sheet of paper outlined with the surface pen. Items can be dragged to reorder.

Each item centres its row vertically and keeps 12 pixels between its content and the ink at the sides and 8 above and below. `itemHeight` is a minimum: items grow when their content or large text needs more room. `spacing`, 6 pixels by default, is the room between one sheet and the next.

```dart
// Live example: reorderable-list-view
HookBuilder(
  builder: (context) {
    final items = useState(['Paper', 'Ink', 'Possibility']);
    return SizedBox(
      height: 220,
      child: WiredReorderableListView(
        onReorder: (from, to) {
          final next = List<String>.of(items.value);
          next.insert(to > from ? to - 1 : to, next.removeAt(from));
          items.value = next;
        },
        children: [
          for (final item in items.value) Text(item, key: ValueKey(item)),
        ],
      ),
    );
  },
)
```

---

## WiredDismissible

A dismissible wrapper with hand-drawn swipe-to-dismiss background. Shows a sketchy indicator as the user swipes.

```dart
// Live example: dismissible
HookBuilder(
  builder: (context) {
    final visible = useState(true);
    return visible.value
        ? WiredDismissible(
            dismissKey: const ValueKey('sketch'),
            onDismissed: (direction) => visible.value = false,
            child: WiredListTile(
              title: Text('Make something lovely'),
              subtitle: const Text('Swipe to put this away'),
              showDivider: false,
            ),
          )
        : WiredTextButton(
            onPressed: () => visible.value = true,
            child: const Text('Bring it back'),
          );
  },
)
```

### Notes

- The default delete background is washed in the theme's `errorColor`, or `deleteColor` when set. Its icon is drawn in the theme's ink or paper, whichever stands out more on that wash.

---

## WiredSelectableText

Selectable text rendered with skribble's text color from the theme. Allows copy-paste of displayed text.

```dart
// Live example: selectable-text
WiredSelectableText('Make something lovely')
```

---

## WiredFitText

One line of text that shrinks to fit the width it is given. A label that fits is drawn at full size. A label that is too wide is scaled down until it fits, but never below `minScale` (three quarters) of its size or below `minFontSize` (9 px), whichever is larger. Past that floor it stays at the floor and ends in an ellipsis, so it never clips, wraps onto a second line, or overflows.

```dart
// Live example: fit-text
SizedBox(
  width: 150,
  child: WiredFilledButton(
    onPressed: true ? () {} : null,
    child: WiredFitText('Make something lovely'),
  ),
)
```

Use `WiredFitText.wrap` to fit a label widget you already have, such as a `Text` or a row of an icon and text. Its `style` is merged into the `DefaultTextStyle` the child inherits.

```dart
// Static example: api
WiredFitText.wrap(
  style: TextStyle(fontSize: 13),
  child: Text('Recently updated'),
)
```

### Constructor parameters

| Parameter        | Type                | Default                            | Description                                                                     |
| ---------------- | ------------------- | ---------------------------------- | ------------------------------------------------------------------------------- |
| `data`           | `String`            | **required**                       | The text to show. `WiredFitText.wrap` takes a `child` widget instead.           |
| `style`          | `TextStyle?`        | `null`                             | Merged over the ambient `DefaultTextStyle`.                                     |
| `semanticsLabel` | `String?`           | `null`                             | Read by screen readers in place of `data`. Not on `.wrap`.                      |
| `minScale`       | `double`            | `kWiredFitTextMinScale` (0.75)     | The least fraction of its size the label shrinks to. `1` never shrinks.         |
| `minFontSize`    | `double`            | `kWiredFitTextMinFontSize` (9)     | The smallest font size, in logical pixels after text scaling, it shrinks to.    |
| `alignment`      | `AlignmentGeometry` | `AlignmentDirectional.centerStart` | Where the label sits when given more room than it needs, such as a tight width. |

### Notes

- Shrinking scales the laid-out line, glyphs and line height together, so it works with any font, including the default Noto, and adds no dependency.
- The reader's text scale is kept: with 2× text a 14 px label starts at 28 px and shrinks to no less than 21 px. A label already at or below `minFontSize` never shrinks; it is only cut short.
- The box reports its full-size width to `IntrinsicWidth` and its scaled baseline to baseline-aligned rows.
- The full text stays available to screen readers, even when the ellipsis cuts what is drawn.
- Chips (`WiredChip`, `WiredChoiceChip`, `WiredFilterChip`, `WiredInputChip`) and navigation items (`WiredBottomNavigationBar`, `WiredNavigationBar`, `WiredNavigationRail`, `WiredTabBar`) fit their labels this way already. Buttons keep wrapping by default; pass `WiredFitText` as a button's `child` to keep its label on one line.

---

## WiredDrawerHeader

A drawer header on a splash of the theme's second wash (sky in the sunny colourway), soft enough for the theme's ink on day and night paper. Pass a `decoration` for a look of your own. Typically placed at the top of a `WiredDrawer`, which draws the outline.

```dart
// Live example: drawer-header
SizedBox(
  height: 180,
  child: WiredDrawerHeader(child: Text('Make something lovely')),
)
```

---

## WiredUserAccountsDrawerHeader

A drawer header with account info: avatar, name, and email. It wears the same splash of colour as `WiredDrawerHeader`, with the name at 17 pixels and the email at 14.

```dart
// Live example: user-accounts-drawer-header
WiredUserAccountsDrawerHeader(
  accountName: Text('Make something lovely'),
  accountEmail: const Text('hello@example.com'),
  currentAccountPicture: const WiredAvatar(child: Text('SK')),
)
```

---

## WiredAvatar

A hand-drawn circular avatar. Displays an image, icon, or initials inside a sketchy circle border with optional hachure fill.

Initials scale down to stay inside the circle, even with the platform text scale turned up.

```dart
// Live example: avatar
const WiredAvatar(
  radius: 32,
  backgroundColor: WiredPalette.bubblegum,
  child: Text('SK'),
)
```

### Constructor parameters

| Parameter         | Type             | Default | Description                                                       |
| ----------------- | ---------------- | ------- | ----------------------------------------------------------------- |
| `backgroundImage` | `ImageProvider?` | `null`  | Background image, clipped to a circle.                            |
| `foregroundImage` | `ImageProvider?` | `null`  | Foreground image overlaid on top.                                 |
| `backgroundColor` | `Color?`         | `null`  | Background color. Defaults to `theme.borderColor` at 15% opacity. |
| `foregroundColor` | `Color?`         | `null`  | Color for text/icons. Defaults to `theme.textColor`.              |
| `radius`          | `double`         | `20`    | Radius of the avatar circle.                                      |
| `child`           | `Widget?`        | `null`  | Content widget (initials text or icon).                           |
| `minRadius`       | `double?`        | `null`  | Minimum radius constraint.                                        |
| `maxRadius`       | `double?`        | `null`  | Maximum radius constraint.                                        |

### Notes

- When `backgroundImage` is provided, the hachure fill is disabled to show the image.
- If the image fails to load, falls back to the child or a `WiredIcon(Icons.person)`.
- Text content is sized at 70% of the radius; icon content matches the radius.
- The circle border is always drawn with `WiredCircleBase` using `theme.borderColor`, on top of a background or foreground image so a photo never hides the ink.
- The fallback icon follows the clamped radius when `minRadius` or `maxRadius` applies.

---

## WiredPageScaffold (Cupertino)

A Cupertino page scaffold with hand-drawn navigation bar and paper-like background. Mirrors the `CupertinoPageScaffold` API.

```dart
// Live example: page-scaffold
SizedBox(
  height: 240,
  child: WiredPageScaffold(
    navigationBar: const WiredCupertinoNavigationBar(
      middle: Text('Little notes'),
    ),
    child: Center(child: Text('Make something lovely')),
  ),
)
```

---

## WiredTabScaffold (Cupertino)

A Cupertino tab scaffold that switches pages from a [`WiredCupertinoTabBar`](navigation#wiredcupertinotabbar), so the open tab sits on the same marker pill as in every skribble navigation bar. Mirrors the `CupertinoTabScaffold` API.

```dart
// Live example: tab-scaffold
SizedBox(
  height: 240,
  child: WiredTabScaffold(
    tabs: const [
      WiredTabItem(
        icon: IconData(0xe318, fontFamily: 'MaterialIcons'),
        label: 'Home',
      ),
      WiredTabItem(
        icon: IconData(0xe25b, fontFamily: 'MaterialIcons'),
        label: 'Saved',
      ),
    ],
    tabBuilder: (context, index) => Center(
      child: Text(index == 0 ? 'A fresh page' : 'Your favourite sketches'),
    ),
  ),
)
```

---

## WiredGridTile

A grid tile with a hand-drawn outline and optional header/footer bars. Mirrors Material's `GridTile`: the child fills the tile while `header` and `footer` overlay its top and bottom edges. All three are cut to the outline's rounded corners, like a photo in an inked frame. Under the mouse and when it is held, a tile you can tap is glazed with the theme's `activeColor`.

```dart
// Live example: grid-tile
SizedBox(
  height: 180,
  child: WiredGridTile(
    footer: WiredGridTileBar(title: Text('Make something lovely')),
    onTap: () {},
    child: const WiredMeadow(semanticLabel: 'A spring meadow'),
  ),
)
```

### Constructor parameters

| Parameter       | Type            | Default | Description                                                             |
| --------------- | --------------- | ------- | ----------------------------------------------------------------------- |
| `child`         | `Widget`        | —       | The tile content, painted beneath the bars.                             |
| `header`        | `Widget?`       | `null`  | Widget overlaid on the top edge (typically `WiredGridTileBar`).         |
| `footer`        | `Widget?`       | `null`  | Widget overlaid on the bottom edge (typically `WiredGridTileBar`).      |
| `onTap`         | `VoidCallback?` | `null`  | Called when the tile is tapped; enables the glaze and button semantics. |
| `semanticLabel` | `String?`       | `null`  | Optional semantic label for accessibility.                              |

---

## WiredGridTileBar

A bar for use as `WiredGridTile.header` or `WiredGridTile.footer`. Mirrors Material's `GridTileBar` with a translucent strip, a rough hand-drawn edge line, and leading/title/subtitle/trailing slots.

```dart
// Live example: grid-tile-bar
WiredGridTileBar(
  title: Text('Make something lovely'),
  subtitle: const Text('A small caption'),
)
```

### Constructor parameters

| Parameter         | Type      | Default | Description                                                       |
| ----------------- | --------- | ------- | ----------------------------------------------------------------- |
| `color`           | `Color?`  | `null`  | Foreground color for text/icons; falls back to `theme.textColor`. |
| `backgroundColor` | `Color?`  | `null`  | Bar background; falls back to a translucent `theme.fillColor`.    |
| `height`          | `double`  | `56`    | Least bar height; the bar grows when large text needs more room.  |
| `titleSpacing`    | `double`  | `16`    | Spacing between leading, title and trailing.                      |
| `leading`         | `Widget?` | `null`  | Widget shown at the start of the bar.                             |
| `title`           | `Widget?` | `null`  | Primary text of the bar.                                          |
| `subtitle`        | `Widget?` | `null`  | Secondary text shown below `title`.                               |
| `trailing`        | `Widget?` | `null`  | Widget shown at the end of the bar.                               |

### Notes

- A rough line parts the bar from the picture: under a header, over a footer. The title and subtitle keep `kWiredInkPadding` from it, even when large text makes the bar grow.
- Use inside `WiredGridTile.header` or `.footer`; standalone usage also renders correctly.

---

## WiredMergeableMaterial

A vertically stacked group of slices and gaps with hand-drawn borders. Mirrors Material's `MergeableMaterial`: `WiredMaterialSlice` children render as rows inside rough-bordered cards; `WiredMaterialGap` items separate cards and animate size changes, so a gap animating to `0` merges the slices around it.

```dart
// Live example: mergeable-material
HookBuilder(
  builder: (context) {
    final open = useState(false);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredButton(
          onPressed: () => open.value = !open.value,
          child: const Text('Separate the notes'),
        ),
        const SizedBox(height: 12),
        WiredMergeableMaterial(
          children: [
            const WiredMaterialSlice(
              key: ValueKey('first'),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('A bright idea'),
              ),
            ),
            if (open.value) const WiredMaterialGap(key: ValueKey('gap')),
            const WiredMaterialSlice(
              key: ValueKey('second'),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('A happy accident'),
              ),
            ),
          ],
        ),
      ],
    );
  },
)
```

### Constructor parameters

| Parameter           | Type                               | Default         | Description                                                |
| ------------------- | ---------------------------------- | --------------- | ---------------------------------------------------------- |
| `children`          | `List<WiredMergeableMaterialItem>` | required        | Slices and gaps, in order.                                 |
| `hasDividers`       | `bool`                             | `false`         | Draws hand-drawn lines between contiguous slices.          |
| `dividerColor`      | `Color?`                           | `null`          | Divider color override; falls back to `theme.borderColor`. |
| `animationDuration` | `Duration`                         | `300ms`         | Duration for gap grow/collapse animations.                 |
| `animationCurve`    | `Curve`                            | `fastOutSlowIn` | Curve for gap grow/collapse animations.                    |

### Notes

- `WiredMaterialSlice({required LocalKey key, required Widget child, Color? color})` mirrors Material's `MaterialSlice`.
- `WiredMaterialGap({required LocalKey key, double size = 16})` mirrors Material's `MaterialGap`. Gap size changes animate automatically; drive expand/collapse by rebuilding `children` with different gap sizes.
- Like Material's 3.47 API there is no controller; stable `LocalKey`s on items are required so animations track rebuilds.
- Contiguous slices (no positive gap between them) share one card silhouette with rounded corners and internal dividers.

<!-- {=docsWidgetInkSection} -->

## Shared ink and typography

Notebook uses `WiredThemeData.surfaceStrokeWidth` for cards and rules, `controlStrokeWidth` for idle controls and `strokeWidth` for emphasis. At the default pen these are 1, 1.5 and 2 logical pixels. Rounded pen caps, bleed insets and room around labels keep the ink clear. See the [theme system](../core/theme-system#outline-colours) for custom widths and [the quality report](https://github.com/openbudgetfun/skribble/blob/main/docs/hand-drawn-quality.md) for rendering checks.

<!-- {/docsWidgetInkSection} -->

## Drawing cards into place

Wrap a card in `WiredDraw` for a one-time outline entrance, or use `WiredDrawTransition` with a caller-owned animation. Patterned fills scribble in after the outline starts. A card with `height: null` now uses its child's natural layout directly, so responsive `LayoutBuilder` content works without intrinsic-size queries. See [Ink motion](../core/motion).

The transitional `WiredExpansionPanelList` source also inherits ink reveals. Setting a panel's `canTapOnHeader` to false keeps header taps inactive and provides a labeled Wired expand button. This component remains available through its source import while its standalone API is developed.

Long `WiredGridTileBar` titles and subtitles stay on one line with an ellipsis, so a narrow tile keeps room for both labels. Their full text remains available to accessibility services.
