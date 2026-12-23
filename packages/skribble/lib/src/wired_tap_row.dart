import 'package:flutter/widgets.dart';

import 'motion/wired_ink_response.dart';
import 'wired_activatable.dart';
import 'wired_focus_frame.dart';

/// A row that can be tapped, such as a list tile or a row of a table.
///
/// Internal to the library. The paper behind the row reacts, a little in from
/// the row's ends, and the focus ring goes round it. What the row holds keeps
/// a resting pen.
class WiredTapRow extends StatelessWidget {
  /// Makes [child] a row that calls [onTap]. Null leaves it as plain content.
  const WiredTapRow({super.key, required this.onTap, required this.child});

  /// Called on a tap, Enter, or Space.
  final VoidCallback? onTap;

  /// What the row holds.
  final Widget child;

  @override
  Widget build(BuildContext context) => WiredActivatable(
    onActivate: onTap,
    showRing: false,
    child: WiredBacking(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      gap: -1,
      child: WiredInkRest(child: child),
    ),
  );
}
