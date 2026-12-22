---
skribble: minor
---

# Make every widget feel like a spring day

A design council of five reviewers scored skribble round after round, and this is what they asked for.

- `WiredMeadow` draws hills, flowers, and a rising sun in the colourway's washes. At night they turn to a moon and fireflies. Give it a `child` to write in its sky, or `sky: false` to let it grow along the foot of a page.
- Idle controls are white paper. Buttons, chips, fields, unchecked boxes, radios, switches, and steppers fill with `fillColor`, so they stand off a tinted page.
- One marker pill, `kWiredMarkerPill` (60 by 36), marks the selected icon in every navigation bar and rail.
- Night tints mix 24% of a wash instead of 14%. Sunshine becomes a dusky indigo and tangerine a coral plum, and coloured cards keep a light rim.
- Buttons are 44 pixels tall (`kWiredButtonHeight`) and chips 40 (`kWiredChipHeight`).
- `WiredCalendarDatePicker` draws its own month and year grids, and `WiredCupertinoDatePicker` lays out its own wheels, so neither wraps the platform's date picker any more. Menus open on rounded paper.
- `WiredThemeData.secondaryTextColor` writes captions and `idleLabelColor` the labels of unpicked chips and segments. `inkOn` keeps captions at 5:1 and errors red on any wash.
- `SkribbleGlyphs` has 60 drawings instead of 51, and `WiredIcon` uses its line drawings for arrows, chevrons, and outlined icons.
- New options: `WiredAppBar.contentWidth`, `WiredNavigationRail.showDivider`, `WiredTextArea.label`, and `WiredCupertinoTabBar` at 74 pixels by default.
- `crampedText` skips pages an `IndexedStack` or `Offstage` hides, and lets a pill's limit grow with the text scale.
