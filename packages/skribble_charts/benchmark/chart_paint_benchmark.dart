import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart' show WiredColorway, WiredThemeData;
import 'package:skribble_charts/src/chart_data.dart';
import 'package:skribble_charts/src/chart_geometry.dart';
import 'package:skribble_charts/src/chart_indicators.dart';
import 'package:skribble_charts/src/chart_painter.dart';
import 'package:skribble_charts/src/chart_theme.dart';

const _measuredFrames = int.fromEnvironment(
  'chartPaintBenchmarkFrames',
  defaultValue: 60,
);
const _warmupFrames = 5;
final _epoch = DateTime.utc(2026, 9, 10, 12);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    const fontPath = 'lib/fonts/SkribbleMonoGentle-Regular.ttf';
    final packageFont = File('../skribble_font_recursive/$fontPath');
    final font = packageFont.existsSync()
        ? packageFont
        : File('packages/skribble_font_recursive/$fontPath');
    final loader = FontLoader('ChartBenchmarkFont')
      ..addFont(font.readAsBytes().then(ByteData.sublistView));
    await loader.load();
  });

  test('hand-drawn candlestick paint with overlays, volume, and RSI', () async {
    final candles = List<WiredChartCandle>.unmodifiable(
      List.generate(400, _candle),
    );
    final lightStyle = WiredChartStyle.fromTheme(
      WiredThemeData.colorway(WiredColorway.sunny),
    );
    final darkStyle = WiredChartStyle.fromTheme(
      WiredThemeData.colorway(WiredColorway.sunny, brightness: Brightness.dark),
    );

    final lightScene = _scene(candles, style: lightStyle);
    final darkScene = _scene(candles, style: darkStyle);
    final crispScene = _scene(
      candles,
      style: WiredChartStyle.fromTheme(
        WiredThemeData.colorway(WiredColorway.sunny),
        handDrawn: false,
      ),
    );

    final capturePrefix = Platform.environment['CHART_CAPTURE_PREFIX'];
    if (capturePrefix != null && capturePrefix.isNotEmpty) {
      await _writePng(
        lightScene,
        '../../.screenshots/$capturePrefix-light.png',
      );
      await _writePng(darkScene, '../../.screenshots/$capturePrefix-dark.png');
    }

    _benchmarkPaint('paintHandDrawn120', lightScene);
    _benchmarkPaint('paintCrisp120', crispScene);
  });
}

void _benchmarkPaint(String operation, ChartScene scene) {
  final painter = ChartPainter(scene);

  for (var i = 0; i < _warmupFrames; i++) {
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), scene.size);
    recorder.endRecording().dispose();
  }

  final stopwatch = Stopwatch()..start();
  for (var i = 0; i < _measuredFrames; i++) {
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), scene.size);
    recorder.endRecording().dispose();
  }
  stopwatch.stop();

  // Keep output machine-readable enough to compare local runs.
  // Run: flutter test benchmark/chart_paint_benchmark.dart
  // ignore: avoid_print
  print({
    'operation': operation,
    'visibleCandles': scene.end - scene.start,
    'frames': _measuredFrames,
    'elapsedMilliseconds': stopwatch.elapsedMilliseconds,
    'microsecondsPerFrame': stopwatch.elapsedMicroseconds / _measuredFrames,
  });
}

Future<void> _writePng(ChartScene scene, String path) async {
  final recorder = ui.PictureRecorder();
  ChartPainter(scene).paint(Canvas(recorder), scene.size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    scene.size.width.toInt(),
    scene.size.height.toInt(),
  );
  picture.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(data!.buffer.asUint8List());
}

ChartScene _scene(
  List<WiredChartCandle> candles, {
  required WiredChartStyle style,
}) => ChartScene(
  candles: candles,
  instrument: WiredChartInstrument(id: 'SOL/USDC'),
  firstVisible: candles.length - 120,
  visibleCount: 120,
  size: const Size(960, 640),
  series: WiredPriceSeries.candlesticks,
  scale: WiredChartPriceScale.linear,
  style: style,
  overlays: const [
    WiredSma(),
    WiredEma(period: 12),
    WiredBollingerBands(),
  ],
  panes: const [
    WiredVolumePane(),
    WiredIndicatorPane(indicator: WiredRsi()),
    WiredIndicatorPane(indicator: WiredMacd()),
  ],
  textStyle: const TextStyle(fontFamily: 'ChartBenchmarkFont', fontSize: 11),
);

WiredChartCandle _candle(int index) {
  final base = 142.0 + index * 0.08 + math.sin(index * 0.35) * 4.5;
  final delta = math.cos(index * 0.9) * 1.8;
  final open = WiredChartDecimal.parse(base.toStringAsFixed(3));
  final close = WiredChartDecimal.parse((base + delta).toStringAsFixed(3));
  final top = math.max(base, base + delta) + 0.6 + (index % 5) * 0.15;
  final bottom = math.min(base, base + delta) - 0.5 - (index % 4) * 0.12;

  return WiredChartCandle(
    time: _epoch.add(Duration(minutes: index)),
    open: open,
    high: WiredChartDecimal.parse(top.toStringAsFixed(3)),
    low: WiredChartDecimal.parse(bottom.toStringAsFixed(3)),
    close: close,
    volume: WiredChartDecimal.fromInt(400 + (index * 37) % 900),
  );
}
