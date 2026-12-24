---
title: Feedback
description: Hand-drawn dialogs, snack bars, tooltips, progress indicators, and other feedback widgets in the skribble design system.
---

# Feedback

Paper that floats over the page, such as a dialog, a sheet, a tooltip or an open menu, is outlined with the control pen in full ink. So is a snack bar; banners, which lie in the page, use the finer surface pen. A primary action inside the panel keeps its full outline.

skribble provides feedback widgets that communicate status, confirmations, and progress using sketchy hand-drawn visuals. All feedback widgets read their palette from `WiredTheme.of(context)`.

---

## WiredDialog

A dialog on a sheet of the theme's paper with a hand-drawn, rounded border. Give it a `title` and `actions` and it lays out a whole note, with a small picture across the top if you pass `art`. Open it with `showWiredDialog`.

```dart
// Live example: dialog
Builder(
  builder: (context) => WiredButton(
    child: const Text('Open a little dialog'),
    onPressed: () => showWiredDialog<void>(
      context: context,
      builder: (context) => WiredDialog(
        art: const WiredMeadow(height: 116, groundHeight: 60, seed: 31),
        title: const Text('The daisies are out'),
        actions: [
          WiredFilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Lovely'),
          ),
        ],
        child: Text('Make something lovely'),
      ),
    ),
  ),
)
```

### Constructor parameters

| Parameter      | Type                  | Default         | Description                                                                              |
| -------------- | --------------------- | --------------- | ---------------------------------------------------------------------------------------- |
| `child`        | `Widget`              | **required**    | The dialog content.                                                                      |
| `art`          | `Widget?`             | `null`          | A picture across the top, such as a small `WiredMeadow`.                                 |
| `title`        | `Widget?`             | `null`          | What the dialog is about, at 20 pixels in bold. Screen readers announce it as a heading. |
| `actions`      | `List<Widget>`        | `const []`      | The answers at the foot. Put the loud one last.                                          |
| `padding`      | `EdgeInsetsGeometry?` | `null`          | Padding around the content. Defaults to 24 pixels on all sides.                          |
| `insetPadding` | `EdgeInsets`          | 24 on all sides | The least space kept between the paper and the edges of the screen.                      |

### showWiredDialog parameters

| Parameter            | Type             | Default      | Description                                                                             |
| -------------------- | ---------------- | ------------ | --------------------------------------------------------------------------------------- |
| `context`            | `BuildContext`   | **required** | Where the dialog is opened from. It carries this theme along.                           |
| `builder`            | `WidgetBuilder`  | **required** | Builds the dialog, usually a `WiredDialog`.                                             |
| `barrierDismissible` | `bool`           | `true`       | Whether a tap outside closes it. Set it to `false` for a question that needs an answer. |
| `barrierLabel`       | `String`         | `'Dismiss'`  | What screen readers call the dimmed page.                                               |
| `useRootNavigator`   | `bool`           | `true`       | Whether it covers the whole app rather than the nearest navigator.                      |
| `routeSettings`      | `RouteSettings?` | `null`       | The settings of the route it opens.                                                     |

### Notes

- The paper is drawn with the ink, so the two share their corners. The outline takes the control pen in the full `theme.borderColor`, so it holds its own against the page beneath.
- The dialog hugs its content: the border is drawn around the child, so a short message gets a short dialog rather than one as tall as the screen.
- With a `title`, `actions` or `art` the dialog is at most 400 pixels wide. The actions sit side by side at the end, and stack when they don't fit. When the dialog is taller than the screen, everything above the actions scrolls.
- `showWiredDialog` returns what the dialog is popped with. It dims the page with the theme's `scrimColor`, a thin veil of its own ink, and springs the paper in. With motion off, the dialog is there at once.
- A dialog, sheet or menu opened from a coloured card is written on the paper of the page, not in the ink of the card.

---

## WiredSnackBarContent / showWiredSnackBar

A snack bar content wrapper with a hand-drawn border and solid fill. The `showWiredSnackBar` helper function displays it via `ScaffoldMessenger`.

```dart
// Live example: snack-bar-content
WiredSnackBarContent(
  leading: const WiredDoodle(
    kind: WiredDoodleKind.sun,
    size: 28,
    strokeWidth: 1.5,
    fillColor: WiredPalette.sunshine,
  ),
  action: WiredTextButton(onPressed: () {}, child: const Text('Undo')),
  child: Text('Make something lovely'),
)
```

### showWiredSnackBar parameters

