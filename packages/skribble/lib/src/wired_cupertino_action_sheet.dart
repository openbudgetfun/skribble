import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_activatable.dart';
import 'wired_base.dart';
import 'wired_floating_paper.dart';
import 'wired_focus_frame.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// A hand-drawn action sheet corresponding to `CupertinoActionSheet`.
///
/// Provides the same title/message/actions/cancelButton API as
/// `CupertinoActionSheet` with sketchy hand-drawn rounded rectangle
/// borders.
class WiredCupertinoActionSheet extends HookWidget {
  /// The optional title at the top of the action sheet.
  final Widget? title;

  /// Optional descriptive message below the title.
  final Widget? message;

  /// The action buttons.
  final List<Widget> actions;

  /// The cancel button at the bottom, separated by a gap.
  final Widget? cancelButton;

  /// Scroll controller for the actions list.
  final ScrollController? actionScrollController;

  /// Scroll controller for the message section.
  final ScrollController? messageScrollController;

  /// Creates a hand-drawn action sheet.
  const WiredCupertinoActionSheet({
    super.key,
    this.title,
    this.message,
    this.actions = const [],
    this.cancelButton,
    this.actionScrollController,
    this.messageScrollController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return buildWiredElement(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Main section: title + message + actions
              WiredFloatingPaper(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title + message
                      if (title != null || message != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (title != null)
                                DefaultTextStyle.merge(
                                  style: TextStyle(
                                    color: theme.secondaryTextColor,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                  child: title!,
                                ),
                              if (title != null && message != null)
                                const SizedBox(height: 4),
                              if (message != null)
                                DefaultTextStyle.merge(
                                  style: TextStyle(
                                    color: theme.secondaryTextColor,
                                    fontSize: 15,
                                  ),
                                  textAlign: TextAlign.center,
                                  child: message!,
                                ),
                            ],
                          ),
                        ),
                      // Separator before actions
                      if ((title != null || message != null) &&
                          actions.isNotEmpty)
                        SizedBox(
                          height: theme.inkExtent,
                          child: WiredCanvas(
                            painter: WiredLineBase(
                              strokeWidth: theme.surfaceStrokeWidth,
                              x1: 0,
                              y1: 1,
                              x2: double.maxFinite,
                              y2: 1,
                              borderColor: theme.surfaceBorderColor(),
                            ),
                            fillerType: RoughFilter.noFiller,
                          ),
                        ),
                      // Action buttons
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0)
                          SizedBox(
                            height: theme.inkExtent,
                            child: WiredCanvas(
                              painter: WiredLineBase(
                                strokeWidth: theme.surfaceStrokeWidth,
                                x1: 0,
                                y1: 1,
                                x2: double.maxFinite,
                                y2: 1,
                                borderColor: theme.surfaceBorderColor(),
                              ),
                              fillerType: RoughFilter.noFiller,
                            ),
                          ),
                        actions[i],
                      ],
                    ],
                  ),
                ),
              ),
              // Cancel button
              if (cancelButton != null) ...[
                const SizedBox(height: 8),
                WiredFloatingPaper(
                  child: SizedBox(width: double.infinity, child: cancelButton),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// An action button for [WiredCupertinoActionSheet],
/// corresponding to `CupertinoActionSheetAction`.
class WiredCupertinoActionSheetAction extends HookWidget {
  /// The label of the action.
  final Widget child;

  /// Called when the action is tapped.
  final VoidCallback onPressed;

  /// Whether this is the default (bold) action.
  final bool isDefaultAction;

  /// Whether this is a destructive (red) action.
  final bool isDestructiveAction;

  /// Creates an action button for a [WiredCupertinoActionSheet].
  const WiredCupertinoActionSheetAction({
    super.key,
    required this.child,
    required this.onPressed,
    this.isDefaultAction = false,
    this.isDestructiveAction = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Semantics(
      button: true,
      enabled: true,
      child: WiredActivatable(
        onActivate: onPressed,
        showRing: false,
        // The paper lies just inside the rules above and below the action.
        child: WiredBacking(
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: isDestructiveAction
                      ? theme.errorColor
                      : theme.textColor,
                  fontSize: 20,
                  fontWeight: isDefaultAction
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [WiredCupertinoActionSheet] as a modal bottom sheet.
Future<T?> showWiredCupertinoActionSheet<T>({
  required BuildContext context,
  Widget? title,
  Widget? message,
  List<Widget> actions = const [],
  Widget? cancelButton,
}) {
  final theme = WiredThemeScope.paperOf(context);
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(),
    clipBehavior: Clip.none,
    barrierColor: theme.scrimColor,
    builder: (context) => WiredThemeScope(
      data: theme,
      child: WiredCupertinoActionSheet(
        title: title,
        message: message,
        actions: actions,
        cancelButton: cancelButton,
      ),
    ),
  );
}
