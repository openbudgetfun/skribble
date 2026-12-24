---
title: Buttons
description: Hand-drawn button widgets for actions, toggles, and segmented controls in skribble.
---

# Buttons

skribble provides a full set of button widgets that replace their Material and Cupertino counterparts with sketchy, hand-drawn borders, solid washes, and wobbly outlines. Every button reads its palette from `WiredTheme.of(context)` and extends `HookWidget`.

---

Notebook draws an outlined action with the 1.5px control pen and gives the primary action the 2px pen. An idle button sits on the theme's paper, so it stands out from a tinted panel or a coloured card; a disabled one lets the panel show through. A button colours in under the mouse and more when it is held, and wears a hand-drawn ring when the keyboard reaches it. See [how controls answer](../core/theme-system#how-controls-answer). None of it changes the button’s size or moves its label.

## WiredButton

A basic button with a hand-drawn rectangle border. The simplest entry point for actions.

<!-- {=docsButtonBasicUsage} -->

```dart
// Live example: button
WiredButton(
  borderRadius: BorderRadius.circular(8),
  onPressed: () {},
  inkInteraction: WiredInkInteraction.pressure,
  child: Text('Make something lovely'),
)
```

<!-- {/docsButtonBasicUsage} -->

### Constructor parameters

| Parameter       | Type               | Default                                 | Description                                                       |
| --------------- | ------------------ | --------------------------------------- | ----------------------------------------------------------------- |
| `borderRadius`  | `BorderRadius`     | `BorderRadius.all(Radius.circular(10))` | Rough corner radii; use zero for square corners.                  |
| `child`         | `Widget`           | **required**                            | The button label.                                                 |
| `onPressed`     | `void Function()?` | `null`                                  | Callback when the button is tapped; `null` disables the button.   |
| `semanticLabel` | `String?`          | `null`                                  | Accessibility label exposed to screen readers.                    |
| `seed`          | `int?`             | `null`                                  | Varies the hand behind the ink. Null follows the label's letters. |

### Notes

- Rectangular buttons are at least `kWiredButtonHeight` (44) tall and grow with their label, keeping `kWiredButtonPadding` (16 at the sides, 8 above and below) between the ink and the text at any font size or text scale. The padding is the same on every platform: Material's compact desktop density no longer takes 8 pixels off it on macOS, Windows, and Linux.
- Labels are 16 pixels at medium weight (`labelWeight` overrides the weight), so a button's words read at a glance on a phone. A label's own `TextStyle` still wins.
- Every button is one semantics node: a button with its enabled state, tap and focus actions, and a label. `semanticLabel` replaces the label text rather than being read alongside it.
- With `seed` left out, the hand follows the letters of a text label, so neighbouring buttons differ without any help from you. Digits don't count: a label such as "3 left" keeps its ink still as it counts down. `WiredElevatedButton`, `WiredFilledButton`, and `WiredOutlinedButton` work the same way.
- `WiredButton` uses `theme.controlBorderColor` at rest and `theme.disabledBorderColor` when disabled.
- Text color inherits from `theme.textColor`.
- Pass `onPressed: null` to disable the button. Taps are ignored and the label renders with `theme.disabledTextColor`, matching `WiredFilledButton` and the other rectangular button variants.

---

## WiredElevatedButton

An elevated variant: a paper face that stands off the page on a block of ink.

```dart
// Live example: elevated-button
WiredElevatedButton(
  borderRadius: BorderRadius.circular(8),
  onPressed: true ? () {} : null,
  inkInteraction: WiredInkInteraction.pressure,
  child: Text('Make something lovely'),
)
```

### Constructor parameters

| Parameter       | Type            | Default                                 | Description                                       |
| --------------- | --------------- | --------------------------------------- | ------------------------------------------------- |
| `borderRadius`  | `BorderRadius`  | `BorderRadius.all(Radius.circular(10))` | Rough corner radii; use zero for square corners.  |
| `child`         | `Widget`        | **required**                            | The button label.                                 |
| `onPressed`     | `VoidCallback?` | `null`                                  | Callback when tapped. `null` disables the button. |
| `semanticLabel` | `String?`       | `null`                                  | Accessibility label.                              |

### Notes

