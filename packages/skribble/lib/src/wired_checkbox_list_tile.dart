import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_checkbox.dart';
import 'wired_choice_style.dart';
import 'wired_control_list_tile.dart';
import 'wired_icon_scale.dart';
import 'wired_theme.dart';

/// A list tile with a hand-drawn checkbox.
///
/// Combines `WiredListTile` with [WiredCheckbox] for a labeled checkbox.
/// The combined widget is wrapped in [Semantics] for accessibility.
///
/// Passing `null` for [onChanged] disables both the checkbox and the tile's tap
/// action, matching Material's `CheckboxListTile.onChanged == null` convention.
class WiredCheckboxListTile extends HookWidget {
  /// Whether the checkbox is checked. A `null` value is treated as unchecked.
  final bool? value;

  /// Called with the new value when the checkbox or the tile is tapped.
  ///
  /// Null disables the checkbox and the tile.
  final ValueChanged<bool?>? onChanged;

  /// The primary content of the tile.
  final Widget? title;

  /// Additional content displayed below [title].
  final Widget? subtitle;

  /// Whether to draw the hand-drawn divider below the tile.
  final bool showDivider;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// The fill while checked, such as a category's own colour. Null takes the
  /// theme's [WiredThemeData.activeColor]. The edge and the tick follow it.
  final Color? activeColor;

  /// The line round the box. Null takes the theme's
  /// [WiredThemeData.choiceEdge].
  final WiredChoiceEdge? edge;

  /// How big the tick is. Null takes the theme's [WiredThemeData.tickSize].
  final WiredTickSize? tickSize;

  /// Creates a list tile with a hand-drawn checkbox.
  const WiredCheckboxListTile({
    super.key,
    required this.value,
    this.onChanged,
    this.title,
    this.subtitle,
    this.showDivider = true,
    this.semanticLabel,
    this.activeColor,
    this.edge,
    this.tickSize,
  });

  @override
  Widget build(BuildContext context) {
    final side = wiredControlSize(context, 30);
    return WiredControlListTile(
      semanticLabel: semanticLabel,
      title: title,
      subtitle: subtitle,
      showDivider: showDivider,
      // The room round the box hangs into the margin, so its ink ends where a
      // switch or an icon in the next tile does.
      trailing: SizedBox(
        width: 23 + side / 2,
        height: 48,
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          maxWidth: 48,
          child: WiredCheckbox(
            value: value,
            onChanged: onChanged,
            activeColor: activeColor,
            edge: edge,
            tickSize: tickSize,
          ),
        ),
      ),
      onTap: onChanged == null ? null : () => onChanged!(!(value ?? false)),
    );
  }
}
