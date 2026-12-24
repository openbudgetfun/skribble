import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_charts/src/chart_annotations.dart';
import 'package:skribble_charts/src/chart_controller.dart';
import 'package:skribble_charts/src/chart_data.dart';
import 'package:skribble_charts/src/chart_geometry.dart';
import 'package:skribble_charts/src/chart_indicators.dart';
import 'package:skribble_charts/src/chart_ink.dart';
import 'package:skribble_charts/src/chart_painter.dart';
import 'package:skribble_charts/src/chart_theme.dart';

/// A financial chart with exact price geometry and restrained ink texture.
///
/// Give the chart bounded width and height. The caller owns [controller] and
/// any supplied [annotations]. Data updates never enter annotation undo history.
/// Drag to pan, pinch or scroll to zoom, and tap or long press to inspect.
/// Drawing tools use one tap for levels/text and two taps for other shapes.
class WiredFinancialChart extends HookWidget {
  /// Creates a chart backed by the caller's data and viewport controller.
  const WiredFinancialChart({
    required this.controller,
    this.annotations,
    this.series = WiredPriceSeries.candlesticks,
    this.scale = WiredChartPriceScale.linear,
    this.overlays = const [],
    this.panes = const [],
    this.style,
    this.tool = WiredChartDrawingTool.none,
    this.annotationLabel = '',
    this.semanticLabel = 'Financial chart',
    this.showSelectionDetails = true,
    this.showLatestPrice = true,
    this.onCandleSelected,
    this.onAnnotationCreated,
    super.key,
  });

  /// Caller-owned history, viewport, and candle selection.
  final WiredChartController controller;

  /// Caller-owned drawings, or a widget-local editor when omitted.
  final WiredChartAnnotations? annotations;

  /// How prices are represented.
  final WiredPriceSeries series;

  /// Coordinate transform for the price pane.
  final WiredChartPriceScale scale;

  /// Indicators drawn on the price pane.
  final List<WiredChartIndicator> overlays;

  /// Additional panes sharing the same time coordinates.
  final List<WiredChartPane> panes;

  /// Chart colors and texture policy. Null draws the chart in the nearest
  /// skribble theme, as [WiredChartStyle.fromTheme] does.
  final WiredChartStyle? style;

  /// Active drawing tool. Normal navigation uses [WiredChartDrawingTool.none].
  final WiredChartDrawingTool tool;

  /// Text attached to newly created annotations. Empty text becomes `Note`.
  final String annotationLabel;

  /// Accessible chart name, normally including the instrument and quote unit.
  final String semanticLabel;

  /// Whether to show exact selected OHLC values below the plot.
  final bool showSelectionDetails;

  /// Whether to mark the last close with a dashed line across the plot and a
  /// slip on the price axis, while it is within the visible range of prices.
  final bool showLatestPrice;

  /// Called when user interaction selects a candle.
  final ValueChanged<WiredChartCandle?>? onCandleSelected;

  /// Called after a complete drawing is added to the annotation editor.
  final ValueChanged<WiredChartAnnotation>? onAnnotationCreated;

  @override
  Widget build(BuildContext context) {
    final style =
        this.style ?? WiredChartStyle.fromTheme(WiredTheme.of(context));
    final editor = useMemoized(
      () => annotations ?? WiredChartAnnotations(),
      [annotations],
    );
    useEffect(() {
      final borrowed = annotations != null;
      return () {
        if (!borrowed) editor.dispose();
      };
    }, [editor]);
    useListenable(controller);
    final index = controller.selectedIndex;
    final selected = index == null ? null : controller.candles[index];
    final instrument = controller.instrument.id;
    final candles = controller.candles;
    final description = selected == null
        ? '$instrument. ${candles.length} candles.'
        : _describeCandle(instrument, selected);
    // Screen readers get whole words instead of the compact O/H/L/C labels,
    // and the latest close when nothing is selected.
    final spoken = selected != null
        ? _speakCandle(instrument, selected)
        : candles.isEmpty
        ? '$instrument. No market data.'
        : '$instrument. ${candles.length} candles. Latest close '
              '${candles.last.close} at ${_formatTime(candles.last.time)}.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (!constraints.hasBoundedWidth ||
                  !constraints.hasBoundedHeight) {
                throw FlutterError(
                  'WiredFinancialChart needs a bounded width and height.',
                );
              }

