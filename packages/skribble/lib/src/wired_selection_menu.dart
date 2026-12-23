import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'design_tokens.g.dart';
import 'wired_floating_paper.dart';
import 'wired_menu_sheet.dart';
import 'wired_text_button.dart';
import 'wired_theme.dart';
import 'wired_theme_scope.dart';

/// Builds the menu a text field opens over its selection.
///
/// Internal to the library: pass it to `contextMenuBuilder`. On recent iOS the
/// system draws the menu itself, because only the system's own Paste reads the
/// clipboard without asking first. Everywhere else the menu is written on the
/// paper under [owner], the widget the field belongs to.
EditableTextContextMenuBuilder wiredFieldMenu(BuildContext owner) {
  final theme = WiredThemeScope.paperOf(owner);
  return (context, field) => SystemContextMenu.isSupportedByField(field)
      ? SystemContextMenu.editableText(editableTextState: field)
      : WiredSelectionMenu(
          anchors: field.contextMenuAnchors,
          items: field.contextMenuButtonItems,
          theme: theme,
        );
}

/// What can be done with the selected text, on a sheet of paper.
///
/// Internal to the library. A finger gets a strip of buttons over the
/// selection, and a mouse a menu at the pointer.
class WiredSelectionMenu extends HookWidget {
  /// Creates a menu of [items].
  const WiredSelectionMenu({
    super.key,
    required this.anchors,
    required this.items,
    required this.theme,
  });

  /// Where the selection is.
  final TextSelectionToolbarAnchors anchors;

  /// What the menu offers.
  final List<ContextMenuButtonItem> items;

  /// The theme of the paper under the text. The menu opens in the overlay,
  /// above it.
  final WiredThemeData theme;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final mouse = switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => false,
      _ => true,
    };
    final safe = MediaQuery.paddingOf(context);
    return DefaultTextStyle(
      style: const TextStyle(),
      child: WiredThemeScope(
        data: theme,
        child: Padding(
          padding: EdgeInsets.fromLTRB(8, safe.top + 8, 8, 8),
          child: CustomSingleChildLayout(
            delegate: mouse
                ? _AtPointer(
                    anchors.primaryAnchor - Offset(8, safe.top + 8),
                  )
                : TextSelectionToolbarLayoutDelegate(
                    anchorAbove:
                        anchors.primaryAnchor - Offset(8, safe.top + 16),
                    anchorBelow:
                        (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
                        Offset(8, safe.top - 16),
                  ),
            // The text keeps its focus, and with it the selection.
            child: ExcludeFocus(
              child: mouse
                  ? ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 180,
                        maxWidth: 260,
                      ),
                      child: IntrinsicWidth(
                        child: WiredMenuSheet(
                          children: [
                            for (final item in items)
                              WiredMenuRow(
                                onActivate: () => item.onPressed?.call(),
                                enabled: item.onPressed != null,
                                child: Text(_label(context, item)),
                              ),
                          ],
                        ),
                      ),
                    )
                  : WiredFloatingPaper(
                      radius: const BorderRadius.all(
                        Radius.circular(kSkribbleRadiusInput),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Wrap(
                          spacing: 4,
                          children: [
                            for (final item in items)
                              WiredTextButton(
                                onPressed: item.onPressed,
                                child: Text(_label(context, item)),
                              ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  static String _label(BuildContext context, ContextMenuButtonItem item) {
    if (item.label case final label?) return label;
    final labels = WidgetsLocalizations.of(context);
    return switch (item.type) {
      ContextMenuButtonType.cut => labels.cutButtonLabel,
      ContextMenuButtonType.copy => labels.copyButtonLabel,
      ContextMenuButtonType.paste => labels.pasteButtonLabel,
      ContextMenuButtonType.selectAll => labels.selectAllButtonLabel,
      ContextMenuButtonType.lookUp => labels.lookUpButtonLabel,
      ContextMenuButtonType.searchWeb => labels.searchWebButtonLabel,
      ContextMenuButtonType.share => labels.shareButtonLabel,
      ContextMenuButtonType.delete => 'Delete',
      ContextMenuButtonType.liveTextInput => 'Scan text',
      ContextMenuButtonType.custom => '',
    };
  }
}

/// Opens the menu with its corner at the pointer, kept on the screen.
class _AtPointer extends SingleChildLayoutDelegate {
  const _AtPointer(this.pointer);

  final Offset pointer;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    pointer.dx.clamp(0, (size.width - childSize.width).clamp(0, size.width)),
    pointer.dy.clamp(0, (size.height - childSize.height).clamp(0, size.height)),
  );

  @override
  bool shouldRelayout(_AtPointer oldDelegate) => pointer != oldDelegate.pointer;
}
