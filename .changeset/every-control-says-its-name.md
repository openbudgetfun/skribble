---
skribble: minor
---

# Say every control's name once, and let the keyboard reach all of them

A new test presses, measures, and tabs through 38 kinds of control and six kinds of text field. These changed to pass it:

- **Screen readers hear one control where they used to hear two.** `WiredListTile`, `WiredCupertinoListTile`, `WiredExpansionTile`, `WiredExpansionPanelList`, `WiredCarouselView`, `WiredGridTile`, `WiredAboutListTile`, and `WiredUserAccountsDrawerHeader` were announced as a named button with a nameless one inside. `WiredCheckboxListTile`, `WiredRadioListTile`, and `WiredSwitchListTile` are now one control with its name and its state.
- **Text fields know their labels.** `WiredTextArea`'s `labelText` and `WiredCupertinoSearchTextField`'s `semanticLabel` used to sit beside the field instead of naming it.
- **The keyboard reaches menu bars and calendars.** `WiredMenuBar` and the days of `WiredCalendar` are each one stop for the Tab key, and the arrow keys move inside. The menu key and Shift+F10 open a `WiredContextMenu`.
- **Taps land where the ink is.** `WiredSearchBar` and `WiredCupertinoSearchTextField` start typing wherever you tap them, not only on their line of text. Tabs answer down to the bottom of the bar, and colour swatches answer in the gaps between them.
- **Nothing is too small for a finger.** `WiredFloatingActionButton.small` is still drawn 40 pixels wide but takes 48 in a layout; pass the new `tapTargetSize: WiredTapTargetSize.shrinkWrap` for the old size. Segmented controls, `WiredCupertinoSlider`, `WiredCupertinoSearchTextField`, and a tappable `WiredStepper`'s last step are at least 44 pixels tall.
- **`WiredCupertinoTextField` answers like every other field**, with a ring while you write, a splash of colour under the mouse, and no fill when it is switched off, where it used to fade. `WiredCupertinoSearchTextField` has `WiredSearchBar`'s magnifier, text size, and room at the ends.

If your tests look for a row by its `semanticLabel` and its title together, look for the label alone: it now replaces the title and subtitle.
