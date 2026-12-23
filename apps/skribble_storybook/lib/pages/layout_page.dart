import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/meadow_friend.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of cards, list tiles, scaffolds and other layout widgets.
class LayoutPage extends HookWidget {
  /// Creates the page.
  const LayoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final checkboxTileValue = useState(true);
    final radioTileValue = useState<String>('a');
    final switchTileValue = useState(true);
    final reorderItems = useState(['Apple', 'Banana', 'Cherry']);

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Layout'),
      ),
      body: ShowcaseList(
        sky: 2,
        seed: 7,
        guest: MeadowFriend.hedgehog,
        landmark: WiredMeadowLandmark.windmill,
        tagline: 'Room for everything to grow.',
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredCard',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'Basic card',
                description: 'A sheet of paper with an inked edge.',
                child: Container(
                  width: double.infinity,
                  // As tall as the colour-coded cards beside it.
                  constraints: const BoxConstraints(minHeight: 92),
                  child: _PaperCard(
                    child: const Column(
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
                        BalancedText(
                          'Meet at the park gates at ten. Bring a pencil.',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'Colour-coded cards',
                description: 'A wash of its own for every card.',
                child: Row(
                  spacing: 12,
                  children: [
                    for (final (i, (label, count)) in const [
                      ('Ideas', '4 notes'),
                      ('To do', '2 notes'),
                      ('Done', '9 notes'),
                    ].indexed)
                      Expanded(
                        child: WiredCard(
                          color: WiredTheme.of(context).accentAt(i + 1),
                          height: 92,
                          padding: const EdgeInsets.all(16),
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
            index: 56,
            title: 'WiredAvatar',
            children: [
              ComponentShowcase(
                title: 'Avatar',
                description: 'Friends, by their initials, in any size.',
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
                      child: const WiredIcon(icon: Icons.person_outline),
                    ),
                    const SizedBox(width: 12),
                    WiredAvatar(
                      radius: 40,
                      backgroundColor: WiredTheme.of(context).accentAt(3),
                      child: const Text('SK'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 15,
            title: 'WiredDivider',
            children: [
              ComponentShowcase(
                title: 'Divider',
                description: 'One stroke of the pen.',
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HangingInk(by: -3, child: Text('Above')),
                    WiredDivider(),
                    HangingInk(by: -3, child: Text('Below')),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 25,
            title: 'WiredListTile',
            children: [
              ComponentShowcase(
                tail: 12,
                title: 'List tiles',
                edgeToEdge: true,
                description: 'Rows with one ruled line between them.',
                child: Column(
                  children: [
                    WiredListTile(
                      leading: const WiredIcon(icon: Icons.inbox_outlined),
                      title: const Text('Inbox'),
                      subtitle: const Text('2 new messages'),
                      trailing: const WiredIcon(icon: Icons.chevron_right),
                      onTap: () {},
                    ),
                    WiredListTile(
                      leading: const WiredIcon(icon: Icons.send_outlined),
                      title: const Text('Sent'),
                      onTap: () {},
                    ),
                    WiredListTile(
                      leading: const WiredIcon(icon: Icons.drafts_outlined),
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
            index: 28,
            title: 'WiredCheckboxListTile',
            children: [
              ComponentShowcase(
                tail: 12,
                title: 'Checkbox list tile',
                description: 'A whole row to tick.',
                edgeToEdge: true,
                child: WiredCheckboxListTile(
                  title: const Text('Enable notifications'),
                  showDivider: false,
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
                tail: 12,
                title: 'Radio list tile',
                description: 'One row out of a few.',
                edgeToEdge: true,
                child: Column(
                  children: [
                    WiredRadioListTile<String>(
                      title: const Text('Tulips by the gate'),
                      value: 'a',
                      groupValue: radioTileValue.value,
                      onChanged: (v) {
                        if (v != null) radioTileValue.value = v;
                        return true;
                      },
                    ),
                    WiredRadioListTile<String>(
                      title: const Text('Daisies by the path'),
                      showDivider: false,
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
            index: 51,
            title: 'WiredSwitchListTile',
            children: [
              ComponentShowcase(
                tail: 12,
                title: 'Switch list tile',
                description: 'A whole row to switch.',
                edgeToEdge: true,
                child: WiredSwitchListTile(
                  title: const Text('Dark mode'),
                  showDivider: false,
                  value: switchTileValue.value,
                  onChanged: (v) => switchTileValue.value = v,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 24,
            title: 'WiredReorderableListView',
            children: [
              ComponentShowcase(
                title: 'Reorderable list',
                description: 'Drag a row by its handle.',
                child: SizedBox(
                  height: 186,
                  child: WiredReorderableListView(
                    padding: EdgeInsets.zero,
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
                          padding: const EdgeInsets.symmetric(horizontal: 4),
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
            index: 25,
            title: 'WiredExpansionTile',
            visitor: MeadowFriend.hedgehog,
            visitorPosition: .3,
            children: [
              ComponentShowcase(
                tail: 11,
                title: 'Expansion tile',
                edgeToEdge: true,
                description: 'Tap to unfold it.',
                child: const WiredExpansionTile(
                  title: Text('What to plant in April'),
                  showDivider: false,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Sweet peas, poppies, and a row of radishes.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredScaffold',
            banded: true,
            children: [
              ComponentShowcase(
                title: 'Material shell',
                description: 'Paper for an app bar, a drawer, and a page.',
                child: DemoPage(
                  height: 260,
                  child: WiredScaffold(
                    appBar: WiredAppBar(title: const Text('Garden diary')),
                    bodyPadding: const EdgeInsets.all(16),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Tuesday, after the rain'),
                        const SizedBox(height: 12),
                        WiredCard(
                          height: null,
                          color: WiredTheme.of(context).accentAt(3),
                          padding: const EdgeInsets.all(16),
                          child: const Text(
                            'The first crocus is out, by the gate.',
                          ),
                        ),
                        const SizedBox(height: 8),
                        WiredCard(
                          height: null,
                          color: WiredTheme.of(context).accentAt(2),
                          padding: const EdgeInsets.all(16),
                          child: const Text('A blackbird sang until dusk.'),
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
                title: 'Page scaffold',
                description: 'A page under a navigation bar.',
                child: DemoPage(
                  height: 224,
                  child: WiredPageScaffold(
                    navigationBar: WiredAppBar(
                      title: const Text('To plant'),
                    ),
                    child: const Column(
                      children: [
                        WiredListTile(
                          title: Text('Sweet peas'),
                          subtitle: Text('By the south wall'),
                        ),
                        WiredListTile(
                          title: Text('Foxgloves'),
                          subtitle: Text('Under the cherry tree'),
                          showDivider: false,
                        ),
                      ],
                    ),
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
                title: 'Tab scaffold',
                description: 'A page for every tab.',
                child: DemoPage(
                  height: 240,
                  child: WiredTabScaffold(
                    tabs: const [
                      WiredTabItem(icon: Icons.home_outlined, label: 'Home'),
                      WiredTabItem(icon: Icons.search, label: 'Search'),
                      WiredTabItem(
                        icon: Icons.person_outline,
                        label: 'Profile',
                      ),
                    ],
                    tabBuilder: (_, i) {
                      const pages = [
                        [
                          ('Bluebells', 'Out in the wood since Friday'),
                          ('Primroses', 'All along the lane'),
                        ],
                        [
                          ('Try “daisy”', 'Search every page of the diary'),
                          ('Try “April”', 'Or everything from one month'),
                        ],
                        [
                          ('Robin Finch', 'Gardening since the spring'),
                          ('12 pages', 'The last one on Tuesday'),
                        ],
                      ];
                      return ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          for (final (row, (title, subtitle))
                              in pages[i].indexed)
                            WiredListTile(
                              title: Text(title),
                              subtitle: Text(subtitle),
                              showDivider: row == 0,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredSliverAppBar',
            children: [
              ComponentShowcase(
                title: 'Sliver app bar',
                description: 'Scroll, and the bar folds away.',
                child: DemoPage(
                  height: 254,
                  child: CustomScrollView(
                    slivers: [
                      WiredSliverAppBar(
                        expandedHeight: 150,
                        pinned: true,
                        title: const Text('Collapsible'),
                        flexibleSpace: const WiredMeadow(
                          height: 150,
                          groundHeight: 72,
                          seed: 4,
                          clouds: false,
                          visitors: false,
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: Text(_planted[i % _planted.length]),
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
                title: 'Swipe to dismiss',
                edgeToEdge: true,
                description: 'Swipe a row to the side to let it go.',
                child: Column(
                  children: [
                    for (final item in const ['Apple', 'Banana', 'Cherry'])
                      WiredDismissible(
                        dismissKey: ValueKey(item),
                        onDismissed: (_) {},
                        child: WiredListTile(
                          title: Text(item),
                          showDivider: item != 'Cherry',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'WiredCarouselView',
            children: [
              ComponentShowcase(
                title: 'Basic carousel',
                description: 'Flick through a row of cards.',
                child: WiredCarouselView(
                  itemExtent: 200,
                  height: 150,
                  onTap: (index) {},
                  children: [
                    for (final item in const [
                      'Snowdrops',
                      'Crocuses',
                      'Daffodils',
                      'Tulips',
                      'Bluebells',
                    ])
                      Center(child: Text(item)),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Filled carousel',
                description: 'The same cards, coloured in with pencil.',
                child: WiredCarouselView(
                  itemExtent: 180,
                  height: 130,
                  fill: true,
                  children: [
                    for (final item in const ['March', 'April', 'May'])
                      Center(child: Text(item)),
                  ],
                ),
              ),
            ],
          ),
          _MergeableShowcase(),
          ShowcaseSection(
            index: 53,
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

/// What grows in the garden under the sliver app bar.
const List<String> _planted = [
  'Sweet peas by the south wall',
  'Foxgloves under the cherry tree',
  'Poppies along the path',
  'Radishes, a short row',
  'Lavender for the bees',
];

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
          index: 6,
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

/// A card in the paper of the panel it lies on.
class _PaperCard extends StatelessWidget {
  const _PaperCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => WiredCard(
    height: null,
    color: WiredTheme.of(context).fillColor,
    padding: const EdgeInsets.all(16),
    child: child,
  );
}
