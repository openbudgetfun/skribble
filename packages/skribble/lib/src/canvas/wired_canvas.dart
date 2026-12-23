import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../motion/wired_boil.dart';
import '../motion/wired_draw.dart';
import '../motion/wired_ink_response.dart';
import '../rough/skribble_rough.dart';
import '../wired_theme.dart';
import 'wired_painter.dart';
import 'wired_painter_base.dart';

/// A widget that paints a hand-drawn shape using a `WiredPainterBase`.
///
/// Combines a rough-drawing painter with a filler type and optional
/// configuration to render sketchy graphics via `CustomPaint`.
///
/// See also:
///  * `WiredPainter`, the `CustomPainter` that drives the rendering.
///  * `WiredPainterBase`, the abstract class painters implement.
class WiredCanvas extends HookWidget {
  /// The shape to draw, such as a rectangle, circle or line painter.
  final WiredPainterBase painter;

  /// The pen settings for the outline. Null uses the theme's
  /// [WiredThemeData.drawConfig].
  final DrawConfig? drawConfig;

  /// The settings for the fill strokes. Null derives them from the resolved
  /// [drawConfig], so the fill follows the outline's hand.
  final FillerConfig? fillerConfig;

  /// The fill pattern drawn inside the shape.
  final RoughFilter fillerType;

  /// The size of the canvas in logical pixels. Null fills the incoming
  /// constraints.
  final Size? size;

  /// Varies the hand behind this shape's ink: the same seed always draws the
  /// same wobble, so neighbouring shapes of the same size need different
  /// seeds to stop them reading as copies of each other. Null keeps the
  /// theme's seed.
  final int? seed;

  /// The fill's colour while the control this shape belongs to is pressed.
  /// Under a mouse the fill goes half way there. Null, the default, leaves the
  /// fill alone.
  ///
  /// `WiredThemeData.pressedColor` picks it for a given fill.
  final Color? washColor;

  /// Creates a canvas that draws [painter] with the [fillerType] fill.
  const WiredCanvas({
    super.key,
    required this.painter,
    required this.fillerType,
    this.drawConfig,
    this.fillerConfig,
    this.size,
    this.seed,
    this.washColor,
  });

  /// Per-element painter cache capacity: holds every drawing of a `WiredBoil`
  /// cycle (typically 3) plus hover/focus state toggles without regenerating
  /// rough geometry on every frame.
  static const int _painterCacheCapacity = 8;

  @override
  Widget build(BuildContext context) {
    // Rebuilds of an ancestor re-enter build with identical inputs; allocating
    // a fresh Filler/WiredPainter each time would force shouldRepaint true and
    // discard the painter's cached geometry. Keep a small bounded LRU of
    // prepared painters per element so both steady rebuilds and WiredBoil
    // frame cycles reuse their prepared RoughDrawing.
    final themeDrawConfig = drawConfig ?? WiredTheme.of(context).drawConfig;
    final boil = seed == null ? 0 : WiredBoil.seedOffsetOf(context);
    final resolvedDrawConfig = useMemoized(
      () => seed == null
          ? themeDrawConfig
          : themeDrawConfig.copyWith(seed: seed! + boil),
      [themeDrawConfig, seed, boil],
    );
    final effectiveFillerConfig = useMemoized(
      () =>
          fillerConfig ??
          FillerConfig.build(drawConfig: resolvedDrawConfig.copyWith()),
      [fillerConfig, resolvedDrawConfig],
    );
    final Filler filler = useMemoized(
      () => _filters[fillerType]!.call(effectiveFillerConfig),
      [fillerType, effectiveFillerConfig],
    );
    final progress = WiredDrawTransition.progressOf(context);
    final pressure = WiredInkResponse.pressureOf(context);
    final wash = washColor == null ? null : WiredInkResponse.washOf(context);
    final cache = useRef<LinkedHashMap<_WiredCanvasKey, WiredPainter>>(
      LinkedHashMap<_WiredCanvasKey, WiredPainter>(),
    ).value;
    final key = _WiredCanvasKey(
      resolvedDrawConfig,
      filler,
      painter,
      progress,
      pressure,
      wash,
      washColor,
    );
    final cached = cache.remove(key);
    final wiredPainter =
        cached ??
        WiredPainter(
          resolvedDrawConfig,
          filler,
          painter,
          progress: progress,
          pressure: pressure,
          wash: wash,
          washColor: washColor,
        );
    cache[key] = wiredPainter;
    if (cache.length > _painterCacheCapacity) {
      cache.remove(cache.keys.first);
    }
    return CustomPaint(
      size: size ?? Size.infinite,
      painter: wiredPainter,
    );
  }
}

final class _WiredCanvasKey {
  const _WiredCanvasKey(
    this.drawConfig,
    this.filler,
    this.painter,
    this.progress,
    this.pressure,
    this.wash,
    this.washColor,
  );

  final DrawConfig drawConfig;
  final Filler filler;
  final WiredPainterBase painter;
  final Animation<double>? progress;
  final Animation<double>? pressure;
  final Animation<double>? wash;
  final Color? washColor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _WiredCanvasKey &&
          other.drawConfig == drawConfig &&
          other.filler == filler &&
          other.painter == painter &&
          identical(other.progress, progress) &&
          identical(other.pressure, pressure) &&
          identical(other.wash, wash) &&
          other.washColor == washColor;

  @override
  int get hashCode => Object.hash(
    drawConfig,
    filler,
    painter,
    identityHashCode(progress),
    identityHashCode(pressure),
    identityHashCode(wash),
    washColor,
  );
}

final Map<RoughFilter, Filler Function(FillerConfig)> _filters =
    <RoughFilter, Filler Function(FillerConfig)>{
      RoughFilter.noFiller: NoFiller.new,
      RoughFilter.hachureFiller: HachureFiller.new,
      RoughFilter.zigZagFiller: ZigZagFiller.new,
      RoughFilter.hatchFiller: HatchFiller.new,
      RoughFilter.dotFiller: DotFiller.new,
      RoughFilter.dashedFiller: DashedFiller.new,
      RoughFilter.solidFiller: SolidFiller.new,
    };

/// The fill pattern used by a [WiredCanvas].
///
/// Each value maps to a [Filler] subclass in the rough engine.
enum RoughFilter {
  /// No fill; only the outline is drawn.
  noFiller,

  /// Parallel hachure lines at an angle.
  hachureFiller,

  /// Connected zig-zag lines.
  zigZagFiller,

  /// Cross-hatching from two perpendicular hachure passes.
  hatchFiller,

  /// Scattered dots.
  dotFiller,

  /// Dashed line segments.
  dashedFiller,

  /// A solid fill with no hatching pattern.
  solidFiller,
}
