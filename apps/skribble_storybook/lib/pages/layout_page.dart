import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of cards, list tiles, scaffolds and other layout widgets.
class LayoutPage extends HookWidget {
  /// Creates the page.
  const LayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final checkboxTileValue = useState(false);
    final radioTileValue = useState<String>('a');
    final switchTileValue = useState(false);
    final reorderItems = useState(['🍎 Apple', '🍌 Banana', '🍒 Cherry']);

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: const StorybookBackButton(),
        title: const Text('Layout'),
      ),
      body: ShowcaseList(
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredAvatar',
            children: [
              ComponentShowcase(
                title: 'Initials',
                description: 'Hand-drawn circle avatar with initials.',
                child: Row(
                  children: [
                    const WiredAvatar(radius: 24, child: Text('AB')),
                    const SizedBox(width: 12),
                    WiredAvatar(
                      radius: 24,
                      backgroundColor: WiredTheme.of(context).accentAt(1),
                      child: const Text('JD'),
                    ),
                    const SizedBox(width: 12),
                    WiredAvatar(
                      radius: 24,
                      backgroundColor: WiredTheme.of(context).accentAt(0),
                      child: const WiredIcon(icon: Icons.person),
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Large Avatar',
                child: WiredAvatar(
                  radius: 40,
                  backgroundColor: WiredTheme.of(context).accentAt(3),
                  child: const Text('SK'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'WiredCard',
            children: [
              ComponentShowcase(
                title: 'Basic Card',
                description: 'Card with hand-drawn rectangle border.',
                child: WiredCard(
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sunday sketch walk',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text('Meet at the park gates at ten. Bring a pencil.'),
                      ],
                    ),
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'Colour-coded cards',
                description:
                    'Each card takes its own wash with theme.accentAt(i); '
                    'labels take the ink that reads on it.',
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (i, (label, count)) in const [
                      ('Ideas', '4 notes'),
                      ('To do', '2 notes'),
                      ('Done', '9 notes'),
                    ].indexed)
                      SizedBox(
                        width: 140,
                        child: WiredCard(
                          color: WiredTheme.of(context).accentAt(i),
                          height: 88,
                          seed: i + 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                label,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(count),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 2,
            title: 'WiredDivider',
            children: [
              ComponentShowcase(
                title: 'Divider',
                description: 'Hand-drawn horizontal line.',
                child: const Column(
                  children: [Text('Above'), WiredDivider(), Text('Below')],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredListTile',
            children: [
              ComponentShowcase(
                title: 'List Tiles',
                description: 'Tiles with hand-drawn separator lines.',
                child: Column(
                  children: [
                    WiredListTile(
                      leading: const WiredIcon(icon: Icons.inbox),
                      title: const Text('Inbox'),
                      subtitle: const Text('2 new messages'),
                      trailing: const WiredIcon(icon: Icons.chevron_right),
                      onTap: () {},
                    ),
                    WiredListTile(
                      leading: const WiredIcon(icon: Icons.send),
                      title: const Text('Sent'),
                      onTap: () {},
                    ),
                    WiredListTile(
                      leading: const WiredIcon(icon: Icons.drafts),
                      title: const Text('Drafts'),
                      showDivider: false,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'WiredCheckboxListTile',
            children: [
              ComponentShowcase(
                title: 'Checkbox List Tile',
                child: WiredCheckboxListTile(
                  title: const Text('Enable notifications'),
                  value: checkboxTileValue.value,
                  onChanged: (v) => checkboxTileValue.value = v ?? false,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredRadioListTile',
            children: [
              ComponentShowcase(
                title: 'Radio List Tiles',
                child: Column(
                  children: [
                    WiredRadioListTile<String>(
                      title: const Text('Option A'),
                      value: 'a',
                      groupValue: radioTileValue.value,
                      onChanged: (v) {
                        if (v != null) radioTileValue.value = v;
                        return true;
                      },
                    ),
                    WiredRadioListTile<String>(
                      title: const Text('Option B'),
                      value: 'b',
                      groupValue: radioTileValue.value,
                      onChanged: (v) {
                        if (v != null) radioTileValue.value = v;
                        return true;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredSwitchListTile',
            children: [
              ComponentShowcase(
                title: 'Switch List Tile',
                child: WiredSwitchListTile(
                  title: const Text('Dark Mode'),
                  value: switchTileValue.value,
                  onChanged: (v) => switchTileValue.value = v,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredReorderableListView',
            children: [
              ComponentShowcase(
                title: 'Reorderable List',
                description: 'Drag handle items in a hand-drawn list.',
                child: SizedBox(
                  height: 200,
                  child: WiredReorderableListView(
                    onReorder: (oldIndex, newIndex) {
                      final items = [...reorderItems.value];
                      final adjustedIndex = newIndex > oldIndex
                          ? newIndex - 1
                          : newIndex;
                      final item = items.removeAt(oldIndex);
                      items.insert(adjustedIndex, item);
                      reorderItems.value = items;
                    },
                    children: [
                      for (final item in reorderItems.value)
                        Padding(
                          key: ValueKey(item),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(item),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredExpansionTile',
            children: [
              ComponentShowcase(
                title: 'Expansion Tile',
                description: 'Expandable with hand-drawn border.',
                child: const WiredExpansionTile(
                  title: Text('Expand me'),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Hidden content revealed!'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredScaffold',
            children: [
              ComponentShowcase(
                title: 'Material Shell',
                description: 'Paper-like Scaffold wrapper for app bars, drawers, and body content.',
                child: SizedBox(
                  height: 260,
                  child: WiredScaffold(
                    appBar: WiredAppBar(title: const Text('Sketch Shell')),
                    bodyPadding: const EdgeInsets.all(16),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Use this as the default Material page shell.'),
                        SizedBox(height: 12),
                        WiredCard(
                          height: null,
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Body content keeps the light paper tone.',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 10,
            title: 'WiredPageScaffold',
            children: [
              ComponentShowcase(
                title: 'Page Scaffold',
                description: 'Hand-drawn page scaffold with nav bar.',
                child: SizedBox(
                  height: 200,
                  child: WiredPageScaffold(
                    navigationBar: WiredAppBar(
                      title: const Text('Sketch Page'),
                    ),
                    child: const Center(child: Text('Page content')),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 11,
            title: 'WiredTabScaffold',
            children: [
              ComponentShowcase(
                title: 'Tab Scaffold',
                description: 'Tabbed layout with hand-drawn tab bar.',
                child: SizedBox(
                  height: 240,
                  child: WiredTabScaffold(
                    tabs: const [
                      WiredTabItem(icon: Icons.home, label: 'Home'),
                      WiredTabItem(icon: Icons.search, label: 'Search'),
                      WiredTabItem(icon: Icons.person, label: 'Profile'),
                    ],
                    tabBuilder: (_, i) {
                      const labels = [
                        'Home view',
                        'Search view',
                        'Profile view',
                      ];
                      return Center(child: Text(labels[i]));
                    },
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 12,
            title: 'WiredSliverAppBar',
            children: [
              ComponentShowcase(
                title: 'Sliver App Bar',
                description: 'Collapsible app bar with sketchy bottom border.',
                child: SizedBox(
                  height: 250,
                  child: CustomScrollView(
                    slivers: [
                      WiredSliverAppBar(
                        expandedHeight: 150,
                        pinned: true,
                        title: const Text('Collapsible'),
                        flexibleSpace: Container(color: Colors.indigo.shade50),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: Text('Scroll item $i'),
                          ),
                          childCount: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 13,
            title: 'WiredDismissible',
            children: [
              ComponentShowcase(
                title: 'Swipe to Dismiss',
                description: 'Swipe items left or right to dismiss with sketchy background.',
                child: Column(
                  children: [
                    for (final item in ['🍎 Apple', '🍌 Banana', '🍒 Cherry'])
                      WiredDismissible(
                        dismissKey: ValueKey(item),
                        onDismissed: (_) {},
                        child: WiredListTile(title: Text(item)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 14,
            title: 'WiredCarouselView',
            children: [
              ComponentShowcase(
                title: 'Basic Carousel',
                description: 'Horizontally scrolling cards with rough borders.',
                child: WiredCarouselView(
                  itemExtent: 200,
                  height: 150,
                  onTap: (index) {},
                  children: [
                    for (final item in ['One', 'Two', 'Three', 'Four', 'Five'])
                      Center(child: Text('Card $item')),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Filled Carousel',
                description: 'Items with hachure background fill.',
                child: WiredCarouselView(
                  itemExtent: 180,
                  height: 130,
                  fill: true,
                  children: [
                    for (final item in ['A', 'B', 'C'])
                      Center(child: Text('Filled $item')),
                  ],
                ),
              ),
            ],
          ),
          _MergeableShowcase(),
          ShowcaseSection(
            index: 15,
            title: 'WiredExpansionPanelList',
            children: [
              WiredExpansionPanelList(
                children: [
                  WiredExpansionPanel(
                    headerBuilder: (context, expanded) =>
                        const Text('Open the notebook'),
                    body: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Each panel expands independently.'),
                    ),
                  ),
                  WiredExpansionPanel(
                    headerBuilder: (context, expanded) =>
                        const Text('Another page'),
                    body: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Room for another idea.'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hand-drawn mergeable material demo (WiredMergeableMaterial).
class _MergeableShowcase extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final expanded = useState(true);

    final firstSlice = WiredMaterialSlice(
      key: const ValueKey('features'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Mergeable slices expand and collapse with a hand-drawn divider '
              'that animates open and closed.',
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShowcaseSection(
          index: 16,
          title: 'WiredMergeableMaterial',
          children: [
            ComponentShowcase(
              title: 'Expandable slices',
              description: 'Toggle a gap slice to animate slices apart.',
              child: WiredMergeableMaterial(
                children: [
                  firstSlice,
                  if (expanded.value)
                    const WiredMaterialGap(key: ValueKey('gap')),
                  const WiredMaterialSlice(
                    key: ValueKey('extra'),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Second slice'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: WiredFilledButton(
                onPressed: () => expanded.value = !expanded.value,
                child: Text(
                  expanded.value ? 'Collapse slices' : 'Expand slices',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
