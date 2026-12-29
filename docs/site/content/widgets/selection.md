---
title: Selection
description: Hand-drawn chips, dropdowns, date/time pickers, and color pickers in the skribble design system.
---

# Selection

At rest, checkboxes, radios and chips use the control pen. Selecting one raises the outline to full strength. A checked box also takes the active wash, and its [edge](inputs#edges-and-ticks) is a deeper shade of that colour by day.

skribble provides selection widgets for choices, filtering, date/time picking, and color selection. Each widget replaces its Material or Cupertino counterpart with sketchy hand-drawn chrome. All selection widgets read their palette from `WiredTheme.of(context)`.

---

## WiredChip

A chip with a hand-drawn pill-shaped border on the theme's paper. Supports an optional avatar and delete action.

Every chip (`WiredChip`, `WiredChoiceChip`, `WiredFilterChip`, `WiredInputChip`, `WiredActionChip`) is at least `kWiredChipHeight` (40) tall and grows with its label, keeping 8 pixels above and below it. An idle chip is filled with paper, so it stands out from a tinted panel; a disabled one lets the panel through, and a disabled one that was chosen keeps a faint wash of ink inside a heavier line.

```dart
// Live example: chip
WiredChip(label: Text('Make something lovely'))
```

### Constructor parameters

| Parameter                   | Type            | Default      | Description                                                        |
| --------------------------- | --------------- | ------------ | ------------------------------------------------------------------ |
| `label`                     | `Widget`        | **required** | The chip label.                                                    |
| `avatar`                    | `Widget?`       | `null`       | Widget displayed before the label.                                 |
| `onDeleted`                 | `VoidCallback?` | `null`       | Called when the delete icon is tapped. Adds a close icon when set. |
| `deleteButtonSemanticLabel` | `String?`       | `null`       | Label read for the close icon's button. Defaults to `Delete`.      |

### Notes

- At least `kWiredChipHeight` (40) tall, growing with the label.
- With `seed` left out, the hand follows the letters of a text label, so neighbouring chips differ on their own.
- The label keeps `kWiredButtonPadding` (16 at the sides, 8 above and below) from the ink, like every chip.
- The delete icon is a 16px hand-drawn close glyph (`SkribbleGlyphs.close`).
- Text uses `theme.textColor` at 14px. A label too wide for the chip shrinks to fit before it ends in an ellipsis; see [`WiredFitText`](layout#wiredfittext).
- The chip itself is not a button. Its close icon is a separate, labelled button that can be focused and activated with Enter or Space.

### Keyboard and semantics for every chip

Chips use `theme.controlBorderColor` at rest. Selected choice, filter and input chips draw the full `theme.borderColor` around their marker wash and set their label in bold. The label of an unpicked one uses `theme.idleLabelColor`: the full ink by day, and a step quieter on night paper, where white ink glows.

`WiredChoiceChip`, `WiredFilterChip`, `WiredInputChip`, and `WiredActionChip` join focus traversal while they can be activated, toggle or fire with a tap, Enter, or Space, colour in under the mouse, and wear a pill-shaped focus ring. See [how controls answer](../core/theme-system#how-controls-answer). Each reports a button with its selected and enabled state.

A chip without a callback (`onSelected: null`, `onPressed: null`, or `enabled: false` on an input chip) is disabled: it ignores taps and keys, leaves focus traversal, and offers no tap action to assistive technology.

Every chip draws at least `kWiredChipHeight` (40) tall but lays out at least 48 pixels tall (`kWiredMinTapTarget`), inside a `WiredTapTarget`, so a tap a little above or below the ink still lands; its semantics cover the whole target. The close button on an input chip draws an 18-pixel cross and takes taps across 32x32 beside the label.

---

## WiredChoiceChip

A selectable chip that toggles between selected and unselected states. Selected chips are coloured in with the theme's `markerColor`, with the label in `theme.onMarkerColor` so small text stays clear.

```dart
// Live example: choice-chip
HookBuilder(
  builder: (context) {
    final selected = useState(false);
    return WiredChoiceChip(
      label: Text('Make something lovely'),
      selected: selected.value,
      onSelected: (value) => selected.value = value,
    );
  },
)
```

### Notes

- Selected state applies a solid `theme.markerColor` fill behind the label. Earlier versions filled it with `theme.borderColor`.
- The label uses `theme.onMarkerColor` when selected. The outline retains the selected roughness level.

---

## WiredFilterChip

A chip with a checkmark indicator that can be toggled on and off for filtering. Selected chips are coloured in with `markerColor` and get a hand-drawn checkmark in `onMarkerColor`.

```dart
// Live example: filter-chip
HookBuilder(
  builder: (context) {
    final selected = useState(true);
    return WiredFilterChip(
      label: Text('Make something lovely'),
      selected: selected.value,
      onSelected: (value) => selected.value = value,
    );
  },
)
```

---

## WiredInputChip

A chip representing a piece of user input (e.g., a tag or email address). Supports avatar, delete, and tap actions. Its selected state uses the same `markerColor` wash as choice and filter chips, with the label and close icon in `theme.onMarkerColor` so they keep their contrast in light and dark themes. Pass `deleteButtonSemanticLabel` to change the close button's spoken label.

```dart
// Live example: input-chip
HookBuilder(
  builder: (context) {
    final visible = useState(true);
    return visible.value
        ? WiredInputChip(
            label: Text('Make something lovely'),
            onDeleted: () => visible.value = false,
          )
        : WiredTextButton(
            onPressed: () => visible.value = true,
            child: const Text('Restore tag'),
          );
  },
)
```

Chip labels across `WiredChip`, `WiredChoiceChip`, `WiredFilterChip`, and `WiredInputChip` are 14 pixels; a selected chip sets its label in bold.

---

## WiredActionChip

A chip that triggers an action when tapped. Has a hand-drawn border but no selected state.

```dart
// Live example: action-chip
HookBuilder(
  builder: (context) {
    final count = useState(0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredActionChip(
          label: Text('Make something lovely'),
          onPressed: () => count.value++,
        ),
        Text('Pressed ${count.value} times'),
      ],
    );
  },
)
```

---

## WiredCombo

A hand-drawn dropdown selector wrapping Flutter's `DropdownButton`. Its rounded field of paper holds a label with 16 px side padding and a pen chevron, and matches a `WiredInput` beside it. The example uses a compact 320 px width; the widget fills the width supplied by its parent.

```dart
// Live example: combo
SizedBox(
  width: 320,
  child: WiredCombo<String>.options(
    options: const {
      'paper': Text('Paper'),
      'ink': Text('Ink'),
      'ideas': Text('Ideas'),
    },
    value: 'paper',
  ),
)
```

### Constructor parameters

| Parameter   | Type                        | Default      | Description                                                               |
| ----------- | --------------------------- | ------------ | ------------------------------------------------------------------------- |
| `value`     | `T?`                        | `null`       | Currently selected value.                                                 |
| `items`     | `List<DropdownMenuItem<T>>` | **required** | Dropdown items.                                                           |
| `onChanged` | `bool? Function(T?)?`       | `null`       | Called on selection. Return `true` to indicate external state management. |
| `hint`      | `String?`                   | `null`       | Shown in the field while `value` is null, such as "Choose one…".          |

### Notes

- Field and item height starts at 48 px, as tall as a `WiredInput`, and grows with text scaling. Labels are vertically centered; long selected labels use an ellipsis and leave space for the indicator.
- The chevron follows the trailing edge, including in right-to-left layouts.
- The field retains its own rounded border when selection is null or the options are empty. The open menu is one sheet of paper, and its field takes the full pen until it closes. The chosen row is swiped with the theme's `markerColor` and set in bold.
- Menu items preserve their `enabled`, `onTap`, and `alignment` values.
- The `onChanged` callback uses a `bool` return pattern: return `true` if managing state externally, `false` (or `null`) to let `WiredCombo` update its internal state.

---

## WiredDatePicker

A date picker dialog widget with hand-drawn calendar grid and navigation. Renders month headers and day cells with sketchy borders. Use `showWiredDatePicker` (top-level helper, shipped with the widget) to open it as a dialog.

```dart
// Live example: date-picker
HookBuilder(
  builder: (context) {
    final selected = useState<DateTime?>(null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredButton(
          onPressed: () async {
            selected.value = await showWiredDatePicker(
              context: context,
              initialDate: DateTime(2026, 9, 9),
            );
          },
          child: Text('Make something lovely'),
        ),
        if (selected.value case final DateTime date)
          Text('${date.day}/${date.month}/${date.year}'),
      ],
    );
  },
)
```

---

## WiredDateRangePickerDialog

A hand-drawn dialog for selecting a date range, analogous to Material's `showDateRangePicker`. A rough circle marks each range endpoint and hachure-filled rectangles highlight the days in between. Days outside `firstDate`..`lastDate` (and from neighbouring months) are dimmed and disabled; the OK action stays disabled until the range is complete.

```dart
// Live example: date-range-picker
Builder(
  builder: (context) => WiredButton(
    onPressed: () => showWiredDateRangePicker(
      context: context,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
    ),
    child: Text('Make something lovely'),
  ),
)
```

### Constructor parameters

| Parameter          | Type                       | Default                                | Description                                     |
| ------------------ | -------------------------- | -------------------------------------- | ----------------------------------------------- |
| `initialDateRange` | `DateTimeRange<DateTime>?` | `null`                                 | Pre-selected range shown when the dialog opens. |
| `firstDate`        | `DateTime?`                | month of `initialDateRange` (or today) | Earliest selectable date.                       |
| `lastDate`         | `DateTime?`                | one year after `firstDate`             | Latest selectable date.                         |
| `semanticLabel`    | `String?`                  | `'Date range picker'`                  | Semantic label for accessibility.               |

### Notes

- Prefer `showWiredDateRangePicker`, which pops the completed `DateTimeRange<DateTime>` (or `null` when cancelled) through the route.
- The month grid follows the `WiredCalendar` pattern: month navigation via hand-drawn `<<` / `>>` controls, clamped to `firstDate`..`lastDate`.
- The month shown on open defaults to the month of `initialDateRange` (or of `firstDate` when no range is given).
- Day cells expose `Semantics` with labels like `Select Jan 20, 2026`; the two range endpoints also report that they are selected.
- The endpoint circles and the hatched days between them are inked in the theme's `borderColor`, so they show in dark themes.
- Each column is headed by a short name, from `Sun` to `Sat`, so the two that start with S and the two that start with T are told apart.
- Weekday names and the month title shrink to one line on narrow screens or with large text, and Cancel and OK stack when they do not fit side by side.
- Days are counted on the calendar, not in 24-hour steps, so months that cross a daylight-saving change list every day once.

---

## WiredTimePicker

A time picker with a hand-drawn clock whose hands turn under a finger, and hour and minute fields that drag up and down. The inline widget streams changes through `onTimeSelected`.

Each hour and minute cell is at least 72 by 56 pixels and grows with its numerals, so they never touch the ink.

```dart
// Live example: time-picker
Builder(
  builder: (context) => WiredButton(
    onPressed: () => showWiredTimePicker(context: context),
    child: Text('Make something lovely'),
  ),
)
```

### Notes

- The hour is picked first: its field takes the theme's `markerColor`, and its hand ends in a knob of the same colour. Tap the face or drag round it to turn that hand. Tap the minutes to turn the other one. The hour hand keeps the half of the day it is in; the fields count all 24 hours.
- The clock face has pen ticks at the hours and numerals at 12, 3, 6, and 9. It is pale sky blue by day and night blue from six in the evening until six in the morning, and a panel in the same wash still shows its edge.
- A sun or a moon beside the time says which half of the day it is. Press it to move the time by twelve hours.
- `showWiredTimePicker` opens a dialog containing `WiredTimePicker` plus hand-drawn Cancel/OK buttons; it returns the selected `TimeOfDay`, or `null` when cancelled or dismissed.
- Hours wrap modulo 24 (23 → 00) and minutes modulo 60 (00 → 59) when dragged.
- Each field can also be focused with Tab and changed with the up and down arrow keys; a focused field is the one the clock sets, and wears the same ring as a focused button.
- Screen readers announce the fields as `Hour` and `Minute` with their values and can raise or lower them with their adjust gestures.
- With large text the hour and minute fields shrink to fit the picker instead of running past its edge, and the digits keep `kWiredInkPadding` from the field's ink.

---

## WiredCalendarDatePicker

An inline calendar date picker (not a dialog) with the parameters of Flutter's `CalendarDatePicker`, drawn entirely by skribble. It looks exactly like `WiredCalendar`: the same month header and day cells, today underlined, and a swipe of the theme's `markerColor` over the picked day. Tap the month's name to pick a year. Weekdays have short names in English, and in other languages the initials that Flutter translates.

The days are one stop for the Tab key. The arrow keys move between them and across months, and Enter or Space picks one. Days before `firstDate`, after `lastDate`, or refused by `selectableDayPredicate` are faded. `onDisplayedMonthChanged` reports the first day of the month that comes into view.

```dart
// Live example: calendar-date-picker
WiredCalendarDatePicker(
  initialDate: DateTime(2026, 9, 9),
  firstDate: DateTime(2026),
  lastDate: DateTime(2027),
  onDateChanged: (date) {},
)
```

---

## WiredColorPicker

A color picker with a hand-drawn grid of color swatches. Each swatch is a sketchy circle painted solid in its colour, and the picked one is ticked in the ink that reads on it.

```dart
// Live example: color-picker
HookBuilder(
  builder: (context) {
    final selected = useState(WiredPalette.tangerine);
    return WiredColorPicker(
      selectedColor: selected.value,
      onColorChanged: (color) => selected.value = color,
    );
  },
)
```

### Notes

- `crossAxisCount` (5 by default) is the most swatches in a row; narrower spaces wrap to fewer.
- A swatch answers taps in the half of `spacing` on each side of it, too, so the default 36 pixel swatches are 44 pixel targets with no dead gaps between them.
- Swatches take keyboard focus, with a ring round the colour, and are chosen with Enter or Space. Screen readers hear each as a button named by its hex value, such as `Color #E8957D`, with its selected state.

---

## WiredCupertinoPicker

Mouse and touch dragging both scroll the wheel. The picker adds mouse support to the surrounding scroll configuration without replacing its other settings. Labels inherit the active Wired theme's font family and roughness variant, including the asset package for bundled fonts. An explicit child text style still overrides those defaults.

Rows default to 40 pixels. The selected row sits on a swipe of the theme's `markerColor`, written in `onMarkerColor`, and the outermost rows fade into the paper instead of being cut by the frame. The wheel holds its text at the size it was designed for, as iOS pickers do, since rows cannot grow.

A Cupertino-style scrolling picker wheel with hand-drawn selection highlight. Mirrors the `CupertinoPicker` API.

```dart
// Live example: cupertino-picker
SizedBox(
  height: 160,
  child: WiredCupertinoPicker(
    onSelectedItemChanged: (index) {},
    children: const [Text('Paper'), Text('Ink'), Text('Possibility')],
  ),
)
```

---

## WiredCupertinoDatePicker

A Cupertino-style date picker with hand-drawn wheel columns. Mirrors the `CupertinoDatePicker` API.

skribble draws these wheels itself. They write in the theme's typeface at 18 pixels, with one swipe of the theme's `markerColor` across the selected row and the rest fading out towards the paper's edge. Rows are 40 pixels tall, and `mode`, `use24hFormat`, `minimumDate`, `maximumDate`, and `minuteInterval` work as Cupertino's do. The picker is `height` tall (216), or as tall as a shorter slot allows, and narrower slots scale the wheels down to fit.

```dart
// Live example: cupertino-date-picker
SizedBox(
  height: 180,
  child: WiredCupertinoDatePicker(
    initialDateTime: DateTime(2026, 9, 9, 12),
    onDateTimeChanged: (date) {},
  ),
)
```

---

## WiredCupertinoSegmentedControl

A Cupertino-style segmented control whose segments join inside one hand-drawn outline on the theme's paper. The selected segment is washed with the theme's `markerColor` and inked in the full pen. Each segment, here and in `WiredSlidingSegmentedControl`, is a focusable button that reports whether it is selected and activates with a tap, Enter, or Space. Both controls are at least 44 pixels tall. `onValueChanged: null` disables them, and the selected one swaps its marker for a faint wash of ink.

```dart
// Live example: cupertino-segmented-control
HookBuilder(
  builder: (context) {
    final selected = useState('paper');
    return WiredCupertinoSegmentedControl<String>(
      children: const {'paper': Text('Paper'), 'ink': Text('Ink')},
      groupValue: selected.value,
      onValueChanged: (value) => selected.value = value,
    );
  },
)
```

<!-- {=docsWidgetInkSection} -->

## Shared ink and typography

Notebook uses `WiredThemeData.surfaceStrokeWidth` for cards and rules, `controlStrokeWidth` for idle controls and `strokeWidth` for emphasis. At the default pen these are 1, 1.5 and 2 logical pixels. Rounded pen caps, bleed insets and room around labels keep the ink clear. See the [theme system](../core/theme-system#outline-colours) for custom widths and [the quality report](https://github.com/openbudgetfun/skribble/blob/main/docs/hand-drawn-quality.md) for rendering checks.

<!-- {/docsWidgetInkSection} -->

`WiredCheckbox` is a binary checkbox: `null` is displayed as unchecked, and taps toggle false/true. Parent value changes reset its local visual state.

Chip labels in `WiredChip`, `WiredChoiceChip`, `WiredFilterChip`, and `WiredInputChip` stay on one line and fit the available width with [`WiredFitText`](layout#wiredfittext): a long label shrinks, to no less than three quarters of its size or 9 px, before it ends in an ellipsis. Labels keep their full text for accessibility and leave room for checkmarks and delete actions.
