---
title: Cupertino parity
description: Hand-drawn Cupertino-style widgets in skribble — activity indicators, list sections, search fields, timer pickers, and form sections.
---

# Cupertino parity

`WiredCupertinoButton.filled` uses the theme accent with a solid wash and contrasting text. Destructive dialog actions use the theme error ink.

Action sheets, alert dialogs, form groups and their dividers use surface ink. An idle switch uses the control pen, then takes full ink when switched on.

The search and text fields use the Notebook control width. Thin list rules use the surface width.

skribble ships hand-drawn equivalents for the most common `Cupertino` widgets. All `wired_cupertino_*` widgets keep the "Wired" prefix, are built as `HookWidget`s, and draw their chrome exclusively with the rough engine (`WiredCanvas` + `WiredPainterBase` painters) — nothing is a skin over a Cupertino widget. Every widget reads its palette from `WiredTheme.of(context)`.

This page is the catalog for the full `wired_cupertino_*` family: the widgets added in the parity batch (`WiredCupertinoActivityIndicator`, `WiredCupertinoListSection`, `WiredCupertinoListTile`, `WiredCupertinoSearchTextField`, `WiredCupertinoTimerPicker`, `WiredCupertinoFormSection`) plus the existing cupertino counterparts.

---

## WiredCupertinoActivityIndicator

A spinner drawn as a little sun: twelve jittered rays around a middle in the theme's `markerColor`. Each ray fades out behind the leading one, and the whole set rotates continuously while `animating` is true.

```dart
// Live example: cupertino-activity-indicator
HookBuilder(
  builder: (context) {
    final running = useState(false);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredCupertinoActivityIndicator(animating: running.value, radius: 18),
        const SizedBox(height: 12),
        WiredTextButton(
          onPressed: () => running.value = !running.value,
          child: Text(running.value ? 'Pause' : 'Animate'),
        ),
      ],
    );
  },
)
```

### Constructor parameters

| Parameter       | Type      | Default             | Description                                                           |
| --------------- | --------- | ------------------- | --------------------------------------------------------------------- |
| `animating`     | `bool`    | `true`              | When false, the spinner renders statically and schedules no frames.   |
| `radius`        | `double`  | `10`                | Radius of the spinner; the widget is a `2 * radius` square.           |
| `color`         | `Color?`  | `theme.borderColor` | Color of the leading segments; trailing segments fade to transparent. |
| `strokeWidth`   | `double`  | `2`                 | Stroke width of each hand-drawn tick.                                 |
| `segmentCount`  | `int`     | `12`                | Number of segments around the circle (at least 2).                    |
| `semanticLabel` | `String?` | `null`              | Optional label exposed to screen readers (e.g. "Loading").            |

### Notes

- Animate via `useEffect` + `AnimationController.repeat()`, mirroring `WiredLoadingIndicator`.
- `animating: false` is idle-safe for tests that use `pumpAndSettle`.

---

## WiredCupertinoListSection

An inset-grouped list section, equivalent to `CupertinoListSection.insetGrouped`. Wraps its children (typically `WiredCupertinoListTile`s) in a single hand-drawn rounded-rectangle card and draws a sketchy separator line between each row. Optional header/footer text renders in a 13px footnote style.

```dart
// Live example: cupertino-list-section
WiredCupertinoListSection(
      header: Text('Make something lovely'),
      children: const [
        WiredCupertinoListTile(title: Text('Sketches')),
        WiredCupertinoListTile(title: Text('Little notes')),
      ],
    )
```

### Constructor parameters

| Parameter         | Type                 | Default                       | Description                                  |
| ----------------- | -------------------- | ----------------------------- | -------------------------------------------- |
| `children`        | `List<Widget>`       | **required**                  | Rows of the section, usually list tiles.     |
| `header`          | `Widget?`            | `null`                        | Small helper text above the group.           |
| `footer`          | `Widget?`            | `null`                        | Small footnote text below the group.         |
| `margin`          | `EdgeInsetsGeometry` | `horizontal: 16, vertical: 8` | Outer margin around the whole section.       |
| `backgroundColor` | `Color?`             | `theme.fillColor`             | Fill color of the group card.                |
| `separatorIndent` | `double`             | `16`                          | Leading inset for the hand-drawn separators. |

