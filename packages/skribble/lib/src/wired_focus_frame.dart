import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'canvas/rough_generation_counter.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_painter_bases.dart';
import 'wired_theme.dart';

/// How far the line of a focus ring runs outside the box of the control it
/// surrounds. The control's own line runs about 3 pixels inside that box.
const double kWiredFocusRingGap = 4;

/// The gap round a small control that fills its box to the edge, such as a
/// radio or a slider's thumb. The wobble of its ink would touch a closer ring.
const double kWiredSmallRingGap = 5.5;

/// The gap that lays a ring's line over the control's own, for one that sits
/// edge to edge with its neighbours. The band goes inside it.
const double kWiredInsideRingGap = -3;

/// The mark of keyboard focus: a band of the theme's `activeColor` round the
/// control, held in by a hand-drawn line in the full pen.
///
/// Internal to the library. Every skribble control shows focus this way. The
/// line is the theme's ink, so it shows on any panel by day and by night, and
/// the band sets it off from the control's own outline. A sliver of the theme's
/// paper parts the two, on a coloured card too. The ring paints past the
/// control's edges without taking up room.
///
/// It follows the nearest [WiredInkResponse] unless [focused] is given.
class WiredFocusFrame extends StatelessWidget {
  /// Draws a focus ring round [child] while its control has focus.
  const WiredFocusFrame({
    super.key,
    required this.child,
    this.focused,
    this.radius = 10,
    this.gap = kWiredFocusRingGap,
    this.paper = true,
  });

  /// The control, or the part of it that the ring hugs.
  final Widget child;

  /// Whether to show the ring. Null follows the nearest control's focus.
  final bool? focused;

  /// The corner radius of what the ring surrounds. The ring's own corners are
  /// rounder by the room between the two lines, so they run side by side. Half
  /// the control's height or more makes the ring a pill or a circle.
  final double radius;

  /// How far the ring's line runs outside [child]. Negative brings it inside,
  /// down to [kWiredInsideRingGap] for a control that sits edge to edge with
  /// its neighbours.
  final double gap;

  /// Whether a sliver of paper parts the ring from the control. One with no
  /// outline of its own needs none.
  final bool paper;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focus = focused == null ? WiredInkResponse.focusOf(context) : null;
    WiredFocusPainter layer({required bool band}) => WiredFocusPainter(
      theme: theme,
      radius: radius,
      gap: gap,
      band: band,
      paper: paper,
      focused: focused ?? false,
      focus: focus,
    );
    return CustomPaint(
      painter: layer(band: true),
      foregroundPainter: layer(band: false),
      child: child,
    );
  }
}

/// A focus ring for ink that Material paints, such as a slider's thumb or a
/// button that an app has not replaced yet.
///
/// Internal to the library. Everything else wears a [WiredFocusFrame].
class WiredFocusRing {
  /// Creates a ring round a control with corners of [radius].
  WiredFocusRing({
    required WiredThemeData theme,
    required double radius,
    double gap = kWiredSmallRingGap,
    bool paper = true,
  }) : _layers = [
         for (final band in [true, false])
           WiredFocusPainter(
             theme: theme,
             radius: radius,
             gap: gap,
             band: band,
             paper: paper,
             focused: true,
             focus: null,
           ),
       ];

  final List<WiredFocusPainter> _layers;

  /// Draws the ring round [control].
  void paint(Canvas canvas, Rect control) {
    canvas
      ..save()
      ..translate(control.left, control.top);
    for (final layer in _layers) {
      layer.paint(canvas, control.size);
    }
    canvas.restore();
  }
}

/// The paper behind a control, or a part of one, that has no fill of its own at
/// rest, such as a text button or a row of a list.
///
/// Internal to the library. It takes the theme's `pressedColor` as the nearest
/// control is hovered and held, and wears its focus ring.
class WiredBacking extends StatelessWidget {
  /// Puts reacting paper behind [child].
  const WiredBacking({
    super.key,
    required this.child,
    this.enabled = true,
    this.radius = 10,
    this.gap = kWiredInsideRingGap,
    this.margin = EdgeInsets.zero,
    this.showRing = true,
  });

  /// The control, or the part of it that the paper backs.
  final Widget child;

  /// Whether the paper reacts.
  final bool enabled;

  /// The paper's corner radius.
  final double radius;

  /// How far the focus ring's line runs outside the paper.
  final double gap;

  /// The room between the paper and the edges of [child]. A negative side runs
  /// the paper past them.
  final EdgeInsets margin;

