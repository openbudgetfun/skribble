import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';
import 'motion/wired_draw.dart';
import 'motion/wired_ink_response.dart';
import 'rough/skribble_rough.dart';
import 'wired_text_button.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// Shows a hand-drawn snack bar: a slip of paper at the foot of the page.
///
/// [content] is usually a [Text]. It is written on the theme's paper, after
/// [leading], such as a small doodle. An [action] sits at its end as a
/// `WiredTextButton`, and closes the snack bar when it is pressed.
///
/// Pass a [WiredSnackBarContent] as [content] to lay the slip out yourself;
/// [leading], [color], and [action] are then left to it.
void showWiredSnackBar(
  BuildContext context, {
  required Widget content,
  Widget? leading,
  Color? color,
  Duration duration = const Duration(seconds: 4),
  SnackBarAction? action,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final theme = WiredThemeScope.paperOf(context);
  final slip = content is WiredSnackBarContent
      ? content
      : WiredSnackBarContent(
          leading: leading,
          color: color,
          action: switch (action) {
            null => null,
            final action => WiredTextButton(
              onPressed: () {
                action.onPressed();
                messenger.hideCurrentSnackBar(
                  reason: SnackBarClosedReason.action,
                );
              },
              child: Text(action.label),
            ),
          },
          child: content,
        );
  messenger.showSnackBar(
    SnackBar(
      // The messenger sits above the page, so the slip carries the page's
      // theme along.
      content: Align(
        // A short line on a wide screen is easier to read, and to reach.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: WiredThemeScope(data: theme, child: slip),
        ),
      ),
      duration: duration,
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(),
      padding: EdgeInsets.zero,
    ),
  );
}

/// A snack bar content wrapper with a hand-drawn border.
///
/// The snack bar content is wrapped in [Semantics] for accessibility, providing
/// screen readers with the content and action information.
class WiredSnackBarContent extends HookWidget {
  /// The message, drawn at 16 logical pixels in the theme's text color.
  final Widget child;

  /// Optional widget shown after the message, such as a button.
  final Widget? action;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// Drawn before the message, such as an icon or a small doodle.
  final Widget? leading;

  /// The colour of the slip. Null uses the theme's paper.
  final Color? color;

  /// Creates snack bar content with a hand-drawn border around [child].
  const WiredSnackBarContent({
    super.key,
    required this.child,
    this.action,
    this.semanticLabel,
    this.leading,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    final page = WiredTheme.of(context);
    final theme = color == null ? page : page.inkOn(color);
    return Semantics(
      label: semanticLabel,
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: RoughBoxDecoration(
          progress: WiredDrawTransition.progressOf(context),
          pressure: WiredInkResponse.pressureOf(context),
          drawConfig: page.drawConfig,
          shape: RoughBoxShape.roundedRectangle,
          borderRadius: BorderRadius.circular(kSkribbleRadiusCard),
          borderStyle: RoughDrawingStyle(
            // It floats over the page, so its edge has to hold its own
            // against whatever is drawn there.
            width: page.controlStrokeWidth,
            color: page.borderColor,
          ),
          fillStyle: RoughDrawingStyle(color: color ?? page.fillColor),
          filler: SolidFiller(FillerConfig.build(drawConfig: page.drawConfig)),
        ),
        child: WiredThemeScope(
          data: theme,
          child: Row(
            children: [
              if (leading case final leading?) ...[
                leading,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: DefaultTextStyle.merge(
                  style: const TextStyle(fontSize: 16),
                  child: child,
                ),
              ),
              if (action != null) ...[const SizedBox(width: 8), action!],
            ],
          ),
        ),
      ),
    );
  }
}