| Parameter  | Type              | Default      | Description                                                                |
| ---------- | ----------------- | ------------ | -------------------------------------------------------------------------- |
| `content`  | `Widget`          | **required** | The snack bar content, usually a `Text`.                                   |
| `leading`  | `Widget?`         | `null`       | Drawn before the message, such as a small `WiredDoodle`.                   |
| `color`    | `Color?`          | `null`       | The colour of the slip. Defaults to the theme's paper.                     |
| `duration` | `Duration`        | `4 seconds`  | How long the snack bar is displayed.                                       |
| `action`   | `SnackBarAction?` | `null`       | An action, drawn as a `WiredTextButton`. Pressing it closes the snack bar. |

### WiredSnackBarContent parameters

| Parameter | Type      | Default      | Description                                                         |
| --------- | --------- | ------------ | ------------------------------------------------------------------- |
| `child`   | `Widget`  | **required** | The message content.                                                |
| `leading` | `Widget?` | `null`       | Drawn before the message.                                           |
| `action`  | `Widget?` | `null`       | Optional trailing action widget.                                    |
| `color`   | `Color?`  | `null`       | The colour of the slip. The message takes the ink that reads on it. |

### Notes

- Pass a `WiredSnackBarContent` as the `content` of `showWiredSnackBar` to lay the slip out yourself.
- The border takes the control pen in the full `theme.borderColor`, so its edge holds against whatever it floats over.
- The snack bar uses `SnackBarBehavior.floating` with transparent background so the hand-drawn border is visible.

---

## WiredTooltip

A tooltip on a rounded slip of paper, outlined with the control pen, with its message at 14 pixels and `kWiredInkPadding` round it. Wraps Flutter's `Tooltip` widget with sketchy decoration.

```dart
// Live example: tooltip
WiredTooltip(
  message: 'Make something lovely',
  child: const Padding(
    padding: EdgeInsets.all(16),
    child: Text('Hover or long press here'),
  ),
)
```

### Constructor parameters

| Parameter      | Type        | Default      | Description                                |
| -------------- | ----------- | ------------ | ------------------------------------------ |
| `child`        | `Widget`    | **required** | The widget that triggers the tooltip.      |
| `message`      | `String`    | **required** | The tooltip message.                       |
| `waitDuration` | `Duration?` | `null`       | Delay before showing the tooltip on hover. |
| `showDuration` | `Duration?` | `null`       | How long the tooltip stays visible.        |

### Notes

- The tooltip decoration uses `RoughBoxDecoration` with `theme.fillColor` background.
- Text is 14 pixels, in the `theme.textColor` of the page.

---

## WiredProgress

A hand-drawn linear progress bar. Give it a `value` from 0 to 1 and the marker fill glides to it; leave the value out while the amount is unknown and a stretch of marker sweeps along the track.

```dart
// Live example: progress
WiredProgress(value: .6, semanticLabel: 'Uploading')
```

Leave the value out while the amount of work is unknown:

```dart
// Static example: api
const WiredProgress(semanticLabel: 'Working');
```

### Constructor parameters

| Parameter       | Type      | Default | Description                                    |
| --------------- | --------- | ------- | ---------------------------------------------- |
| `value`         | `double?` | `null`  | Progress from 0 to 1, or null when unknown.    |
| `height`        | `double`  | `20`    | Bar height in logical pixels, ink included.    |
| `semanticLabel` | `String?` | `null`  | Accessible description, read with the percent. |

### Notes

- The fill is the theme's `activeColor` over paper, under an ink outline. It is cut off square at the value with a stroke of ink, so the amount never rests on colour alone.
- With motion off, a bar without a value rests its marker in the middle of the track, where it cannot be read as an amount done.
- The glide is decorative and settles immediately when `WiredMotion` or the platform turns motion off. The indeterminate sweep keeps moving, like Flutter's own indicators, because it tells people work is happening.
- Values outside 0 to 1 are clamped. Right-to-left text fills from the right.
- The fill is laid out inside the track's ink, so its painted edge lands exactly on the value and even a small value shows.
- The pen's line and wobble sit inside `height`. A bar shorter than the theme's `inkExtent` plus a 6-pixel band is raised to that height rather than drawn as a hairline.

---

## WiredCircularProgress

A circular progress indicator: a hand-drawn ring coloured in as far as the work has come, like `WiredProgress` bent round. Supports both determinate and indeterminate modes.

```dart
// Live example: circular-progress
WiredCircularProgress(value: .6)
```

### Constructor parameters

| Parameter       | Type      | Default | Description                                              |
| --------------- | --------- | ------- | -------------------------------------------------------- |
| `value`         | `double?` | `null`  | Progress from 0.0 to 1.0. `null` for indeterminate mode. |
| `size`          | `double`  | `48.0`  | Diameter of the indicator.                               |
| `strokeWidth`   | `double`  | `8`     | Width of the ring, ink included.                         |
| `semanticLabel` | `String?` | `null`  | Accessible description, such as "Uploading photos".      |

