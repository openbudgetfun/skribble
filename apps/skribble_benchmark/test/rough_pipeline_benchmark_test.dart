import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/testing.dart';

/// Benchmark and regression gate for rough widget rebuilding and `WiredBoil`
/// frame cycling.
///
/// Run with:
///   flutter test apps/skribble_benchmark/test/rough_pipeline_benchmark_test.dart
void main() {
  testWidgets('rebuilding decorated controls generates zero new rough shapes', (
    tester,
  ) async {
    Widget buildScreen(int tick) => WiredMaterialApp(
      wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
      home: WiredScaffold(
        body: Column(
          children: [
            Row(
              children: [
                WiredFilledButton(
                  seed: 4101,
                  onPressed: () {},
                  child: Text('Save $tick'),
                ),
                WiredElevatedButton(
                  seed: 4102,
                  onPressed: () {},
                  child: const Text('Elevated'),
                ),
                WiredOutlinedButton(
                  seed: 4103,
                  onPressed: () {},
                  child: const Text('Outline'),
                ),
              ],
            ),
            SizedBox(
              width: 300,
              height: 130,
              child: WiredCard(
                seed: 4104,
                fill: true,
                child: Text('Tick $tick'),
              ),
            ),
            const SizedBox(
              width: 300,
              height: 64,
              child: WiredGlass(child: Text('Glass')),
            ),
          ],
        ),
      ),
    );

    await tester.pumpWidget(buildScreen(0));
    await tester.pumpAndSettle();

    // Measure steady-state parent rebuilds (e.g. counter/state updates).
    RoughGenerationCounter.reset();
    final sw = Stopwatch()..start();
    const cycles = 40;
    for (var i = 1; i <= cycles; i++) {
      await tester.pumpWidget(buildScreen(0));
      tester.allRenderObjects.whereType<RenderCustomPaint>().forEach(
        (r) => r.markNeedsPaint(),
      );
      await tester.pump();
    }
    sw.stop();

    debugPrint(
      'Steady rebuild + repaint (5 rough widgets, $cycles cycles): '
      '${(sw.elapsedMicroseconds / cycles).toStringAsFixed(0)} us/cycle, '
      'generations=${RoughGenerationCounter.generations}',
    );
    expect(
      RoughGenerationCounter.generations,
      0,
      reason: 'rebuilding and repainting unchanged controls must reuse caches',
    );
  });

  testWidgets('WiredBoil reaches zero steady-state rough generations', (
    tester,
  ) async {
    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
        home: const WiredScaffold(
          body: Center(
            child: WiredBoil(
              framesPerSecond: 10,
              child: SizedBox(
                width: 240,
                height: 100,
                child: WiredCard(seed: 4201, child: Text('Boiling')),
              ),
            ),
          ),
        ),
      ),
    );

    // Warm through all 3 boil drawings (0, 100ms, 200ms).
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    RoughGenerationCounter.reset();
    final sw = Stopwatch()..start();
    const ticks = 30;
    for (var i = 0; i < ticks; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    sw.stop();

    debugPrint(
      'WiredBoil steady cycling ($ticks ticks, 3 drawings): '
      '${(sw.elapsedMicroseconds / ticks).toStringAsFixed(0)} us/tick, '
      'generations=${RoughGenerationCounter.generations}',
    );
    expect(
      RoughGenerationCounter.generations,
      0,
      reason: 'WiredBoil must recycle its prepared drawings without regen',
    );
  });
}
