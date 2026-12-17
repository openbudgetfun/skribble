import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../wired_doodle.dart';
import '../wired_doodle_kind.dart';
import '../wired_theme.dart';
import 'wired_motion.dart';

/// A decorative guide in the margin beside a sequence of steps.
///
/// Give the margin a height, for example with [PositionedDirectional].
/// Keep the current step labelled in the content itself. The guide never
/// handles taps, focus or semantics.
class WiredGuide extends StatefulWidget {
  /// Flies a single butterfly from its current position to [position].
  /// With reduced motion the butterfly rests at its destination.
  const WiredGuide.butterfly({
    super.key,
    required this.position,
    this.size = 40,
    this.duration = const Duration(milliseconds: 560),
  }) : assert(position >= 0 && position <= 1),
       assert(size > 0 && size < double.infinity);

  /// A fraction of the available travel, from the top (0) to the bottom (1).
  final double position;

  /// Preferred size of the butterfly, constrained by its margin.
  final double size;

  /// Duration of a flight. Zero settles immediately.
  final Duration duration;

  @override
  State<WiredGuide> createState() => _WiredGuideState();
}

class _WiredGuideState extends State<WiredGuide>
    with SingleTickerProviderStateMixin {
  late final _flight = AnimationController(vsync: this, value: 1);
  late Offset _start = Offset(0, widget.position);
  late double _end = widget.position;
  late bool _enabled;

  // Keep the vertical coordinate relative to available travel. A resize or
  // text scale change then preserves the destination without a layout read.
  Offset _point(double t) {
    final u = Curves.easeInOut.transform(t);
    return Offset.lerp(_start, Offset(0, _end), u)! -
        Offset(0.22 * math.sin(u * math.pi), 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enabled = WiredMotion.enabledOf(context);
    if (!_enabled) _flight.value = 1;
  }

  @override
  void didUpdateWidget(WiredGuide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.position != oldWidget.position) {
      _start = _point(_flight.value);
      _end = widget.position;
      if (_enabled && widget.duration > Duration.zero) {
        _flight.duration = widget.duration;
        _flight.forward(from: 0);
      } else {
        _flight.value = 1;
      }
    } else if (widget.duration <= Duration.zero) {
      _flight.value = 1;
    }
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final side = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final size = math.min(widget.size, bounds.biggest.shortestSide);
            if (size == 0) return const SizedBox.shrink();
            final height = bounds.hasBoundedHeight ? bounds.maxHeight : size;
            return SizedBox(
              width: size,
              height: height,
              child: AnimatedBuilder(
                animation: _flight,
                child: WiredDoodle(
                  kind: WiredDoodleKind.butterfly,
                  size: size,
                  fillColor: theme.accentAt(0),
                ),
                builder: (context, child) {
                  final t = _flight.value;
                  final point = _point(t);
                  final bank = (_end - _start.dy).sign * math.sin(math.pi * t);
                  final beat = math.sin(4 * math.pi * t);
                  return Align(
                    alignment: Alignment.topCenter,
                    child: Transform.translate(
                      offset: Offset(
                        side * point.dx * size,
                        point.dy * (height - size),
                      ),
                      child: Transform.rotate(
                        angle: side * (0.45 + bank * 0.78),
                        child: Transform.scale(
                          scaleX: 1 - 0.55 * beat * beat,
                          child: child,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