---

## WiredCupertinoListTile

An iOS-style list tile with the same leading / title / subtitle / trailing API as `CupertinoListTile`, plus an `additionalTrailingText` detail label. The whole row is tappable and exposed as a button to assistive tech.

```dart
// Live example: cupertino-list-tile
WiredCupertinoListTile(
  title: Text('Make something lovely'),
  subtitle: const Text('Saved for a rainy day'),
  onTap: () {},
)
```

### Constructor parameters

| Parameter                | Type                  | Default                        | Description                                                  |
| ------------------------ | --------------------- | ------------------------------ | ------------------------------------------------------------ |
| `leading`                | `Widget?`             | `null`                         | Widget at the start of the tile.                             |
| `title`                  | `Widget?`             | `null`                         | Primary content (17px `theme.textColor`).                    |
| `subtitle`               | `Widget?`             | `null`                         | Secondary content (14px `theme.secondaryTextColor`).         |
| `trailing`               | `Widget?`             | `null`                         | Widget at the end of the tile (e.g. a chevron).              |
| `additionalTrailingText` | `String?`             | `null`                         | Small detail label before the trailing widget.               |
| `onTap`                  | `VoidCallback?`       | `null`                         | Called when the tile is tapped.                              |
| `backgroundColor`        | `Color?`              | `null`                         | Hand-drawn solid fill behind the tile when set.              |
| `padding`                | `EdgeInsetsGeometry?` | `horizontal: 16, vertical: 10` | Padding around the tile content.                             |
| `semanticLabel`          | `String?`             | `null`                         | Optional semantic label; the tile is a button when tappable. |

### Notes

- Requires `title` or `subtitle` (at least one must be provided).
- The tap target spans the full row width. With `onTap`, the row takes keyboard focus, colours in under the mouse, and is read as one button.

---

## WiredCupertinoSearchTextField

A stadium-shaped search input equivalent to `CupertinoSearchTextField`. It has a hand-drawn rounded border, the same magnifier as `WiredSearchBar`, placeholder support, and submit handling. Built on `EditableText` (flutter/widgets only).

`height` defaults to 44 and is a minimum: the field grows with larger text, with 16 pixels between each end of the pill and its contents. A tap anywhere on the pill starts typing. A screen reader hears one search field, named by `semanticLabel`, then `placeholder`, then "Search".

```dart
// Live example: cupertino-search-text-field
WiredCupertinoSearchTextField(
      placeholder: 'Make something lovely',
      enabled: true,
      borderRadius: BorderRadius.circular(8),
    )
```

### Constructor parameters

| Parameter          | Type                     | Default                        | Description                                         |
| ------------------ | ------------------------ | ------------------------------ | --------------------------------------------------- |
| `controller`       | `TextEditingController?` | `null` — creates one           | Controls the text being edited.                     |
| `placeholder`      | `String?`                | `null`                         | Shown when the field is empty, hidden while typing. |
| `placeholderStyle` | `TextStyle?`             | 16px `theme.disabledTextColor` | Style for the placeholder.                          |
| `style`            | `TextStyle?`             | 16px `theme.textColor`         | Style for the input text.                           |
| `onChanged`        | `ValueChanged<String>?`  | `null`                         | Called on every text change.                        |
| `onSubmitted`      | `ValueChanged<String>?`  | `null`                         | Called when the search action fires.                |
| `prefixWidget`     | `Widget?`                | a hand-drawn magnifier         | Widget before the text.                             |
| `suffixWidget`     | `Widget?`                | `null`                         | Widget after the text.                              |
| `enabled`          | `bool`                   | `true`                         | Disabled fields are muted and are no tab stop.      |
| `autofocus`        | `bool`                   | `false`                        | Requests focus on first build.                      |
| `focusNode`        | `FocusNode?`             | `null` — creates one           | Focus node for the field.                           |
| `textInputAction`  | `TextInputAction?`       | `.search`                      | Keyboard submit action.                             |
| `height`           | `double`                 | `44`                           | Least field height; grows with larger text.         |
| `borderRadius`     | `BorderRadius?`          | stadium matching `height`      | Hand-drawn border radius.                           |
| `semanticLabel`    | `String?`                | `null`                         | Optional semantic label.                            |

