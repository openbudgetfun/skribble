import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_charts/skribble_charts.dart';

import '../example/example.dart';

void main() {
  testWidgets('the package example draws a run of candles, then a line', (
    tester,
  ) async {
    await tester.pumpWidget(const SkribbleApp(home: ChartExample()));
    await tester.pump(const Duration(seconds: 1));

    WiredFinancialChart chart() =>
        tester.widget(find.byType(WiredFinancialChart));
    expect(chart().controller.candles, hasLength(60));
    expect(chart().series, WiredPriceSeries.candlesticks);

    await tester.tap(find.text('Line'));
    await tester.pump(const Duration(seconds: 1));
    expect(chart().series, WiredPriceSeries.line);
    expect(tester.takeException(), isNull);
  });
}
