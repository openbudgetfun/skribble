import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'canvas/wired_canvas.dart';
import 'wired_base.dart';
import 'wired_icon_scale.dart';
import 'wired_tap_row.dart';
import 'wired_theme.dart';

/// A list tile with a hand-drawn separator line.
///
/// The list tile is wrapped in [Semantics] for accessibility, providing
/// screen readers with the title and tap action when applicable.
class WiredListTile extends HookWidget {
  /// Widget shown before the title, such as an icon or avatar.
  final Widget? leading;

  /// Primary content of the tile, drawn at 16 logical pixels in the theme's
  /// text color.
  final Widget? title;

  /// Secondary content below [title], drawn at 14 logical pixels in the
  /// theme's disabled text color.
  final Widget? subtitle;

  /// Widget shown after the title, such as an icon or a control.
  final Widget? trailing;

  /// Called when the tile is tapped. When null, the tile is not tappable.
  final VoidCallback? onTap;

  /// <!-- {=dartTileShowDivider|trim|linePrefix:"  /// "} -->
  /// Whether a hand-drawn line is drawn below the tile. Defaults to true.
  /// <!-- {/dartTileShowDivider} -->
  final bool showDivider;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// The room above and below the content. Defaults to 12; a tile that holds
  /// a control with room of its own, such as a radio button, needs less.
  final double minVerticalPadding;

  /// Whether the tile is switched on. A tile that is off writes its title and
  /// subtitle in the theme's disabled ink, ignores taps, and leaves focus
  /// traversal. Mirrors Material's `ListTile.enabled`.
  ///
  /// A tile that is on but has no [onTap] is plain content and keeps its ink.
  final bool enabled;

  /// Creates a list tile with a hand-drawn separator line.
  const WiredListTile({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = true,
    this.semanticLabel,
    this.minVerticalPadding = 12,
    this.enabled = true,
  }) : _button = true,
       assert(minVerticalPadding >= 0);

  /// Creates a tile that stands for the control it holds, so that a screen
  /// reader meets a checkbox or a switch and not a button.
  @internal
  const WiredListTile.control({
    super.key,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = true,
    this.semanticLabel,
    this.minVerticalPadding = 4,
    this.enabled = true,
  }) : _button = false,
       assert(minVerticalPadding >= 0);

  final bool _button;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    Widget icon(Widget child) => WiredScaledIcons(
      color: enabled ? null : theme.disabledTextColor,
      child: child,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredTapRow(
          semanticLabel: semanticLabel,
          button: _button,
          enabled: onTap == null && enabled ? null : enabled,
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              // Large words need more room from the rule under them.
              vertical: wiredControlSize(context, minVerticalPadding),
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  icon(leading!),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: ExcludeSemantics(
                    excluding: semanticLabel != null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title != null)
                          DefaultTextStyle.merge(
                            style: TextStyle(
                              color: enabled
                                  ? theme.textColor
                                  : theme.disabledTextColor,
                              fontSize: 16,
                            ),
                            child: title!,
                          ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          DefaultTextStyle.merge(
                            style: TextStyle(
                              color: enabled
                                  ? theme.secondaryTextColor
                                  : theme.disabledTextColor,
                              fontSize: 14,
                            ),
                            child: subtitle!,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 16),
                  icon(trailing!),
                ],
              ],
            ),
          ),
        ),
        if (showDivider)
          // The rule starts and ends with the content.
          Container(
            height: theme.inkExtent,
            margin: const EdgeInsets.symmetric(horizontal: 16),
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
      ],
    );
  }
}