---

## WiredCupertinoTimerPicker

Drag either wheel with a mouse or touch to change its value, or click a nearby row. Wheel labels use the active Wired font and its Gentle, Playful, or Expressive variant. The same input and typography behavior applies to `WiredCupertinoPicker` wherever it is used.

`itemExtent` defaults to 40, so each row clears the hand-drawn selection band.

An iOS timer picker built by composing hour / minute / second wheels on top of `WiredCupertinoPicker`, so the sketches on the borders and center highlight come straight from the picker internals. Rows read "01 hour" and "02 hours". Modes: `hm` (default), `hms`, and `ms`. Wheel granularity is controlled with `minuteInterval` / `secondInterval` (both must evenly divide 60).

```dart
// Live example: cupertino-timer-picker
WiredCupertinoTimerPicker(
  initialTimerDuration: const Duration(hours: 1, minutes: 15),
  onTimerDurationChanged: (duration) {},
)
```

### Constructor parameters

| Parameter                | Type                            | Default      | Description                                   |
| ------------------------ | ------------------------------- | ------------ | --------------------------------------------- |
| `onTimerDurationChanged` | `ValueChanged<Duration>`        | **required** | Called whenever any wheel settles.            |
| `initialTimerDuration`   | `Duration`                      | `zero`       | Used only when the widget is first built.     |
| `mode`                   | `WiredCupertinoTimerPickerMode` | `.hm`        | Which wheels to show (`hm`, `hms`, `ms`).     |
| `minuteInterval`         | `int`                           | `1`          | Granularity of the minutes wheel; divides 60. |
| `secondInterval`         | `int`                           | `1`          | Granularity of the seconds wheel; divides 60. |
| `itemExtent`             | `double`                        | `32`         | Height of each wheel item.                    |
| `height`                 | `double`                        | `216`        | Total height of the picker.                   |

---

## WiredCupertinoFormSection

A grouped form-section wrapper equivalent to `CupertinoFormSection.insetGrouped`. Children sit in one hand-drawn rounded rectangle with sketchy dividers between rows, plus optional header/footer text. Unlike `WiredCupertinoListSection`, the group is left unfilled so nested inputs keep a clean paper background.

Rows sit `kWiredInkPadding` inside the section border.

```dart
// Live example: cupertino-form-section
WiredCupertinoFormSection(
  header: Text('Make something lovely'),
  children: const [
    WiredCupertinoTextField(placeholder: 'Your name'),
    WiredCupertinoTextField(placeholder: 'Your next idea'),
  ],
)
```

### Constructor parameters

| Parameter       | Type                 | Default                       | Description                                 |
| --------------- | -------------------- | ----------------------------- | ------------------------------------------- |
| `children`      | `List<Widget>`       | **required**                  | Rows of the section, e.g. inputs and tiles. |
| `header`        | `Widget?`            | `null`                        | Small helper text above the group.          |
| `footer`        | `Widget?`            | `null`                        | Small footnote text below the group.        |
| `margin`        | `EdgeInsetsGeometry` | `horizontal: 16, vertical: 8` | Outer margin around the whole section.      |
| `dividerIndent` | `double`             | `16`                          | Leading inset for the hand-drawn dividers.  |

---

## Existing cupertino widgets

