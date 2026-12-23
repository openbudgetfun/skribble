import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_charts/skribble_charts.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/meadow_friend.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/testing/chart_keys.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// A complete chart workspace using deterministic illustrative market data.
class ChartsPage extends HookWidget {
  /// Creates the Storybook financial chart route.
  const ChartsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = useMemoized(
      () => WiredChartController(
        instrument: WiredChartInstrument(id: 'SOL / USDC', volumeDecimals: 0),
        candles: chartExampleCandles(360),
      ),
    );
    final annotations = useMemoized(WiredChartAnnotations.new);
    final series = useState(WiredPriceSeries.candlesticks);
    final scale = useState(WiredChartPriceScale.linear);
    final interval = useState(1);
    final overlays = useState<List<WiredChartIndicator>>(const [WiredSma()]);
    final panes = useState<List<WiredChartPane>>(const [WiredVolumePane()]);
    final tool = useState(WiredChartDrawingTool.none);

    final handDrawn = useState(true);
    final night = useState<bool?>(null);
    final live = useState(false);
    final count = useRef(360);
    final note = useTextEditingController(text: 'Watch this level');
    final saved = useState<WiredChartWorkspace?>(null);
    final savedInterval = useState(1);
    final status = useState(
      'Illustrative prices, not live.',
    );
    useListenable(annotations);
    useListenable(note);

    useEffect(() {
      return () {
        controller.dispose();
        annotations.dispose();
      };
    }, [controller, annotations]);

    void refresh() {
      final candles = chartExampleCandles(count.value);
      controller.mergeCandles(
        interval.value == 1
            ? candles
            : aggregateWiredChartCandles(
                candles,
                interval: Duration(minutes: interval.value),
                sourceInterval: const Duration(minutes: 1),
              ),
      );
    }

    useEffect(() {
      if (!live.value) return null;
      final timer = Timer.periodic(const Duration(seconds: 2), (_) {
        count.value += 1;
        refresh();
      });
      return timer.cancel;
    }, [live.value, interval.value]);

    // About ten pixels a candle, so there is room to colour each one in: a
    // phone shows a readable stretch of the day instead of a striped smear.
    final screenWidth = MediaQuery.sizeOf(context).width;
    final gutter = screenWidth >= kShowcaseTwoColumnWidth ? 24.0 : 16.0;
    final fit = ((screenWidth - 2 * gutter - 132) / 10).clamp(18, 90).round();
    useEffect(() {
      final total = controller.candles.length.toDouble();
      controller.setViewport(
        (total - fit).clamp(0, total).toDouble(),
        fit.toDouble(),
      );
      return null;
    }, [fit]);

