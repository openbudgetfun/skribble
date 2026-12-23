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

/// Searchable gallery of every bundled icon set, with size and ink comparisons.
///
/// Renders only the visible rows of the grid via `SliverGrid.builder`, with a
/// search bar filtering by identifier and tappable cells that open a preview
/// dialog showing each roughness level at 24/48/96 px.
class SkribbleIconsPage extends HookWidget {
  /// Creates the page.
  const SkribbleIconsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final labelSize = MediaQuery.textScalerOf(context).scale(13);
    final theme = WiredTheme.of(context);
    final searchQuery = useState('');
    final selectedSet = useState(SkribbleIconSet.glyphs);
    final weight = useState<double>(400);
    final catalog = _catalogs[selectedSet.value]!;

    final sortedEntries = useMemoized(() {
      final entries =
          catalog.names.entries
              .where((entry) => catalog.icons.containsKey(entry.value))
              .toList()
            ..sort((a, b) => a.key.compareTo(b.key));
      return entries;
    }, [selectedSet.value]);

    final filteredEntries = useMemoized(() {
      final query = searchQuery.value.trim().toLowerCase();
      if (query.isEmpty) {
        return sortedEntries;
      }
      return sortedEntries
          .where((entry) => entry.key.toLowerCase().contains(query))
          .toList(growable: false);
    }, [searchQuery.value, sortedEntries]);

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('skribble icons'),
      ),
      // Icons below read their weight from IconTheme, as Flutter's do.
      body: IconTheme.merge(
        data: IconThemeData(weight: weight.value),
        child: ShowcaseGallery(
          scene: PageScene.icons,
          tagline: '${catalog.label}, drawn by hand',
          caption: '${sortedEntries.length} icons',
          index: 1,
          controls: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              WiredInput(
                hintText: 'Search icons by name…',
                semanticLabel: 'Search Skribble icons',
                onChanged: (value) => searchQuery.value = value,
              ),
              GalleryControl(
                label: 'Set',
                children: [
                  for (final entry in _catalogs.entries)
                    WiredChoiceChip(
                      label: Text(entry.value.label),
                      selected: selectedSet.value == entry.key,
                      onSelected: (_) => selectedSet.value = entry.key,
                    ),
                ],
              ),
              GalleryControl(
                label: 'Weight',
                children: [
                  for (final (label, value) in const [
                    ('Thin', 200.0),
                    ('Normal', 400.0),
                    ('Bold', 650.0),
                  ])
                    WiredChoiceChip(
                      key: ValueKey('icon-weight-${value.round()}'),
                      label: Text(label),
                      selected: weight.value == value,
                      onSelected: (_) => weight.value = value,
                    ),
                ],
              ),
            ],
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
                // Tiles grow with the label's text size, so at large text a
                // name such as "download" keeps its word whole and both of its
                // lines fit under the icon.
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: math.max(104, labelSize * 8),
                  mainAxisExtent: GalleryTile.height + 8 + labelSize * 2.6,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 14,
                ),
                itemCount: filteredEntries.length,
                itemBuilder: (context, index) {
                  final entry = filteredEntries[index];
                  return GalleryTile(
                    index: index,
                    label: entry.key.replaceAll('_', ' '),
                    onTap: () => _showPreview(
                      context,
                      entry.key,
                      catalog.icons[entry.value]!,
                    ),
                    child: WiredSvgIcon(
                      data: catalog.icons[entry.value]!,
                      size: 36,
                      markerColor: theme.accentAt(index),
                      semanticLabel: '${catalog.label}: ${entry.key}',
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  /// Compares all three ink levels at 24/48/96 px in a scrollable dialog.
  void _showPreview(
    BuildContext context,
    String identifier,
    WiredSvgIconData data,
  ) {
    final theme = WiredTheme.of(context);
    unawaited(
      showWiredDialog<void>(
        context: context,
        builder: (dialogContext) => GalleryPreview(
          title: identifier,
          children: [
            for (final (level, name, index) in const [
              (WiredRoughness.gentle, 'Gentle', 3),
              (WiredRoughness.playful, 'Playful', 1),
              (WiredRoughness.expressive, 'Expressive', 0),
            ]) ...[
              if (level != WiredRoughness.gentle) const SizedBox(height: 12),
              PreviewRow(
                index: index,
                title: name,
                drawings: [
                  for (final size in const [24.0, 48.0, 96.0])
                    (
                      WiredThemeScope(
                        data: theme.copyWith(roughnessLevel: level),
                        child: WiredSvgIcon(
                          data: data,
                          size: size,
                          markerColor: theme.accentAt(index),
                          semanticLabel:
                              '$identifier, ${level.name}, '
                              '${size.round()} pixels',
                        ),
                      ),
                      '${size.round()}px',
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Glyphs are keyed by name rather than codepoint, so index them to share
// the catalog shape of the other sets.
final Map<String, int> _glyphNames = {
  for (final (index, name) in SkribbleGlyphs.all.keys.indexed) name: index,
};
final Map<int, WiredSvgIconData> _glyphIcons = {
  for (final (index, data) in SkribbleGlyphs.all.values.indexed) index: data,
};

final _catalogs =
    <
      SkribbleIconSet,
      ({String label, Map<String, int> names, Map<int, WiredSvgIconData> icons})
    >{
      SkribbleIconSet.glyphs: (
        label: 'Glyphs',
        names: _glyphNames,
        icons: _glyphIcons,
      ),
      SkribbleIconSet.material: (
        label: 'Material',
        names: kMaterialRoughIconsCodePoints,
        icons: kMaterialRoughIcons,
      ),
      SkribbleIconSet.lucide: (
        label: 'Lucide',
        names: kLucideIconCodePoints,
        icons: kLucideIcons,
      ),
      SkribbleIconSet.simple: (
        label: 'Simple Icons',
        names: kSimpleIconCodePoints,
        icons: kSimpleIcons,
      ),
      SkribbleIconSet.bxs: (
        label: 'Boxicons',
        names: kBxsIconCodePoints,
        icons: kBxsIcons,
      ),
      SkribbleIconSet.cib: (
        label: 'CoreUI Brands',
        names: kCibIconCodePoints,
        icons: kCibIcons,
      ),
    };