- The block is solid ink in `theme.controlBorderColor`, 3 logical pixels down and right of the face.
- A disabled button lies flat: no block, a faded outline, and no paper.
- Held down, the face sinks onto its block.

---

## WiredFilledButton

A button coloured in with the theme's highlighter, analogous to Material's `FilledButton`. Good for primary call-to-action placement. By default it is filled with the theme's `accentColor` (tomato in the sunny colourway), the one loud thing on the screen to press, and labelled in whichever of ink or paper reads better on it. Pass `fillColor` for another colour, such as `theme.accentAt(2)`.

```dart
// Live example: filled-button
WiredFilledButton(
  borderRadius: BorderRadius.circular(8),
  onPressed: true ? () {} : null,
  fillColor: const Color(0xffff6b4a),
  inkInteraction: WiredInkInteraction.pressure,
  child: Text('Make something lovely'),
)
```

### Constructor parameters

| Parameter         | Type            | Default                                 | Description                                                                                            |
| ----------------- | --------------- | --------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `borderRadius`    | `BorderRadius`  | `BorderRadius.all(Radius.circular(10))` | Rough corner radii; use zero for square corners.                                                       |
| `child`           | `Widget`        | **required**                            | The button label.                                                                                      |
| `onPressed`       | `VoidCallback?` | `null`                                  | Callback when tapped.                                                                                  |
| `fillColor`       | `Color?`        | `null`                                  | Custom fill color. Defaults to `theme.accentColor`.                                                    |
| `foregroundColor` | `Color?`        | `null`                                  | Text/icon color. Defaults to the theme's text or paper colour, whichever contrasts more with the fill. |
| `semanticLabel`   | `String?`       | `null`                                  | Accessibility label.                                                                                   |

### Notes

- The label is set at weight 600 so it keeps its contrast on the accent wash at small sizes. A disabled filled button gives up its wash and keeps a faded outline, with its label in `theme.disabledTextColor`, like every other control that is switched off.
- The solid fill keeps the label readable and retains a small, uneven overlap along the outline.
- When `fillColor` is not provided the button uses `theme.accentColor`. Earlier versions washed it with `theme.markerColor`; pass `fillColor: theme.markerColor` to keep that softer look.
- Give each screen one filled button, and use `WiredOutlinedButton` or `WiredTextButton` for the rest. See [Vivid and alive](/guides/vivid-design).

---

## WiredFloatingActionButton

A circular floating action button: a hand-drawn circle filled with `theme.accentColor`, with its icon in `theme.onAccentColor`. Designed for primary screen actions. Mirrors Material's `FloatingActionButton`, including the small, large, and extended forms.

```dart
// Live example: floating-button
WiredFloatingActionButton(
  icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),
  semanticLabel: 'Add an idea',
  onPressed: true ? () {} : null,
)
```

### Sizes

`WiredFloatingActionButton.small` is 40px and `WiredFloatingActionButton.large` is 96px, matching Material. The small one takes taps, and room in a layout, across 48px; pass `tapTargetSize: WiredTapTargetSize.shrinkWrap` for only the circle.

```dart
// Live example: floating-button-sizes
Wrap(
  spacing: 16,
  runSpacing: 16,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: [
    WiredFloatingActionButton.small(
      icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),
      tooltip: 'Add',
      onPressed: true ? () {} : null,
    ),
    WiredFloatingActionButton(
      icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),
      tooltip: 'Add',
      onPressed: true ? () {} : null,
    ),
    WiredFloatingActionButton.large(
      icon: const IconData(0xe047, fontFamily: 'MaterialIcons'),
      tooltip: 'Add',
      onPressed: true ? () {} : null,
    ),
  ],
)
```

### Extended

`WiredFloatingActionButton.extended` draws a hand-drawn pill around an optional icon and a label. Turn `isExtended` off, for example while a list scrolls, and it springs back to a circle around the icon. Tap the example to try it.

```dart
// Live example: floating-button-extended
HookBuilder(
  builder: (context) {
    final extended = useState(true);
    return WiredFloatingActionButton.extended(
      icon: const IconData(0xe21a, fontFamily: 'MaterialIcons'),
      label: Text('Make something lovely'),
      isExtended: extended.value,
      onPressed: true
          ? () => extended.value = !extended.value
          : null,
    );
  },
)
```

