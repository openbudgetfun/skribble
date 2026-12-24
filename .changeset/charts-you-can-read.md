---
skribble_charts: minor
skribble_core: minor
leptoskit_skribble: minor
---

# Draw charts you can read at a glance

A `WiredFinancialChart` with no `style` now draws in your skribble theme, by day and by night, and its axes count in round numbers. A dashed line and a slip on the price axis mark the last close.

- `WiredFinancialChart.style` is now nullable and used to default to a light paper palette. Pass `const WiredChartStyle()` to keep that palette. Code that reads `chart.style` needs a null check.
- `showLatestPrice` marks the last close, and is on by default. Pass `false` to leave it off.
- Prices stand at round values and times at whole minutes, hours, days, or Mondays. Dates read `10 Sep` instead of `10/09`.
- The price line and OHLC bars are bolder, and areas, Bollinger Bands, marked rectangles, and Fibonacci levels are coloured in under the grid.
- `WiredChartStyle.marker` is the highlighter behind a picked price and time, drawing labels, trend lines, and price levels. `fromTheme` takes the theme's `markerColor`.
- Notes, areas, trend lines, and Fibonacci percentages put their labels where they cover the fewest candles.
- A chart with no candles shows a small drawing over "No market data", without a grid of invented prices.
- Each overlay or pane now takes one colour of `indicatorColors` for all of its lines, and overlays are named in the top corner of the chart. A key of your own for them is no longer needed.
- A chart focused with the keyboard shows skribble's focus ring inside its edge.

Charts in Rust are ruled at round values too, where they used to be ruled at quarters of their height:

- `WiredCandlestickChart` writes its prices and marks the last close with `show_prices`, and `WiredLineChart` and `WiredBarChart` write their values with `show_values`. All three are off by default.
- In `skribble_core`, `price_ticks`, `value_ticks`, and `latest_price` return an `AxisTick` for each number to write. `CandlestickChart` has a new `show_latest_price` field, so add it, or `..CandlestickChart::new(candles)`, where you name every field.
- OHLC bars and lines are bolder, and the paper between Bollinger Bands is tinted.
