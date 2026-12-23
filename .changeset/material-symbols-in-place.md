---
skribble_icons_material: patch
skribble: patch
---

# Draw 44 Material icons in place

`add_call`, `edit_document`, `sunny`, `snowing`, `motorcycle`, `eco`, and the other icons that Flutter takes from Material Symbols were drawn a whole icon above where they belong, over whatever was there. They now sit in their own box like the rest. The icon generator moves any drawing whose `viewBox` doesn't start at zero, so your own sets are drawn in place too.

The pen for an icon's outline and fill no longer depends on the size of its `viewBox`. `WiredIcon` and `WiredSvgIcon` draw a 960-unit icon with the same line as a 24-unit one, where the line used to be too fine to see. The CoreUI brand icons, on a 32-unit grid, get a slightly stronger line that matches the other sets.