### Constructor parameters

| Parameter                  | Type                   | Default      | Description                                                                                   |
| -------------------------- | ---------------------- | ------------ | --------------------------------------------------------------------------------------------- |
| `icon`                     | `IconData`             | **required** | The icon in the center. Optional for `.extended`.                                             |
| `label`                    | `Widget`               | **required** | `.extended` only: the label beside the icon.                                                  |
| `onPressed`                | `VoidCallback?`        | `null`       | Callback when tapped. Null disables the button.                                               |
| `size`                     | `double`               | `56.0`       | Diameter of the FAB, or the minimum height of an extended one.                                |
| `iconSize`                 | `double?`              | `null`       | Glyph size. Defaults to 43% of `size` (20 for `.small`, 36 for `.large`, 24 for `.extended`). |
| `backgroundColor`          | `Color?`               | `null`       | The wash, such as `theme.accentAt(2)`. Defaults to `theme.accentColor`.                       |
| `foregroundColor`          | `Color?`               | `null`       | Icon and label color. Defaults to `theme.onColor(backgroundColor)`.                           |
| `iconColor`                | `Color?`               | `null`       | Icon color override; wins over `foregroundColor` for the icon.                                |
| `tooltip`                  | `String?`              | `null`       | Hand-drawn tooltip on long press or hover, also read by screen readers.                       |
| `heroTag`                  | `Object?`              | `null`       | Wraps the button in a `Hero`. Null adds none, so several FABs never clash.                    |
| `inkInteraction`           | `WiredInkInteraction?` | `null`       | Overrides the theme's ink feedback on press.                                                  |
| `autofocus`                | `bool`                 | `false`      | Focuses the button when nothing else is focused.                                              |
| `focusNode`                | `FocusNode?`           | `null`       | An optional focus node.                                                                       |
| `semanticLabel`            | `String?`              | `null`       | Accessibility label.                                                                          |
| `tapTargetSize`            | `WiredTapTargetSize`   | `.padded`    | Pads the button to at least 48px square for taps. `.shrinkWrap` claims only the drawing.      |
| `isExtended`               | `bool`                 | `true`       | `.extended` only: shows the label, or collapses to a circle when false.                       |
| `extendedIconLabelSpacing` | `double`               | `8`          | `.extended` only: space between the icon and the label.                                       |
| `extendedPadding`          | `EdgeInsetsGeometry?`  | `null`       | `.extended` only: padding inside the pill. Defaults to 16 at the sides.                       |

### Notes

- The circular forms reach out to the size they promise, in the full pen, with an icon half as wide drawn at weight 600; the extended form uses a pill-shaped `RoughBoxDecoration` at least 56px tall, which grows with larger text.
- Taps, hover, keyboard focus, and Enter or Space activation are handled without a Material ancestor, and pressing presses the ink like the other buttons.
- Typically placed in `WiredScaffold.floatingActionButton`, or as the `leading` widget of a `WiredNavigationRail`.

---

## WiredIconButton

An icon button in a hand-drawn circle on the theme's paper. Ideal for toolbar actions and compact controls. Mirrors Material's `IconButton`, including its filled, tonal, and outlined forms and its toggle behaviour.

```dart
// Live example: icon-button
WiredIconButton(
  icon: const IconData(0xe25b, fontFamily: 'MaterialIcons'),
  semanticLabel: 'Favourite',
  onPressed: true ? () {} : null,
)
```

### Variants

`WiredIconButton.filled` washes the circle with `theme.accentColor`, for the one loud action in a toolbar. `WiredIconButton.filledTonal` washes it with `theme.markerColor`. `WiredIconButton.outlined` matches the default look, since every skribble icon button already draws its ring, and exists so Material code ports unchanged. Pass `fillColor: theme.accentAt(i)` to colour-code a row of them.

