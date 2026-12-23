import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_icon_scale.dart';
import 'wired_palette.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// A hand-drawn banner corresponding to Flutter's [MaterialBanner].
///
/// Displays a persistent message at the top of the screen with
/// sketchy hand-drawn borders and optional actions.
class WiredMaterialBanner extends HookWidget {
  /// The content of the banner.
  final Widget content;

  /// The leading widget, typically an [Icon] or a WiredAvatar.
  final Widget? leading;

  /// Action buttons at the end of the banner.
  final List<Widget> actions;

  /// The banner's wash. Defaults to a soft tint of the theme's
  /// `markerColor`; its content is inked to read on it.
  final Color? backgroundColor;

  /// Content text style.
  final TextStyle? contentTextStyle;

  /// Padding around the content.
  final EdgeInsetsGeometry? padding;

  /// Padding around the leading widget.
  final EdgeInsetsGeometry? leadingPadding;

  /// Whether to force actions below the content. Narrow banners, under 480
  /// pixels wide, always put their actions below.
  final bool forceActionsBelow;

  /// Called once, after the banner is first built.
  final VoidCallback? onVisible;

  /// Creates a hand-drawn banner showing [content] with optional [actions].
  const WiredMaterialBanner({
    super.key,
    required this.content,
    this.leading,
    this.actions = const [],
    this.backgroundColor,
    this.contentTextStyle,
    this.padding,
    this.leadingPadding,
    this.forceActionsBelow = false,
    this.onVisible,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    useEffect(() {
      onVisible?.call();
      return null;
    }, const []);

    // A soft highlighter tint, so the banner reads as a note pinned to the
    // page rather than more paper. At night it takes the evening tint every
    // other surface has, and its outline keeps the marker's glow.
    final night = theme.fillColor.computeLuminance() < 0.2;
    final bgColor =
        backgroundColor ??
        (night
            ? WiredPalette.nightTint(theme.markerColor, theme.fillColor)
            : WiredPalette.mix(theme.markerColor, theme.fillColor, 0.5));
    final outline = night && backgroundColor == null
        ? theme.markerColor
        : theme.surfaceBorderColor(bgColor);

    return buildWiredElement(
      child: Stack(
        children: [
          Positioned.fill(
            child: WiredCanvas(
              painter: WiredRoundedRectangleBase(
                strokeWidth: theme.surfaceStrokeWidth,
                borderRadius: BorderRadius.circular(12),
                fillColor: bgColor,
                borderColor: outline,
              ),
              fillerType: RoughFilter.solidFiller,
            ),
          ),
          Padding(
            padding:
                padding ??
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: WiredThemeScope(
              data: theme.inkOn(bgColor),
              child: _buildLayout(theme.inkOn(bgColor)),
            ),
          ),
        ],
      ),
    );
  }

  /// Below this width, actions move under the message so it keeps room to
  /// read instead of wrapping into a narrow column.
  static const double _actionsBelowWidth = 480;

  Widget _buildLayout(WiredThemeData theme) => LayoutBuilder(
    builder: (context, box) => _layout(
      theme,
      below:
          forceActionsBelow ||
          (actions.isNotEmpty && box.maxWidth < _actionsBelowWidth),
    ),
  );

  Widget _layout(WiredThemeData theme, {required bool below}) {
    if (below) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null)
                Padding(
                  padding:
                      leadingPadding ??
                      const EdgeInsetsDirectional.only(end: 16),
                  child: WiredScaledIcons(child: leading!),
                ),
              Expanded(
                child: DefaultTextStyle.merge(
                  style:
                      contentTextStyle ??
                      TextStyle(color: theme.textColor, fontSize: 16),
                  child: content,
                ),
              ),
            ],
          ),
          if (actions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              // Long labels move to a second line instead of running off
              // the banner.
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: actions,
                ),
              ),
            ),
        ],
      );
    }

    return Row(
      children: [
        if (leading != null)
          Padding(
            padding:
                leadingPadding ?? const EdgeInsetsDirectional.only(end: 16),
            child: WiredScaledIcons(child: leading!),
          ),
        Expanded(
          child: DefaultTextStyle.merge(
            style:
                contentTextStyle ??
                TextStyle(color: theme.textColor, fontSize: 16),
            child: content,
          ),
        ),
        for (final action in actions) ...[
          const SizedBox(width: 8),
          action,
        ],
      ],
    );
  }
}

/// Shows a [WiredMaterialBanner] using [ScaffoldMessenger].
///
/// The banner carries [content], [leading], [actions], and
/// [backgroundColor]; [onVisible] runs once the banner has finished sliding
/// in. Close it with the returned controller or
/// `ScaffoldMessenger.of(context).hideCurrentMaterialBanner()`.
ScaffoldFeatureController<MaterialBanner, MaterialBannerClosedReason>
showWiredMaterialBanner(
  BuildContext context, {
  required Widget content,
  Widget? leading,
  List<Widget> actions = const [],
  Color? backgroundColor,
  VoidCallback? onVisible,
}) {
  return ScaffoldMessenger.of(context).showMaterialBanner(
    MaterialBanner(
      // The hand-drawn banner lays out its own message and actions; the
      // Material banner only hosts it, so it keeps no padding, colour,
      // divider, or action bar of its own.
      content: WiredMaterialBanner(
        content: content,
        leading: leading,
        actions: actions,
        backgroundColor: backgroundColor,
      ),
      actions: const [SizedBox.shrink()],
      forceActionsBelow: true,
      minActionBarHeight: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      dividerColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      onVisible: onVisible,
    ),
  );
}