### Notes

- The finished part is filled with the theme's `activeColor` (sky blue in sunny) between the ring's two outlines, and the rest is paper. The ring's edges wander a little, as a circle drawn by hand does, and the colour follows them.
- In indeterminate mode, the arc rotates continuously with a 2-second cycle. It stops as soon as `value` is set, so a finished indicator no longer schedules frames.
- Screen readers hear `semanticLabel` and, when determinate, the percentage, like `WiredProgress`.

### WiredCircularProgressIndicator

The slim version, like the track of a `WiredSlider` bent round: a ribbon in the theme's `activeColor`, edged in ink, runs round a thin ink circle as far as `value`. Set `color` for another ribbon, `strokeWidth` (3 by default) for its width inside the ink, and `backgroundColor` for a track as broad as the ribbon. It takes the same `semanticLabel` and stops its sweep once it has a value. Use `WiredCircularProgress` where the ring is the point, and this one beside a line of text.

---

## WiredRefreshIndicator

`WiredRefreshIndicator` wraps Flutter's `RefreshIndicator` with the skribble aesthetic, and `WiredCustomRefreshIndicator` shows a `WiredLoadingIndicator` while an overscroll-triggered refresh runs.

```dart
// Static example: api
WiredRefreshIndicator(
  onRefresh: () async {
    await fetchLatest();
  },
  semanticLabel: 'Refreshing content',
  child: listView,
);
```

The custom variant clears its spinner whether the refresh succeeds or fails, so an erroring refresh can no longer wedge the spinner on screen, and the `semanticLabel` is announced once — as the label, not also as the value.

`WiredCustomRefreshIndicator` refreshes once the list is pulled more than 50 pixels past its top, adding up the many small steps of a real drag. It works with clamping (Android) and bouncing (iOS) scroll physics, refreshes once per pull, and is safe to remove while a refresh is still running.

---

## WiredBadge

A badge overlay that positions a hand-drawn dot, or a pill around a short label, at the top-right corner of its child.

```dart
// Live example: badge
WiredBadge(
  label: '3',
  isVisible: true,
  child: const Padding(padding: EdgeInsets.all(16), child: Text('New ideas')),
)
```

### Constructor parameters

| Parameter         | Type      | Default      | Description                                                                                                                                                                                |
| ----------------- | --------- | ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `child`           | `Widget`  | **required** | The widget to badge.                                                                                                                                                                       |
| `label`           | `String?` | `null`       | Text inside the badge. When `null`, shows a dot.                                                                                                                                           |
| `isVisible`       | `bool`    | `true`       | Whether the badge is shown.                                                                                                                                                                |
| `backgroundColor` | `Color?`  | `null`       | Badge colour. Defaults to `theme.accentAt(0)`, bubblegum in sunny, with the label in `theme.onColor(fill)`. A count is news, not an action, so it leaves the accent to the primary button. |

### Notes

- A badge's label is 12 pixels and bold. A badge with a label is a pill pinned to the child's top-end corner and nudged out past it, so the count sits on the corner instead of covering the icon. A dot sits on the corner itself, touching what it marks.
- Dot badges are a 16px circle; labeled badges are a rounded pill, at least 24px wide so a single digit sits in a round one, that grows with the label, so the text never spills past the ink.
- Both are washed solid with the background colour, and labels use the ink that reads on it.

---

## WiredBottomSheet

The sheet pads its content above the bottom safe area, so it stays clear of the home indicator of notched phones.

A sheet of paper with round corners at the top and a small handle, slid up from the foot of the page. `showWiredBottomSheet` opens it over a page dimmed with the theme's `scrimColor`.

```dart
// Live example: bottom-sheet
Builder(
  builder: (context) => WiredButton(
    onPressed: () => showWiredBottomSheet<void>(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(child: Text('Make something lovely')),
                const SizedBox(width: 12),
                WiredFilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
          // The sheet ends in grass, clear of its ink at both sides.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: WiredMeadow(
              sky: false,
              hills: false,
              height: 56,
              groundHeight: 48,
            ),
          ),
        ],
      ),
    ),
    child: const Text('Open the sheet'),
  ),
)
```

---

## WiredAboutDialog / showWiredAboutDialog

An about dialog with a hand-drawn border, application icon, and version info. The `showWiredAboutDialog` helper function displays it.

