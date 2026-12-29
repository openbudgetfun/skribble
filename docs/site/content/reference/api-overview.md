---
title: API overview
description: High-level map of the skribble public API — exports, key types, and where to find them.
---

The main library is imported via a single barrel file:

```dart
// Static example: api
import 'package:skribble/skribble.dart';
```

This barrel exports the full widget set, rough engine, theming, app shell, canvas system, and motion helpers, plus a clearly-labelled compatibility group at the end. Only symbols exported here are public API; files under `lib/src/` are internal implementation. See [Architecture](/core/architecture) for the dependency rule and layer structure.

## API layers

The public API is organized into six layers, from lowest to highest. Everything except layer 5 is core: it imports only `flutter/widgets.dart` and below.

### 1. Rough engine

The Dart port of rough.js that generates hand-drawn paths. The geometry lives in the pure-Dart [`skribble_rough`](#skribble_rough) package; `package:skribble` re-exports the same names below and adds the `dart:ui` painting layer (`Rough`, `RoughDrawing`, `RoughBoxDecoration`).

| Export                | Purpose                                                           |
| --------------------- | ----------------------------------------------------------------- |
| `skribble_rough.dart` | Rough engine re-export (from `package:skribble_rough`) + painting |

Key types:

- `DrawConfig` — roughness, bowing, seed, curve settings, and the pen
- `RoughPen` — how ink is laid along a line: taper, pressure, lighter partial repeat passes, and loop closure (`uniform`, `fineliner`, `ink`, `brush`)
- `InkStroke` — pure-Dart variable-width ink sampled from rough operations or direct polyline points (`InkStroke.fromPoints`); writes outlines (with optional Ramer–Douglas–Peucker `tolerance`) to an `InkOutlineSink` (`PathInkOutline`, `SvgInkOutline`, `CompactSvgInkOutline`)
- `DrawableInk`, `DrawableInkSet`, `InkSvgPath` — a whole drawable's ink, prepared for painting or SVG export
- `RoughDrawing` — cached Flutter ink snapshot (including `RoughDrawing.layers` for multi-layer painters) with sub-pixel outline simplification and fast centreline sketch fills
- `Generator` — creates `Drawable` shapes (rectangle, circle, polygon, arc, etc.)
- `ellipsePolygon` — the points of a circle or ellipse fill, no more than a tenth of a pixel inside the curve
- `Filler` — abstract fill pattern (`HachureFiller`, `DotFiller`, `SolidFiller`, etc.) with value equality on type and config
- `FillerConfig` — gap, angle, dash settings for fillers
- `RoughFilter` — enum mapping to filler types
- `Drawable` — output of Generator, contains OpSets for rendering
- `PointD` — 2D point with double precision
- `RoughBoxDecoration` — drop-in `BoxDecoration` replacement with a level `color` fill, `inkInset`, clipping, value equality (including `filler`), a shared bounded drawing cache, and `lerp`
- `RoughDrawingStyle` — stroke/fill style for decorations, with value equality and `lerp`
- `RoughBoxShape` — shape enum (rectangle, roundedRectangle, circle, ellipse)
- `RoughOutlinedBorder` — hand-drawn rounded-rectangle `OutlinedBorder` for `ShapeDecoration` and themed control shapes

### 2. Canvas and painting

Low-level painting infrastructure.

| Export                    | Purpose                                              |
| ------------------------- | ---------------------------------------------------- |
| `wired_canvas.dart`       | HookWidget that renders rough shapes via CustomPaint |
| `wired_painter_base.dart` | Abstract base class for shape painters               |

Key types:

- `WiredPainterBase` — override `paintRough(Canvas, Size, DrawConfig, Filler)`
- `WiredCanvas` — widget that takes a painter + filler type
- `waverPath`, `waverSvgPath`, `waverOval`, `waveredPolygons`, `WaveredContour` — the smooth hand-drawn wavering icons and emoji share: waver any `Path`, SVG path string, or oval in pure Dart, then fill the contours or ink them with `contour.toInkStroke(...)`

### 3. Base utilities

Shared constants, paint helpers, and repaint isolation.

| Export            | Purpose                                         |
| ----------------- | ----------------------------------------------- |
| `wired_base.dart` | WiredBase, WiredBaseWidget, painters, constants |

Key types:

- `WiredBase` — static `fillPainter(Color)` and `pathPainter(double, {Color})`
- `WiredBaseWidget` — abstract HookWidget with built-in RepaintBoundary
- `WiredRepaintMixin` — mixin for RepaintBoundary wrapping
- `buildWiredElement()` — standalone helper function
- `WiredRectangleBase`, `WiredCircleBase`, `WiredLineBase`, `WiredRoundedRectangleBase`, `WiredInvertedTriangleBase` — concrete painters
- `kWiredButtonHeight` — the least height of a button (44.0); buttons grow with their label
- `kWiredChipHeight` — the least height of a chip (40.0)
- `kWiredMarkerPill` — the size of the marker pill behind the selected icon in every navigation bar and rail: 60 by 36
- `kWiredFieldLabelStyle` — how `WiredInput`, `WiredTextArea`, and `WiredAutocomplete` write their labels: 16 pixels, bold
- `kWiredInkPadding` — the least space between the ink and the content inside it: 8 above and below, 12 at the sides
- `kWiredStrokeWidth` — the default pen width, 2 logical pixels: what `WiredThemeData.strokeWidth` and the painter bases start from
- `kWiredButtonPadding` — the space inside buttons and chips: 8 above and below, 16 at the sides

### 4. Theme and app shell

Colors, roughness, and the widgets-based application root.

| Export                        | Purpose                                                                     |
| ----------------------------- | --------------------------------------------------------------------------- |
| `wired_theme.dart`            | WiredThemeData + WiredTheme (Material sync)                                 |
| `wired_theme_scope.dart`      | WiredThemeScope (widgets-only theme boundary)                               |
| `skribble_app.dart`           | SkribbleApp / SkribbleApp.router, SkribbleThemeMode, SkribbleScrollBehavior |
| `skribble_localizations.dart` | SkribbleLocalizationsDelegate (widgets-only localization)                   |

Key types:

- `WiredThemeData` — [outline colours](../core/theme-system#outline-colours) (`borderColor`, `surfaceBorderColor([wash])`, `controlBorderColor`, `disabledBorderColor`, `softenBorders`), textColor, `secondaryTextColor`, `idleLabelColor`, [`pressedColor([fill])` and `errorPaper`](../core/theme-system#how-controls-answer), fillColor, strokeWidth, roughness, drawConfig
- `WiredTheme` — inherited theme and typography scope, accessed via `WiredTheme.of(context)`; also syncs Material text styles
- `WiredThemeScope` — the Material-free half of `WiredTheme`; what `SkribbleApp` installs. `WiredThemeScope.paperOf(context)` is the theme of the page's own paper, for what opens over a coloured card
- `SkribbleApp` — widgets-based app shell (home/routes, router, theme, localization, shortcuts); see [App shell](../core/app-shell)
- `SkribbleThemeMode` — `system`/`light`/`dark` without importing Material's `ThemeMode`
- `SkribbleScrollBehavior` — `SkribbleApp`'s default scrolling: stretch overscroll on Android and an ink-coloured desktop scrollbar
- `SkribbleLocalizations`, `SkribbleLocalizationsDelegate` — English widgets labels and right-to-left text direction

### 5. Compatibility layer (transitional)

Sourced from `lib/src/compat/` and exported as a trailing group. These are the only files allowed to import `package:flutter/material.dart` or `package:flutter/cupertino.dart`; the core must not depend on them. See [Material bridge](../core/material-bridge).

| Export                           | Purpose                                                                          |
| -------------------------------- | -------------------------------------------------------------------------------- |
| `rough_input_border.dart`        | `RoughInputBorder` — hand-drawn `InputBorder` for Material text fields           |
| `wired_material_app.dart`        | `WiredMaterialApp` — transitional `MaterialApp` bridge                           |
| `wired_material_theme.dart`      | `WiredMaterialTheme` — Material theme + localizations inside `SkribbleApp`       |
| `wired_material_theme_data.dart` | `WiredMaterialThemeData` — `toThemeData` and `toColorScheme` on `WiredThemeData` |
| `wired_theme_adapters.dart`      | `WiredThemeFromMaterial`, `WiredThemeFromCupertino`                              |
| `wired_theme_interop.dart`       | `WiredThemeInterop`, `WiredThemeModeInterop`                                     |

### 6. Widgets (80+)

All widgets follow the `Wired*` naming convention and extend `HookWidget`.

#### Buttons (10)

| Widget                      | File                          |
| --------------------------- | ----------------------------- |
| `WiredButton`               | `wired_button.dart`           |
| `WiredElevatedButton`       | `wired_elevated_button.dart`  |
| `WiredFilledButton`         | `wired_filled_button.dart`    |
| `WiredFloatingActionButton` | `wired_fab.dart`              |
| `WiredIconButton`           | `wired_icon_button.dart`      |
| `WiredOutlinedButton`       | `wired_outlined_button.dart`  |
| `WiredTextButton`           | `wired_text_button.dart`      |
| `WiredToggleButtons`        | `wired_toggle_buttons.dart`   |
| `WiredSegmentedButton`      | `wired_segmented_button.dart` |
| `WiredCupertinoButton`      | `wired_cupertino_button.dart` |

#### Inputs (19)

| Widget                                                       | File                                     |
| ------------------------------------------------------------ | ---------------------------------------- |
| `WiredInput`                                                 | `wired_input.dart`                       |
| `WiredTextArea`                                              | `wired_text_area.dart`                   |
| `WiredSearchBar`                                             | `wired_search_bar.dart`                  |
| `WiredSearchAnchor`                                          | `wired_search_anchor.dart`               |
| `WiredChoiceEdge`, `WiredTickSize`                           | `wired_choice_style.dart`                |
| `WiredCheckbox`                                              | `wired_checkbox.dart`                    |
| `WiredCheckboxListTile`                                      | `wired_checkbox_list_tile.dart`          |
| `WiredRadio`                                                 | `wired_radio.dart`                       |
| `WiredRadioListTile`                                         | `wired_radio_list_tile.dart`             |
| `WiredSwitch`                                                | `wired_switch.dart`                      |
| `WiredSwitchListTile`                                        | `wired_switch_list_tile.dart`            |
| `WiredSlider`                                                | `wired_slider.dart`                      |
| `WiredRangeSlider`                                           | `wired_range_slider.dart`                |
| `WiredToggle`                                                | `wired_toggle.dart`                      |
| `WiredTapTarget`, `WiredTapTargetSize`, `kWiredMinTapTarget` | `wired_tap_target.dart`                  |
| `WiredRefreshIndicator`                                      | `wired_refresh_indicator.dart`           |
| `WiredForm`                                                  | `wired_form.dart`                        |
| `WiredAutocomplete`                                          | `wired_autocomplete.dart`                |
| `WiredCupertinoTextField`                                    | `wired_cupertino_text_field.dart`        |
| `WiredCupertinoSlider`                                       | `wired_cupertino_slider.dart`            |
| `WiredCupertinoSwitch`                                       | `wired_cupertino_switch.dart`            |
| `WiredCupertinoSearchTextField`                              | `wired_cupertino_search_text_field.dart` |
| `WiredCupertinoFormSection`                                  | `wired_cupertino_form_section.dart`      |

#### Navigation (15)

| Widget                        | File                                  |
| ----------------------------- | ------------------------------------- |
| `WiredAppBar`                 | `wired_app_bar.dart`                  |
| `WiredBottomNavigationBar`    | `wired_bottom_nav.dart`               |
| `WiredNavigationBar`          | `wired_navigation_bar.dart`           |
| `WiredNavigationRail`         | `wired_navigation_rail.dart`          |
| `WiredNavigationDrawer`       | `wired_navigation_drawer.dart`        |
| `WiredTabBar`                 | `wired_tab_bar.dart`                  |
| `WiredDrawer`                 | `wired_drawer.dart`                   |
| `WiredPopupMenuButton`        | `wired_popup_menu.dart`               |
| `WiredMenuBar`                | `wired_menu_bar.dart`                 |
| `WiredCheckboxMenuButton`     | `wired_menu_bar.dart`                 |
| `WiredRadioMenuButton`        | `wired_menu_bar.dart`                 |
| `WiredAboutListTile`          | `wired_about_list_tile.dart`          |
| `WiredBottomAppBar`           | `wired_bottom_app_bar.dart`           |
| `WiredSliverAppBar`           | `wired_sliver_app_bar.dart`           |
| `WiredCupertinoNavigationBar` | `wired_cupertino_navigation_bar.dart` |
| `WiredCupertinoTabBar`        | `wired_cupertino_tab_bar.dart`        |

The navigation bar and rail take `WiredNavigationDestination` and `WiredNavigationRailDestination` items, and the `WiredNavigationDestinationLabelBehavior` and `WiredNavigationRailLabelType` enums choose which labels show.

#### Selection (13)

| Widget                           | File                                     |
| -------------------------------- | ---------------------------------------- |
| `WiredChip`                      | `wired_chip.dart`                        |
| `WiredChoiceChip`                | `wired_choice_chip.dart`                 |
| `WiredFilterChip`                | `wired_filter_chip.dart`                 |
| `WiredInputChip`                 | `wired_input_chip.dart`                  |
| `WiredCombo`                     | `wired_combo.dart`                       |
| `WiredDatePicker`                | `wired_date_picker.dart`                 |
| `WiredDateRangePickerDialog`     | `wired_date_range_picker.dart`           |
| `WiredTimePicker`                | `wired_time_picker.dart`                 |
| `WiredCalendarDatePicker`        | `wired_calendar_date_picker.dart`        |
| `WiredColorPicker`               | `wired_color_picker.dart`                |
| `WiredCupertinoPicker`           | `wired_cupertino_picker.dart`            |
| `WiredCupertinoDatePicker`       | `wired_cupertino_date_picker.dart`       |
| `WiredCupertinoSegmentedControl` | `wired_cupertino_segmented_control.dart` |
| `WiredCupertinoTimerPicker`      | `wired_cupertino_timer_picker.dart`      |

#### Feedback (15)

| Widget                            | File                                      |
| --------------------------------- | ----------------------------------------- |
| `WiredDialog`                     | `wired_dialog.dart`                       |
| `WiredSnackBarContent`            | `wired_snack_bar.dart`                    |
| `WiredTooltip`                    | `wired_tooltip.dart`                      |
| `WiredProgress`                   | `wired_progress.dart`                     |
| `WiredCircularProgress`           | `wired_circular_progress.dart`            |
| `WiredLoadingIndicator`           | `wired_loading_indicator.dart`            |
| `WiredLoadingScreen`              | `wired_loading_screen.dart`               |
| `WiredCupertinoActivityIndicator` | `wired_cupertino_activity_indicator.dart` |
| `WiredBadge`                      | `wired_badge.dart`                        |
| `WiredBottomSheet`                | `wired_bottom_sheet.dart`                 |
| `WiredAboutDialog`                | `wired_about_dialog.dart`                 |
| `WiredContextMenu`                | `wired_context_menu.dart`                 |
| `WiredAnimatedIcon`               | `wired_animated_icon.dart`                |
| `WiredMaterialBanner`             | `wired_material_banner.dart`              |
| `WiredCupertinoAlertDialog`       | `wired_cupertino_alert_dialog.dart`       |
| `WiredCupertinoActionSheet`       | `wired_cupertino_action_sheet.dart`       |

`showWiredDialog` opens a `WiredDialog`, which takes `art`, a `title`, and `actions`. `showWiredSnackBar` and `WiredSnackBarContent` take a `leading` drawing and a `color`.

#### Layout (26)

| Widget                      | File                                |
| --------------------------- | ----------------------------------- |
| `WiredCarouselView`         | `wired_carousel_view.dart`          |
| `WiredLicensePage`          | `wired_license_page.dart`           |
| `WiredCard`                 | `wired_card.dart`                   |
| `WiredDivider`              | `wired_divider.dart`                |
| `WiredListTile`             | `wired_list_tile.dart`              |
| `WiredExpansionTile`        | `wired_expansion_tile.dart`         |
| `WiredExpansionPanelList`   | `wired_expansion_panel_list.dart`   |
| `WiredExpansionPanel`       | `wired_expansion_panel_list.dart`   |
| `WiredDataTable`            | `wired_data_table.dart`             |
| `WiredPaginatedDataTable`   | `wired_paginated_data_table.dart`   |
| `WiredStepper`              | `wired_stepper.dart`                |
| `WiredCalendar`             | `wired_calendar.dart`               |
| `WiredScrollbar`            | `wired_scrollbar.dart`              |
| `WiredScaffold`             | `wired_scaffold.dart`               |
| `WiredReorderableListView`  | `wired_reorderable_list_view.dart`  |
| `WiredDismissible`          | `wired_dismissible.dart`            |
| `WiredGridTile`             | `wired_grid_tile.dart`              |
| `WiredGridTileBar`          | `wired_grid_tile.dart`              |
| `WiredMergeableMaterial`    | `wired_mergeable_material.dart`     |
| `WiredSelectableText`       | `wired_selectable_text.dart`        |
| `WiredFitText`              | `wired_fit_text.dart`               |
| `WiredGlass`                | `wired_glass.dart`                  |
| `WiredGlassVariant`         | `wired_glass.dart`                  |
| `WiredGlassGroup`           | `wired_glass.dart`                  |
| `WiredGlassStyle`           | `wired_glass.dart`                  |
| `WiredGlassTheme`           | `wired_glass.dart`                  |
| `WiredGlassInkBase`         | `wired_glass.dart`                  |
| `WiredDrawerHeader`         | `wired_drawer_header.dart`          |
| `WiredAvatar`               | `wired_avatar.dart`                 |
| `WiredPageScaffold`         | `wired_cupertino_scaffold.dart`     |
| `WiredTabScaffold`          | `wired_cupertino_scaffold.dart`     |
| `WiredCupertinoListSection` | `wired_cupertino_list_section.dart` |
| `WiredCupertinoListTile`    | `wired_cupertino_list_tile.dart`    |

#### Icons

| Export                                        | File                               |
| --------------------------------------------- | ---------------------------------- |
| `WiredIcon`, `WiredSvgIcon`                   | `wired_icon.dart`                  |
| `SkribbleIcon`                                | `skribble_icon.dart`               |
| `WiredIconFillStyle`, `wiredIconWeightFactor` | `wired_svg_icon_painter.dart`      |
| `SkribbleGlyphs`                              | `generated/skribble_glyphs.g.dart` |
| `WiredSvgIconData`                            | `wired_svg_icon_data.dart`         |
| `WiredAnimatedIcon`                           | `wired_animated_icon.dart`         |

Every icon widget takes a `weight` from 100 to 700 (falling back to `IconTheme.weight`), and scales with the theme's `strokeWidth`. `SkribbleGlyphs` holds skribble's 60 hand-drawn stroke glyphs as named constants plus `SkribbleGlyphs.all`; `WiredIcon` draws the arrows, chevrons, and outlined Material icons with them, and other common icons when no catalog is registered.

## Testing library

`package:skribble/testing.dart` checks laid-out screens for the ink's breathing room, in widget tests and with no extra dependencies:

- `crampedText(root)` — text closer than `kWiredInkPadding` to the hand-drawn shape around it, as `CrampedText` reports; `lines: true` and `icons: true` also report lines crossing text and icons crowding their shape, tagged with `CrampedInk`
- `RoughGenerationCounter` — how many times rough geometry has been generated since `RoughGenerationCounter.reset()`; cache regression tests assert it does not climb on rebuilds with equal-valued painters. `debugIconPainterGenerations` / `debugResetIconPainterCacheStats()` do the same for the icon painter cache.
- `squeezedText(root)` — paragraphs wrapped into a narrow column on a small screen

See [Testing](../guides/testing#check-the-inks-breathing-room).

## Package dependencies

The main library depends on:

| Package          | Version   | Purpose                                   |
| ---------------- | --------- | ----------------------------------------- |
| `flutter`        | SDK       | Core Flutter framework                    |
| `flutter_hooks`  | `^0.21.3` | HookWidget, useState, useEffect, etc.     |
| `path_parsing`   | `^1.1.0`  | SVG path parsing for rough icon rendering |
| `skribble_rough` | `^0.3.1`  | The pure-Dart rough engine it re-exports  |

## Companion packages

<!-- {=docsPackageCatalog} -->

| Package                                                                           | What it adds                                                                                 |
| --------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| [`skribble`](https://pub.dev/packages/skribble)                                   | The Wired widgets, `SkribbleApp`, the theme, and the Flutter painting layer. Start here.     |
| [`skribble_font_noto`](https://pub.dev/packages/skribble_font_noto)               | Plain skribble Noto, the default hand-drawn lettering                                        |
| [`skribble_font_noto_sketch`](https://pub.dev/packages/skribble_font_noto_sketch) | skribble Noto Sketch, with a bounce and alternating letters                                  |
| [`skribble_font_noto_lively`](https://pub.dev/packages/skribble_font_noto_lively) | skribble Noto Lively, the most playful Noto level                                            |
| [`skribble_font_recursive`](https://pub.dev/packages/skribble_font_recursive)     | Roughened Recursive Casual, Linear, and Mono, which follow the roughness level               |
| [`skribble_icons`](https://pub.dev/packages/skribble_icons)                       | Every icon set behind one import, with a unified lookup                                      |
| [`skribble_icons_material`](https://pub.dev/packages/skribble_icons_material)     | Flutter's Material icons as hand-drawable geometry                                           |
| [`skribble_icons_lucide`](https://pub.dev/packages/skribble_icons_lucide)         | Lucide outline icons                                                                         |
| [`skribble_icons_bxs`](https://pub.dev/packages/skribble_icons_bxs)               | Boxicons Solid icons                                                                         |
| [`skribble_icons_simple`](https://pub.dev/packages/skribble_icons_simple)         | Simple Icons brand marks                                                                     |
| [`skribble_icons_cib`](https://pub.dev/packages/skribble_icons_cib)               | CoreUI Brands marks                                                                          |
| [`skribble_emoji`](https://pub.dev/packages/skribble_emoji)                       | skribble's own hand-drawn emoji for every Unicode emoji                                      |
| [`skribble_maps`](https://pub.dev/packages/skribble_maps)                         | MapLibre maps with hand-drawn pins, routes, areas, and controls                              |
| [`skribble_charts`](https://pub.dev/packages/skribble_charts)                     | Exact OHLC data, hand-drawn financial charts, indicators, and drawing tools                  |
| [`skribble_rough`](https://pub.dev/packages/skribble_rough)                       | The pure-Dart rough engine, with SVG path output and no Flutter dependency                   |
| [`skribble_jaspr`](https://pub.dev/packages/skribble_jaspr)                       | Server-rendered hand-drawn components for Jaspr sites                                        |
| [`skribble_font_roughen`](https://pub.dev/packages/skribble_font_roughen)         | A command-line tool that roughens your own fonts                                             |
| [`skribble_emoji_gen`](https://pub.dev/packages/skribble_emoji_gen)               | The generator that compiles emoji, glyph art, and icon sets into Dart catalogs (maintainers) |
| [`skribble_lints`](https://pub.dev/packages/skribble_lints)                       | Shared lint rules, extending `very_good_analysis`                                            |

<!-- {/docsPackageCatalog} -->

### skribble_icons

```dart
// Static example: api
import 'package:skribble_icons/skribble_icons.dart';
```

| Export                                                                     | Type             | Purpose                                                      |
| -------------------------------------------------------------------------- | ---------------- | ------------------------------------------------------------ |
| `registerSkribbleIcons()`                                                  | function         | Registers the Material catalog for `WiredIcon`               |
| `lookupSkribbleIconByIdentifier()`                                         | function         | Geometry for a name, searching glyphs first, then sets       |
| `lookupSkribbleIcon()`                                                     | function         | The same, plus the `SkribbleIconSet` that matched            |
| `SkribbleIconSet`                                                          | enum             | `glyphs`, `simple`, `material`, `lucide`, `bxs`, `cib`       |
| Each set's catalog                                                         | maps and lookups | Re-exported from the individual icon packages                |
| `MaterialRoughIcons`, `LucideIcons`, `BxsIcons`, `CibIcons`, `SimpleIcons` | classes          | One constant per icon; a build keeps only the icons it names |

`WiredSvgIcon`, `WiredIcon`, and `SkribbleIcon` (from `package:skribble/skribble.dart`) inherit the theme's Gentle, Playful, or Expressive treatment. `SkribbleIcon.drawConfig` optionally overrides that treatment, including `DrawConfig.build(roughness: 0)` to draw the supplied geometry without additional wavering.

### skribble_emoji

```dart
// Static example: api
import 'package:skribble_emoji/skribble_emoji.dart';
```

| Export                                                      | Type     | Purpose                                                           |
| ----------------------------------------------------------- | -------- | ----------------------------------------------------------------- |
| `WiredEmoji` (`WiredEmoji.entry`, `WiredEmoji.art`)         | widget   | Draws one emoji, inked live with the theme pen                    |
| `WiredEmojiText`, `emojiSpans()`                            | widget   | Text with every emoji in it drawn by `WiredEmoji`                 |
| `WiredMeadowFriend`, `MeadowFriend`                         | widget   | An animal for a `WiredMeadow`, in the meadow's own ink and washes |
| `SkribbleEmoji`                                             | class    | The catalog: `all`, `lookup`, `named`, `inGroup`, `search`, tones |
| `SkribbleEmojis`, `SkribbleEmojiArt`                        | classes  | Named, tree-shakeable constants for every untoned emoji and art   |
| `EmojiEntry`, `EmojiGroup`                                  | classes  | One Unicode emoji with its name, group, subgroup, and art         |
| `EmojiSkinTone`, `EmojiVariant`                             | enums    | Fitzpatrick tones and the person, man, and woman variants         |
| `EmojiPalette`, `EmojiToken`                                | classes  | The colour roles art paints with, and what each one looks like    |
| `EmojiDrawing`, `emojiDrawingFor()`, `emojiDrawingForArt()` | class    | A prepared emoji for custom painters, with poseable named parts   |
| `emojiDrawConfig()`                                         | function | The wavering and pen emoji use under a theme at a size            |
| `EmojiArt`, `EmojiShape`, `EmojiPaint`                      | classes  | Art data, for drawing your own emoji in skribble's style          |

See [Emoji](/widgets/emoji) for live examples.

### skribble_maps

```dart
// Static example: api
import 'package:skribble_maps/skribble_maps.dart';
```

| Export                 | Type   | Purpose                                                     |
| ---------------------- | ------ | ----------------------------------------------------------- |
| `WiredMap`             | widget | MapLibre basemap with hand-drawn Flutter overlays           |
| `WiredMapController`   | class  | Camera movement, projection, and unprojection               |
| `WiredMapStyle`        | class  | Themed basemap (the default), or any MapLibre style         |
| `WiredMapMarkerLayer`  | widget | Geographic placement for a small set of Flutter widgets     |
| `WiredMapMarker`       | class  | Position, size, semantics, and interaction for one marker   |
| `WiredMapPin`          | widget | Hand-drawn pin with a large rough category icon             |
| `WiredMapPinIcon`      | enum   | Typed place, check-in, cafe, market, gallery, and user icon |
| `WiredMapFeatureLayer` | widget | Precise routes and hand-hatched polygons                    |
| `WiredMapAttribution`  | widget | Optional provider attribution badge                         |
| `WiredMapZoomControls` | widget | Accessible hand-drawn zoom controls                         |

`WiredMap` draws `WiredMapStyle.themed(theme)` unless you pass a `style`, so it follows your colourway by day and night. It enables pan and pinch zoom by default and exposes `onTap` and `onCameraChanged`. `WiredMapMarker` and `WiredMapPin` each expose `onTap` and `onLongPress` for app-owned selection, including accessibility actions. See the [maps guide](../widgets/maps.md) for gesture arbitration inside scroll views and connecting real API data.

### skribble_charts

```dart
// Static example: api
import 'package:skribble_charts/skribble_charts.dart';
```

| Export                                                                 | Purpose                                                                      |
| ---------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| `WiredFinancialChart`                                                  | Candlesticks, OHLC bars, lines, areas, latest price, crosshair, and gestures |
| `WiredChartDecimal`, `WiredChartCandle`, `WiredChartInstrument`        | Exact prices, validated OHLCV values, and display precision                  |
| `WiredChartController`, `WiredChartFeed`                               | Viewport, revision-aware history updates, and snapshot/live coordination     |
| `aggregateWiredChartCandles`                                           | UTC-aligned interval aggregation                                             |
| `WiredChartPriceTransform`, `WiredChartViewport`                       | Coordinates and linear, logarithmic, and percentage scales                   |
| `WiredSma`, `WiredEma`, `WiredBollingerBands`, `WiredRsi`, `WiredMacd` | Indicator calculations and warmup handling                                   |
| `WiredVolumePane`, `WiredIndicatorPane`, `WiredChartStyle`             | Pane layout and controlled hand-drawn appearance                             |
| `WiredChartAnnotations`, `WiredChartDrawingTool`                       | Trend lines, price lines, rectangles, notes, Fibonacci levels, and undo/redo |
| `WiredChartWorkspace`                                                  | Versioned chart settings and annotation persistence                          |

Hosts own and dispose controllers and feeds. The chart owns an annotation editor only when none is supplied. See [Charts](/widgets/charts) for the live example, numeric guarantees, and supported interactions.

### skribble_rough

```dart
// Static example: api
import 'package:skribble_rough/skribble_rough.dart';
```

The Flutter-free engine: `DrawConfig`, `Generator`, the `Filler` family, `RoughPen`, `InkStroke`, `DrawableInk`, geometry, and the op-set types. It depends only on the Dart SDK.

| Export                 | Purpose                                                                                                                               |
| ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| `opSetToSvgPath`       | One `OpSet` as an SVG `d` attribute (solid fills closed with `Z`)                                                                     |
| `RoughSvg`             | A `Drawable` split into `outline`, `sketch`, and `solid` path data, and `repeat` with `lightRepeats`; `toPathElements()`, `compact()` |
| `compactSvgPath`       | Any SVG path data rewritten in its smallest equivalent form, at a chosen precision                                                    |
| `CompactSvgInkOutline` | Writes an `InkStroke` outline as Ramer–Douglas–Peucker-simplified two-decimal SVG path data                                           |
| `RoughFillStyle`       | Named fill patterns; `filler(config)` builds the matching `Filler`                                                                    |

See [Rough engine](/core/rough-engine#scalable-svg-centrelines).

### skribble_jaspr

```dart
// Static example: api
import 'package:skribble_jaspr/skribble_jaspr.dart';
```

| Export                                 | Purpose                                                                         |
| -------------------------------------- | ------------------------------------------------------------------------------- |
| `WiredBox`, `WiredCard`, `WiredCircle` | Content wrapped in a rough rectangle or ellipse, optionally filled              |
| `WiredButton`, `WiredButtonVariant`    | A rough `<a>` or `<button>`; `primary` or `secondary`                           |
| `WiredHighlight`, `WiredHighlightKind` | Inline underline, circle, marker, strikethrough, or box around text             |
| `WiredMeadow`                          | Rolling hills with flowers behind a header, or `.hills` for a page's foot       |
| `WiredDivider`                         | A rough horizontal rule                                                         |
| `WiredGuide`                           | A brief wing beat beside the next action or a scroll-linked trail between steps |
| `WiredSketch`, `SketchPoint`           | Standalone doodles at an explicit size, with optional arrowheads                |
| `SketchLayer`                          | One shape in a `WiredSketch.layers` scene, with its own ink, fill, and wobble   |
| `skribbleGuideScript`                  | Optional browser helper that moves a butterfly between HTML targets             |
| `skribbleCss`                          | The base stylesheet: positioning, custom properties, motion, focus              |
| `SkribbleHead`, `SkribbleFonts`        | `<head>` content that inks and letters the first frame                          |
| `skribbleInlineFontScript`             | The same for a small font of your own                                           |
| `skribbleFontFaceCss`                  | An `@font-face` rule for characters outside the embedded core                   |
| `RoughFillStyle`                       | Re-exported from `skribble_rough`                                               |

Components render on the server and need no client JavaScript. See [Using skribble on Jaspr](/guides/jaspr) and [No flash on first load](/guides/first-paint).

## npm packages

The `js/` workspace publishes skribble's rough engine to npm. See [Using skribble from JavaScript](/guides/javascript).

| Package                      | Main exports                                                                                                            |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| `@skribble.dev/rough`        | `sketch`, `toSvgString`, `rough` (`canvas`, `svg`, `generator`), `drawOnCanvas`, `Generator`, `RoughPen`, `DrawableInk` |
| `@skribble.dev/rough/theme`  | `skribbleTheme`, `skribblePalette`, `mixColors`: skribble's colourways and pens for drawings of your own                |
| `@skribble.dev/rough/font`   | `skribbleFontHead`, `skribbleFontHeadTags`, `skribbleFontStack`, `skribbleFontFaceCss`                                  |
| `@skribble.dev/react`        | `Sketch`, `useSketch`, `skribbleTheme`, `SkribbleFonts`, `skribbleFontStack`                                            |
| `@skribble.dev/react-native` | `Sketch`, `useSketch`, `skribbleTheme`                                                                                  |
| `@skribble.dev/vue`          | `Sketch`, `useSketch`, `skribbleTheme`, `skribbleFontHeadTags`, `skribbleFontHead`, `skribbleFontStack`                 |
| `@skribble.dev/svelte`       | `Sketch`, `sketch`, `skribbleTheme`, `SkribbleFonts`, `skribbleFontStack`                                               |

## Rust crates

The `rust/` workspace ports the rough engine to Rust (`skribble_rough`) and builds `skribble_core` on it: colourways, component ink, scribbles, spring meadows, charts, and maps with no UI framework. See [skribble for Rust](/guides/rust). leptoskit's [`leptoskit_skribble`](https://github.com/openbudgetfun/skribble/tree/main/rust/leptoskit) crate turns them into leptoskit components; see [Using skribble with leptoskit](/guides/leptoskit).

| Crate            | Main exports                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `skribble_rough` | `sketch`, `Shape`, `SketchOptions`, `Generator`, `DrawConfig`, `Filler`, `FillStyle`, `RoughPen`, `DrawableInk`, `InkStroke`, `RoughSvgPaths`                                                                                                                                                                                                                                                                                                                 |
| `skribble_core`  | `Theme`, `Palette`, `Tone`, `colorway` (`Rgba`, `Colorway`, `Appearance`, `swatch`), `components`, `Ink`, `InkDrawing`, `Scribble`, `charts` (`CandlestickChart`, `LineChart`, `BarChart`, `ChartTheme`, `AxisTick`, `indicators`), `maps` (`Camera`, `CameraGesture`, `LatLng`, `MapFeature`, `Basemap`, `MapStyle`, `PinCategory`), `icons` (`Icon`, `IconPath`; `icons::lucide` behind the `icons-lucide` feature), `web_font` (`head_html`, `FONT_STACK`) |

`skribble_core`'s `InkFill` has `style`, `tone`, and `weight` fields. `weight` is how wide a sketched fill's lines are, as a share of the theme's pen: `Ink::filled` sets three quarters, and `Ink::sketched(weight)` changes it, as `components::card()` does to hatch with the full pen. Code that writes an `InkFill` literal sets all three fields, and a pattern that destructures it names `weight` or ends in `..`. `leptoskit_skribble` re-exports `skribble_core`, so upgrade the two crates together.

## API documentation

Full dartdoc API reference is available at:

- [pub.dev/documentation/skribble/latest/](https://pub.dev/documentation/skribble/latest/)

## Hand-drawn quality additions

- `WiredThemeData.inkExtent`: pen-and-wobble space for dividers; default `strokeWidth` is `kWiredStrokeWidth` (2) and `roughness` is 1.1.
- `WiredSvgPrimitive.path(clipPaths: ...)`: SVG clipping paths in primitive coordinates; source colors support optional alpha.
- `skribble_font_roughen` exports `VisualDiff` and `DiffResult` for HTML specimens and outline-change statistics; these are not pixel comparisons.

SVG path primitives also accept `strokeDashArray`, `strokeDashOffset`, `strokeCap`, `strokeJoin`, and `strokeMiterLimit`. `buildStrokePath()` expands dashes in source coordinates before display scaling; fill geometry remains unchanged.

### Roughness presets

`WiredRoughness.gentle`, `.playful`, and `.expressive` are public exports. Pass a level through `WiredThemeData(roughnessLevel: ...)` or `copyWith(roughnessLevel: ...)` to coordinate the font, pen, and drawing defaults; `WiredThemeData(pen: ...)` overrides only the pen. `WiredThemeData.fontPackage` resolves bundled families for standalone text styles. Explicit font and geometry overrides remain supported. `DrawConfig.lineWobble` selects the local wandering strength, with zero restoring gently bowed edges.

## Ink motion

- [`WiredGuide.butterfly`](../widgets/flourishes#guide-the-next-step) tracks a vertical position from 0 to 1, including mid-flight changes.
- `WiredThemeData.accentLike(color)`: the theme's own colour nearest in hue, for drawings that need [a yellow sun or a green leaf](../core/theme-system#paint-by-hue) in any colourway.
- `WiredThemeData.choiceEdge` and `tickSize`: the [edge and tick](../widgets/inputs#edges-and-ticks) of every checkbox and radio.
- `WiredThemeData.surfaceStrokeWidth` and `controlStrokeWidth` scale with `strokeWidth` for Notebook surfaces and controls.

- `WiredDraw`: opt-in, one-time drawing entrance.
- `WiredDrawTransition`: inherited pen progress from any `Animation<double>`.
- `WiredMotion`: cascading decorative motion opt-out.
- `WiredThemeData.motionEnabled`: app-level ink motion preference.
- `RoughDrawing`: prepared geometry with measured reveal and pen pressure.
- `WiredPainterBase.prepare`: optional animation support for custom painters.
- `WiredEntrance`: a spring entrance that lifts, fades, and settles its child while its ink draws on; `WiredEntrance.staggered(index: i, ...)` offsets lazily built list items.
- `WiredCascade`: a column or row whose children spring in one after another.
- `WiredBoil`: redraws its subtree's seeded ink a few times a second, like hand-drawn animation.
- `WiredCurves` (`springy`, `snappy`, `bouncy`, `pen`) and `WiredSpringCurve`: motion curves that overshoot and settle exactly on 1.
- `WiredMeadow` and `WiredMeadowLandmark`: a hand-drawn spring meadow that grows in once and sways when a pointer brushes past, with a burst of petals for a tap, for a header, an empty state, or the foot of a page, and a cottage, windmill, or other landmark to put in it. See [Flourishes](../widgets/flourishes#set-a-scene).
- `WiredHighlight` and `WiredHighlightStyle`: a marker swipe or underline that draws itself on behind a phrase.

See [Ink motion](../core/motion) for examples and supported components.

## Selection and interaction ink

- `WiredSelectionArea` enables selection across participating Flutter text widgets, with Wired handles and localized Copy and Select all controls. See [Text selection](/core/selection).
- `WiredInkInteraction` configures `none`, `pressure`, or `redraw` feedback through `WiredThemeData.inkInteraction` or a button override. See [Ink motion](/core/motion).
- `WiredThemeData()` and `skribbleFontFamily` now use Playful. Select `WiredRoughness.expressive` explicitly to retain the stronger former default.

### Constructor conveniences

- `WiredRangeSlider.between` accepts numeric `start` and `end` values.
- `WiredCombo.options` accepts a map of values to label widgets.
- `WiredCupertinoTabBar.destinations` accepts `WiredBottomNavItem` values.
- `WiredAnimatedIcon.menuClose` selects Flutter's menu-to-close compatibility morph.

These constructors preserve the original constructors and avoid requiring Material types at these call sites. No new exports are required.

## Typeface and brand choices

`WiredLogo` draws the skribble logo, the inked brackets: a smiling face in square brackets over a marker-filled face with rosy cheeks (`faceColor`, `cheekColor`). `WiredDoodle` adds seeded butterflies, hearts, smiles, flowers, sparkles, scribbles, and leaves through `WiredDoodleKind`. `WiredPalette` holds the design kit's colours, including the vivid washes (`sunshine`, `tomato`, `tangerine`, `sky`, `aqua`, `mint`, `lime`, `bubblegum`, `grape`, `cobalt`). `WiredColorway` (`sunny`, `berry`, `ocean`, `citrus`, `quiet`) and `WiredThemeData.colorway(...)` build a light or dark theme from one of them; `WiredThemeData.cuddly()` is the sunny colourway. Themes carry `accentColor` and `accents`, with `accentAt(index)`, `onColor(wash)`, `onMarkerColor`, `onAccentColor`, and `inkOn(wash)` keeping labels at 4.5:1 contrast. See [Vivid and alive](/guides/vivid-design). See [Flourishes and logo](/widgets/flourishes).

`WiredFont` selects bundled Casual, Sans Linear, or Mono typography, with dedicated upright and italic weights 300–900. `WiredFont.variableFamilyFor` resolves a shared variable font for each roughness level; use `FontVariation` values for continuous weight, casualness, monospace, and slant, plus cursive letterform selection. `WiredThemeData.font` defaults to `WiredFont.noto`; the Recursive values follow the inherited roughness, and `fontFamily` remains the explicit string override. `WiredFont.noto`, `noto`, and `notoLively` select the fixed-level skribble Noto families. `skribbleFontFamily` is `'SkribbleNoto'`, registered by `skribble_font_noto`. `WiredFont.package` and `WiredFont.packageFor(family)` name the package whose pubspec registers a family (null for the Recursive families, which the app declares from `skribble_font_recursive` under their plain names), `WiredFont.assetPackage` and `WiredFont.assetPackageFor(family)` name the package that ships the font files, `WiredFont.recursiveFonts` and `WiredFont.notoFonts` group the values, and `WiredThemeData.fontPackage` resolves through `packageFor`. `skribble_font_recursive` exports `skribbleRecursiveFaces`, `selectRecursiveFaces`, and `recursivePubspecFonts` (with `RecursiveFace`, `RecursiveFont`, and `RecursiveLevel`) for the pubspec entries its `pubspec_fonts` command prints. `WiredBrandIcon` exposes curated Simple Icons vector artwork through `.data` for `WiredSvgIcon`.

### Map location indicators

`package:skribble_maps/skribble_maps.dart` exports `WiredMapLocation` for a standalone current-location dot, `WiredMapLocationLayer` for geographic placement inside `WiredMap`, and `WiredMapHeadingStyle` for translucent wash, hatching, or combined facing indicators. See [Maps](../widgets/maps.md).

## Loading states

`WiredLoader` offers `orbit`, `dots`, `bars`, `ripple`, `flower`, `scribble`, and `mark` rhythms through `WiredLoaderStyle`. It accepts a caller-owned phase animation or runs its own clock. `WiredLoadingScreen` fills the viewport with themed paper, centers one loader, and announces an optional status message as a live region. `WiredSkeleton` draws softly pulsing pencil placeholders. `WiredSkeletonOverlay` preserves a child's measured layout and mounted state while excluding its input, focus, semantics, and tickers. See [Loading and skeletons](/widgets/loading) for the live gallery and motion policies.
