import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';

/// A hand-drawn button corresponding to Flutter's `CupertinoButton`.
///
/// Provides the same API as `CupertinoButton` with a sketchy hand-drawn
/// rounded rectangle border and optional solid fill.
class WiredCupertinoButton extends HookWidget {
  /// The widget below this in the tree.
  final Widget child;

  /// Called when the button is tapped.
  final VoidCallback? onPressed;

  /// The amount of padding around the [child].
  final EdgeInsetsGeometry? padding;

  final bool _filled;

  /// Custom background. The filled constructor reads the theme accent.
  final Color? color;

  /// The color to use when the button is disabled.
  final Color disabledColor;

  /// Minimum size of the button.
  final double minSize;

  /// Opacity when pressed.
  final double pressedOpacity;

  /// Border radius of the button.
  final BorderRadius? borderRadius;

  /// Alignment of the child within the button.
  final AlignmentGeometry alignment;

  /// Creates a hand-drawn Cupertino-style button.
  const WiredCupertinoButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.padding,
    this.color,
    this.disabledColor = WiredPalette.mutedPaper,
    this.minSize = 44,
    this.pressedOpacity = 0.4,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.alignment = Alignment.center,
  }) : _filled = false;

  /// Creates a filled variant, analogous to `CupertinoButton.filled`.
  const WiredCupertinoButton.filled({
    super.key,
    required this.child,
    required this.onPressed,
    this.padding,
    this.disabledColor = WiredPalette.mutedPaper,
    this.minSize = 44,
    this.pressedOpacity = 0.4,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.alignment = Alignment.center,
  }) : color = null,
       _filled = true;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final isPressed = useState(false);
    final enabled = onPressed != null;
    final effectiveFill = enabled
        ? (_filled ? theme.accentColor : color)
        : disabledColor;
    final hasFill = effectiveFill != null;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(8);

    return Semantics(
      button: true,
      enabled: enabled,
      child: buildWiredElement(
        // Focus, taps, the Enter and Space keys, and the hand-drawn focus
        // ring. The listener inside only fades the button while a pointer is
        // down, so it never competes with the tap.
        child: WiredActivatable(
          onActivate: onPressed,
          ringRadius: effectiveRadius.topLeft.x,
          child: Listener(
            onPointerDown: enabled ? (_) => isPressed.value = true : null,
            onPointerUp: enabled ? (_) => isPressed.value = false : null,
            onPointerCancel: enabled ? (_) => isPressed.value = false : null,
            child: AnimatedOpacity(
              opacity: !enabled
                  ? 0.4
                  : isPressed.value
                  ? pressedOpacity
                  : 1.0,
              duration: const Duration(milliseconds: 100),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: minSize,
                  minWidth: minSize,
                ),
                child: Stack(
                  alignment: alignment,
                  children: [
                    Positioned.fill(
                      child: WiredCanvas(
                        painter: WiredRoundedRectangleBase(
                          strokeWidth: _filled
                              ? theme.strokeWidth
                              : theme.controlStrokeWidth,
                          borderRadius: effectiveRadius,
                          fillColor: hasFill ? effectiveFill : theme.fillColor,
                          borderColor: !enabled
                              ? theme.disabledBorderColor
                              : _filled
                              ? theme.borderColor
                              : theme.controlBorderColor,
                        ),
                        fillerType: hasFill || enabled
                            ? RoughFilter.solidFiller
                            : RoughFilter.noFiller,
                      ),
                    ),
                    Padding(
                      padding:
                          padding ??
                          const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(
                          color: hasFill
                              ? theme.onColor(effectiveFill)
                              : theme.textColor,
                          fontSize: 16,
                        ),
                        child: child,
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
