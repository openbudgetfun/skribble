---
skribble: patch
skribble_icons: minor
skribble_icons_material: minor
skribble_icons_simple: patch
skribble_icons_cib: patch
skribble_icons_lucide: patch
skribble_icons_bxs: patch
skribble_emoji_gen: minor
skribble_core: patch
---

# Compact Iconify icon catalogs and add tree-shakeable MaterialRoughIcons

- **Iconify catalog compaction (`skribble_emoji_gen`, `skribble_icons_{simple,cib,lucide,bxs}`, `skribble_core`)**: Added `minBendLength` to `SvgTransform.path` / `extractShapesFromMarkup` so micro-edges shorter than 2 units stay straight lines instead of inflating into 3-decimal cubics, compacted all generated Iconify SVG paths with `compactSvgPath`, and omitted redundant default `fillRule: WiredSvgFillRule.nonZero`. Compressed pub archive sizes dropped by 1.9–3.3× (`skribble_icons_simple` 3.00 → 1.00 MiB, `skribble_icons_cib` 1.00 → 0.30 MiB, `skribble_icons_lucide` 0.33 → 0.17 MiB, `skribble_icons_bxs` 0.18 → 0.08 MiB), and `rust/core/src/icons/lucide.rs` shrank from 1.8 MB to 1.1 MB.
- **Tree-shakeable `MaterialRoughIcons` (`skribble_icons_material`, `skribble_icons`, `skribble` generator)**: Emitted `abstract final class MaterialRoughIcons` with named `static const WiredSvgIconData` entries (including legacy aliases) mirroring Flutter's `Icons`, backed by `kMaterialRoughIcons`, cutting a single-icon release web build from 3.74 MB (1,186 KB gz) to 1.26 MB (420 KB gz). Removed unused `material.dart`/`cupertino.dart` imports from `skribble_icons_material.dart`.
- **Example app & size budgets**: Migrated `apps/skribble_example` off `registerSkribbleIcons()` to `SkribbleGlyphs` + `MaterialRoughIcons.notes`, and tightened compressed package-size budgets for all icon catalog packages in `scripts/package_size_budgets.txt`.
