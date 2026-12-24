<!-- Shared text for the npm packages in js/: their READMEs and the JavaScript
     guide on the docs site. Edit it here, then run `mdt update`. -->

<!-- {@npmThemeIntro} -->

`skribbleTheme()` gives a drawing the same colours as skribble's Flutter widgets: white paper and indigo ink, or an indigo night with `appearance: "dark"`. Pick one of five colourways with `colorway`: `"sunny"` (the default), `"berry"`, `"ocean"`, `"citrus"`, or the muted `"quiet"`.

<!-- {/npmThemeIntro} -->

<!-- {@npmThemeTable} -->

| From the theme               | Use it for                                                                                |
| ---------------------------- | ----------------------------------------------------------------------------------------- |
| `paper`, `ink`, `mutedInk`   | The page, its text and outlines, and secondary text                                       |
| `accentAt(i)`                | A colour each for cards, chips, tags, and chart series                                    |
| `tintAt(i)`, `tint(colour)`  | A soft wash behind a page section, a panel, or a banner                                   |
| `marker`, `accent`, `active` | What is selected, the one loud action, and what is switched on                            |
| `onColor(colour)`            | The label or icon that reads on a colour                                                  |
| `surface(wash)`, `control()` | Sketch options for a card, and for an idle field or secondary button                      |
| `action(wash)`               | Sketch options for the loud button, in `accent` unless you pass a colour such as `active` |
| `radii`                      | Corner radii: `button`, `card`, `input`, `checkbox`, and `box`                            |

<!-- {/npmThemeTable} -->

<!-- {@npmThemeComponents} -->

Spread `theme.surface(wash)`, `theme.control()`, or `theme.action()` over a sketch to ink and fill it as skribble does a card, a field, or its one loud button. The table of colours is in the [`@skribble.dev/rough` README](https://github.com/openbudgetfun/skribble/tree/main/js/rough#skribbles-colours).

<!-- {/npmThemeComponents} -->
