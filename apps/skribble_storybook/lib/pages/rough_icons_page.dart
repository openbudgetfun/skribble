import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_icons/skribble_icons.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Lazy-rendered gallery of every precomputed roughened Material icon.
///
/// Renders only the visible rows of the grid via `GridView.builder`, so the
/// full icon catalog stays scrollable on low-end devices. Cells are
/// tappable and open a hand-drawn preview dialog with the icon drawn at
/// 24/48/96 px alongside its identifier.
class RoughIconsPage extends HookWidget {
  /// Creates the page.
  const RoughIconsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final searchQuery = useState('');

    final sortedEntries = useMemoized(() {
      final entries = materialRoughFontCodePoints.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      return entries;
    });

    final filteredEntries = useMemoized(
      () {
        final query = searchQuery.value.trim().toLowerCase().replaceAll(
          ' ',
          '_',
        );
        if (query.isEmpty) {
          return sortedEntries;
        }
        return sortedEntries
            .where(
              (entry) => _matchesQuery(entry.key, entry.value, query),
            )
            .toList(growable: false);
      },
      [searchQuery.value, sortedEntries],
    );

    final totalCount = sortedEntries.length;
    final labelSize = MediaQuery.textScalerOf(context).scale(13);

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: const StorybookBackButton(),
        title: const PageTitle('Rough icons'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Generated rough Material icon catalog',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalCount icons',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                WiredInput(
                  hintText: 'Search icons by name or codepoint…',
                  semanticLabel: 'Search rough Material icons',
                  hintStyle: TextStyle(color: theme.disabledTextColor),
                  onChanged: (value) => searchQuery.value = value,
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredEntries.isEmpty
                ? Center(
                    child: Text(
                      'No icons match "${searchQuery.value.trim()}"',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: theme.disabledTextColor,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 8 * labelSize,
                      mainAxisExtent: 60 + 4.5 * labelSize,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: filteredEntries.length,
                    itemBuilder: (context, index) {
                      final entry = filteredEntries[index];
                      final face = _iconFace(entry.key);
                      return InkWell(
                        onTap: () =>
                            _showPopup(context, entry.key, entry.value),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            WiredIcon(
                              // Storybook gallery: renders every catalogued
                              // codepoint at runtime; const evaluation (and
                              // the icon tree-shaking it enables) does not
                              // apply.
                              icon: IconData(
                                // Renders every catalogued codepoint at
                                // runtime; const evaluation (and the icon
                                // tree-shaking it enables) does not apply in
                                // the storybook. This ignore suppresses the
                                // linter since runtime codepoints cannot be
                                // const-evaluated by the shaker.
                                // ignore: non_const_argument_for_const_parameter
                                entry.value,
                                fontFamily: 'MaterialIcons',
                              ),
                              size: 32,
                              markerColor: theme.accentAt(face.wash),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              face.name,
                              style: const TextStyle(fontSize: 13, height: 1.3),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              face.variant,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.4,
                                color: theme.disabledTextColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Opens a hand-drawn preview dialog showing the icon at 24/48/96 px.
  void _showPopup(BuildContext context, String identifier, int codePoint) {
    final theme = WiredTheme.of(context);

    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(20),
              decoration: RoughBoxDecoration(
                // Per-icon fixed seed: the wobble is deterministic for the
                // same icon across rebuilds and app runs.
                seed: codePoint,
                borderStyle: RoughDrawingStyle(
                  width: theme.surfaceStrokeWidth,
                  color: theme.surfaceBorderColor(),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    identifier,
                    style: Theme.of(dialogContext).textTheme.titleMedium
                        ?.copyWith(color: theme.textColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatCodePoint(codePoint),
                    style: Theme.of(dialogContext).textTheme.bodySmall
                        ?.copyWith(color: theme.disabledTextColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final size in const [24.0, 48.0, 96.0])
                        Column(
                          children: [
                            WiredIcon(
                              icon: IconData(
                                // Storybook gallery: renders every catalogued
                                // codepoint at runtime; const evaluation
                                // (and the icon tree-shaking it enables)
                                // does not apply.
                                // ignore: non_const_argument_for_const_parameter
                                codePoint,
                                fontFamily: 'MaterialIcons',
                              ),
                              size: size,
                              markerColor: theme.accentAt(
                                _iconFace(identifier).wash,
                              ),
                              semanticLabel: identifier,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${size.round()}px',
                              style: Theme.of(dialogContext).textTheme.bodySmall
                                  ?.copyWith(color: theme.textColor),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// A style keeps its marker colour when search changes the order of the grid.
({String name, String variant, int wash}) _iconFace(String identifier) {
  final split = identifier.lastIndexOf('_');
  final (variant, wash) = switch (identifier.substring(split + 1)) {
    'outlined' => ('Outlined', 1),
    'rounded' => ('Rounded', 2),
    'sharp' => ('Sharp', 3),
    _ => ('Regular', 0),
  };
  final name = wash == 0 || split < 0
      ? identifier
      : identifier.substring(0, split);
  return (
    name: name[0].toUpperCase() + name.substring(1).replaceAll('_', ' '),
    variant: variant,
    wash: wash,
  );
}

/// Returns whether [query] matches the icon [identifier] or its raw
/// [codePoint] (with or without the `0x` prefix).
bool _matchesQuery(String identifier, int codePoint, String query) {
  if (identifier.toLowerCase().contains(query)) {
    return true;
  }

  final hexQuery = query.replaceFirst('0x', '');

  return hexQuery.isNotEmpty && codePoint.toRadixString(16).contains(hexQuery);
}

String _formatCodePoint(int codePoint) {
  final hex = codePoint.toRadixString(16);

  return '0x${hex.toUpperCase()}';
}
