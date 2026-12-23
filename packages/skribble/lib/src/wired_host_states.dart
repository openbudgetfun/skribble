import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_ink_response.dart';

/// Passes the states of a control that handles its own pointer and keys, such as
/// a slider, down to its ink, as `WiredActivatable` does for a button.
///
/// Internal to the library. The ink inside takes the theme's `pressedColor`
/// while the control is hovered and held. Its focus ring shows for a reader who
/// arrives with the keyboard or presses a key, and stays away while a mouse or
/// a finger uses it.
class WiredHostStates extends HookWidget {
  /// Follows the pointer and the keyboard over [child].
  const WiredHostStates({
    super.key,
    required this.child,
    required this.enabled,
    this.onStep,
  });

  /// The control.
  final Widget child;

  /// Whether the control can be used.
  final bool enabled;

  /// Moves a slider's value one step up (1) or down (-1), for one with no
  /// keyboard handling of its own. Null leaves the keys, and the focus, to the
  /// control inside.
  final ValueChanged<int>? onStep;

  @override
  Widget build(BuildContext context) => WiredInkResponse(
    builder: (context, states) => _States(this, states),
  );
}

class _States extends HookWidget {
  const _States(this.host, this.states);

  final WiredHostStates host;
  final WidgetStatesController states;

  @override
  Widget build(BuildContext context) {
    final enabled = host.enabled;
    final onStep = host.onStep;
    final byPointer = useRef(false);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The Focus widget below owns `canRequestFocus`, which `useFocusNode`
    // would reset on every rebuild.
    final node = useMemoized(() => FocusNode(debugLabel: 'WiredHostStates'));
    useEffect(() => node.dispose, [node]);
    // A control that was clicked shows its ring from the first key on. The one
    // inside may take the keys for itself, so they are only seen here.
    useEffect(() {
      bool onAnyKey(KeyEvent event) {
        if (node.hasFocus) states.update(WidgetState.focused, true);
        return false;
      }

      HardwareKeyboard.instance.addHandler(onAnyKey);
      return () => HardwareKeyboard.instance.removeHandler(onAnyKey);
    }, [node, states]);
    useEffect(() {
      states.update(WidgetState.disabled, !enabled);
      if (!enabled) {
        states
          ..update(WidgetState.pressed, false)
          ..update(WidgetState.hovered, false);
      }
      return null;
    }, [states, enabled]);

    void release() {
      states.update(WidgetState.pressed, false);
      // The control asks for focus as it is used, which must not count as
      // arriving by keyboard.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => byPointer.value = false,
      );
    }

    KeyEventResult onKey(FocusNode node, KeyEvent event) {
      if (event is KeyUpEvent) return KeyEventResult.ignored;
      final direction = switch (event.logicalKey) {
        LogicalKeyboardKey.arrowUp => 1,
        LogicalKeyboardKey.arrowDown => -1,
        LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
        LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
        _ => 0,
      };
      if (direction == 0 || onStep == null) return KeyEventResult.ignored;
      onStep(direction);
      return KeyEventResult.handled;
    }

    return Focus(
      focusNode: node,
      canRequestFocus: enabled && onStep != null,
      skipTraversal: !enabled || onStep == null,
      includeSemantics: onStep != null,
      onFocusChange: (focused) =>
          states.update(WidgetState.focused, focused && !byPointer.value),
      onKeyEvent: enabled ? onKey : null,
      child: MouseRegion(
        onEnter: (_) => states.update(WidgetState.hovered, enabled),
        onExit: (_) => states.update(WidgetState.hovered, false),
        child: Listener(
          onPointerDown: (_) {
            if (!enabled) return;
            byPointer.value = true;
            states
              ..update(WidgetState.pressed, true)
              ..update(WidgetState.focused, false);
          },
          onPointerUp: (_) => release(),
          onPointerCancel: (_) => release(),
          child: host.child,
        ),
      ),
    );
  }
}
