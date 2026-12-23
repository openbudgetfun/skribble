import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'design_tokens.g.dart';
import 'motion/wired_curves.dart';
import 'motion/wired_motion.dart';
import 'rough/skribble_rough.dart';
import 'wired_base.dart';
import 'wired_floating_paper.dart';
import 'wired_menu_paper.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// The space kept between a menu and the screen's safe edges.
const double _kScreenMargin = 8;

/// Opens a menu on a sheet of paper beside the widget [context] belongs to.
///
/// Internal to the library. `WiredCombo`, `WiredPopupMenuButton`, and
/// `WiredContextMenu` all open with it, so their menus look and move alike.
///
/// The menu opens under its owner, or over it when the space below is short,
/// and stays within the safe area of the screen. [width] fixes its width; null
/// makes it as wide as its widest row, between 200 and 280 pixels. [alignEnd]
/// lines its end up with the owner's end, for a button in a corner. [scrim]
/// dims the page behind it.
///
/// The menu takes focus. The arrow keys move between its rows, and Escape or a
/// tap outside closes it.
Future<T?> showWiredMenu<T>({
  required BuildContext context,
  required String semanticLabel,
  required List<Widget> Function(BuildContext context) rows,
  double? width,
  double gap = 6,
  bool alignEnd = false,
  bool scrim = false,
}) async {
  final navigator = Navigator.maybeOf(context);
  final renderBox = context.findRenderObject() as RenderBox?;
  if (navigator == null ||
      renderBox == null ||
      !renderBox.attached ||
      !renderBox.hasSize) {
    return null;
  }
  final overlay = navigator.overlay?.context.findRenderObject() as RenderBox?;
  final anchor =
      renderBox.localToGlobal(Offset.zero, ancestor: overlay) & renderBox.size;
  // The route is built under the navigator, above any theme the menu's owner
  // sits in, so it carries along the theme of the paper under its owner.
  final theme = WiredThemeScope.paperOf(context);
  final moving = WiredMotion.enabledOf(context);

  return navigator.push(
    RawDialogRoute<T>(
      barrierColor: scrim
          ? theme.scrimColor.withValues(alpha: theme.scrimColor.a * .6)
          : null,
      barrierLabel: 'Dismiss menu',
      transitionDuration: moving
          ? const Duration(milliseconds: 260)
          : Duration.zero,
      transitionBuilder: (context, animation, _, child) =>
          _MenuEntrance(animation: animation, anchor: anchor, child: child),
      // Routes sit outside the page's text style, so the menu starts a plain
      // one for the theme to fill in.
      pageBuilder: (routeContext, _, _) => DefaultTextStyle(
        style: const TextStyle(),
        child: WiredThemeScope(
          data: theme,
          child: Builder(
            builder: (context) => CustomSingleChildLayout(
              delegate: _MenuLayout(
                anchor: anchor,
                safe:
                    MediaQuery.paddingOf(context) +
                    MediaQuery.viewInsetsOf(context),
                textDirection: Directionality.of(context),
                gap: gap,
                alignEnd: alignEnd,
              ),
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: semanticLabel,
                child: ConstrainedBox(
                  constraints: width == null
                      ? const BoxConstraints(minWidth: 200, maxWidth: 280)
                      : BoxConstraints.tightFor(width: width),
                  child: IntrinsicWidth(
                    child: WiredMenuSheet(children: rows(context)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A menu's rows on their sheet of paper, scrolling when they do not fit.
///
/// Internal to the library.
class WiredMenuSheet extends HookWidget {
  /// Creates a sheet of [children], usually [WiredMenuRow]s.
  const WiredMenuSheet({super.key, required this.children});

  /// The rows, from the top.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => WiredFloatingPaper(
    radius: const BorderRadius.all(Radius.circular(kSkribbleRadiusInput)),
    child: SingleChildScrollView(
      primary: false,
      padding: kWiredMenuPadding,
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

/// One row of an open menu.
///
/// Internal to the library. The [picked] row is swiped with the marker and
/// inked with the full pen. A row under the pointer takes a soft wash, and the
/// row the keyboard is on is outlined as well.
class WiredMenuRow extends HookWidget {
  /// Creates a row that reads [child].
  const WiredMenuRow({
    super.key,
    required this.child,
    required this.onActivate,
    this.leading,
    this.picked = false,
    this.current = false,
    this.autofocus = false,
    this.enabled = true,
    this.color,
  });

  /// The row's label.
  final Widget child;

  /// Drawn before the label, such as an icon.
  final Widget? leading;

  /// Called on a tap, Enter, or Space.
  final VoidCallback onActivate;

  /// Whether the row is the current choice.
  final bool picked;

  /// Whether the keyboard is on the row while focus stays elsewhere, as in the
  /// suggestions under a text field.
  final bool current;

  /// Whether the row takes focus when the menu opens.
  final bool autofocus;

  /// Whether the row can be chosen.
  final bool enabled;

  /// The label's ink. Null uses the theme's.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focused = useState(false);
    final hovered = useState(false);
    final onRow = focused.value || current;

    // A long list opens at the current choice.
    useEffect(() {
      if (!picked && !current) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Scrollable.maybeOf(context)?.position.ensureVisible(
            context.findRenderObject()!,
            alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
            alignment: .5,
          );
        }
      });
      return null;
    }, [picked, current]);

    final wash = switch ((picked, onRow || hovered.value)) {
      (true, _) => theme.markerColor,
      (false, true) => theme.tintAt(1),
      _ => null,
    };
    final ink = !enabled
        ? theme.disabledTextColor
        : wash == null || (color != null && !picked)
        ? color ?? theme.textColor
        : theme.onColor(wash);

    return Semantics(
      button: true,
      enabled: enabled,
      selected: picked ? true : null,
      child: FocusableActionDetector(
        enabled: enabled,
        autofocus: autofocus,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => focused.value = value,
        onShowHoverHighlight: (value) => hovered.value = value,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              onActivate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onActivate : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: DecoratedBox(
              decoration: wash == null
                  ? const BoxDecoration()
                  : RoughBoxDecoration(
                      drawConfig: theme.drawConfig,
                      shape: RoughBoxShape.roundedRectangle,
                      borderRadius: BorderRadius.circular(10),
                      borderStyle: RoughDrawingStyle(
                        width: picked
                            ? theme.strokeWidth
                            : theme.controlStrokeWidth,
                        color: picked || onRow ? theme.borderColor : wash,
                      ),
                      fillStyle: RoughDrawingStyle(color: wash),
                      filler: SolidFiller(
                        FillerConfig.build(drawConfig: theme.drawConfig),
                      ),
                    ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(color: ink),
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: ink,
                        fontWeight: picked ? FontWeight.bold : null,
                      ),
                      child: Row(
                        children: [
                          if (leading case final leading?) ...[
                            leading,
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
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
          ),
        ),
      ),
    );
  }
}

/// The line that keeps actions that destroy something apart from the rest.
///
/// Internal to the library.
class WiredMenuRule extends HookWidget {
  /// Creates a rule as wide as the menu's rows.
  const WiredMenuRule({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: theme.inkExtent,
        child: WiredCanvas(
          painter: WiredLineBase(
            strokeWidth: theme.surfaceStrokeWidth,
            x1: 0,
            y1: 0,
            x2: double.infinity,
            y2: 0,
            borderColor: theme.surfaceBorderColor(),
          ),
          fillerType: RoughFilter.noFiller,
        ),
      ),
    );
  }
}

/// Unfolds a menu from the widget it belongs to.
class _MenuEntrance extends StatelessWidget {
  const _MenuEntrance({
    required this.animation,
    required this.anchor,
    required this.child,
  });

  final Animation<double> animation;
  final Rect anchor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: const Interval(0, .4)),
      child: ScaleTransition(
        alignment: Alignment(
          anchor.center.dx / math.max(1, screen.width) * 2 - 1,
          anchor.center.dy / math.max(1, screen.height) * 2 - 1,
        ),
        scale: Tween<double>(begin: .92, end: 1).animate(
          CurvedAnimation(
            parent: animation,
            curve: WiredCurves.springy,
            reverseCurve: Curves.easeIn,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Places the menu under its anchor, or above it when the space below is
/// short, and keeps it within the safe area of the screen.
class _MenuLayout extends SingleChildLayoutDelegate {
  _MenuLayout({
    required this.anchor,
    required this.safe,
    required this.textDirection,
    required this.gap,
    required this.alignEnd,
  });

  final Rect anchor;
  final EdgeInsets safe;
  final TextDirection textDirection;
  final double gap;
  final bool alignEnd;

  Rect _bounds(Size size) => Rect.fromLTRB(
    safe.left + _kScreenMargin,
    safe.top + _kScreenMargin,
    size.width - safe.right - _kScreenMargin,
    size.height - safe.bottom - _kScreenMargin,
  );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final bounds = _bounds(constraints.biggest);
    return BoxConstraints.loose(
      Size(math.max(0, bounds.width), math.max(0, bounds.height)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final bounds = _bounds(size);
    final below = anchor.bottom + gap;
    final above = anchor.top - gap - childSize.height;
    final double top;
    if (below + childSize.height <= bounds.bottom) {
      top = below;
    } else if (above >= bounds.top) {
      top = above;
    } else {
      top = bounds.bottom - childSize.height;
    }
    final fromRight = (textDirection == TextDirection.rtl) != alignEnd;
    final start = fromRight ? anchor.right - childSize.width : anchor.left;
    final maxLeft = math.max(bounds.left, bounds.right - childSize.width);
    return Offset(
      start.clamp(bounds.left, maxLeft),
      top.clamp(
        bounds.top,
        math.max(bounds.top, bounds.bottom - childSize.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      anchor != oldDelegate.anchor ||
      safe != oldDelegate.safe ||
      textDirection != oldDelegate.textDirection ||
      gap != oldDelegate.gap ||
      alignEnd != oldDelegate.alignEnd;
}
