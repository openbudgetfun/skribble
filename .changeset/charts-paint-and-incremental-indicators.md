---
skribble_charts: minor
---

# Speed up skribble_charts paint and incremental live-tick updates

- **O(1) persistent snapshots & incremental indicators**: Backed `WiredChartController` with an immutable chunked `ChartCandleSnapshot` so trailing live corrections share the finalized prefix in O(1) without copying history, and weakly cached finalized prefix state for `WiredSma`, `WiredEma`, `WiredRsi`, `WiredMacd`, and `WiredBollingerBands` (48.7× faster live updates on 20,000 candles).
- **Fast decimals & direct double mapping**: Cached `WiredChartDecimal.toDouble()` lazily with cached powers-of-ten tables and added `WiredChartPriceTransform.yForDouble(double)` to eliminate per-vertex decimal parsing on overlay indicators.
- **Batched rendering & label caching**: Replaced per-candle `HachureFiller` hatching with single-path closed-form `-45°` hatching, batched candlestick/bar/volume/histogram drawing with reused `Paint`s, and added bounded LRU caching for laid-out chart labels (5.5×–7.0× faster frame painting).