```dart
// Live example: about-dialog
Builder(
  builder: (context) => WiredButton(
    onPressed: () => showWiredAboutDialog(
      context: context,
      applicationName: 'Make something lovely',
      applicationVersion: '1.0',
    ),
    child: const Text('About this sketchbook'),
  ),
)
```

### Notes

- The dialog is drawn on the theme's `fillColor`, so its text stays readable in dark themes.
- When `applicationName` is null, the dialog shows the app's title from the nearest `MaterialApp`, `SkribbleApp`, or other `WidgetsApp`.
- **View licenses** opens `WiredLicensePage` through `showWiredLicensePage`; **Close** pops the dialog. On narrow screens or with large text, the two actions stack at the end instead of overflowing.
- Content scrolls when the screen is too short to show all of it.

---

## WiredLicensePage / showWiredLicensePage

A hand-drawn license page listing the open source packages the app uses, analogous to Material's `LicensePage`. Data is read from `LicenseRegistry` (each entry contributes its paragraphs to every package it names), so the page reflects the same license inventory as Material's page. Each package renders as a rough-bordered header with its license paragraphs beneath a hand-drawn divider.

```dart
// Live example: license-page
Builder(
  builder: (context) => WiredButton(
    onPressed: () =>
        showWiredLicensePage(context: context, applicationName: 'Make something lovely'),
    child: const Text('Read the licenses'),
  ),
)
```

Also exported: `loadWiredLicenses()` and `WiredLicenseLibrary` for callers that want the aggregated package/paragraph data.

### Constructor parameters

| Parameter            | Type                 | Default              | Description                                    |
| -------------------- | -------------------- | -------------------- | ---------------------------------------------- |
| `applicationName`    | `String?`            | `'This app'`         | name in the page header.                       |
| `applicationVersion` | `String?`            | `null`               | Version line under the header.                 |
| `applicationIcon`    | `Widget?`            | `null`               | Icon (typically a logo) above the header text. |
| `padding`            | `EdgeInsetsGeometry` | `EdgeInsets.all(16)` | Padding around the scrollable license list.    |

### Notes

- `showWiredLicensePage` pushes a full-screen route wrapping the page in a wired scaffold with a "Licenses" app bar and back button.
- While licenses load asynchronously the page shows a wired spinner, then a "Built with N open source packages" summary line.
- Packages are listed alphabetically and deduplicated by name.

---

## WiredContextMenu

A context menu with hand-drawn borders, triggered by long-press or right-click. Menu items appear on the theme's paper inside a sketchy rounded border.

```dart
// Live example: context-menu
WiredContextMenu(
  actions: [
    WiredContextMenuAction(label: 'Save', onPressed: () {}),
    WiredContextMenuAction(label: 'Share', onPressed: () {}),
  ],
  child: Padding(
    padding: const EdgeInsets.all(24),
    child: Text('Make something lovely'),
  ),
)
```

### Notes

- While something in `child` has keyboard focus, the menu key and Shift+F10 open the menu, as they do on the desktop. Put a control in the child, such as a button or a `WiredListTile` with `onTap`, so there is something to focus.
- The menu opens below the long-pressed widget, or above it when there is no room below, and always stays inside the screen's safe area, clear of notches and the home indicator.
- It is a modal route: focus moves to the first action and stays in the menu, and a tap outside, the Escape key, or the system back gesture closes it. Enter or Space activates the focused action.
- Activating an action closes the menu, then calls its `onPressed`.
- Screen readers announce the menu by `semanticLabel`, which defaults to `Menu`.
- Destructive actions (`isDestructive: true`) are drawn in the theme's `errorColor`.

| Parameter       | Type                           | Default      | Description                                |
| --------------- | ------------------------------ | ------------ | ------------------------------------------ |
| `child`         | `Widget`                       | **required** | The widget that opens the menu.            |
| `actions`       | `List<WiredContextMenuAction>` | **required** | The menu's items, in order.                |
| `semanticLabel` | `String?`                      | `null`       | Name of the open menu. Defaults to `Menu`. |

---

## WiredAnimatedIcon

An icon that morphs between two shapes as an animation runs. `WiredAnimatedIcon.menuClose` and `AnimatedIcons.menu_arrow` are drawn with skribble's own pen: three strokes, a little uneven, that swing into a cross or an arrow. The other `AnimatedIcons` keep Material's smooth morph in skribble's text colour.

```dart
// Live example: animated-icon
HookBuilder(
  builder: (context) {
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 350),
    );
    final open = useState(false);
    return WiredButton(
      onPressed: () {
        open.value = !open.value;
        if (MediaQuery.disableAnimationsOf(context)) {
          controller.value = open.value ? 1 : 0;
        } else if (open.value) {
          controller.forward();
        } else {
          controller.reverse();
        }
      },
      child: WiredAnimatedIcon.menuClose(
        progress: controller,
        semanticLabel: open.value ? 'Close' : 'Open menu',
      ),
    );
  },
)
```

