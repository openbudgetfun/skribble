import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'motion/wired_curves.dart';
import 'motion/wired_motion.dart';
import 'wired_floating_paper.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// A dialog on a sheet of paper with a hand-drawn, rounded border.
///
/// Reads fill color from the nearest [WiredTheme] ancestor. The dialog hugs
/// its [child]: the border is drawn around the content, never stretched to
/// the height of the screen.
///
/// Give it a [title] and [actions], and it lays out a whole note: the title
/// over the [child], and the actions side by side at its foot, one under the
/// other when they don't fit. [art] is a picture across the top, such as a
/// small `WiredMeadow`:
///
/// ```dart
/// WiredDialog(
///   art: const WiredMeadow(height: 120, groundHeight: 56),
///   title: const Text('The daisies are out'),
///   actions: [
///     WiredOutlinedButton(onPressed: leave, child: const Text('Leave them')),
///     WiredFilledButton(onPressed: pick, child: const Text('Pick some')),
///   ],
///   child: const Text('Shall we pick a bunch?'),
/// )
/// ```
///
/// A note like this is at most 400 pixels wide. When it is taller than the
/// screen, everything above the actions scrolls.
///
/// Open it with [showWiredDialog], which dims the page with the theme's
/// `scrimColor` and springs the paper in.
class WiredDialog extends HookWidget {
  /// The content of the dialog.
  final Widget child;

  /// A picture across the top of the paper.
  final Widget? art;

  /// What the dialog is about, at 20 pixels in bold.
  final Widget? title;

  /// The answers at the foot of the dialog. Put the loud one last.
  final List<Widget> actions;

  /// Padding around the content.
  final EdgeInsetsGeometry? padding;

  /// The least space kept between the paper and the edges of the screen.
  final EdgeInsets insetPadding;

  /// Creates a dialog with a hand-drawn border.
  const WiredDialog({
    super.key,
    required this.child,
    this.art,
    this.title,
    this.actions = const [],
    this.padding,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 24,
    ),
  });

  @override
  Widget build(BuildContext context) => Dialog(
    // The paper is drawn with the ink, so the two share their corners.
    backgroundColor: const Color(0x00000000),
    elevation: 0,
    shape: const RoundedRectangleBorder(),
    insetPadding: insetPadding,
    child: WiredFloatingPaper(
      margin: const EdgeInsets.all(5),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(24),
        child: art == null && title == null && actions.isEmpty
            ? child
            : _note(),
      ),
    ),
  );

  Widget _note() => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 352),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            primary: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (art case final art?) ...[art, const SizedBox(height: 16)],
                if (title case final title?) ...[
                  Semantics(
                    header: true,
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.3,
                        fontWeight: FontWeight.bold,
                      ),
                      child: title,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                child,
              ],
            ),
          ),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 20),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: 12,
            overflowSpacing: 8,
            children: actions,
          ),
        ],
      ],
    ),
  );
}

/// Opens a dialog over the page, usually a [WiredDialog].
///
/// The page behind it dims to the theme's `scrimColor`, and the paper springs
/// in. With motion turned off, it is there at once. The dialog carries the
/// theme of [context] along, so a dialog opened from a themed section looks
/// like that section.
///
/// Returns what the dialog is popped with, or null when it is dismissed with a
/// tap outside, Escape, or the back gesture. Set [barrierDismissible] to false
/// for a question that needs an answer.
///
/// ```dart
/// final picked = await showWiredDialog<bool>(
///   context: context,
///   builder: (context) => WiredDialog(
///     child: WiredFilledButton(
///       onPressed: () => Navigator.of(context).pop(true),
///       child: const Text('Pick some'),
///     ),
///   ),
/// );
/// ```
Future<T?> showWiredDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  // A dialog opened from a coloured card is still written on the page's paper.
  final theme = WiredThemeScope.paperOf(context);
  final moving = WiredMotion.enabledOf(context);
  return navigator.push(
    RawDialogRoute<T>(
      settings: routeSettings,
      barrierColor: theme.scrimColor,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      transitionDuration: moving
          ? const Duration(milliseconds: 320)
          : Duration.zero,
      transitionBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Interval(0, .4),
        ),
        child: ScaleTransition(
          scale: Tween<double>(begin: .9, end: 1).animate(
            CurvedAnimation(
              parent: animation,
              curve: WiredCurves.springy,
              reverseCurve: Curves.easeIn,
            ),
          ),
          child: child,
        ),
      ),
      pageBuilder: (context, _, _) => SafeArea(
        child: themes.wrap(
          WiredThemeScope(
            data: theme,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}
