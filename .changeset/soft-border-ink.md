---
skribble: minor
---

# Soften outlines so focus and selection stand out

Card outlines pick up the colour of their wash. Dividers, app bar lines and disabled outlines use quiet ink. Idle controls use a stronger outline, and focus rings and selected chips keep full ink.

Use `theme.copyWith(softenBorders: false)` to restore uniform outlines. Setting `borderColor` also turns softening off unless you pass `softenBorders: true`.