              return _ChartCanvas(
                chart: this,
                style: style,
                editor: editor,
                size: constraints.biggest,
                description: spoken,
              );
            },
          ),
        ),
        if (showSelectionDetails)
          // The details sit on the chart's own paper, so a night palette in a
          // light app, or the reverse, keeps its foreground readable.
          ColoredBox(
            color: style.background,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              // The chart's semantic value already announces the selection.
              child: ExcludeSemantics(
                child: Text(
                  description,
                  key: const ValueKey('chart-selection-details'),
                  style: TextStyle(color: style.foreground, fontSize: 13),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ChartCanvas extends HookWidget {
  const _ChartCanvas({
    required this.chart,
    required this.style,
    required this.editor,
    required this.size,
    required this.description,
  });

  final WiredFinancialChart chart;
  final WiredChartStyle style;
  final WiredChartAnnotations editor;
  final Size size;
  final String description;

  @override
  Widget build(BuildContext context) {
    final controller = chart.controller;
    useListenable(editor);
    final focus = useFocusNode();
    useListenable(focus);
    // A press focuses the chart too, so that its keys work, but the ring is for
    // someone who got here, or carries on, with the keyboard.
    final byPointer = useState(false);
    useEffect(() {
      if (!focus.hasFocus) byPointer.value = false;
      return null;
    }, [focus.hasFocus]);
    final showsFocus =
        focus.hasPrimaryFocus &&
        !byPointer.value &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    void focusByPointer() {
      byPointer.value = true;
      focus.requestFocus();
    }

    final pending = useState<WiredChartAnchor?>(null);
    final preview = useState<WiredChartAnnotation?>(null);
    final editing = useRef<({WiredChartAnnotation drawing, int handle})?>(null);
    final gestureOrigin = useRef(Offset.zero);
    final gestureFirst = useRef<double>(0);

    final gestureCount = useRef<double>(60);
    final pointers = useRef<Map<int, Offset>>({});
    final nextId = useRef(0);
    useEffect(() {
      pending.value = null;
      preview.value = null;
      editing.value = null;
      return null;
    }, [chart.tool, controller, chart.scale, editor]);
    useEffect(() {
      final edit = editing.value;
      if (edit != null &&
          (editor.selectedId != edit.drawing.id ||
              !editor.annotations.any(
                (drawing) => identical(drawing, edit.drawing),
              ))) {
        preview.value = null;
        editing.value = null;
      }
      return null;
    }, [editor.annotations, editor.selectedId]);
    final drawings = useMemoized(
      () => [
        for (final drawing in editor.annotations)
          if (drawing.id != preview.value?.id &&
              (chart.scale != WiredChartPriceScale.logarithmic ||
                  drawing.anchors.every(
                    (anchor) => anchor.price > WiredChartDecimal.zero,
                  )))
            drawing,
        ?preview.value,
      ],
      [editor.annotations, preview.value, chart.scale],
    );
    final textStyle = DefaultTextStyle.of(context).style;
    // Axis labels follow the reader's text size up to double, where the
    // measured gutters still leave most of the chart for prices.
    final textScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: 2);
    final scene = useMemoized(
      () => ChartScene(
        candles: controller.candles,
        instrument: controller.instrument,
        firstVisible: controller.firstVisible,
        visibleCount: controller.visibleCount,
        size: size,
        series: chart.series,
        scale: chart.scale,
        percentageReference: controller.percentageReference,
        style: style,
        showLatestPrice: chart.showLatestPrice,
        overlays: chart.overlays,
        panes: chart.panes,
        annotations: drawings,
        textStyle: textStyle,
        textScaler: textScaler,
      ),
      [
        controller,
        controller.dataRevision,
        controller.percentageReference,
        controller.firstVisible,
        controller.visibleCount,
        size,
        chart.series,
        chart.scale,
        style,
        chart.showLatestPrice,
        chart.overlays,
        chart.panes,
        drawings,
        textStyle,
        textScaler,
      ],
    );
    // Gesture recognition begins after touch slop. Keep the actual initial
    // centroid so zoom does not drift and an editing handle remains hittable.
    void resetGestureOrigin() {
      if (pointers.value.isEmpty) return;
      gestureOrigin.value =
          pointers.value.values.reduce((a, b) => a + b) /
          pointers.value.length.toDouble();
      gestureFirst.value = controller.firstVisible;
      gestureCount.value = controller.visibleCount;
    }

    ({WiredChartAnnotation drawing, int handle})? handleAt(Offset point) {
      if (chart.tool != WiredChartDrawingTool.none) return null;
      final selected = drawings
          .where((drawing) => drawing.id == editor.selectedId)
          .firstOrNull;

      if (selected == null) return null;

      for (var index = 0; index < selected.anchors.length; index++) {
        if ((scene.positionForAnchor(selected.anchors[index]) - point)
                .distance <=
            22) {
          return (drawing: selected, handle: index);
        }
      }

      return null;
    }

    void finishEdit() {
      final changed = preview.value;
      final edit = editing.value;
      if (changed != null &&
          edit != null &&
          editor.selectedId == edit.drawing.id &&
          editor.annotations.any(
            (drawing) => identical(drawing, edit.drawing),
          )) {
        editor.update(changed);
      }
      editing.value = null;
      preview.value = null;
    }

    void inspect(double x) {
      final index = scene.indexForX(x);

      if (index == controller.selectedIndex) return;
      controller.selectIndex(index);
      chart.onCandleSelected?.call(
        index == null ? null : controller.candles[index],
      );
    }

    WiredChartAnchor anchorAt(Offset point) => WiredChartAnchor(
      time: scene.timeForX(
        point.dx.clamp(scene.priceRect.left, scene.priceRect.right),
      ),
      price: scene.priceForY(
        point.dy.clamp(scene.priceRect.top, scene.priceRect.bottom),
      ),
    );

    void zoom(double factor, double anchor) {
      controller.zoom(factor, anchorFraction: anchor);
    }

    void tap(Offset point) {
      focusByPointer();

      if (controller.candles.isEmpty || !scene.priceRect.contains(point)) {
        return;
      }

      inspect(point.dx);

      if (chart.tool == WiredChartDrawingTool.none) {
        editor.select(_hitDrawing(scene, drawings, point)?.id);

        return;
      }

      final anchor = anchorAt(point);
      final single =
          chart.tool == WiredChartDrawingTool.horizontalLine ||
          chart.tool == WiredChartDrawingTool.text;

      if (!single && pending.value == null) {
        pending.value = anchor;

        return;
      }

      String id;

      do {
        id = 'drawing-${controller.instrument.id}-${nextId.value++}';
      } while (editor.annotations.any((annotation) => annotation.id == id));
      final drawing = _newDrawing(
        chart.tool,
        id,
        pending.value ?? anchor,
        anchor,
        chart.annotationLabel,
      );
      editor
        ..add(drawing)
        ..select(drawing.id);
      pending.value = null;
      chart.onAnnotationCreated?.call(drawing);
    }

    KeyEventResult keyEvent(FocusNode node, KeyEvent event) {
      if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
        return KeyEventResult.ignored;
      }

      final key = event.logicalKey;
      final keyboard = HardwareKeyboard.instance;
      final command = keyboard.isControlPressed || keyboard.isMetaPressed;

      if (command && key == LogicalKeyboardKey.keyZ) {
        keyboard.isShiftPressed ? editor.redo() : editor.undo();
      } else if (command && key == LogicalKeyboardKey.keyY) {
        editor.redo();
      } else if (key == LogicalKeyboardKey.escape) {
        pending.value = null;
        preview.value = null;
        editing.value = null;

        editor.select(null);
      } else if (key == LogicalKeyboardKey.delete ||
          key == LogicalKeyboardKey.backspace) {
        editing.value = null;
        preview.value = null;
        final id = editor.selectedId;

        if (id != null) editor.remove(id);
      } else if (key == LogicalKeyboardKey.end) {
        controller.scrollToLatest();
      } else if (key == LogicalKeyboardKey.equal ||
          key == LogicalKeyboardKey.add) {
        zoom(1.25, .5);
      } else if (key == LogicalKeyboardKey.minus ||
          key == LogicalKeyboardKey.numpadSubtract) {
        zoom(.8, .5);
      } else if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.arrowRight) {
        if (controller.candles.isEmpty) return KeyEventResult.handled;
        final delta = key == LogicalKeyboardKey.arrowLeft ? -1 : 1;
        final next =
            ((controller.selectedIndex ?? controller.candles.length - 1) +
                    delta)
                .clamp(0, controller.candles.length - 1);
        controller.selectIndex(next);
        if (next < controller.firstVisible ||
            next >= controller.firstVisible + controller.visibleCount) {
          controller.setViewport(
            next - controller.visibleCount / 2,
            controller.visibleCount,
          );
        }
        chart.onCandleSelected?.call(controller.candles[next]);
      } else {
        return KeyEventResult.ignored;
      }

      byPointer.value = false;

      return KeyEventResult.handled;
    }

    String zoomDescription(double count) =>
        '$description ${count.toStringAsFixed(1)} visible candle slots.';

    return Semantics(
      label: chart.semanticLabel,
      value: zoomDescription(controller.visibleCount),
      increasedValue: zoomDescription(
        (controller.visibleCount / 1.25).clamp(1.0, 1000000.0),
      ),
      decreasedValue: zoomDescription(
        (controller.visibleCount / .8).clamp(1.0, 1000000.0),
      ),
      hint: 'Drag to pan. Pinch to zoom. Tap to inspect. Arrow keys select candles.',
      onIncrease: controller.visibleCount > 1 ? () => zoom(1.25, .5) : null,
      onDecrease: controller.visibleCount < 1000000 ? () => zoom(.8, .5) : null,
      child: Focus(
        focusNode: focus,
        onKeyEvent: keyEvent,
        child: Listener(
          onPointerDown: (event) {
            pointers.value[event.pointer] = event.localPosition;
            resetGestureOrigin();
          },
          onPointerMove: (event) {
            pointers.value[event.pointer] = event.localPosition;
          },
          onPointerUp: (event) {
            pointers.value.remove(event.pointer);
            resetGestureOrigin();
          },
          onPointerCancel: (event) {
            pointers.value.remove(event.pointer);
            resetGestureOrigin();
          },
          onPointerPanZoomStart: (event) {
            gestureOrigin.value = event.localPosition;
            gestureFirst.value = controller.firstVisible;
            gestureCount.value = controller.visibleCount;
          },
          onPointerSignal: (event) {
            if (event is! PointerScrollEvent ||
                !scene.priceRect.contains(event.localPosition)) {
              return;
            }
            GestureBinding.instance.pointerSignalResolver.register(event, (_) {
              final anchor =
                  ((event.localPosition.dx - scene.priceRect.left) /
                          scene.priceRect.width)
                      .clamp(0.0, 1.0);
              zoom(
                math.exp(-event.scrollDelta.dy.clamp(-200.0, 200.0) * .003),
                anchor,
              );
            });
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.precise,
            onHover: (event) {
              if (scene.priceRect.contains(event.localPosition)) {
                inspect(event.localPosition.dx);
              }
            },
            child: RawGestureDetector(
              gestures: {
                _ChartHandleDragGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      _ChartHandleDragGestureRecognizer
                    >(
                      _ChartHandleDragGestureRecognizer.new,
                      (recognizer) {
                        recognizer
                          ..isHandle = ((point) => handleAt(point) != null)
                          // Match the parent scroll drag threshold only when
                          // this pointer starts on a selected editing handle.
                          ..gestureSettings = DeviceGestureSettings(
                            touchSlop:
                                (MediaQuery.maybeGestureSettingsOf(context)
                                        ?.touchSlop ??
                                    kTouchSlop) /
                                2,
                          )
                          ..dragStartBehavior = DragStartBehavior.down
                          ..onStart = (_) {
                            focusByPointer();
                            editing.value = handleAt(gestureOrigin.value);
                          }
                          ..onUpdate = (details) {
                            final edit = editing.value;
                            if (edit == null) return;
                            preview.value = edit.drawing.withAnchor(
                              edit.handle,
                              anchorAt(details.localPosition),
                            );
                          }
                          ..onEnd = (_) {
                            finishEdit();
                          }
                          ..onCancel = () {
                            editing.value = null;
                            preview.value = null;
                          };
                      },
                    ),
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                dragStartBehavior: DragStartBehavior.down,
                onTapUp: (details) => tap(details.localPosition),
                onLongPressStart: (details) =>
                    inspect(details.localPosition.dx),
                onLongPressMoveUpdate: (details) =>
                    inspect(details.localPosition.dx),
                onScaleStart: (details) {
                  focusByPointer();
                  editing.value = handleAt(gestureOrigin.value);
                },
                onScaleUpdate: (details) {
                  final edit = editing.value;
                  if (edit != null) {
                    preview.value = edit.drawing.withAnchor(
                      edit.handle,
                      anchorAt(details.localFocalPoint),
                    );
                    return;
                  }
                  if (chart.tool != WiredChartDrawingTool.none ||
                      scene.priceRect.width <= 0) {
                    return;
                  }
                  final anchor =
                      ((gestureOrigin.value.dx - scene.priceRect.left) /
                              scene.priceRect.width)
                          .clamp(0.0, 1.0);
                  final count = (gestureCount.value / details.scale).clamp(
                    1.0,
                    1000000.0,
                  );
                  final moved =
                      (details.localFocalPoint.dx - gestureOrigin.value.dx) /
                      scene.priceRect.width *
                      count;
                  controller.setViewport(
                    gestureFirst.value +
                        anchor * (gestureCount.value - count) -
                        moved,
                    count,
                  );
                },
                onScaleEnd: (_) => finishEdit(),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        key: const ValueKey('chart-plot'),
                        painter: ChartPainter(scene),
                      ),
                    ),
                    IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _InteractionPainter(
                            scene: scene,
                            selected: controller.selectedIndex,
                            drawing: drawings
                                .where(
                                  (drawing) => drawing.id == editor.selectedId,
                                )
                                .firstOrNull,
                            pending: pending.value,
                          ),
                        ),
                      ),
                    ),
                    if (pending.value != null)
                      Positioned(
                        left: scene.priceRect.left + 6,
                        top: scene.priceRect.top + 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: style.markerWash,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              'Tap the second point',
                              style: TextStyle(
                                color: style.inkOn(style.markerWash),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (showsFocus)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: _FocusRing(style),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keyboard focus inside the edge of a chart, which can fill its box: a band of
/// the theme's active colour, held in by a hand-drawn line of the chart's ink.
class _FocusRing extends StatelessWidget {
  const _FocusRing(this.style);

  final WiredChartStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);

    return CustomPaint(
      painter: _FocusBand(theme.activeColor),
      child: WiredCanvas(
        fillerType: RoughFilter.noFiller,
        painter: WiredRoundedRectangleBase(
          borderRadius: BorderRadius.circular(12),
          borderColor: style.foreground,
          strokeWidth: theme.strokeWidth,
        ),
      ),
    );
  }
}

class _FocusBand extends CustomPainter {
  const _FocusBand(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide < 16) return;
    // The pen keeps its line about three pixels inside its box.
    final outer = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(3),
      const Radius.circular(12),
    );
    canvas.drawDRRect(outer, outer.deflate(4), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FocusBand oldDelegate) => color != oldDelegate.color;
}

/// Joins the gesture arena only for pointers that start on an editing handle.
class _ChartHandleDragGestureRecognizer extends PanGestureRecognizer {
  late bool Function(Offset) isHandle;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      isHandle(event.localPosition) && super.isPointerAllowed(event);
}

String _describeCandle(String instrument, WiredChartCandle candle) =>
    '$instrument · ${_formatTime(candle.time)} · '
    'O ${candle.open}  H ${candle.high}  L ${candle.low}  C ${candle.close}  V ${candle.volume}';

String _speakCandle(String instrument, WiredChartCandle candle) =>
    '$instrument, ${_formatTime(candle.time)}. Open ${candle.open}, '
    'high ${candle.high}, low ${candle.low}, close ${candle.close}, '
    'volume ${candle.volume}.';

/// Formats a candle time as `2026-09-10 12:30 UTC`, adding seconds and a
/// fraction only when the timestamp has them.
String _formatTime(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  final utc = time.toUtc();
  final date =
      '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-${two(utc.day)}';
  final fraction = utc.millisecond * 1000 + utc.microsecond;
  final buffer = StringBuffer('$date ${two(utc.hour)}:${two(utc.minute)}');

  if (utc.second != 0 || fraction != 0) buffer.write(':${two(utc.second)}');

  if (fraction != 0) {
    final digits = fraction.toString().padLeft(6, '0');
    buffer.write('.${digits.replaceFirst(RegExp(r'0+$'), '')}');
  }

  return '$buffer UTC';
}

WiredChartAnnotation _newDrawing(
  WiredChartDrawingTool tool,
  String id,
  WiredChartAnchor start,
  WiredChartAnchor end,
  String label,
) => switch (tool) {
  WiredChartDrawingTool.trendLine => WiredChartTrendLine(
    id: id,
    start: start,
    end: end,
    label: label,
  ),
  WiredChartDrawingTool.horizontalLine => WiredChartHorizontalLine(
    id: id,
    anchor: end,
    label: label,
  ),
  WiredChartDrawingTool.rectangle => WiredChartRectangle(
    id: id,
    start: start,
    end: end,
    label: label,
  ),
  WiredChartDrawingTool.text => WiredChartText(
    id: id,
    anchor: end,
    label: label.isEmpty ? 'Note' : label,
  ),
  WiredChartDrawingTool.fibonacci => WiredChartFibonacci(
    id: id,
    start: start,
    end: end,
    label: label,
  ),
  WiredChartDrawingTool.none => throw StateError('No drawing tool selected.'),
};

WiredChartAnnotation? _hitDrawing(
  ChartScene scene,
  List<WiredChartAnnotation> drawings,
  Offset point,
) {
  for (final drawing in drawings.reversed) {
    final first = scene.positionForAnchor(drawing.anchors.first);
    if (drawing is WiredChartHorizontalLine &&
        (first.dy - point.dy).abs() < 14) {
      return drawing;
    }
    if (drawing is WiredChartText &&
        Rect.fromLTWH(
          first.dx - 10,
          first.dy - 20,
          math.max(44, drawing.label.length * 8),
          36,
        ).contains(point)) {
      return drawing;
    }
    if (drawing.anchors.any(
      (anchor) => (scene.positionForAnchor(anchor) - point).distance < 20,
    )) {
      return drawing;
    }

    if (drawing.anchors.length < 2) continue;
    final second = scene.positionForAnchor(drawing.anchors.last);
    if (drawing is WiredChartRectangle &&
        Rect.fromPoints(first, second).inflate(10).contains(point)) {
      return drawing;
    }

    if (_segmentDistance(point, first, second) < 14) return drawing;

    if (drawing is WiredChartFibonacci) {
      for (final level in WiredChartFibonacci.levels) {
        final price = drawing.anchors.first.price.interpolate(
          drawing.anchors.last.price,
          level,
        );
        final y = scene.yForPrice(price);
        if ((point.dy - y).abs() < 10 &&
            point.dx >= math.min(first.dx, second.dx) - 10 &&
            point.dx <= math.max(first.dx, second.dx) + 10) {
          return drawing;
        }
      }
    }
  }

  return null;
}

double _segmentDistance(Offset point, Offset start, Offset end) {
  final span = end - start;

  if (span.distanceSquared == 0) return (point - start).distance;
  final fraction =
      (((point.dx - start.dx) * span.dx + (point.dy - start.dy) * span.dy) /
              span.distanceSquared)
          .clamp(0.0, 1.0);

  return (point - (start + span * fraction)).distance;
}

class _InteractionPainter extends CustomPainter {
  _InteractionPainter({
    required this.scene,
    required this.selected,
    required this.drawing,
    required this.pending,
  });

  final ChartScene scene;
  final int? selected;
  final WiredChartAnnotation? drawing;
  final WiredChartAnchor? pending;

  @override
  void paint(Canvas canvas, Size size) {
    final style = scene.style;
    final ink = Paint()
      ..color = style.foreground
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final index = selected;

    if (index != null && index < scene.candles.length) {
      final candle = scene.candles[index];
      final x = scene.xForTime(candle.time);

      if (x >= scene.priceRect.left && x <= scene.priceRect.right) {
        _pick(canvas, candle, Offset(x, scene.yForPrice(candle.close)), ink);
      }
    }

    for (final anchor in [...?drawing?.anchors, ?pending]) {
      final point = scene.positionForAnchor(anchor);
      canvas
        ..drawCircle(point, 6.5, Paint()..color = style.background)
        ..drawCircle(point, 6.5, ink..strokeWidth = 2);
    }

    canvas.restore();
  }

  /// Leads from the picked candle's close to its price and its time.
  void _pick(
    Canvas canvas,
    WiredChartCandle candle,
    Offset close,
    Paint ink,
  ) {
    final style = scene.style;
    final plot = scene.priceRect;
    final marker = style.markerWash;
    final dashes = Path();
    addDashes(
      dashes,
      Offset(close.dx, plot.top),
      Offset(close.dx, scene.plotBottom),
    );
    final visible = close.dy >= plot.top && close.dy <= plot.bottom;
    if (visible) {
      addDashes(
        dashes,
        Offset(plot.left, close.dy),
        Offset(plot.right, close.dy),
      );
    }
    canvas.drawPath(dashes, ink);
    if (visible) {
      canvas
        ..drawCircle(close, 4.5, Paint()..color = marker)
        ..drawCircle(close, 4.5, ink);
    }

    if (scene.priceTicks.isEmpty) return;
    final paper = Paint()..color = style.background;
    void slip(
      String text,
      Rect Function(Size) place,
      Iterable<Rect> covered, {
      double? fontSize,
      double maxWidth = double.infinity,
    }) {
      final bounds = Offset.zero & scene.size;
      final size = chartSlipSize(
        scene,
        text,
        fontSize: fontSize,
        maxWidth: maxWidth,
      );
      final box = keepWithin(place(size), bounds).inflate(2);
      // Take away whole labels, rather than leave half of one showing.
      for (final label in covered) {
        if (label.overlaps(box)) canvas.drawRect(label.inflate(1.5), paper);
      }
      paintChartSlip(
        canvas,
        scene,
        text,
        place: place,
        within: bounds,
        fill: marker,
        fontSize: fontSize,
        maxWidth: maxWidth,
      );
    }

    if (visible) {
      slip(
        scene.priceLabel(candle.close),
        scene.priceSlip(close.dy),
        [...scene.priceLabelRects, ?scene.latestSlip],
        maxWidth: scene.priceSlipWidth,
      );
    }
    slip(
      scene.timeLabel(candle.time),
      (size) => Rect.fromLTWH(
        close.dx - size.width / 2,
        scene.plotBottom + 6,
        size.width,
        size.height,
      ),
      [for (final label in scene.timeLabels) label.rect],
      fontSize: chartTimeFontSize,
    );
  }

  @override
  bool shouldRepaint(covariant _InteractionPainter oldDelegate) =>
      scene != oldDelegate.scene ||
      selected != oldDelegate.selected ||
      drawing != oldDelegate.drawing ||
      pending != oldDelegate.pending;
}
