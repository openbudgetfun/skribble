---
skribble: minor
---

# Give each meadow a landmark of its own

`WiredMeadow` can hold a cottage, a windmill, a pond, a picket fence, a signposted path, a hot-air balloon, a market stall, or a stand of pines: pass a `WiredMeadowLandmark` as `landmark`, and move it with `landmarkPosition`. Each is drawn in the theme's washes with the scene's own pen, grows in with the flowers, mirrors in right-to-left layouts, and stays clear of the words. Flowers, trees, and clouds leave it room.

- The sun always shows at least half its face, where a far hill used to hide most of it, and a meadow's frame no longer changes its wobble each time the meadow is resized.
- Badges fill with the first of the theme's accents, bubblegum in sunny, instead of `accentColor`, so tomato marks only the primary action. That covers `WiredBadge` and the badges of navigation bars and rails. Pass `backgroundColor: theme.accentColor` to keep the old fill.
- A `WiredRadioListTile` keeps the same gap between its control and its label as the other list tiles.
- The frame of a `WiredForm` is inked like an idle field, so it shows on a coloured panel.