    // The chart starts on the page's own paper, and "Night" turns it over
    // whatever the page is on.
    final pageTheme = WiredTheme.of(context);
    final pageIsNight = isNightTheme(pageTheme);
    final onNight = night.value ?? pageIsNight;
    final chartTheme = onNight == pageIsNight
        ? pageTheme
        : WiredThemeData.cuddly(
            brightness: onNight ? Brightness.dark : Brightness.light,
          );
    final style = WiredChartStyle.fromTheme(
      chartTheme,
      handDrawn: handDrawn.value,
    );

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Financial charts'),
      ),
      body: _ScrollToLawn(
        // The same gutter as the other storybook pages.
        padding: EdgeInsets.all(gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ShowcaseMeadow(
              tagline: 'Markets, in ink.',
              caption: 'Sample SOL / USDC prices',
              seed: 9,
              guest: MeadowFriend.bull,
              landmark: WiredMeadowLandmark.stall,
              sky: 4,
            ),
            SizedBox(height: gutter >= 24 ? 24 : 20),
            // The chart's own controls share a sky panel with it.
            ShowcasePanel(
              index: 1,
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const ShowcaseBand(title: 'WiredFinancialChart', index: 1),
                  Padding(
                    // In line with the title on its band.
                    padding: EdgeInsets.fromLTRB(
                      gutter >= 24 ? 20 : 18,
                      12,
                      gutter >= 24 ? 20 : 18,
                      gutter >= 24 ? 20 : 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // How the prices are drawn, then what they are drawn on.
                        // On a phone the four ways to draw them sit close enough
                        // to share a row.
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: gutter >= 24 ? 0 : 2,
                          ),
                          child: Wrap(
                            spacing: 32,
                            runSpacing: 4,
                            children: [
                              Wrap(
                                spacing: gutter >= 24 ? 8 : 2,
                                runSpacing: 4,
                                children: [
                                  for (final value in WiredPriceSeries.values)
                                    _ChartChoice(
                                      label: _seriesLabel(value),
                                      selected: series.value == value,
                                      onPressed: () => series.value = value,
                                    ),
                                ],
                              ),
                              Wrap(
                                spacing: gutter >= 24 ? 8 : 2,
                                runSpacing: 4,
                                children: [
                                  // Ticks mark these two as switches of their own
                                  // rather than one more choice.
                                  _ChartChoice(
                                    ticked: true,
                                    label: 'Ink',
                                    selected: handDrawn.value,
                                    onPressed: () =>
                                        handDrawn.value = !handDrawn.value,
                                  ),
                                  _ChartChoice(
                                    ticked: true,
                                    label: 'Night',
                                    selected: onNight,
                                    onPressed: () => night.value = !onNight,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        // The chart sits on its own sheet of paper, inked round like
                        // every other skribble surface.
                        WiredCard(
                          color: style.background,
                          height: null,
                          padding: EdgeInsets.zero,
                          child: Padding(
                            // A phone gives the room to the plot.
                            padding: gutter >= 24
                                ? const EdgeInsets.fromLTRB(12, 12, 12, 20)
                                : const EdgeInsets.fromLTRB(4, 12, 4, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  height: 380 + panes.value.length * 110,
                                  child: WiredFinancialChart(
                                    key: ChartDemoKeys.chart,
                                    controller: controller,
                                    annotations: annotations,
                                    series: series.value,
                                    scale: scale.value,
                                    overlays: overlays.value,
                                    panes: panes.value,
                                    style: style,
                                    tool: tool.value,
                                    annotationLabel: note.text,
                                    semanticLabel:
                                        'SOL price in USDC, illustrative data',
                                    onAnnotationCreated: (_) {
                                      tool.value = WiredChartDrawingTool.none;
                                      status.value = 'Drawing added. Drag its handles to adjust it.';
                                    },
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Padding(
                                  // Under the plot's own left edge.
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 8,
                                  ),
                                  child: _ChartKey(
                                    key: const ValueKey('chart-key'),
                                    style: style,
                                    overlays: overlays.value,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Choices (interval, live data) are chips; actions are buttons.
            ShowcasePanel(
              index: 3,
              padding: gutter >= 24
                  ? const EdgeInsets.all(20)
                  : const EdgeInsets.fromLTRB(19, 16, 15, 16),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _PanelTitle('Time and zoom', index: 3),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 32,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final minutes in [1, 5, 15])
                              _ChartChoice(
                                label: '${minutes}m',
                                selected: interval.value == minutes,
                                onPressed: () {
                                  interval.value = minutes;
                                  final candles = chartExampleCandles(
                                    count.value,
                                  );
                                  controller.replaceCandles(
                                    minutes == 1
                                        ? candles
                                        : aggregateWiredChartCandles(
                                            candles,
                                            interval: Duration(
                                              minutes: minutes,
                                            ),
                                            sourceInterval: const Duration(
                                              minutes: 1,
                                            ),
                                          ),
                                  );
                                  controller.scrollToLatest();
                                },
                              ),
                            // On or off rather than an interval, so it is a
                            // switch of its own.
                            Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: gutter >= 24 ? 8 : 0,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 10,
                                children: [
                                  WiredSwitch(
                                    key: ChartDemoKeys.choice('Stream'),
                                    value: live.value,
                                    semanticLabel: 'Stream',
                                    onChanged: (value) => live.value = value,
                                  ),
                                  // The switch names itself, and the word
                                  // beside it turns it on too.
                                  GestureDetector(
                                    excludeFromSemantics: true,
                                    onTap: () => live.value = !live.value,
                                    child: const ExcludeSemantics(
                                      child: Text('Stream'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            WiredButton(
                              onPressed: () => controller.zoom(1.4),
                              semanticLabel: 'Zoom chart in',
                              child: const Text('Zoom in'),
                            ),
                            WiredButton(
                              onPressed: () => controller.zoom(1 / 1.4),
                              semanticLabel: 'Zoom chart out',
                              child: const Text('Zoom out'),
                            ),
                            WiredButton(
                              onPressed: controller.scrollToLatest,
                              child: const Text('Latest'),
                            ),
                            WiredButton(
                              onPressed: () {
                                count.value += 1;
                                refresh();
                              },
                              child: const Text('Add candle'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      liveRegion: true,
                      child: Padding(
                        // In line with the buttons' ink.
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Text(
                          status.value,
                          key: ChartDemoKeys.status,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ShowcasePanel(
              index: 4,
              // The tiles bring 16 pixels of their own.
              padding: EdgeInsets.fromLTRB(
                gutter >= 24 ? 7 : 6,
                gutter >= 24 ? 20 : 16,
                gutter >= 24 ? 7 : 3,
                gutter >= 24 ? 24 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(13, 0, 13, 10),
                    child: _PanelTitle('Indicators and drawing', index: 4),
                  ),
                  WiredExpansionTile(
                    title: const Text('Indicators and scales'),
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final value in WiredChartPriceScale.values)
                            _ChartChoice(
                              label: value.name,
                              selected: scale.value == value,
                              onPressed: () => scale.value = value,
                            ),
                          for (final indicator in const <WiredChartIndicator>[
                            WiredSma(),
                            WiredEma(),
                            WiredBollingerBands(),
                          ])
                            _ChartChoice(
                              label: indicator.label,
                              selected: overlays.value.any(
                                (value) =>
                                    value.runtimeType == indicator.runtimeType,
                              ),
                              onPressed: () {
                                final exists = overlays.value.any(
                                  (value) =>
                                      value.runtimeType ==
                                      indicator.runtimeType,
                                );
                                overlays.value = exists
                                    ? overlays.value
                                          .where(
                                            (value) =>
                                                value.runtimeType !=
                                                indicator.runtimeType,
                                          )
                                          .toList()
                                    : [...overlays.value, indicator];
                              },
                            ),
                          _ChartChoice(
                            label: 'Volume',
                            selected: panes.value.any(
                              (pane) => pane is WiredVolumePane,
                            ),
                            onPressed: () {
                              panes.value =
                                  panes.value.any(
                                    (pane) => pane is WiredVolumePane,
                                  )
                                  ? panes.value
                                        .where(
                                          (pane) => pane is! WiredVolumePane,
                                        )
                                        .toList()
                                  : [...panes.value, const WiredVolumePane()];
                            },
                          ),
                          for (final indicator in const <WiredChartIndicator>[
                            WiredRsi(),
                            WiredMacd(),
                          ])
                            _ChartChoice(
                              label: indicator.label,
                              selected: panes.value
                                  .whereType<WiredIndicatorPane>()
                                  .any(
                                    (pane) =>
                                        pane.indicator.runtimeType ==
                                        indicator.runtimeType,
                                  ),
                              onPressed: () {
                                final exists = panes.value
                                    .whereType<WiredIndicatorPane>()
                                    .any(
                                      (pane) =>
                                          pane.indicator.runtimeType ==
                                          indicator.runtimeType,
                                    );
                                panes.value = exists
                                    ? panes.value
                                          .where(
                                            (pane) =>
                                                pane is! WiredIndicatorPane ||
                                                pane.indicator.runtimeType !=
                                                    indicator.runtimeType,
                                          )
                                          .toList()
                                    : [
                                        ...panes.value,
                                        WiredIndicatorPane(
                                          indicator: indicator,
                                        ),
                                      ];
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                  WiredExpansionTile(
                    title: const Text(
                      'Draw and save',
                      key: ChartDemoKeys.drawings,
                    ),
                    children: [
                      const Text(
                        'Choose a tool, then tap the chart. Lines, rectangles, and Fibonacci use two points. Select a drawing to move its handles.',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final value in WiredChartDrawingTool.values)
                            _ChartChoice(
                              label: _toolLabel(value),
                              selected: tool.value == value,
                              onPressed: () => tool.value = value,
                            ),
                          WiredButton(
                            onPressed: annotations.undo,
                            child: const Text('Undo'),
                          ),
                          WiredButton(
                            onPressed: annotations.redo,
                            child: const Text('Redo'),
                          ),
                          WiredButton(
                            onPressed: () {
                              final id = annotations.selectedId;
                              if (id != null) annotations.remove(id);
                            },
                            child: const Text('Delete drawing'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      WiredInput(
                        controller: note,
                        labelText: 'Annotation text',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          WiredButton(
                            key: ChartDemoKeys.save,
                            onPressed: () {
                              saved.value = WiredChartWorkspace.capture(
                                controller,
                                annotations,
                                series: series.value,
                                scale: scale.value,
                                overlays: overlays.value,
                                panes: panes.value,
                                handDrawn: handDrawn.value,
                              );
                              savedInterval.value = interval.value;
                              status.value =
                                  'Workspace saved in this demo session.';
                            },
                            child: const Text('Save workspace'),
                          ),
                          WiredButton(
                            key: ChartDemoKeys.restore,
                            onPressed: () {
                              final snapshot = saved.value;
                              if (snapshot == null) {
                                status.value = 'Save a workspace first.';
                                return;
                              }

                              final restored = WiredChartWorkspace.fromJson(
                                snapshot.toJson(),
                              );
                              if (interval.value != savedInterval.value) {
                                interval.value = savedInterval.value;
                                final candles = chartExampleCandles(
                                  count.value,
                                );
                                controller.replaceCandles(
                                  interval.value == 1
                                      ? candles
                                      : aggregateWiredChartCandles(
                                          candles,
                                          interval: Duration(
                                            minutes: interval.value,
                                          ),
                                          sourceInterval: const Duration(
                                            minutes: 1,
                                          ),
                                        ),
                                );
                              }

                              restored.restore(
                                controller: controller,
                                annotations: annotations,
                              );
                              series.value = restored.series;
                              scale.value = restored.scale;
                              overlays.value = restored.overlays;
                              panes.value = restored.panes;
                              handDrawn.value = restored.handDrawn;
                              status.value = 'Workspace restored, including your drawings.';
                            },
                            child: const Text('Restore workspace'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      // No wider than is easy to read.
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: const ShowcaseCaption(
                          'Keyboard: arrows select candles, +\u00a0/\u00a0−\u00a0zoom, End '
                          'returns to the latest candle. Ctrl/Cmd+Z undoes a '
                          'drawing; Delete removes the selection.',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the chart's colours, hatching and lines stand for.
class _ChartKey extends HookWidget {
  const _ChartKey({
    required this.style,
    required this.overlays,
    super.key,
  });

  final WiredChartStyle style;
  final List<WiredChartIndicator> overlays;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    Widget entry(Widget swatch, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        swatch,
        Text(label, style: TextStyle(fontSize: 14, color: style.foreground)),
      ],
    );
    Widget box(Color color, {required bool hatched}) => SizedBox.square(
      dimension: 16,
      child: CustomPaint(
        painter: _KeyBox(
          color: color,
          ink: style.outline ?? theme.borderColor,
          hatched: hatched,
        ),
      ),
    );
    return Wrap(
      spacing: 20,
      runSpacing: 6,
      children: [
        entry(box(style.riseWash ?? style.rise, hatched: true), 'Up'),
        entry(box(style.fallWash ?? style.fall, hatched: false), 'Down'),
        for (final (i, overlay) in overlays.indexed)
          entry(
            Container(
              width: 20,
              height: 3,
              decoration: BoxDecoration(
                color: style.indicatorColor(i),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            overlay.label,
          ),
      ],
    );
  }
}

/// A little candle body for [_ChartKey].
class _KeyBox extends CustomPainter {
  const _KeyBox({
    required this.color,
    required this.ink,
    required this.hatched,
  });

  final Color color;
  final Color ink;
  final bool hatched;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(.5);
    final pen = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke;
    canvas.drawRect(box, Paint()..color = color);
    if (hatched) {
      final reach = size.shortestSide;
      canvas
        ..drawLine(Offset(1, reach * .55), Offset(reach * .55, 1), pen)
        ..drawLine(
          Offset(reach * .3, reach - 1),
          Offset(reach - 1, reach * .3),
          pen,
        );
    }
    canvas.drawRect(box, pen);
  }

  @override
  bool shouldRepaint(_KeyBox oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.ink != ink ||
      oldDelegate.hatched != hatched;
}

/// A panel's name in a swipe of its own wash, with a small drawing opposite.
class _PanelTitle extends HookWidget {
  const _PanelTitle(this.title, {required this.index});

  final String title;

  /// Which wash the panel has.
  final int index;

  @override
  Widget build(BuildContext context) => ShowcaseTitle(
    title,
    mark: WiredTheme.of(context).accentAt(index),
    seed: index,
    doodle: switch (index) {
      1 => WiredDoodleKind.butterfly,
      2 => WiredDoodleKind.sun,
      3 => WiredDoodleKind.sprout,
      _ => WiredDoodleKind.heart,
    },
  );
}

/// Scrolls [child] over the strip of meadow every storybook page ends in.
class _ScrollToLawn extends HookWidget {
  const _ScrollToLawn({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    key: ChartDemoKeys.scroll,
    slivers: [
      SliverPadding(
        padding: padding,
        sliver: SliverToBoxAdapter(child: child),
      ),
      const SliverFillRemaining(
        hasScrollBody: false,
        child: ShowcaseLawn(seed: 9),
      ),
    ],
  );
}

class _ChartChoice extends HookWidget {
  const _ChartChoice({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.ticked = false,
  });

  /// Whether the choice stands alone and wears a tick when it is on.
  final bool ticked;

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ticked
      ? WiredFilterChip(
          key: ChartDemoKeys.choice(label),
          selected: selected,
          onSelected: (_) => onPressed(),
          label: Text(label),
        )
      : WiredChoiceChip(
          key: ChartDemoKeys.choice(label),
          selected: selected,
          onSelected: (_) => onPressed(),
          label: Text(label),
        );
}

String _seriesLabel(WiredPriceSeries series) => switch (series) {
  WiredPriceSeries.candlesticks => 'Candles',
  WiredPriceSeries.line => 'Line',
  WiredPriceSeries.area => 'Area',
  WiredPriceSeries.bars => 'OHLC',
};

String _toolLabel(WiredChartDrawingTool tool) => switch (tool) {
  WiredChartDrawingTool.none => 'Navigate',
  WiredChartDrawingTool.trendLine => 'Trend line',
  WiredChartDrawingTool.horizontalLine => 'Price level',
  WiredChartDrawingTool.rectangle => 'Rectangle',
  WiredChartDrawingTool.text => 'Text note',
  WiredChartDrawingTool.fibonacci => 'Fibonacci',
};

/// Deterministic synthetic candles for the gallery and its integration tests:
/// a seeded walk that drifts, stalls, and turns the way a market does, with
/// more volume behind the bigger moves.
List<WiredChartCandle> chartExampleCandles(int count) {
  final start = DateTime.utc(2026, 9, 10, 9);
  final random = math.Random(41);
  double wander(double reach) => (random.nextDouble() * 2 - 1) * reach;
  var previous = 14000;
  var mood = 0.0;

  return List.generate(count, (index) {
    // The mood carries over from minute to minute, so moves come in runs, and
    // a gentle pull keeps the walk near its trend.
    final trend = 14000 + index * 1.6 + math.sin(index * .045) * 160;
    mood = mood * .72 + wander(16);
    final open = previous;
    final move = mood + wander(20) + (trend - open) * .06;
    final close = open + move.round();
    previous = close;
    final effort = move.abs() / 45;
    WiredChartDecimal price(int cents) =>
        WiredChartDecimal(BigInt.from(cents), 2);

    return WiredChartCandle(
      time: start.add(Duration(minutes: index)),
      open: price(open),
      high: price(
        math.max(open, close) + 3 + (random.nextDouble() * 26).round(),
      ),
      low: price(
        math.min(open, close) - 3 - (random.nextDouble() * 26).round(),
      ),
      close: price(close),
      volume: WiredChartDecimal.fromInt(
        (120 + effort * 420 + random.nextDouble() * 260).round(),
      ),
      revision: count,
    );
  });
}
