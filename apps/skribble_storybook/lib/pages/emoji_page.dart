import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/components/showcase_gallery.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// The emoji each group tab shows.
const Map<EmojiGroup, String> _groupIcons = {
  EmojiGroup.smileysAndEmotion: '😀',
  EmojiGroup.peopleAndBody: '👋',
  EmojiGroup.animalsAndNature: '🐱',
  EmojiGroup.foodAndDrink: '🍕',
  EmojiGroup.travelAndPlaces: '🚀',
  EmojiGroup.activities: '🎉',
  EmojiGroup.objects: '💡',
  EmojiGroup.symbols: '✅',
  EmojiGroup.flags: '🇯🇵',
};

/// Browses skribble's hand-drawn emoji like a picker: one tab per Unicode
/// group, search by name, and a skin tone for every emoji that has one.
///
/// Tapping an emoji opens a preview: animated, at several sizes, and at
/// several pen weights.
class EmojiPage extends HookWidget {
  /// Creates the page.
  const EmojiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final group = useState(EmojiGroup.smileysAndEmotion);
    final query = useState('');
    final tone = useState(EmojiSkinTone.none);

    final entries = useMemoized(() {
      final found = query.value.trim().isEmpty
          ? SkribbleEmoji.inGroup(group.value)
          : SkribbleEmoji.search(query.value, limit: 200);
      return [
        for (final entry in found)
          if (entry.hasTones && tone.value != EmojiSkinTone.none)
            SkribbleEmoji.withTone(entry, tone.value) ?? entry
          else
            entry,
      ];
    }, [group.value, query.value, tone.value]);

    final searching = query.value.trim().isNotEmpty;
    final hands = EmojiPalette.skribble.copyWith(
      colors: {EmojiToken.ink: theme.borderColor},
    );
    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Emoji'),
      ),
      body: ShowcaseGallery(
        scene: PageScene.emoji,
        tagline: 'Emoji, drawn by hand',
        caption:
            '${_thousands(SkribbleEmoji.all.length)} emoji, each with its own '
            'face.',
        index: 4,
        controls: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            WiredInput(
              hintText: 'Search emoji by name…',
              semanticLabel: 'Search hand-drawn emoji',
              onChanged: (value) => query.value = value,
            ),
            GalleryControl(
              label: 'Skin tone',
              scrolls: true,
              children: [
                for (final value in EmojiSkinTone.values)
                  WiredChoiceChip(
                    selected: tone.value == value,
                    onSelected: (_) => tone.value = value,
                    semanticLabel: '${value.label} skin tone',
                    label: WiredEmoji(
                      SkribbleEmoji.withTone(
                        SkribbleEmoji.lookup('👋')!,
                        value,
                      )!.emoji,
                      // Six hands side by side on a phone, the darkest too.
                      size: MediaQuery.sizeOf(context).width < 640 ? 18 : 22,
                      // The darkest hands show on night paper too, and the
                      // picked one is on its marker.
                      palette: tone.value == value
                          ? EmojiPalette.skribble
                          : hands,
                    ),
                  ),
              ],
            ),
            if (!searching)
              GalleryControl(
                label: 'Group',
                scrolls: true,
                children: [
                  for (final MapEntry(key: value, value: icon)
                      in _groupIcons.entries)
                    WiredChoiceChip(
                      selected: group.value == value,
                      onSelected: (_) => group.value = value,
                      semanticLabel: value.label,
                      label: WiredEmoji(
                        icon,
                        size: 22,
                        semanticLabel: value.label,
                      ),
                    ),
                ],
              ),
          ],
        ),
        slivers: [
          if (!searching)
            SliverPadding(
              // The swipe under the words starts before they do.
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              sliver: SliverToBoxAdapter(
                child: ShowcaseTitle(
                  group.value.label,
                  mark: theme.accentAt(group.value.index),
                  seed: group.value.index + 1,
                ),
              ),
            ),
          if (entries.isEmpty)
            SliverToBoxAdapter(
              child: GalleryEmpty('No emoji match "${query.value.trim()}"'),
            )
          else
            SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 64,
              ),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Tooltip(
                  message: entry.name,
                  child: GalleryTile(
                    index: index,
                    quiet: true,
                    onTap: () => _showPreview(context, entry),
                    child: WiredEmoji(entry.emoji, size: 42),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  /// Opens a preview of [entry] at several sizes and pen weights.
  void _showPreview(BuildContext context, EmojiEntry entry) {
    unawaited(
      showWiredDialog<void>(
        context: context,
        builder: (dialogContext) => _EmojiPreview(entry: entry),
      ),
    );
  }
}

/// The emoji animated, at three sizes, and at three pen weights, with its
/// name and code.
class _EmojiPreview extends StatelessWidget {
  const _EmojiPreview({required this.entry});

  final EmojiEntry entry;

  @override
  Widget build(BuildContext context) {
    final codes = [
      for (final rune in entry.emoji.runes)
        'U+${rune.toRadixString(16).toUpperCase().padLeft(4, '0')}',
    ].join(' ');
    return GalleryPreview(
      title: entry.name,
      detail: '$codes · ${entry.group.label} › ${entry.subgroup}',
      children: [
        PreviewRow(
          index: 2,
          drawings: [(WiredAnimatedEmoji(entry.emoji, size: 96), 'Animated')],
        ),
        const SizedBox(height: 12),
        PreviewRow(
          index: 1,
          drawings: [
            for (final size in const [24.0, 48.0, 96.0])
              (WiredEmoji(entry.emoji, size: size), '${size.round()} px'),
          ],
        ),
        const SizedBox(height: 12),
        PreviewRow(
          index: 0,
          drawings: [
            for (final (weight, label) in const [
              (200.0, 'Light'),
              (400.0, 'Regular'),
              (700.0, 'Bold'),
            ])
              (WiredEmoji(entry.emoji, size: 56, weight: weight), label),
          ],
        ),
      ],
    );
  }
}

/// [value] with thousands separators, such as `3,963`.
String _thousands(int value) => value.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+(?!\d))'),
  (_) => ',',
);