### Constructor parameters

| Parameter       | Type                | Default      | Description                                                |
| --------------- | ------------------- | ------------ | ---------------------------------------------------------- |
| `icon`          | `AnimatedIconData`  | **required** | The animated icon data (e.g., `AnimatedIcons.menu_arrow`). |
| `progress`      | `Animation<double>` | **required** | Animation progress from 0.0 to 1.0.                        |
| `color`         | `Color?`            | `null`       | Icon color. Defaults to `theme.textColor`.                 |
| `size`          | `double?`           | `null`       | Icon size.                                                 |
| `semanticLabel` | `String?`           | `null`       | Accessibility label.                                       |
| `textDirection` | `TextDirection?`    | `null`       | Text direction for the icon.                               |

---

## WiredMaterialBanner

A banner with a hand-drawn border displayed at the top of the scaffold. Contains a message and action buttons.

Under 480 pixels wide the actions move below the message, so it keeps room to read instead of wrapping into a narrow column. `forceActionsBelow` puts them below at any width. Long labels there move to a second line instead of running off the banner.

`showWiredMaterialBanner(context, content: ..., leading: ..., actions: [...])` shows the banner at the top of the nearest `Scaffold` through `ScaffoldMessenger` and returns its controller. `onVisible` runs once the banner has slid in.

```dart
// Live example: material-banner
HookBuilder(
  builder: (context) {
    final visible = useState(true);
    return visible.value
        ? WiredMaterialBanner(
            content: Text('Make something lovely'),
            backgroundColor: WiredTheme.of(context).accentAt(3),
            actions: [
              WiredTextButton(
                onPressed: () => visible.value = false,
                child: const Text('Got it'),
              ),
            ],
          )
        : WiredTextButton(
            onPressed: () => visible.value = true,
            child: const Text('Show banner'),
          );
  },
)
```

By default the banner sits on a soft tint of the theme's `markerColor`. On night paper the tint comes from `WiredPalette.nightTint`, so it glows in the marker's hue instead of turning olive, and the marker itself draws the outline.

---

## WiredCupertinoAlertDialog

A Cupertino-style alert dialog on a sheet of paper with a hand-drawn border. Mirrors the `CupertinoAlertDialog` API with sketchy styling. Two actions sit side by side, and stack once the reader's text is larger than 1.2 times its usual size.

```dart
// Live example: cupertino-alert-dialog
Builder(
  builder: (context) => WiredButton(
    child: const Text('Show an alert'),
    onPressed: () => showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close alert',
      pageBuilder: (context, animation, secondaryAnimation) =>
          WiredCupertinoAlertDialog(
            title: Text('Make something lovely'),
            content: const Text('Your sketch is ready to keep.'),
            actions: [
              WiredCupertinoDialogAction(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Keep it'),
              ),
            ],
          ),
    ),
  ),
)
```

---

## WiredCupertinoActionSheet

A Cupertino-style action sheet with hand-drawn borders. Slides up from the bottom of the screen.

```dart
// Live example: cupertino-action-sheet
Builder(
  builder: (context) => WiredButton(
    child: const Text('Choose what happens next'),
    onPressed: () => showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close actions',
      pageBuilder: (context, animation, secondaryAnimation) => Align(
        alignment: Alignment.bottomCenter,
        child: WiredCupertinoActionSheet(
          title: Text('Make something lovely'),
          actions: [
            WiredCupertinoActionSheetAction(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Save the sketch'),
            ),
          ],
          cancelButton: WiredCupertinoActionSheetAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ),
      ),
    ),
  ),
)
```

<!-- {=docsWidgetInkSection} -->

## Shared ink and typography

Notebook uses `WiredThemeData.surfaceStrokeWidth` for cards and rules, `controlStrokeWidth` for idle controls and `strokeWidth` for emphasis. At the default pen these are 1, 1.5 and 2 logical pixels. Rounded pen caps, bleed insets and room around labels keep the ink clear. See the [theme system](../core/theme-system#outline-colours) for custom widths and [the quality report](https://github.com/openbudgetfun/skribble/blob/main/docs/hand-drawn-quality.md) for rendering checks.

<!-- {/docsWidgetInkSection} -->

## More loading styles

See [Loading and skeletons](/widgets/loading) for six animated ink rhythms, drawing flourishes, pencil placeholders, and overlays that preserve component layout. `WiredLoadingIndicator` now shares the orbit renderer and respects reduced motion and disabled ticker scopes.
