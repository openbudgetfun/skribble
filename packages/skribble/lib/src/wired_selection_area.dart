import 'package:flutter/rendering.dart' show SelectedContent;
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'wired_selection_handles.dart';
import 'wired_selection_menu.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// Enables selection across rich text, paragraphs, and scrollable descendants.
///
/// Uses Flutter's selection system with Wired handles and a localized context
/// menu. Interactive examples can opt out with [SelectionContainer.disabled].
class WiredSelectionArea extends HookWidget {
  /// Creates a selectable region with hand-drawn selection controls.
  const WiredSelectionArea({
    super.key,
    required this.child,
    this.focusNode,
    this.onSelectionChanged,
  });

  /// Content whose participating text widgets can be selected together.
  final Widget child;

  /// Optional caller-owned focus node, which this widget never disposes.
  final FocusNode? focusNode;

  /// Reports the plain text represented by the current selection.
  final ValueChanged<SelectedContent?>? onSelectionChanged;

  @override
  Widget build(BuildContext context) {
    final ownedFocus = useFocusNode();
    final theme = WiredTheme.of(context);
    final paper = WiredThemeScope.paperOf(context);

    return DefaultSelectionStyle(
      child: SelectableRegion(
        focusNode: focusNode ?? ownedFocus,
        selectionControls: WiredSelectionHandles(theme.borderColor),
        onSelectionChanged: onSelectionChanged,
        contextMenuBuilder: (context, state) => WiredSelectionMenu(
          anchors: state.contextMenuAnchors,
          items: [
            for (final item in state.contextMenuButtonItems)
              if (item.type == ContextMenuButtonType.copy ||
                  item.type == ContextMenuButtonType.selectAll)
                item,
          ],
          theme: paper,
        ),
        child: child,
      ),
    );
  }
}