  /// Whether the paper wears the focus ring. Something larger may wear it.
  final bool showRing;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final wash = WiredInkResponse.washOf(context);
    return Stack(
      // Transparent to layout, like the ring.
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: margin.left,
          top: margin.top,
          right: margin.right,
          bottom: margin.bottom,
          child: IgnorePointer(
            child: WiredFocusFrame(
              focused: showRing ? null : false,
              radius: radius,
              gap: gap,
              paper: false,
              child: CustomPaint(
                painter: enabled && wash != null
                    ? _BackingPainter(
                        theme: theme,
                        radius: radius,
                        wash: wash,
                      )
                    : null,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Paints a [WiredBacking]'s paper. A control at rest draws nothing, and a long
/// list prepares no ink until a row is used.
class _BackingPainter extends CustomPainter {
  _BackingPainter({
    required this.theme,
    required this.radius,
    required this.wash,
  }) : super(repaint: wash);

  final WiredThemeData theme;
  final double radius;
  final Animation<double> wash;

  late RoughDrawing _paper;
  Size? _size;

  @override
  void paint(Canvas canvas, Size size) {
    if (wash.value == 0 || size.isEmpty) return;
    final pressed = theme.pressedColor();
    if (_size != size) {
      RoughGenerationCounter.record();
      _paper =
          WiredRoundedRectangleBase(
            borderRadius: BorderRadius.circular(
              math.min(radius, size.shortestSide / 2),
            ),
            strokeWidth: 0,
            borderColor: const Color(0x00000000),
            fillColor: pressed.withValues(alpha: 0),
          ).prepare(
            size,
            theme.drawConfig.copyWith(),
            SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
          );
      _size = size;
    }
    _paper.paint(canvas, washColor: pressed, wash: wash.value);
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_BackingPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.radius != radius ||
      oldDelegate.wash != wash;
}

/// Paints the band behind the control, or the line over it.
///
/// Internal to the library.
class WiredFocusPainter extends CustomPainter {
  /// Creates one layer of a focus ring.
  WiredFocusPainter({
    required this.theme,
    required this.radius,
    required this.gap,
    required this.band,
    this.paper = true,
    required this.focused,
    required this.focus,
  }) : super(repaint: focus);

  /// The theme whose ink and active colour the ring takes.
  final WiredThemeData theme;

  /// The corner radius of the control.
  final double radius;

  /// How far the line runs outside the control's box.
  final double gap;

  /// Whether this layer paints the band rather than the line.
  final bool band;

  /// Whether a sliver of paper goes inside the band.
  final bool paper;

  /// Whether the ring shows, when [focus] is null.
  final bool focused;

  /// The control's focus, which the ring follows.
  final ValueListenable<bool>? focus;

  /// The colour of the band.
  Color get bandColor => theme.activeColor;

  /// The line, before the pen wobbles it.
  WiredRoundedRectangleBase get line => WiredRoundedRectangleBase(
    borderRadius: BorderRadius.circular(radius + gap - kWiredInsideRingGap),
    strokeWidth: theme.strokeWidth,
    borderColor: theme.borderColor,
  );

  /// The band's width, with the line's own. Round a control it stops short of
  /// it, and a sliver of paper parts the two, so a blue checkbox still reads as
  /// a checkbox in a ring.
  static const double _bandWidth = 4;

  late RoughDrawing _ring;
  Size? _size;

  @override
  void paint(Canvas canvas, Size size) {
    if (!(focus?.value ?? focused)) return;
    // The pen keeps its wobble inside the box it is given.
    final box = (Offset.zero & size).inflate(
      gap + roughInkInset(theme.strokeWidth, theme.drawConfig),
    );
    final path = (Offset.zero & size).inflate(gap);
    if (path.width <= 0 || path.height <= 0) return;
    // Outside the control, the band goes behind it. Inside, it goes over the
    // control's fill.
    final inside = gap <= kWiredInsideRingGap;
    if (band != inside) {
      final corner = line.borderRadius.topLeft.x;
      final outer = RRect.fromRectAndRadius(
        path,
        Radius.circular(math.min(corner, path.shortestSide / 2)),
      );
      if (outer.shortestSide > _bandWidth * 2) {
        canvas.drawDRRect(
          outer,
          outer.deflate(_bandWidth),
          Paint()..color = bandColor,
        );
        final inner = outer.deflate(_bandWidth);
        final sliver = gap - kWiredInsideRingGap - _bandWidth;
        if (paper && sliver > 0 && inner.shortestSide > sliver * 2) {
          canvas.drawDRRect(
            inner,
            inner.deflate(sliver),
            Paint()..color = theme.fillColor,
          );
        }
      }
    }
    if (band) return;

    if (_size != size) {
      RoughGenerationCounter.record();
      // Its own wobble, so the ring does not trace the control's outline.
      final config = theme.drawConfig.copyWith(seed: 7);
      _ring = line.prepare(box.size, config, NoFiller());
      _size = size;
    }
    canvas
      ..save()
      ..translate(box.left, box.top);
    _ring.paint(canvas);
    canvas.restore();
  }

  // The ring is decoration round the control, never part of it.
  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(WiredFocusPainter oldDelegate) =>
      oldDelegate.theme != theme ||
      oldDelegate.radius != radius ||
      oldDelegate.gap != gap ||
      oldDelegate.paper != paper ||
      oldDelegate.focused != focused ||
      oldDelegate.focus != focus;
}
