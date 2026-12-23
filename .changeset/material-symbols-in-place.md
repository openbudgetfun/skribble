---
skribble_icons_material: patch
skribble: patch
---

# Draw 44 Material icons in place

`add_call`, `edit_document`, `sunny`, `snowing`, `motorcycle`, `eco`, and the other icons that Flutter takes from Material Symbols were drawn a whole icon above where they belong, over whatever was there. They now sit in their own box like the rest. The icon generator moves any drawing whose `viewBox` doesn't start at zero, so your own sets are drawn in place too.