```dart
// Live example: icon-button-variants
Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    WiredIconButton(
      icon: const IconData(0xe25b, fontFamily: 'MaterialIcons'),
      tooltip: 'Favourite',
      onPressed: true ? () {} : null,
    ),
    WiredIconButton.filled(
      icon: const IconData(0xe571, fontFamily: 'MaterialIcons'),
      tooltip: 'Send',
      onPressed: true ? () {} : null,
    ),
    WiredIconButton.filledTonal(
      icon: const IconData(0xe593, fontFamily: 'MaterialIcons'),
      tooltip: 'Share',
      onPressed: true ? () {} : null,
    ),
    WiredIconButton.outlined(
      icon: const IconData(0xe21a, fontFamily: 'MaterialIcons'),
      tooltip: 'Edit',
      onPressed: true ? () {} : null,
    ),
  ],
)
```

### Toggle

Pass `isSelected` and `selectedIcon` to make a toggle. A selected button draws `selectedIcon` on a wash and is announced as selected; an unselected filled or tonal toggle keeps only its ring.

```dart
// Live example: icon-button-toggle
HookBuilder(
  builder: (context) {
    final saved = useState(false);
    return WiredIconButton(
      icon: const IconData(0xe0f4, fontFamily: 'MaterialIcons'),
      selectedIcon: const IconData(0xe0f1, fontFamily: 'MaterialIcons'),
      isSelected: saved.value,
      tooltip: saved.value ? 'Remove bookmark' : 'Bookmark',
      onPressed: true ? () => saved.value = !saved.value : null,
    );
  },
)
```

### Constructor parameters

| Parameter        | Type                   | Default      | Description                                                                     |
| ---------------- | ---------------------- | ------------ | ------------------------------------------------------------------------------- |
| `icon`           | `IconData`             | **required** | The icon to display.                                                            |
| `onPressed`      | `VoidCallback?`        | `null`       | Callback when tapped. Null disables the button.                                 |
| `size`           | `double`               | `48.0`       | Overall width and height of the hand-drawn frame.                               |
| `iconSize`       | `double?`              | `null`       | Glyph size; mirrors `IconButton.iconSize`. Defaults to `size / 2`.              |
| `iconColor`      | `Color?`               | `null`       | Glyph color override. Defaults to the ink that reads on the wash.               |
| `color`          | `Color?`               | `null`       | Glyph color; mirrors `IconButton.color` and wins over `iconColor`.              |
| `fillColor`      | `Color?`               | `null`       | The wash of a filled, tonal, or selected button, such as `theme.accentAt(3)`.   |
| `isSelected`     | `bool?`                | `null`       | Toggle state, mirroring `IconButton.isSelected`. Null makes an ordinary button. |
| `selectedIcon`   | `IconData?`            | `null`       | Icon drawn while `isSelected` is true. Falls back to `icon`.                    |
| `tooltip`        | `String?`              | `null`       | Hand-drawn tooltip on long press or hover, also read by screen readers.         |
| `inkInteraction` | `WiredInkInteraction?` | `null`       | Overrides the theme's ink feedback on press.                                    |
| `autofocus`      | `bool`                 | `false`      | Focuses the button when nothing else is focused.                                |
| `focusNode`      | `FocusNode?`           | `null`       | An optional focus node.                                                         |
| `semanticLabel`  | `String?`              | `null`       | Accessibility label.                                                            |

### Notes

- The inner icon renders at `iconSize`, which defaults to 50% of `size`.
- A button drawn smaller than 48 pixels still takes taps across 48x48 (`kWiredMinTapTarget`), with the circle centred in a `WiredTapTarget`. Toolbars in the storybook and example app draw it at 48.
- `WiredIconButton.bare` leaves the ring off, for a quiet action on something else's surface, such as the bin on a note. On a coloured card, pass `color: theme.onColor(wash)`. It keeps the 48-pixel tap target and the focus ring, and draws its ring and wash when `isSelected` is true.
- The standard and outlined circles are filled with the theme's paper, so they lift off a coloured card. The filled button, and any toggled one, takes the full pen.
- With `onPressed: null` and no explicit `color` or `iconColor`, the glyph uses `theme.disabledTextColor`. A disabled button has no wash and no paper, only its faded ring.
- Built on `package:flutter/widgets.dart` alone: no Material `IconButton` underneath, so it works in a `SkribbleApp` without a Material ancestor.

---

## WiredOutlinedButton

A button with a hand-drawn outline and no fill.

