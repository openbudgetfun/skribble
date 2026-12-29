import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_choice_style.dart';
import 'wired_control_list_tile.dart';
import 'wired_icon_scale.dart';
import 'wired_radio.dart';
import 'wired_theme.dart';

/// A list tile with a hand-drawn radio button.
///
/// Combines `WiredListTile` with [WiredRadio] for a labeled radio button.
/// The combined widget is wrapped in [Semantics] for accessibility.
class WiredRadioListTile<T> extends HookWidget {
  /// The value this tile's radio represents.
  final T value;

  /// The currently selected value of the group.
  final T? groupValue;

  /// Called with [value] when the radio or the tile is tapped.
  ///
  /// Null disables both the radio and the tile: neither can be tapped or
  /// focused. The returned bool is ignored.
  final bool Function(T?)? onChanged;

  /// The primary content of the tile.
  final Widget? title;

  /// Additional content displayed below [title].
  final Widget? subtitle;

  /// <!-- {=dartTileShowDivider|trim|linePrefix:"  /// "} -->
  /// Whether a hand-drawn line is drawn below the tile. Defaults to true.
  /// <!-- {/dartTileShowDivider} -->
  final bool showDivider;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  /// The fill while selected, such as a category's own colour. Null takes the
  /// theme's [WiredThemeData.activeColor]. The edge and the dot follow it.
  final Color? activeColor;

  /// The line round the circle. Null takes the theme's
  /// [WiredThemeData.choiceEdge].
  final WiredChoiceEdge? edge;

  /// Creates a list tile with a leading hand-drawn radio button.
  const WiredRadioListTile({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.showDivider = true,
    this.semanticLabel,
    this.activeColor,
    this.edge,
  });

  @override
  Widget build(BuildContext context) {
    final ink = wiredControlSize(context, 30);
    final room = wiredControlSize(context, 28);
    return WiredControlListTile(
      semanticLabel: semanticLabel,
      title: title,
      subtitle: subtitle,
      showDivider: showDivider,
      // The room round the radio's ink hangs into the margin, so the ring
      // lines up with everything else in the column.
      leading: SizedBox(
        width: room,
        height: 48,
        child: OverflowBox(
          alignment: AlignmentDirectional((48 - ink) / (48 - room) - 1, 0),
          maxWidth: 48,
          child: WiredRadio<T>(
            value: value,
            groupValue: groupValue,
            onChanged: onChanged,
            activeColor: activeColor,
            edge: edge,
          ),
        ),
      ),
      onTap: onChanged == null ? null : () => onChanged!(value),
    );
  }
}
