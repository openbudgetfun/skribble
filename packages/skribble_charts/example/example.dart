import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_charts/skribble_charts.dart';

/// Draws sixty illustrative candles, their average, and their volume.
void main() => runApp(
  SkribbleApp(
    title: 'Price chart',
    wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
    darkWiredTheme: WiredThemeData.colorway(
      WiredColorway.sunny,
      brightness: Brightness.dark,
    ),
    home: const ChartExample(),
  ),
);

/// A price, its change, and a chart to drag, pinch, and tap.
class ChartExample extends HookWidget {
  /// Creates the example screen.
  const ChartExample({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final series = useState(WiredPriceSeries.candlesticks);
    // The app owns the controller, so it also disposes it.
    final controller = useMemoized(
      () => WiredChartController(
        instrument: WiredChartInstrument(id: 'SOL / USDC', volumeDecimals: 0),
        candles: _illustrativeCandles(60),
        visibleCount: 36,
      ),
    );
    useEffect(() => controller.dispose, [controller]);

    return WiredScaffold(
      appBar: const WiredAppBar(title: Text('SOL / USDC')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                WiredHighlight(
                  color: theme.markerColor,
                  child: Text(
                    '${controller.candles.last.close}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    for (final (label, value) in const [
                      ('Candles', WiredPriceSeries.candlesticks),
                      ('Line', WiredPriceSeries.line),
                    ])
                      WiredChoiceChip(
                        label: Text(label),
                        selected: series.value == value,
                        onSelected: (_) => series.value = value,
                      ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: WiredFinancialChart(
                controller: controller,
                series: series.value,
                overlays: const [WiredSma(period: 9)],
                panes: const [WiredVolumePane()],
                semanticLabel: 'Illustrative SOL price in USDC',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Made-up prices that wander upwards. Parse real ones from the exact strings
/// your data source sends, as in `WiredChartDecimal.parse('142.98')`.
List<WiredChartCandle> _illustrativeCandles(int count) {
  int cents(int i) =>
      (14200 + i * 4 + 150 * math.sin(i / 7) + 70 * math.sin(i / 1.9)).round();
  WiredChartDecimal price(int cents) =>
      WiredChartDecimal(BigInt.from(cents), 2);

  return [
    for (var i = 0; i < count; i++)
      WiredChartCandle(
        time: DateTime.utc(2026, 9, 10, 9).add(Duration(minutes: 5 * i)),
        open: price(cents(i)),
        high: price(math.max(cents(i), cents(i + 1)) + 12 + i * 7 % 19),
        low: price(math.min(cents(i), cents(i + 1)) - 10 - i * 5 % 17),
        close: price(cents(i + 1)),
        volume: WiredChartDecimal.fromInt(
          400 + (cents(i + 1) - cents(i)).abs() * 9 + i * 37 % 160,
        ),
      ),
  ];
}
