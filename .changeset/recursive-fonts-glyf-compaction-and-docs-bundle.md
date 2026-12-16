---
skribble_font_roughen: patch
skribble_font_recursive: patch
---

# Compact TrueType glyf outlines in Recursive fonts and tree-shake docs icons

`TrueTypeFont` now encodes simple glyph coordinates losslessly with OpenType short-vector deltas, repeated-coordinate flags, and run-length-encoded flag runs, shrinking static Recursive faces by ~33% (saving 16.6 MB uncompressed and 3 MiB compressed across `skribble_font_recursive` with zero pixel changes). The documentation site also registers only the Material icons its live examples and map demos render, tree-shaking the rest of the 8,600+ icon catalog from its deferred web bundle.
