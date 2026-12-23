import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../design_tokens.g.dart';
import '../wired_theme.dart';
import 'wired_draw.dart';
import 'wired_ink_interaction.dart';
import 'wired_motion.dart';

/// Internal bridge from a control's states to its ink.
///
/// It turns the states into two animations for the ink below it: the pen's
/// pressure ([pressureOf]) and how far the fill has moved towards its pressed
/// colour ([washOf]). It also says whether the control has keyboard focus
/// ([focusOf]), for a control that draws its focus ring round one part of
/// itself. The underlying control keeps gesture, focus, and semantics
/// ownership.
class WiredInkResponse extends StatefulWidget {
  /// Builds a control using the supplied states controller.
  const WiredInkResponse({super.key, required this.builder, this.interaction});

  /// Optional per-control override of the theme's interaction style.
  final WiredInkInteraction? interaction;

  /// Must pass the controller to the underlying Flutter control.
  final Widget Function(BuildContext context, WidgetStatesController states)
  builder;

  /// Returns the nearest button's ink pressure, respecting motion policy.
  static Animation<double>? pressureOf(BuildContext context) {
    if (!WiredMotion.enabledOf(context)) return null;
    final pressure = context
        .dependOnInheritedWidgetOfExactType<_InkPressure>()
        ?.pressure;

    if (pressure == null || TickerMode.of(context)) return pressure;
    return AlwaysStoppedAnimation(pressure.value);
  }

  /// How far the nearest control's fill has moved towards its pressed colour:
  /// half way under a mouse, and all the way while it is held.
  ///
  /// This is feedback, not decoration, so it still answers when motion is off
  /// or the theme's ink interaction is `none`. It then changes at once instead
  /// of fading.
  static Animation<double>? washOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InkPressure>()?.wash;

  /// Whether the nearest control has keyboard focus. Null outside a control.
  static ValueListenable<bool>? focusOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InkPressure>()?.focus;

  @override
  State<WiredInkResponse> createState() => _WiredInkResponseState();
}

class _WiredInkResponseState extends State<WiredInkResponse>
    with TickerProviderStateMixin {
  final _states = WidgetStatesController();
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: kSkribbleMotionPressMs),
  );
  late final AnimationController _wash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: kSkribbleMotionPressMs),
  );
  final _focus = ValueNotifier<bool>(false);
  bool _enabled = true;
  bool _pressed = false;
  WiredInkInteraction _interaction = WiredInkInteraction.pressure;
  late final _redraw = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: kSkribbleMotionBoilMs),
  );
  late final Animation<double> _drawProgress = _redraw.drive(
    CurveTween(curve: Curves.easeOutCubic),
  );
  Animation<double>? _parentProgress;
  Animation<double>? _combinedProgress;

  @override
  void initState() {
    super.initState();
    _states.addListener(_updatePressure);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enabled = WiredMotion.enabledOf(context) && TickerMode.of(context);
    _interaction = widget.interaction ?? WiredTheme.of(context).inkInteraction;
    _parentProgress = WiredDrawTransition.progressOf(context);
    _combinedProgress = _parentProgress == null
        ? _drawProgress
        : _InkProgress(first: _parentProgress!, next: _drawProgress);
    _updatePressure();
  }

  @override
  void didUpdateWidget(WiredInkResponse oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.interaction == widget.interaction) return;
    _interaction = widget.interaction ?? WiredTheme.of(context).inkInteraction;
    _updatePressure();
  }

  void _updatePressure() {
    final states = _states.value;
    final off = states.contains(WidgetState.disabled);
    _focus.value = !off && states.contains(WidgetState.focused);
    final wash = off
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? 1.0
        : states.contains(WidgetState.hovered)
        ? 0.5
        : 0.0;

    if (_enabled) {
      _wash.animateTo(wash, curve: Curves.easeOutCubic);
    } else {
      _wash.value = wash;
    }

    final idle = !_enabled || off || _interaction == WiredInkInteraction.none;
    final pressed = states.contains(WidgetState.pressed);

    if (idle || _interaction != WiredInkInteraction.redraw) {
      _redraw.value = 1;
    } else if (pressed && !_pressed) {
      _redraw.forward(from: 0);
    }

    _pressed = pressed;
    final target = idle
        ? 0.0
        : states.contains(WidgetState.pressed)
        ? 1.0
        : states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.focused)
        ? 0.5
        : 0.0;

    if (idle) {
      _controller.value = target;
    } else {
      _controller.animateTo(target, curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _states.removeListener(_updatePressure);
    _states.dispose();
    _focus.dispose();
    _controller.dispose();
    _wash.dispose();
    _redraw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _InkPressure(
    pressure: _controller,
    wash: _wash,
    focus: _focus,
    child: WiredDrawTransition(
      progress: _combinedProgress ?? _drawProgress,
      child: Builder(builder: (context) => widget.builder(context, _states)),
    ),
  );
}

/// Interaction ink never reveals more than an enclosing entrance permits.
class _InkProgress extends CompoundAnimation<double> {
  _InkProgress({required super.first, required super.next});

  @override
  double get value => math.min(first.value, next.value);
}

/// Shields what a control holds from the control's own feedback.
///
/// A pressed row reacts with its paper. The switch at its end and the pictures
/// in it are drawn with a resting pen.
class WiredInkRest extends StatelessWidget {
  /// Draws [child] with a resting pen inside a control.
  const WiredInkRest({super.key, required this.child});

  /// What the control holds.
  final Widget child;

  @override
  Widget build(BuildContext context) => _InkPressure(child: child);
}

class _InkPressure extends InheritedWidget {
  const _InkPressure({
    this.pressure,
    this.wash,
    this.focus,
    required super.child,
  });
  final Animation<double>? pressure;
  final Animation<double>? wash;
  final ValueListenable<bool>? focus;

  @override
  bool updateShouldNotify(_InkPressure oldWidget) =>
      pressure != oldWidget.pressure ||
      wash != oldWidget.wash ||
      focus != oldWidget.focus;
}
