---
title: Inputs
description: Hand-drawn form controls, text fields, toggles, and sliders in the skribble design system.
---

# Inputs

The autocomplete field uses the control pen until it gains focus. The suggestions panel uses the surface pen so its frame stays quieter than the field.

Every field uses `theme.controlBorderColor` at rest, colours in under the mouse, and on focus keeps its own line and gains the ring a focused button has. See [how controls answer](../core/theme-system#how-controls-answer). An enabled `WiredInput` with an error sits on `theme.errorPaper` inside a line of `theme.errorColor`, focused or not. A disabled field has no paper of its own, so it never looks like an empty one, and what is written in it steps back to `theme.secondaryTextColor`.

Input borders inherit the theme's roughness (1.1 by default) and its pen. Fields use 1.5px, and the focus ring 2px. A checked box also gets full ink. Long outlines use two gently wandering strokes. Small circular switch and slider thumbs reduce their jitter with their size, preserving a visible paper centre under the stronger theme.

skribble replaces standard form controls with sketchy, hand-drawn equivalents. All input widgets read their palette from `WiredTheme.of(context)` and extend `HookWidget`.

---

## WiredInput

The default ink corners have a 12 px radius. Set `borderRadius: BorderRadius.zero` for square corners or supply another `BorderRadius`. Focus draws a ring round the field, without moving anything beside it.

A single-line text field on a sheet of the theme's paper with a hand-drawn rounded border, so it stands out from a tinted panel. Supports labels, hints, error text, a length counter, and password masking.

```dart
// Live example: input
WiredInput(
  labelText: 'Make something lovely',
  hintText: 'A tiny spark of an idea…',
)
```

### Constructor parameters

| Parameter     | Type                     | Default | Description                                       |
| ------------- | ------------------------ | ------- | ------------------------------------------------- |
| `controller`  | `TextEditingController?` | `null`  | External text controller.                         |
| `style`       | `TextStyle?`             | `null`  | Text style for the value, over `theme.textColor`. |
| `labelText`   | `String?`                | `null`  | Label displayed above the field.                  |
| `labelStyle`  | `TextStyle?`             | `null`  | Style for the label text.                         |
| `hintText`    | `String?`                | `null`  | Placeholder text inside the field.                |
| `hintStyle`   | `TextStyle?`             | `null`  | Style for the hint text.                          |
| `onChanged`   | `void Function(String)?` | `null`  | Called on every text change.                      |
| `obscureText` | `bool`                   | `false` | Hides input for passwords.                        |

### Notes

- The text keeps the same padding from the ink on every platform: like the buttons, skribble's fields opt out of Material's compact desktop density, which would take 4 pixels off each side on macOS, Windows, and Linux. The same holds for `WiredTextArea`, `WiredAutocomplete`, `WiredSearchBar`, and `WiredCupertinoTextField`.
- The border is a `WiredRoundedRectangleBase` around the editable line only.
- When `labelText` is set, the label sits 8px above the field, in line with its ink, in `kWiredFieldLabelStyle`: 16 pixels and bold, so a form scans by its labels. `labelStyle` merges over it.
- With `seed` left out, the hand follows the letters of `labelText`, or else `hintText`, so neighbouring fields differ on their own.
- `errorText` and the `maxLength` counter are written below the ink, 8px clear of it, so they never touch the hand-drawn line or the focus ring. The field's outline takes `theme.errorColor`, and the message is bold, in `theme.textColor`, beside an icon in `theme.errorColor`, so it reads on every wash and never rests on colour alone. The error is announced as a live region. In a disabled field the message and its icon are muted, too.
- The value is written in `theme.textColor` and the cursor in `theme.borderColor`, so the field reads on dark paper.
- Uses `InputBorder.none` internally since the sketchy border replaces the standard decoration.

---

## WiredTextArea

A multi-line text input with a hand-drawn rounded border, using the same 12 px corners as `WiredInput`. The border fills behind the text area using `Positioned.fill`.

Text sits 16 pixels from the side ink and 10 from the top, on the theme's paper.

```dart
// Live example: text-area
WiredTextArea(
  hintText: 'Make something lovely',
)
```

### Constructor parameters

| Parameter    | Type                     | Default | Description                                                              |
| ------------ | ------------------------ | ------- | ------------------------------------------------------------------------ |
| `controller` | `TextEditingController?` | `null`  | External text controller.                                                |
| `style`      | `TextStyle?`             | `null`  | Text style.                                                              |
| `labelText`  | `String?`                | `null`  | Label written above the area. It names the field for screen readers too. |
| `labelStyle` | `TextStyle?`             | `null`  | Style for the label, over `kWiredFieldLabelStyle`.                       |
| `hintText`   | `String?`                | `null`  | Placeholder text.                                                        |
| `hintStyle`  | `TextStyle?`             | `null`  | Hint text style.                                                         |
| `onChanged`  | `void Function(String)?` | `null`  | Called on text changes.                                                  |
| `maxLines`   | `int`                    | `5`     | Maximum visible lines.                                                   |
| `minLines`   | `int`                    | `3`     | Minimum visible lines.                                                   |
| `enabled`    | `bool`                   | `true`  | Whether the reader can write in it. Off, it is muted and is no tab stop. |

### Notes

- Content padding is 16px at the sides and 10px above and below.
- A screen reader hears one text field, named by `semanticLabel`, or by `labelText` when you leave that out.
- The sketchy border scales automatically with the text area height.
- The value uses `theme.textColor`, the hint `theme.disabledTextColor`, and the cursor `theme.borderColor`.

---

## WiredSearchBar

A search input with a pill-shaped hand-drawn border (24px border radius). Includes a leading search icon and optional trailing widget.

The pill is at least 48 pixels tall, grows with its text, and leaves 16 pixels at each curved end.

```dart
// Live example: search-bar
WiredSearchBar(hintText: 'Make something lovely')
```

### Constructor parameters

| Parameter     | Type                     | Default | Description                                                                                       |
| ------------- | ------------------------ | ------- | ------------------------------------------------------------------------------------------------- |
| `controller`  | `TextEditingController?` | `null`  | Text controller.                                                                                  |
| `hintText`    | `String?`                | `null`  | Placeholder text. Defaults to `'Search...'`.                                                      |
| `onChanged`   | `ValueChanged<String>?`  | `null`  | Called on every keystroke.                                                                        |
| `onSubmitted` | `ValueChanged<String>?`  | `null`  | Called when the user submits.                                                                     |
| `leading`     | `Widget?`                | `null`  | Custom leading widget. Defaults to a `WiredIcon` search icon.                                     |
| `trailing`    | `Widget?`                | `null`  | Optional trailing widget (e.g., a clear button).                                                  |
| `onTap`       | `VoidCallback?`          | `null`  | Called when the bar is tapped. Pair with `WiredSearchAnchor` (e.g. `onTap: controller.openView`). |
| `autoFocus`   | `bool`                   | `false` | Whether the internal text field requests focus on first build.                                    |

### Notes

- A tap anywhere on the paper starts typing, including on the search icon and beside the text.
- The default leading icon uses `WiredIcon` with its default `WiredIconFillStyle.marker`.
- The hint color uses `theme.disabledTextColor`.

---

## WiredSearchAnchor

A search anchor that pairs a collapsed search field with an in-place suggestions view, analogous to Material 3's `SearchAnchor`. The collapsed state is built by `builder` (which receives a `WiredSearchController` whose `openView()` opens the view); the open state renders a wired search bar plus the widgets returned by `suggestionsBuilder`, which re-runs on every keystroke so suggestions can filter live.

```dart
// Live example: search-anchor
WiredSearchAnchor(
  builder: (context, controller) => WiredSearchBar(
    controller: controller,
    hintText: 'Make something lovely',
    onTap: controller.openView,
  ),
  suggestionsBuilder: (context, controller) => [
    for (final option in ['Paper', 'Ink', 'Possibility'].where(
      (option) => option.toLowerCase().contains(controller.text.toLowerCase()),
    ))
      WiredListTile(
        title: Text(option),
        showDivider: false,
        onTap: () => controller.closeView(option),
      ),
  ],
)
```

Also exported: `WiredSearchController` (a `TextEditingController` plus `openView()` / `closeView([String? selectedText])` / `isOpen`).

### Constructor parameters

| Parameter            | Type                       | Default  | Description                                                                                  |
| -------------------- | -------------------------- | -------- | -------------------------------------------------------------------------------------------- |
| `searchController`   | `WiredSearchController?`   | `null`   | Controller for the query text and open state. Created internally when omitted.               |
| `builder`            | `WiredSearchAnchorBuilder` | required | Builds the collapsed field. Call `controller.openView()` on tap to open.                     |
| `suggestionsBuilder` | `WiredSuggestionsBuilder`  | required | Builds the suggestion widgets; re-invoked on every view rebuild.                             |
| `viewHintText`       | `String?`                  | `null`   | Hint text for the view's bar. Defaults to `'Search...'`.                                     |
| `viewLeading`        | `Widget?`                  | `null`   | Leading widget for the view's bar. Defaults to a hand-drawn back arrow that closes the view. |
| `viewTrailing`       | `Widget?`                  | `null`   | Trailing widget for the view's bar.                                                          |
| `viewEmptyWidget`    | `Widget?`                  | `null`   | Widget shown when `suggestionsBuilder` returns an empty list.                                |

### Notes

- The search view replaces the collapsed field in place and draws its outer border with the control pen, like the field it replaces.
- Selection flow: call `controller.closeView(option)` from a suggestion's tap handler; the view closes and the query text is replaced with the selection.
- When the anchor creates its own controller, it is disposed with the widget; controllers passed via `searchController` are not disposed for you.

---

## WiredCheckbox

The 27 px visual uses 6 px rounded ink corners. Override `borderRadius` when needed. The box takes taps across a 48x48 area around it, so it is easy to hit on a phone; pass `tapTargetSize: WiredTapTargetSize.shrinkWrap` where a list tile or row already takes the tap.

A hand-drawn checkbox with a sketchy rectangle border.

```dart
// Live example: checkbox
HookBuilder(
  builder: (context) {
    final checked = useState(false);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredCheckbox(
          value: checked.value,
          onChanged: (value) => checked.value = value ?? false,
          semanticLabel: 'Keep this idea',
        ),
        const SizedBox(width: 12),
        Flexible(child: Text('Make something lovely')),
      ],
    );
  },
)
```

### Constructor parameters

| Parameter       | Type                   | Default      | Description                                                                                                                     |
| --------------- | ---------------------- | ------------ | ------------------------------------------------------------------------------------------------------------------------------- |
| `value`         | `bool?`                | **required** | Current checked state. Supports tristate (`null`).                                                                              |
| `onChanged`     | `ValueChanged<bool?>?` | `null`       | Called when the user taps the checkbox. Null disables it.                                                                       |
| `tapTargetSize` | `WiredTapTargetSize`   | `padded`     | Pads the tap area to at least 48x48 around the drawing. `shrinkWrap` claims only the drawing.                                   |
| `activeColor`   | `Color?`               | `null`       | The fill while checked, such as a category's own colour. Null takes the theme's `activeColor`. The edge and the tick follow it. |
| `edge`          | `WiredChoiceEdge?`     | `null`       | The line round the box: `shaded`, `solid`, or `ink`. Null takes the theme's `choiceEdge`.                                       |
| `tickSize`      | `WiredTickSize?`       | `null`       | How big the tick is: `small` or `full`. Null takes the theme's `tickSize`.                                                      |

### Edges and ticks

A checked box keeps its bright fill, and a small tick sits clear of the edge all round. `WiredChoiceEdge` chooses the line round it, and `WiredRadio` draws its ring the same way:

| Edge     | By day                                                                                     | By night                         | Empty                                                |
| -------- | ------------------------------------------------------------------------------------------ | -------------------------------- | ---------------------------------------------------- |
| `shaded` | A deeper shade of the fill's own colour. The default.                                      | Light ink                        | The softer outline of an idle control                |
| `solid`  | The fill's own colour, one solid shape. A bright fill deepens until it shows on the paper. | The fill's own colour            | The softer outline of an idle control                |
| `ink`    | The theme's `borderColor`, dark                                                            | The theme's `borderColor`, light | The same ink, at the lighter pen of an empty control |

```dart
// Live example: checkbox-edges
HookBuilder(
  builder: (context) {
    final checked = useState({...WiredChoiceEdge.values});
    return Wrap(
      children: [
        for (final edge in WiredChoiceEdge.values)
          WiredCheckbox(
            value: checked.value.contains(edge),
            edge: edge,
            activeColor: WiredTheme.of(context).accentAt(edge.index),
            semanticLabel: edge.name,
            onChanged: (on) => checked.value = on ?? false
                ? {...checked.value, edge}
                : checked.value.difference({edge}),
          ),
      ],
    );
  },
)
```

`WiredTickSize.small` is the default; `WiredTickSize.full` reaches the edge. The three options combine freely. Set the edge and the tick once for a whole app in the theme:

```dart
// Static example: setup
final theme = WiredThemeData(
  choiceEdge: WiredChoiceEdge.ink,
  tickSize: WiredTickSize.full,
);
```

An edge is at least 3:1 against paper and against `theme.tintAt(i)`, and a tick at least 4.5:1 on its fill, in every built-in colourway. On a card filled with a whole wash, wrap the content in `WiredTheme(data: theme.inkOn(wash), ...)`: where a shaded or solid edge would sink into that wash, `inkOn` changes it to ink.

### Notes

- The checkbox draws 30x30 logical pixels and lays out 48x48, centred in its tap target. A tap anywhere in that area toggles it. The box grows with large text, up to 42 pixels.
- A checked box fills with its `activeColor`, and its tick takes whichever ink reads on that fill, as `theme.onColor` picks it. An unchecked box is filled with the theme's paper, so it stands out from a tinted panel.
- The checkbox is controlled, like Material's: it always shows `value`, and a tap only reports the new value through `onChanged`. Rebuild it with that value to check it; a parent that ignores the change keeps it as it was.
- Passing `null` for `onChanged` disables the checkbox the Material way: a checked box and its check are drawn in `theme.disabledTextColor` and an empty one in `theme.disabledBorderColor`, both on bare paper, and no tap action is advertised to assistive technology.

---

## WiredCheckboxListTile

Combines `WiredCheckbox` with a `WiredListTile`-style layout including title, subtitle, and optional secondary widget. Follows the same API pattern as Material's `CheckboxListTile`.

```dart
// Live example: checkbox-list-tile
HookBuilder(
  builder: (context) {
    final checked = useState(true);
    return WiredCheckboxListTile(
      value: checked.value,
      onChanged: (value) => checked.value = value ?? false,
      title: Text('Make something lovely'),
      showDivider: false,
    );
  },
)
```

### Notes

- `activeColor`, `edge`, and `tickSize` work as they do on [`WiredCheckbox`](#wiredcheckbox). `WiredRadioListTile` takes `activeColor` and `edge`.
- The row and its box are one control for a screen reader and for the Tab key: it hears "Make something lovely", a checkbox, and whether it is ticked. `WiredRadioListTile` and `WiredSwitchListTile` do the same.

---

## WiredRadio

A hand-drawn radio button with a sketchy circle border. When selected, a neat solid dot is inked in the middle.

```dart
// Live example: radio
HookBuilder(
  builder: (context) {
    final selected = useState('paper');
    return Wrap(
      children: [
        for (final value in ['paper', 'ink'])
          WiredRadio<String>(
            value: value,
            groupValue: selected.value,
            semanticLabel: value,
            onChanged: true
                ? (value) => selected.value = value!
                : null,
          ),
      ],
    );
  },
)
```

### Constructor parameters

| Parameter     | Type                 | Default      | Description                                                                                                                 |
| ------------- | -------------------- | ------------ | --------------------------------------------------------------------------------------------------------------------------- |
| `value`       | `T`                  | **required** | The value this radio represents.                                                                                            |
| `groupValue`  | `T?`                 | **required** | The currently selected value in the group.                                                                                  |
| `onChanged`   | `bool Function(T?)?` | **required** | Called when this radio is selected.                                                                                         |
| `activeColor` | `Color?`             | `null`       | The fill while selected. Null takes the theme's `activeColor`. The ring and the dot follow it.                              |
| `edge`        | `WiredChoiceEdge?`   | `null`       | The ring: `shaded`, `solid`, or `ink`, as round a [`WiredCheckbox`](#edges-and-ticks). Null takes the theme's `choiceEdge`. |

### Notes

- The circle is drawn about 30 pixels across, inside a 48x48 tap target, and grows with large text, up to 42. An unpicked radio is filled with the theme's paper.
- A selected radio fills its outer circle with its `activeColor`, and the solid dot takes whichever ink reads on that fill. A disabled radio has no fill: a selected one draws its circle and dot in `theme.disabledTextColor`, and any other draws its circle in `theme.disabledBorderColor`.
- The radio is one semantics node in a mutually exclusive group. It takes a tap, Enter, or Space without a Material ancestor. With `onChanged: null` it is disabled: it leaves focus traversal and offers no tap action. `WiredRadioListTile` and `WiredSwitchListTile` likewise disable the whole row when `onChanged` is null.

---

## WiredRadioListTile

Combines `WiredRadio` with a list tile layout. Follows the `RadioListTile` API pattern. The ring lines up with the rest of the column: the empty part of its tap target hangs into the margin.

```dart
// Live example: radio-list-tile
HookBuilder(
  builder: (context) {
    final selected = useState('paper');
    return Column(
      children: [
        for (final value in ['paper', 'ink'])
          WiredRadioListTile<String>(
            title: Text(value),
            value: value,
            groupValue: selected.value,
            showDivider: false,
            onChanged: true
                ? (value) {
                    selected.value = value!;
                    return true;
                  }
                : null,
          ),
      ],
    );
  },
)
```

---

## WiredSwitch

A toggle switch with a hand-drawn rounded rectangle track and a circle thumb that animates between on and off positions.

```dart
// Live example: switch
HookBuilder(
  builder: (context) {
    final enabled = useState(true);
    return WiredSwitch(
      value: enabled.value,
      semanticLabel: 'Notifications',
      onChanged: (value) {
        enabled.value = value;
      },
    );
  },
)
```

### Constructor parameters

| Parameter       | Type                  | Default      | Description                                                                                   |
| --------------- | --------------------- | ------------ | --------------------------------------------------------------------------------------------- |
| `value`         | `bool`                | **required** | Current on/off state.                                                                         |
| `onChanged`     | `ValueChanged<bool>?` | `null`       | Called when toggled.                                                                          |
| `activeColor`   | `Color?`              | `null`       | Track color when on. Defaults to `theme.activeColor`.                                         |
| `inactiveColor` | `Color?`              | `null`       | Track color when off. Defaults to `theme.fillColor`.                                          |
| `semanticLabel` | `String?`             | `null`       | Accessibility label.                                                                          |
| `tapTargetSize` | `WiredTapTargetSize`  | `padded`     | Pads the tap area to at least 48x48 around the drawing. `shrinkWrap` claims only the drawing. |

### Notes

- Track dimensions: 60x24 logical pixels. The switch lays out 60x48, with the track centred in its tap target; `WiredTapTargetSize.shrinkWrap` makes it 60x24. It grows with large text, up to 84x34.
- Thumb diameter: 24px.
- Animation duration: 200ms with `Curves.easeInOut`.
- The active track is washed with the theme's `activeColor`; the inactive track is bare paper unless `inactiveColor` is set.
- A disabled switch draws its track and knob outlines in `theme.disabledTextColor` when it is on and `theme.disabledBorderColor` when it is off, keeps the knob's paper fill, and paints no track wash, even when `activeColor` or `inactiveColor` is set.

---

## WiredSwitchListTile

Combines `WiredSwitch` with a list tile layout. Follows the `SwitchListTile` API pattern.

```dart
// Live example: switch-list-tile
HookBuilder(
  builder: (context) {
    final enabled = useState(true);
    return WiredSwitchListTile(
      value: enabled.value,
      onChanged: (value) => enabled.value = value,
      title: Text('Make something lovely'),
      showDivider: false,
    );
  },
)
```

---

## WiredSlider

A slider with a sketchy track line and a hand-drawn circle thumb. Supports divisions and labels.

```dart
// Live example: slider
WiredSlider(
  value: .6,
  divisions: 10,
  semanticLabel: 'Amount',
  onChanged: true ? (value) => true : null,
)
```

### Constructor parameters

| Parameter   | Type                     | Default      | Description                                                                      |
| ----------- | ------------------------ | ------------ | -------------------------------------------------------------------------------- |
| `value`     | `double`                 | **required** | Current slider value.                                                            |
| `divisions` | `int?`                   | `null`       | Number of discrete steps.                                                        |
| `label`     | `String?`                | `null`       | Label displayed above the thumb.                                                 |
| `min`       | `double`                 | `0.0`        | Minimum value.                                                                   |
| `max`       | `double`                 | `1.0`        | Maximum value.                                                                   |
| `onChanged` | `bool Function(double)?` | `null`       | Called on drag. Return `true` to accept the new value. Null disables the slider. |

### Notes

- The chosen part of the track is a bar in the theme's `activeColor` between two lines of ink, like a progress bar, so its end shows against any panel. The rest is one even line of the pen, which starts and ends where the thumb's middle does.
- The thumb is a paper circle in the full pen.
- It stands 48 pixels tall (`kWiredMinTapTarget`), so a finger finds the thumb and a label above it stays clear of the ink. Give it a shorter `SizedBox` in a dense layout.
- The `onChanged` callback returns a `bool` -- return `true` to accept the value and update the thumb position.
- Omitting `onChanged` renders a disabled slider; previously the parameter was `required`, so callers passed `null` explicitly.

---

## WiredRangeSlider

A dual-handle variant of `WiredSlider` for selecting a range of values. Follows the `RangeSlider` API.

```dart
// Live example: range-slider
HookBuilder(
  builder: (context) {
    final range = useState((start: .2, end: .8));
    return WiredRangeSlider.between(
      start: range.value.start,
      end: range.value.end,
      divisions: 10,
      onChanged: true
          ? (start, end) {
              range.value = (start: start, end: end);
              return true;
            }
          : null,
    );
  },
)
```

The chosen range between the two thumbs is a bar in the theme's `activeColor` between two lines of ink, over one line of the pen from end to end, as `WiredSlider` draws its value.

---

## WiredToggle

A simple on/off toggle with a hand-drawn rectangle track and an animated circle thumb. More minimal than `WiredSwitch`.

```dart
// Live example: toggle
HookBuilder(
  builder: (context) {
    final enabled = useState(false);
    return WiredToggle(
      value: enabled.value,
      semanticLabel: 'Ink enabled',
      onChanged: (v) => enabled.value = v,
    );
  },
)
```

### Constructor parameters

| Parameter       | Type                   | Default      | Description                                                                                   |
| --------------- | ---------------------- | ------------ | --------------------------------------------------------------------------------------------- |
| `value`         | `bool`                 | **required** | Current toggle state.                                                                         |
| `onChange`      | `bool Function(bool)?` | `null`       | Called on tap. Return `true` to accept.                                                       |
| `thumbRadius`   | `double`               | `24.0`       | Radius of the thumb circle.                                                                   |
| `semanticLabel` | `String?`              | `null`       | Accessibility label.                                                                          |
| `tapTargetSize` | `WiredTapTargetSize`   | `padded`     | Pads the tap area to at least 48x48 around the drawing. `shrinkWrap` claims only the drawing. |

### Notes

- Track width is `thumbRadius * 2.5`; track height is `thumbRadius`. The toggle lays out at least 48 tall, which also keeps its overhanging thumb inside its own box.
- The thumb animates with a 250ms ease-in curve.
- The `onChange` callback uses a `bool` return value pattern -- the toggle position only updates when `true` is returned, enabling controlled state management.

---

## WiredForm

A hand-drawn wrapper around Flutter's `Form` widget. Draws a sketchy rounded rectangle border around form content.

```dart
// Live example: form
WiredForm(
  borderRadius: BorderRadius.circular(8),
  child: WiredInput(labelText: 'Make something lovely', hintText: 'Your next idea'),
)
```

### Constructor parameters

| Parameter          | Type                    | Default                     | Description                         |
| ------------------ | ----------------------- | --------------------------- | ----------------------------------- |
| `child`            | `Widget`                | **required**                | Form content.                       |
| `formKey`          | `GlobalKey<FormState>?` | `null`                      | Key for the underlying `Form`.      |
| `autovalidateMode` | `AutovalidateMode`      | `AutovalidateMode.disabled` | When to auto-validate.              |
| `onChanged`        | `VoidCallback?`         | `null`                      | Called when any form field changes. |
| `padding`          | `EdgeInsetsGeometry`    | `EdgeInsets.all(16)`        | Padding around the form content.    |
| `borderRadius`     | `BorderRadius`          | `BorderRadius.circular(16)` | Corner radius of the border.        |

### Notes

- The border is drawn with `WiredRoundedRectangleBase` behind the form content.
- The form itself is a standard Flutter `Form`, so all `FormField` widgets work as expected.

---

## WiredAutocomplete

A hand-drawn autocomplete field that displays suggestions in a sketchy dropdown as the user types. Wraps Flutter's `Autocomplete` widget.

`labelText` sits above the field in the same bold style as `WiredInput`'s. The field is at least 48 pixels tall and keeps 16 pixels between the ink and the text. The value is written in `theme.textColor`, and the suggestions sit on the theme's paper so the page beneath does not show through them.

```dart
// Live example: autocomplete
WiredAutocomplete<String>(
  options: const ['Apple', 'Apricot', 'Banana', 'Cherry'],
  displayStringForOption: (value) => value,
  hintText: 'Make something lovely',
  optionsWidth: 260,
)
```

---

## WiredCupertinoTextField

A Cupertino-styled text field with a hand-drawn rounded rectangle border. Mirrors the `CupertinoTextField` API. The field is filled with the theme's paper, and the `prefix` and `suffix` keep 12px from the ink at the start and end, mirrored under right-to-left text.

It answers like every skribble field: the paper colours in under the mouse, and a [ring](../core/theme-system#how-controls-answer) goes round it while you write. `enabled: false` takes away its fill and mutes its line and its words.

```dart
// Live example: cupertino-text-field
WiredCupertinoTextField(
  placeholder: 'Make something lovely',
  enabled: true,
  borderRadius: BorderRadius.circular(8),
)
```

---

## WiredCupertinoSlider

A Cupertino-styled slider with a sketchy track and thumb. Mirrors the `CupertinoSlider` API.

It reports a slider role, its value, and increase and decrease actions (one division, or a tenth of the range when continuous) to assistive technology, and accepts an optional `semanticLabel`. Divisions are counted from `min`, so a 1–4 range in two steps lands on 1, 2.5, and 4. Under right-to-left text the minimum sits at the right. A range whose `min` equals `max` keeps the thumb at the start.

The chosen part of the track is as thick as `WiredSlider`'s, in a target 44 pixels tall, and fills with `activeColor`, or the theme's `activeColor` when you leave it out.

```dart
// Live example: cupertino-slider
HookBuilder(
  builder: (context) {
    final value = useState(.6);
    return WiredCupertinoSlider(
      value: value.value,
      semanticLabel: 'Brightness',
      onChanged: true ? (next) => value.value = next : null,
    );
  },
)
```

---

## WiredCupertinoSwitch

A Cupertino-styled toggle switch with hand-drawn track and thumb. Mirrors the `CupertinoSwitch` API.

It joins focus traversal while enabled, toggles with a tap, Enter, or Space, and reports its toggled and enabled state. `applyTheme` is accepted for parity but has no effect; colours come from `WiredTheme`. The 52x32 switch lays out 52x48 so its tap target meets the 48 px minimum; `tapTargetSize: WiredTapTargetSize.shrinkWrap` claims only the drawing.

```dart
// Live example: cupertino-switch
HookBuilder(
  builder: (context) {
    final value = useState(true);
    return WiredCupertinoSwitch(
      value: value.value,
      semanticLabel: 'Aeroplane mode',
      onChanged: true ? (next) => value.value = next : null,
    );
  },
)
```

## Tap targets

`WiredSwitch`, `WiredCheckbox`, `WiredToggle`, `WiredCupertinoSwitch`, every chip, and `WiredIconButton` draw small, but each takes taps across at least 48x48 logical pixels (`kWiredMinTapTarget`), the minimum in [Material's accessibility guidance](https://m3.material.io/foundations/designing/structure) and above [Apple's 44 pt](https://developer.apple.com/design/human-interface-guidelines/accessibility). The drawing keeps its size and sits in the middle of that area, and a tap in the padding counts as a tap on the control. On the switches, checkbox, and toggle, pass `tapTargetSize: WiredTapTargetSize.shrinkWrap` where something larger, such as a list tile, already takes the tap.

`WiredFloatingActionButton.small` is drawn 40 pixels wide and claims 48 in the same way, with the same `tapTargetSize`. Fields, tabs, segments, colour swatches, and rows are at least 44 pixels tall, and each takes taps to its edge.

Wrap a small control of your own in `WiredTapTarget` for the same behaviour:

```dart
// Static example: api
WiredTapTarget(
  child: GestureDetector(onTap: onTap, child: const SkribbleIcon(data: SkribbleGlyphs.star, size: 20)),
)
```

## Handwriting and large text

`WiredInput` places its label above the sketch border, where a long label can wrap. The field grows with text scaling and uses one transparent Material input decoration, leaving the hand-drawn border visible. Focus draws a ring round it. Put forms in a scrollable parent when large text exceeds the viewport height.

`WiredTextArea` likewise avoids an opaque second input border. Checkbox and slider state follows subsequent external value changes, including a parent reset after interaction. Slider updates no longer schedule a new future on each build. Pixel and interaction regressions cover these paths alongside input text at 100–300% scaling.

The switch thumb has an opaque paper fill and a full-size sketch outline, so the track cannot show through it. Its semantics expose the disabled state.

`WiredSlider` positions its thumb during the first layout, including custom nonzero ranges, and keeps both endpoints inside its bounds. A null callback disables interaction. `WiredInput` hints merge the themed secondary text color with any explicit hint style so empty fields remain readable on dark paper.

Input lettering inherits the active `WiredRoughness` level. Changing the root theme or a nested `WiredTheme` changes both the input border and font without clearing controller text. An explicit text style or drawing configuration continues to override inherited defaults.

## Ink entrances

Rough borders in input components inherit `WiredDrawTransition` progress. Their text, focus, hit targets, and existing functional state animations remain available throughout the reveal. See [Ink motion](../core/motion) for opt-in entrances and reduced-motion behavior. The slider's endpoint thumb now paints into its reserved outer padding, so its circle remains whole at both minimum and maximum values.

## Numeric range endpoints

`WiredRangeSlider.between(start: .2, end: .8, onChanged: (start, end) => true)` accepts numbers directly. Return `true` to accept an interaction or `false` to keep the current range. A null callback disables input. Rebuilding with different endpoints updates the displayed range. Both thumbs use the theme's rough drawing configuration.

`WiredCombo.options(options: {'one': Text('One')}, value: 'one', onChanged: (value) => true)` accepts a map of values to labels without requiring Material dropdown items. Return true when the caller owns the value and rebuilds it; return false or null, or omit the callback, to update the selection internally.

Give `WiredCalendar` a bounded height, for example `SizedBox(height: 360, child: WiredCalendar(...))`. Its month heading and weekday columns adapt to narrow widths.

---

## WiredInput parameters

`WiredInput` wraps the common `TextField` surface: `controller`, `style`, `labelText`/`labelStyle`, `hintText`/`hintStyle`, `onChanged`, `onSubmitted`, `inputFormatters`, `keyboardType`, `textInputAction`, `maxLength`, `enabled`, `autofocus`, `obscureText`, `prefix`/`suffix`, `prefixIcon`/`suffixIcon`, `errorText`, `borderRadius`, and `semanticLabel`. While `errorText` is set the ink border draws in the theme's `errorColor`, with the message in ink beside an error icon; a disabled input draws muted ink.

---

## API consistency with Material

The boolean inputs and sliders were audited against their Material counterparts. What matches: `value`/`groupValue` shapes, nullable `onChanged` meaning "disabled", `semanticLabel`, and the `showDivider` layout extension on the list-tile variants. `WiredCheckbox`, `WiredCheckboxListTile`, `WiredSlider`, and `WiredRangeSlider` now make `onChanged` optional, matching Material's nullability; omitting it disables the control and drops its tap action (and for the list tiles, the tile's).

`WiredRadio.onChanged` and `WiredToggle` follow the same convention now: `WiredRadio.onChanged` is an optional `ValueChanged<T?>?` (null disables the radio), and `WiredToggle` takes `onChanged` — the old boolean-returning `onChange` still works for one migration window but is deprecated.

Deliberate deviations, documented rather than silently changed because fixing them is source-breaking:

- `WiredSlider.onChanged` and `WiredRangeSlider.onChanged` return `bool` so a controlled caller can reject a value; `Slider.onChanged` returns `void`.
- `WiredInputChip.enabled` mirrors Material's `isEnabled` concept under a shorter name.
- `WiredSwitchListTile` and `WiredRadioListTile` expose the common tile subset (`title`, `subtitle`, `showDivider`, `semanticLabel`) rather than every `ListTile` knob.

## Varying the hand-drawn wobble

Every widget that paints its own rough shape takes a `seed`: `WiredCard`, `WiredChip`, `WiredChoiceChip`, `WiredBadge`, `WiredInput`, `WiredToggle`, `WiredRadio`, and `WiredOutlinedButton`. The same seed always draws the same wobble, so a column of same-sized cards needs different seeds to stop them reading as photocopies of each other; null keeps the theme's seed. Buttons, chips, and labelled fields look after themselves: without a `seed`, their hand follows the letters of their own label.

```dart
// Static example: api
WiredCard(seed: 3, child: ...),
WiredCard(seed: 7, child: ...),
```