```dart
// Live example: outlined-button
WiredOutlinedButton(
  borderRadius: BorderRadius.circular(8),
  onPressed: true ? () {} : null,
  inkInteraction: WiredInkInteraction.pressure,
  child: Text('Make something lovely'),
)
```

### Constructor parameters

| Parameter       | Type            | Default                                 | Description                                      |
| --------------- | --------------- | --------------------------------------- | ------------------------------------------------ |
| `borderRadius`  | `BorderRadius`  | `BorderRadius.all(Radius.circular(10))` | Rough corner radii; use zero for square corners. |
| `child`         | `Widget`        | **required**                            | The button label.                                |
| `onPressed`     | `VoidCallback?` | `null`                                  | Callback when tapped.                            |
| `semanticLabel` | `String?`       | `null`                                  | Accessibility label.                             |

### Notes

- Enabled buttons use `theme.outlinedButtonBorderColor` (85% ink with softened borders, compared with 70% for `WiredButton`). Both use `theme.strokeWidth` and switch to `theme.disabledBorderColor` when disabled.

---

## WiredTextButton

A text-only button with a sketchy underline drawn beneath the label. No border or fill surrounds the text.

```dart
// Live example: text-button
WiredTextButton(
  onPressed: true ? () {} : null,
  inkInteraction: WiredInkInteraction.pressure,
  child: Text('Make something lovely'),
)
```

### Constructor parameters

| Parameter       | Type            | Default      | Description           |
| --------------- | --------------- | ------------ | --------------------- |
| `child`         | `Widget`        | **required** | The button label.     |
| `onPressed`     | `VoidCallback?` | `null`       | Callback when tapped. |
| `semanticLabel` | `String?`       | `null`       | Accessibility label.  |

### Notes

- A hand-drawn underline in the control pen runs close under the label and as wide as it, clear of the tails of letters such as g and y, and stays with the words at every text scale. It ignores pointer events, so taps go to the button.
- The label takes the same size and weight as every other button's: 16 pixels, medium.
- Good for inline-style links within paragraphs of text.
- There is deliberately no `borderRadius`: the text button draws a line, not a box.
- The label keeps `kWiredInkPadding` (12 at the sides, 8 above and below) at every text scale and on every platform, so nothing beside the button crowds it. A disabled label uses `theme.disabledTextColor`.

---

## WiredToggleButtons

A row of buttons that toggle on their own, joined inside one rounded outline like a `WiredSegmentedButton`. Selected buttons are washed with the theme's `markerColor` and inked all the way round in the full pen; the rest are bare paper.

```dart
// Live example: toggle-buttons
HookBuilder(
  builder: (context) {
    final selected = useState([true, false, false]);
    return WiredToggleButtons(
      isSelected: selected.value,
      onPressed: true
          ? (index) {
              final next = List<bool>.of(selected.value);
              next[index] = !next[index];
              selected.value = next;
            }
          : null,
      children: const [Text('B'), Text('I'), Text('U')],
    );
  },
)
```

### Constructor parameters

| Parameter           | Type                 | Default      | Description                                                    |
| ------------------- | -------------------- | ------------ | -------------------------------------------------------------- |
| `children`          | `List<Widget>`       | **required** | Button labels.                                                 |
| `isSelected`        | `List<bool>`         | **required** | Selection state per button. Must match `children` length.      |
| `onPressed`         | `ValueChanged<int>?` | `null`       | Called with the tapped index.                                  |
| `height`            | `double`             | `44`         | Least height of each toggle button; it grows with larger text. |
| `horizontalPadding` | `double`             | `16`         | Horizontal padding inside each button.                         |

### Notes

- Asserts that `children.length == isSelected.length` at construction time.
- Selected buttons keep their ink text and icons, in a heavier weight, over the marker wash.
- Labels keep 8 pixels above and below; every button in the group matches the tallest label.
- Each button is focusable, activates with Enter or Space, and reports a button with its toggled state. `onPressed: null` disables every button and takes them out of focus traversal. The selected ones swap the marker for a faint wash of ink, inside a heavier line.

---

## WiredSegmentedButton

A segmented control with connected rounded rectangles, analogous to Material 3's `SegmentedButton`. Each segment can display a label and optional icon.

