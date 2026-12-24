import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_maps/src/wired_map_control_surface.dart';

/// A compact, hand-drawn attribution badge for a map data source.
///
/// Map providers usually require visible attribution. Keep this widget on top
/// of the map and connect [onTap] to the provider's attribution page when the
/// source terms require a link.
class WiredMapAttribution extends HookWidget {
  /// Creates a map attribution badge.
  const WiredMapAttribution({
    required this.text,
    super.key,
    this.onTap,
    this.semanticLabel,
    this.padding = kWiredInkPadding,
  });

  /// The visible provider and data attribution.
  ///
  /// It wraps onto as many lines as it needs; constrain the badge's width to
  /// choose where it breaks.
  final String text;

  /// Called when the badge is activated.
  final VoidCallback? onTap;

  /// An optional accessibility label that replaces [text].
  final String? semanticLabel;

  /// Space between the attribution text and the hand-drawn outline.
  ///
  /// Defaults to [kWiredInkPadding], the breathing room every skribble
  /// control keeps between its content and its ink.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final focused = useState(false);
    final hovered = useState(false);
    final pressed = useState(false);
    final content = Padding(
      padding: padding,
      // Providers require the whole credit, so it wraps instead of being
      // cut short with an ellipsis.
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: theme.textColor,
          fontFamily: theme.fontFamily,
          package: theme.fontPackage,
          fontSize: 12,
          height: 1.25,
        ),
      ),
    );

    return buildWiredElement(
      child: Semantics(
        label: semanticLabel ?? text,
        link: onTap != null,
        button: onTap != null,
        // The gesture detector's tap action is excluded with its subtree, so
        // screen readers activate the badge through this one.
        onTap: onTap,
        excludeSemantics: true,
        child: FocusableActionDetector(
          enabled: onTap != null,
          mouseCursor: onTap != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (value) => focused.value = value,
          onShowHoverHighlight: (value) => hovered.value = value,
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                onTap?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            onTapDown: onTap != null ? (_) => pressed.value = true : null,
            onTapUp: onTap != null ? (_) => pressed.value = false : null,
            onTapCancel: onTap != null ? () => pressed.value = false : null,
            child: Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: WiredMapControlSurface(
                    radius: 8,
                    lineColor: theme.borderColor.withValues(alpha: 0.65),
                    lineWidth: 1,
                    hovered: hovered.value,
                    pressed: pressed.value,
                    focused: focused.value,
                  ),
                ),
                content,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
