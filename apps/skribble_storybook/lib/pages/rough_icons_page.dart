import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_icons/skribble_icons.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/components/showcase_gallery.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Lazy-rendered gallery of every precomputed roughened Material icon.
///
/// Renders only the visible rows of the grid via `SliverGrid.builder`, so the
/// full icon catalog stays scrollable on low-end devices. Cells are
/// tappable and open a hand-drawn preview dialog with the icon drawn at
/// 24/48/96 px alongside its identifier.
class RoughIconsPage extends HookWidget {
  /// Creates the page.
  const RoughIconsPage({super.key});

  @override
  Widget build(BuildContext context) {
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
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Rough icons'),
      ),
      body: ShowcaseGallery(
        scene: PageScene.roughIcons,
        tagline: 'Material icons, with the edges roughed up',
        caption: '$totalCount icons',
        index: 2,
        controls: WiredInput(
          hintText: 'Search icons by name or codepoint…',
          semanticLabel: 'Search rough Material icons',
          onChanged: (value) => searchQuery.value = value,
        ),
        slivers: [
          if (filteredEntries.isEmpty)
            SliverToBoxAdapter(
              child: GalleryEmpty(
                'No icons match "${searchQuery.value.trim()}"',
              ),
            )
          else
            SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: math.max(112, 8.5 * labelSize),
                mainAxisExtent: GalleryTile.height + 8 + 4.1 * labelSize,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
              ),
              itemCount: filteredEntries.length,
              itemBuilder: (context, index) {
                final MapEntry(key: name, value: codePoint) =
                    filteredEntries[index];
                final face = _iconFace(name);
                return GalleryTile(
                  index: face.wash,
                  label: face.name,
                  detail: face.variant,
                  onTap: () => _showPreview(context, name, codePoint),
                  child: _RoughIcon(codePoint, size: 36, wash: face.wash),
                );
              },
            ),
        ],
      ),
    );
  }

  /// Opens a hand-drawn preview dialog showing the icon at 24/48/96 px.
  void _showPreview(BuildContext context, String identifier, int codePoint) {
    final wash = _iconFace(identifier).wash;
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => GalleryPreview(
          title: identifier,
          detail: _formatCodePoint(codePoint),
          children: [
            PreviewRow(
              index: wash,
              drawings: [
                for (final size in const [24.0, 48.0, 96.0])
                  (
                    _RoughIcon(
                      codePoint,
                      size: size,
                      wash: wash,
                      semanticLabel: identifier,
                    ),
                    '${size.round()}px',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The Material icon at [codePoint], coloured in with one of the washes.
class _RoughIcon extends StatelessWidget {
  const _RoughIcon(
    this.codePoint, {
    required this.size,
    required this.wash,
    this.semanticLabel,
  });

  final int codePoint;
  final double size;
  final int wash;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => WiredIcon(
    icon: IconData(
      // The storybook renders every catalogued codepoint at runtime, so the
      // icon tree-shaking that const evaluation enables does not apply here.
      // ignore: non_const_argument_for_const_parameter
      codePoint,
      fontFamily: 'MaterialIcons',
    ),
    size: size,
    markerColor: WiredTheme.of(context).accentAt(wash),
    semanticLabel: semanticLabel,
  );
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
