import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'motion/wired_ink_response.dart';
import 'wired_base.dart';
import 'wired_focus_frame.dart';
import 'wired_theme.dart';

/// The paper and ink behind a field that takes typing.
///
/// Internal to the library. The paper colours in a little under a mouse, like
/// every other control's, and stays white once the field is being typed in,
/// when a focus ring goes round it. A field that is switched off has no paper
/// of its own, so it never looks like an empty one.
class WiredFieldFrame extends HookWidget {
  /// Puts paper and ink behind [child].
  const WiredFieldFrame({
    super.key,
    required this.focusNode,
    required this.child,
    this.enabled = true,
    this.hasError = false,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(kSkribbleRadiusInput),
    ),
    this.seed,
    this.alignment = AlignmentDirectional.topStart,
  });

  /// The field's focus.
  final FocusNode focusNode;

  /// The field, laid over the paper.
  final Widget child;

  /// Whether the field can be typed in.
  final bool enabled;

  /// Whether the value needs putting right.
  final bool hasError;

  /// The corners of the outline.
  final BorderRadius borderRadius;

  /// Varies the hand behind the outline.
  final int? seed;

  /// Where [child] sits on the paper when it is the smaller of the two.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => WiredInkResponse(
    builder: (context, states) => _Frame(this, states),
  );
}

class _Frame extends HookWidget {
  const _Frame(this.field, this.states);

  final WiredFieldFrame field;
  final WidgetStatesController states;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final enabled = field.enabled;
    final hasError = enabled && field.hasError;
    final paper = hasError ? theme.errorPaper : theme.fillColor;
    useListenable(field.focusNode);
    final focused = enabled && field.focusNode.hasFocus;
    final inside = useState(false);
    final hovered = inside.value && enabled && !focused;
    useEffect(() {
      states.update(WidgetState.hovered, hovered);
      return null;
    }, [states, hovered]);

    return MouseRegion(
      onEnter: (_) => inside.value = true,
      onExit: (_) => inside.value = false,
      child: Stack(
        // The focus ring reaches past the paper.
        clipBehavior: Clip.none,
        alignment: field.alignment,
        children: [
          Positioned.fill(
            child: WiredFocusFrame(
              focused: focused,
              radius: field.borderRadius.topLeft.x,
              child: WiredCanvas(
                washColor: enabled ? theme.pressedColor(paper) : null,
                painter: WiredRoundedRectangleBase(
                  borderRadius: field.borderRadius,
                  fillColor: paper,
                  borderColor: !enabled
                      ? theme.disabledBorderColor
                      : hasError
                      ? theme.errorColor
                      : theme.controlBorderColor,
                  // Focus draws a ring round it, as round a button, and
                  // leaves the field's own line alone.
                  strokeWidth: hasError
                      ? theme.strokeWidth
                      : theme.controlStrokeWidth,
                ),
                seed: field.seed,
                fillerType: enabled
                    ? RoughFilter.solidFiller
                    : RoughFilter.noFiller,
              ),
            ),
          ),
          field.child,
        ],
      ),
    );
  }
}