```dart
// Live example: segmented-button
HookBuilder(
  builder: (context) {
    final selected = useState({'week'});
    return WiredSegmentedButton<String>(
      segments: const [
        WiredButtonSegment(value: 'day', label: Text('Day')),
        WiredButtonSegment(value: 'week', label: Text('Week')),
        WiredButtonSegment(value: 'month', label: Text('Month')),
      ],
      selected: selected.value,
      onSelectionChanged: true
          ? (value) => selected.value = value
          : null,
    );
  },
)
```

### WiredButtonSegment parameters

| Parameter | Type        | Default      | Description                           |
| --------- | ----------- | ------------ | ------------------------------------- |
| `value`   | `T`         | **required** | The value this segment represents.    |
| `label`   | `Widget`    | **required** | Displayed label.                      |
| `icon`    | `IconData?` | `null`       | Optional icon shown before the label. |

### WiredSegmentedButton parameters

| Parameter               | Type                          | Default      | Description                                                                        |
| ----------------------- | ----------------------------- | ------------ | ---------------------------------------------------------------------------------- |
| `segments`              | `List<WiredButtonSegment<T>>` | **required** | The available segments.                                                            |
| `selected`              | `Set<T>`                      | **required** | Currently selected values.                                                         |
| `onSelectionChanged`    | `void Function(Set<T>)?`      | `null`       | Called when selection changes.                                                     |
| `multiSelectionEnabled` | `bool`                        | `false`      | Allow selecting multiple segments simultaneously.                                  |
| `expanded`              | `bool`                        | `false`      | Share the full width equally instead of hugging each label. Needs a bounded width. |

### Notes

- The outer container uses `WiredRoundedRectangleBase` with 8px border radius.
- The outer border and vertical dividers use `theme.controlBorderColor` when enabled.
- A selected segment is washed with the theme's `markerColor`, inside the outline and round its corners, and inked all the way round in the full pen, with a bold label in `theme.onMarkerColor`.
- The other segments are bare paper, with labels in `theme.idleLabelColor`: the full ink by day, and a step quieter on night paper, where white ink glows.
- Each segment is focusable, activates with Enter or Space, and reports a button with its selected state. `onSelectionChanged: null` disables every segment. The selected one swaps the marker for a faint wash of ink, inside a heavier line.

---

## WiredCupertinoButton

A Cupertino-style press-opacity button with a hand-drawn rounded rectangle border. Mirrors the `CupertinoButton` API including a `.filled` factory constructor.

```dart
// Live example: cupertino-button
WiredCupertinoButton(
  onPressed: true ? () {} : null,
  color: WiredPalette.tangerine,
  borderRadius: BorderRadius.circular(8),
  child: Text('Make something lovely'),
)
```

### Constructor parameters

| Parameter        | Type                  | Default                                | Description                                        |
| ---------------- | --------------------- | -------------------------------------- | -------------------------------------------------- |
| `child`          | `Widget`              | **required**                           | The button label.                                  |
| `onPressed`      | `VoidCallback?`       | **required**                           | Callback when tapped. `null` disables the button.  |
| `padding`        | `EdgeInsetsGeometry?` | `null`                                 | Padding around the child. Defaults to `16h / 10v`. |
| `color`          | `Color?`              | `null`                                 | Background color. Set automatically by `.filled`.  |
| `disabledColor`  | `Color`               | `CupertinoColors.quaternarySystemFill` | Background when disabled.                          |
| `minSize`        | `double`              | `kMinInteractiveDimensionCupertino`    | Minimum tap target size.                           |
| `pressedOpacity` | `double`              | `0.4`                                  | Opacity applied during a press gesture.            |
| `borderRadius`   | `BorderRadius?`       | `BorderRadius.circular(8)`             | Rounded rectangle corner radius.                   |
| `alignment`      | `AlignmentGeometry`   | `Alignment.center`                     | Child alignment within the button.                 |

### Notes

- Uses a `useState` hook for tracking press state and `AnimatedOpacity` for the press feedback.
- The filled variant sets `color` to `CupertinoColors.activeBlue` and uses hachure fill.
- Disabled buttons render at 40% opacity.
- The button reports a button role and its enabled state, joins focus traversal while enabled, and activates with Enter or Space.