The widgets below were part of earlier releases and keep their individual APIs:

| Widget                           | Replaces (Cupertino)        | Docs location   |
| -------------------------------- | --------------------------- | --------------- |
| `WiredCupertinoButton`           | `CupertinoButton`           | Buttons page    |
| `WiredCupertinoTextField`        | `CupertinoTextField`        | Inputs page     |
| `WiredCupertinoSlider`           | `CupertinoSlider`           | Inputs page     |
| `WiredCupertinoPicker`           | `CupertinoPicker`           | Selection page  |
| `WiredCupertinoDatePicker`       | `CupertinoDatePicker`       | Selection page  |
| `WiredCupertinoSegmentedControl` | `CupertinoSegmentedControl` | Selection page  |
| `WiredCupertinoSwitch`           | `CupertinoSwitch`           | Inputs page     |
| `WiredCupertinoNavigationBar`    | `CupertinoNavigationBar`    | Navigation page |
| `WiredCupertinoTabBar`           | `CupertinoTabBar`           | Navigation page |
| `WiredCupertinoScaffold`         | `CupertinoPageScaffold`     | Layout page     |
| `WiredCupertinoAlertDialog`      | `CupertinoAlertDialog`      | Feedback page   |
| `WiredCupertinoActionSheet`      | `CupertinoActionSheet`      | Feedback page   |

## Keyboard, focus, and large text

Every interactive Cupertino widget can be reached with Tab and activated with Enter or Space: `WiredCupertinoButton`, `WiredCupertinoSwitch`, each segment of `WiredCupertinoSegmentedControl` and `WiredSlidingSegmentedControl`, each tab of `WiredCupertinoTabBar`, `WiredCupertinoDialogAction`, `WiredCupertinoActionSheetAction`, and the navigation bar's back button. A focused control wears the same [ring](../core/theme-system#how-controls-answer) as every skribble control. Each reports its role (button, toggled switch, selected segment or tab) and enabled state, and a disabled control leaves focus traversal.

- `WiredCupertinoSlider` reports a slider with increase and decrease actions; see the Inputs page.
- `WiredCupertinoTabBar.height` is a minimum: the bar grows with larger text instead of overflowing.
- `WiredCupertinoAlertDialog` stacks its actions one per row when there are more than two or the text is scaled past 1.5×, so no label breaks mid-word.
- `WiredCupertinoAlertDialog` and `WiredCupertinoActionSheet` sit on the theme's `fillColor` with the sketchy outline drawn over it, so their text keeps its contrast in dark themes.
- The navigation bar's back button is read as the previous page's title, or `Back`.
- `WiredCupertinoSearchTextField` keeps its placeholder at the start of the line under right-to-left text, and accepts a `focusNode` supplied after the first build.
- Section headers and footers in `WiredCupertinoListSection` and `WiredCupertinoFormSection` are indented from the start edge, mirrored under right-to-left text.

## Building the font and icon sets

Every glyph and icon in this catalog is generated:

- Fonts: `melos run` font tooling — see `skribble_font_roughen`
- Icons: `melos run rough-icons` — see the generation guide

<!-- {=docsWidgetInkSection} -->

## Shared ink and typography

Notebook uses `WiredThemeData.surfaceStrokeWidth` for cards and rules, `controlStrokeWidth` for idle controls and `strokeWidth` for emphasis. At the default pen these are 1, 1.5 and 2 logical pixels. Rounded pen caps, bleed insets and room around labels keep the ink clear. See the [theme system](../core/theme-system#outline-colours) for custom widths and [the quality report](https://github.com/openbudgetfun/skribble/blob/main/docs/hand-drawn-quality.md) for rendering checks.

<!-- {/docsWidgetInkSection} -->

## Destinations without Cupertino item types

`WiredCupertinoTabBar.destinations` accepts the library's `WiredBottomNavItem` values through `items`, with the same `currentIndex` and `onTap` behavior as the original constructor.
