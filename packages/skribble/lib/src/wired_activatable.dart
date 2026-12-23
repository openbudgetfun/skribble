import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_ink_response.dart';
import 'wired_focus_frame.dart';

/// Keyboard, focus, and hover chrome for hand-rolled tappable controls.
///
/// Material controls (which `WiredButtonBase` wraps) get focus, keyboard
/// activation, and pointer states for free. Widgets built directly on
/// `GestureDetector` do not. This wrapper supplies the missing layers without
/// pulling in Material, so a sketchy control stays activatable from a
/// keyboard and traversable by focus even before its Material wrapper is
/// retired.
///
/// It also passes the control's states down to its ink: a `WiredCanvas` or a
/// `RoughBoxDecoration` inside it presses its pen harder, and moves its fill
/// towards its `washColor`, while the control is hovered or held.
///
/// It is deliberately internal (not exported from the barrel): the public
/// widgets own their own semantics and simply forward an activation callback.
class WiredActivatable extends HookWidget {
  /// Creates the wrapper.
  ///
  /// When [enabled] is false, the control is dropped from focus traversal and
  /// ignores keyboard and pointer activation.
  const WiredActivatable({
    super.key,
    required this.child,
    this.onActivate,
    this.enabled = true,
    this.autofocus = false,
    this.focusNode,
    this.states,
    this.ringRadius = 10,
    this.ringGap = kWiredFocusRingGap,
    this.showRing = true,
  });

  /// Receives the control's pressed, hovered, focused, and disabled states,
  /// for a control that sets up its own `WiredInkResponse`. Null makes this
  /// widget set one up.
  final WidgetStatesController? states;

  /// The corner radius of the drawn control, which the focus ring follows. A
  /// large one makes the ring a pill or a circle.
  final double ringRadius;

  /// How far the focus ring's line runs outside [child]. Negative brings it
  /// inside.
  final double ringGap;

  /// Whether to draw the focus ring round the whole of [child]. False leaves
  /// it to a [WiredFocusFrame] further in, round the part that stands for the
  /// control, such as the marker pill of a tab.
  final bool showRing;

  /// The control being wrapped.
  final Widget child;

  /// Called on tap, Space, or Enter. Null behaves like [enabled] `false`.
  final VoidCallback? onActivate;

  /// Whether the control can be activated or focused.
  final bool enabled;

  /// Whether to focus this control when nothing else is focused.
  final bool autofocus;

  /// An optional externally supplied focus node.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final states = this.states;
    return states == null
        ? WiredInkResponse(
            builder: (context, states) => _Detector(this, states),
          )
        : _Detector(this, states);
  }
}

/// The focus, keyboard, and pointer half of [WiredActivatable].
class _Detector extends HookWidget {
  const _Detector(this.control, this.states);

  final WiredActivatable control;
  final WidgetStatesController states;

  @override
  Widget build(BuildContext context) {
    final onActivate = control.onActivate;
    final focusNode = control.focusNode;
    final canActivate = control.enabled && onActivate != null;
    // The detector below owns `canRequestFocus`. `useFocusNode` would reset it
    // on every rebuild, so a control that cannot be activated would flip its
    // node on each rebuild and notify listeners, scheduling another frame.
    final ownNode = useMemoized(
      () => FocusNode(debugLabel: 'WiredActivatable'),
    );
    useEffect(() => ownNode.dispose, [ownNode]);
    final resolvedNode = focusNode ?? ownNode;
    final isFocused = useState(false);

    // Only the control itself: a chip does not light up along with the close
    // mark inside it.
    void showFocus() {
      isFocused.value = resolvedNode.hasPrimaryFocus;
      states.update(WidgetState.focused, resolvedNode.hasPrimaryFocus);
    }

    // Rebuild when the node's primary focus changes so the ring repaints even
    // if the caller owns the node and we never see a focus callback.
    useEffect(() {
      resolvedNode.addListener(showFocus);
      return () => resolvedNode.removeListener(showFocus);
    }, [resolvedNode, states]);

    useEffect(() {
      states.update(WidgetState.disabled, !canActivate);
      if (!canActivate) {
        states
          ..update(WidgetState.pressed, false)
          ..update(WidgetState.hovered, false);
      }
      return null;
    }, [states, canActivate]);

    void setPressed(bool value) => states.update(WidgetState.pressed, value);

    return FocusableActionDetector(
      enabled: canActivate,
      focusNode: resolvedNode,
      autofocus: control.autofocus,
      mouseCursor: canActivate
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onShowFocusHighlight: (_) => showFocus(),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (intent) {
            onActivate?.call();
            return null;
          },
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (intent) {
            onActivate?.call();
            return null;
          },
        ),
      },
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      child: MouseRegion(
        // Not the detector's own hover callback, which waits until a mouse has
        // been clicked on a device that is mostly touched.
        onEnter: (_) => states.update(WidgetState.hovered, canActivate),
        onExit: (_) => states.update(WidgetState.hovered, false),
        child: GestureDetector(
          // A control without a drawn frame still takes a tap anywhere in it,
          // rather than handing the gaps in its ink to whatever is underneath.
          behavior: HitTestBehavior.opaque,
          onTap: canActivate ? onActivate : null,
          onTapDown: canActivate ? (_) => setPressed(true) : null,
          onTapUp: canActivate ? (_) => setPressed(false) : null,
          onTapCancel: canActivate ? () => setPressed(false) : null,
          child: control.showRing
              ? WiredFocusFrame(
                  focused: isFocused.value,
                  radius: control.ringRadius,
                  gap: control.ringGap,
                  child: control.child,
                )
              : control.child,
        ),
      ),
    );
  }
}