## Long labels on one line

A button label wraps onto a second line when the button is too narrow for it, and the button grows taller to keep it clear of the ink. To keep a label on one line instead, as in a row of equal-width buttons on a phone, pass a [`WiredFitText`](layout#wiredfittext) as the `child`. It shrinks the label to fit, to no less than three quarters of its size or 9 px, then ends it with an ellipsis.

```dart
// Static example: setup
Row(
  children: [
    Expanded(
      child: WiredOutlinedButton(
        onPressed: () {},
        child: WiredFitText('Save for later'),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: WiredFilledButton(
        onPressed: () {},
        child: WiredFitText('Save and continue'),
      ),
    ),
  ],
)
```

## Keyboard and focus

Icon buttons and toggles use `theme.controlBorderColor` at rest and the full `theme.borderColor` around their wash when selected.

Every button, chip, segment, and Cupertino control on this page can be reached with Tab and activated with Enter or Space. A focused control wears the ring every skribble control wears: a line in the theme's `borderColor` and full pen, with a band of its `activeColor` inside it. The ring follows the control's shape, so a floating action button gets a circle and a chip a pill. A segment or a toggle button joined to its neighbours, and a text button, wear it along their own edge. A disabled control leaves focus traversal and reports itself disabled.

<!-- {=docsWidgetInkSection} -->

## Shared ink and typography

Notebook uses `WiredThemeData.surfaceStrokeWidth` for cards and rules, `controlStrokeWidth` for idle controls and `strokeWidth` for emphasis. At the default pen these are 1, 1.5 and 2 logical pixels. Rounded pen caps, bleed insets and room around labels keep the ink clear. See the [theme system](../core/theme-system#outline-colours) for custom widths and [the quality report](https://github.com/openbudgetfun/skribble/blob/main/docs/hand-drawn-quality.md) for rendering checks.

<!-- {/docsWidgetInkSection} -->

`WiredFilledButton` uses an opaque rough fill so its label stays readable. Without an explicit foreground color, it picks the theme's text or paper colour, whichever contrasts more with the fill.

## Ink motion

Wrap this component in `WiredDraw` or `WiredDrawTransition` to draw its rough outline and patterned fill. Button variants also reinforce their ink on hover, focus, and press. Labels and solid backgrounds stay readable. See [Ink motion](../core/motion) for timing, supported variants, and disabling motion.

## Decorative interaction styles

The six standard Wired button variants accept `inkInteraction`. Leave it unset to inherit `WiredThemeData.inkInteraction`, use `WiredInkInteraction.none` for still ink, `pressure` for subtle reinforcement, or `redraw` for a short pen trace on press. Text and opaque fills stay visible. Reduced motion always takes precedence. See [Ink motion](/core/motion#choose-how-buttons-respond) for examples and animation ownership.

## Rough rounded corners

`WiredButton`, `WiredFilledButton`, `WiredElevatedButton`, and `WiredOutlinedButton` use a soft 10 px corner radius. Their `borderRadius` parameter accepts a `BorderRadius`, including `BorderRadius.zero` for square corners. Both the straight segments and corner arcs use the nearest theme's roughness; a radius does not introduce a smooth, machine-drawn outline.

Change **radius** beside a live example to compare square, softly rounded, and rounder shapes. The fill follows the same rough contour, retaining a little marker overlap.

---

## API consistency with Material

The button family was audited against its Material counterparts so a migration is a small diff. What matches: `child`, `onPressed` (nullable, and null disables the button), `semanticLabel`, and per-widget color overrides. `WiredIconButton` now also accepts `iconSize` and `color`, the names `IconButton` uses; `size` and `iconColor` remain as the original names.

Deliberate deviations, kept because renaming them would break existing callers:

- `WiredIconButton.size` measures the whole frame, while Material's `iconSize` measures the glyph. Use `iconSize` for the Material meaning.
- The Wired buttons have no `style`/`ButtonStyle`, `onLongPress`, `focusNode`, `autofocus`, or `statesController`. Styling flows through `WiredThemeData` and `inkInteraction` instead.
- `WiredTextButton` has no `borderRadius` because it draws an underline, not a box.
