---
skribble_charts: minor
---

Speed up `skribble_charts` live updates and frame painting with O(1) persistent trailing-bar snapshots, incremental prefix-cached indicators (`WiredSma`, `WiredEma`, `WiredRsi`, `WiredMacd`, `WiredBollingerBands`), lazy cached decimal doubles and `WiredChartPriceTransform.yForDouble`, LRU label layout caching, and single-path batched candlestick, volume, histogram, and hand-drawn hatching rendering.
