import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';

import 'generated/skribble_glyphs.g.dart';
import 'wired_activatable.dart';
import 'wired_focus_frame.dart';
import 'wired_icon.dart';
import 'wired_tap_target.dart';

/// The hand-drawn close mark at the end of a deletable chip.
///
/// Internal to the library and deliberately not exported from the package
/// barrel. It is its own labelled button, so a screen reader can reach the
/// delete action separately from the chip, and a keyboard user can focus it
/// and press Enter or Space.
class WiredChipDeleteButton extends StatelessWidget {
  /// Creates the delete button for a chip.
  const WiredChipDeleteButton({
    super.key,
    required this.onDeleted,
    required this.color,
    this.semanticLabel,
  });

  /// Called when the mark is tapped or activated from the keyboard.
  final VoidCallback onDeleted;

  /// The colour of the close mark.
  final Color color;

  /// The label read for the button. Defaults to `Delete`.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: true,
      label: semanticLabel ?? 'Delete',
      // Its own 32-pixel target inside the chip, so the small mark is easy
      // to hit. [WiredChipContent] keeps it out of the chip's padding, so
      // a deletable chip is as tall as any other.
      child: WiredTapTarget(
        minSize: const Size.square(32),
        child: WiredActivatable(
          onActivate: onDeleted,
          showRing: false,
          child: WiredBacking(
            // A round one that stays inside the chip's outline.
            radius: 16,
            margin: const EdgeInsets.all(-4),
            gap: -1,
            child: WiredSvgIcon(
              data: SkribbleGlyphs.close,
              size: 18,
              color: color,
              weight: 400,
            ),
          ),
        ),
      ),
    );
  }
}

/// The row inside a chip's ink: an optional avatar, the label, and an
/// optional close mark.
///
/// Internal to the library. The close mark's touch area runs to the ink
/// instead of adding to the padding, so chips with and without one share a
/// height and line up in a row.
class WiredChipContent extends HookWidget {
  /// Creates a chip's content.
  const WiredChipContent({
    super.key,
    required this.label,
    this.avatar,
    this.delete,
    this.enabled = true,
  });

  /// The chip's label.
  final Widget label;

  /// A widget shown before the label.
  final Widget? avatar;

  /// The close mark, a [WiredChipDeleteButton].
  final Widget? delete;

  /// Whether the chip is switched on. A photo or drawing has no muted ink of
  /// its own, so the avatar of a chip that is off fades.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hasDelete = delete != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              // An avatar is round, so it sits closer to the chip's end.
              avatar == null
                  ? kSkribbleButtonPaddingHorizontal
                  : kSkribbleInkPaddingHorizontal,
              kSkribbleButtonPaddingVertical,
              hasDelete ? 0 : kSkribbleButtonPaddingHorizontal,
              kSkribbleButtonPaddingVertical,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (avatar != null) ...[
                  if (enabled) avatar! else Opacity(opacity: .6, child: avatar),
                  const SizedBox(width: 8),
                ],
                Flexible(child: label),
              ],
            ),
          ),
        ),
        if (hasDelete)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: delete,
          ),
      ],
    );
  }
}
