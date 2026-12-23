import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// The documentation's own colours, by day and by night.
extension DocsColors on WiredThemeData {
  /// Whether the page is night paper.
  bool get isNight => fillColor.computeLuminance() < .2;

  /// Hairline colour shared by frames, table rules, and the header edge.
  Color get docsRule =>
      WiredPalette.mix(textColor, fillColor, isNight ? .3 : .18);

  /// Secondary copy: groups, breadcrumbs, hints, and quiet labels.
  Color get docsQuietInk => secondaryTextColor;

  /// Links in running text.
  Color get docsLinkInk => isNight
      ? WiredPalette.mix(accentAt(0), textColor, .6)
      : WiredPalette.mix(WiredPalette.magenta, textColor, .55);

  /// Names from code in running text.
  Color get docsCodeInk => isNight
      ? WiredPalette.mix(accentAt(4), textColor, .5)
      : WiredPalette.mix(WiredPalette.grape, textColor, .6);

  /// A panel of the theme's wash [index], strong enough to tell from the
  /// next one and pale enough to read on.
  Color docsPanel(int index) => isNight
      ? WiredPalette.nightTint(accentAt(index), fillColor)
      : tintAt(index, amount: const {2, 5}.contains(index % 6) ? .34 : .24);

  /// The paper that source is written on: the grape panel, faint enough for a
  /// whole screen of it.
  Color get docsCodePaper => isNight
      ? WiredPalette.mix(docsPanel(4), fillColor, .5)
      : tintAt(4, amount: .14);
}

/// A quiet paper surface with corners drawn by the surrounding Wired theme,
/// [outlined] with the full pen where it marks a choice or keyboard focus.
RoughBoxDecoration docsSurface(
  BuildContext context, {
  required Color color,
  bool outlined = false,
  double radius = 8,
}) {
  final theme = WiredTheme.of(context);

  return RoughBoxDecoration(
    shape: RoughBoxShape.roundedRectangle,
    borderRadius: BorderRadius.circular(radius),
    drawConfig: theme.drawConfig,
    filler: SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
    fillStyle: RoughDrawingStyle(color: color),
    borderStyle: RoughDrawingStyle(
      color: outlined ? theme.borderColor : const Color(0x00000000),
      width: outlined ? theme.strokeWidth : 0,
    ),
  );
}

/// A rough rounded outline that groups related content, over [color] if there
/// is one.
RoughBoxDecoration docsFrame(
  BuildContext context, {
  double radius = 12,
  Color? color,
}) {
  final theme = WiredTheme.of(context);

  return RoughBoxDecoration(
    shape: RoughBoxShape.roundedRectangle,
    borderRadius: BorderRadius.circular(radius),
    drawConfig: theme.drawConfig,
    fillStyle: color == null ? null : RoughDrawingStyle(color: color),
    filler: color == null
        ? null
        : SolidFiller(FillerConfig.build(drawConfig: theme.drawConfig)),
    borderStyle: RoughDrawingStyle(
      color: theme.surfaceBorderColor(color),
      width: theme.surfaceStrokeWidth,
    ),
  );
}

/// A drawn line that parts the menu, the header, and the page.
class DocsRule extends HookWidget {
  /// Creates a rule across the width there is, or down the height there is
  /// when it is [vertical].
  const DocsRule({this.vertical = false, super.key});

  /// Whether the rule stands between two columns.
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // Room for the line to wander in.
    final extent = theme.inkExtent;
    return SizedBox(
      width: vertical ? extent : double.infinity,
      height: vertical ? double.infinity : extent,
      child: WiredCanvas(
        painter: WiredLineBase(
          x1: vertical ? extent / 2 : 0,
          y1: vertical ? 0 : extent / 2,
          x2: vertical ? extent / 2 : double.infinity,
          y2: vertical ? double.infinity : extent / 2,
          strokeWidth: theme.surfaceStrokeWidth,
          borderColor: theme.surfaceBorderColor(),
        ),
        fillerType: RoughFilter.noFiller,
      ),
    );
  }
}

/// Keyboard-accessible documentation action without a permanent underline.
class DocsAction extends HookWidget {
  /// Creates a compact action, optionally representing a selected link.
  const DocsAction({
    required this.onPressed,
    required this.child,
    this.selected,
    this.link = false,
    this.dense = false,
    super.key,
  });

  /// Invoked by pointer, keyboard, or accessibility activation.
  final VoidCallback onPressed;

  /// The visible label.
  final Widget child;

  /// Whether this action represents the current choice, or null for an action
  /// that does not participate in a selection.
  final bool? selected;

  /// Whether the action navigates to a document.
  final bool link;

  /// Whether to use the compact 36-pixel height for dense lists and segmented
  /// choices instead of the standard 44-pixel target.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focused = useState(false);
    final hovered = useState(false);

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (value) => focused.value = value,
      onShowHoverHighlight: (value) => hovered.value = value,
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            onPressed();
            return null;
          },
        ),
      },
      child: Semantics(
        button: !link,
        link: link,
        selected: selected,
        onTap: onPressed,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onPressed,
          child: Stack(
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              // The current choice has a line of its own already, so keyboard
              // focus draws a second one around it.
              if (focused.value && selected == true)
                Positioned.fill(
                  left: -3,
                  top: -3,
                  right: -3,
                  bottom: -3,
                  child: DecoratedBox(
                    decoration: docsSurface(
                      context,
                      color: const Color(0x00000000),
                      outlined: true,
                      radius: 11,
                    ),
                  ),
                ),
              DecoratedBox(
                // Not a Container, which would make room for the line and so
                // move everything beside it.
                decoration: selected == true || hovered.value || focused.value
                    ? docsSurface(
                        context,
                        color: selected == true
                            ? theme.markerColor
                            : hovered.value
                            ? theme.docsPanel(1)
                            : const Color(0x00000000),
                        outlined: focused.value || selected == true,
                      )
                    : const BoxDecoration(),
                child: Container(
                  constraints: BoxConstraints(minHeight: dense ? 36 : 44),
                  // skribble's ink padding: 8 above and below, 12 at the
                  // sides.
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: dense ? 8 : 9,
                  ),
                  child: DefaultTextStyle.merge(
                    // On the marker at night, the ink is the dark one.
                    style: TextStyle(
                      color: selected == true ? theme.onMarkerColor : null,
                      fontWeight: selected == true && link
                          ? FontWeight.w600
                          : null,
                    ),
                    // In the middle of its height, and at the start of its
                    // width.
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
