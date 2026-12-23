---
skribble: minor
---

# Make every widget feel like a spring day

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
