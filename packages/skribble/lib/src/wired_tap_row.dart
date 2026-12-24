import 'package:flutter/widgets.dart';

import 'motion/wired_ink_response.dart';
import 'wired_activatable.dart';
import 'wired_focus_frame.dart';

/// A row that can be tapped, such as a list tile or a row of a table.
///
/// Internal to the library. The paper behind the row reacts, a little in from
/// the row's ends, and the focus ring goes round it. What the row holds keeps
/// a resting pen.
///
/// A row that can be tapped is one thing to a screen reader, called what is
/// written in it. A button inside the row stays a thing of its own.
class WiredTapRow extends StatelessWidget {
  /// Makes [child] a row that calls [onTap]. Null leaves it as plain content.
  const WiredTapRow({
    super.key,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.button = true,
    this.enabled,
    this.expanded,
  });

  /// Called on a tap, Enter, or Space.
  final VoidCallback? onTap;

  /// What the row holds.
  final Widget child;

  /// What to call the row. Leave what is written in it out of the semantics
  /// tree when this is given.
  final String? semanticLabel;

  /// Whether a row that can be tapped is a button. One that stands for the
  /// checkbox or switch in it is not.
  final bool button;

  /// Whether the row says that it is on or off. Null says nothing.
  final bool? enabled;

  /// Whether the row says that what it opens is open. Null says nothing.
  final bool? expanded;

  @override
  Widget build(BuildContext context) => Semantics(
    container: onTap != null || enabled != null || expanded != null,
    label: semanticLabel,
    button: onTap != null && button,
    enabled: enabled,
    expanded: expanded,
    child: WiredActivatable(
      onActivate: onTap,
      showRing: false,
      child: WiredBacking(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        gap: -1,
        child: WiredInkRest(child: child),
      ),
    ),
  );
}
