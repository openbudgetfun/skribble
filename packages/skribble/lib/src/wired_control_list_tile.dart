import 'package:flutter/widgets.dart';

import 'wired_list_tile.dart';

/// Shared composition for the checkbox, switch, and radio list tiles.
///
/// Internal to the library and deliberately not exported from the package
/// barrel. The three public tiles differ only in the control they place
/// (leading or trailing) and the value they report through [onTap].
class WiredControlListTile extends StatelessWidget {
  /// Creates a list tile around a single control.
  const WiredControlListTile({
    super.key,
    this.onTap,
    this.leading,
    this.trailing,
    this.title,
    this.subtitle,
    this.showDivider = true,
    this.semanticLabel,
  });

  /// Called when the row is tapped; null when the control is disabled.
  final VoidCallback? onTap;

  /// Control shown before the title.
  final Widget? leading;

  /// Control shown after the title.
  final Widget? trailing;

  /// Primary line of the tile.
  final Widget? title;

  /// Secondary line of the tile.
  final Widget? subtitle;

  /// Whether to draw the hand-drawn divider under the row.
  final bool showDivider;

  /// <!-- {=dartSemanticLabelOptional|trim|linePrefix:"  /// "} -->
  /// Optional semantic label for accessibility.
  /// <!-- {/dartSemanticLabelOptional} -->
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // The row and its control are one thing to a screen reader: the control's
    // state, called what is written beside it.
    return MergeSemantics(
      child: WiredListTile.control(
        semanticLabel: semanticLabel,
        title: title,
        subtitle: subtitle,
        showDivider: showDivider,
        // The control brings the room around it for a finger.
        leading: _control(leading),
        trailing: _control(trailing),
        enabled: onTap != null,
        onTap: onTap,
      ),
    );
  }

  /// The row and its control do the same thing, so the keyboard stops at the
  /// row alone, as it does in Material's tiles.
  Widget? _control(Widget? control) =>
      control == null ? null : ExcludeFocus(child: control);
}
