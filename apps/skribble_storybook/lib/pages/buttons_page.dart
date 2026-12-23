import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/meadow_friend.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of the button family, from [WiredButton] to [WiredSegmentedButton].
///
/// Momentary buttons name the pressed example in a floating marker note. Each
/// press replaces the previous message, and leaving the gallery dismisses it.
/// Toggles and selectors demonstrate their own state changes instead.
class ButtonsPage extends HookWidget {
  /// Creates the page.
  const ButtonsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ScaffoldMessenger(child: _ButtonsGallery());
}

class _ButtonsGallery extends HookWidget {
  const _ButtonsGallery();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final segmentSelected = useState<Set<String>>({'day'});
    final toggleSelected = useState([true, false, false]);
    final bookmarked = useState(false);
    final liked = useState(true);
    final fabExtended = useState(true);

    VoidCallback demo(String label) => () {
      final wash = theme.markerColor;
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.transparent,
            elevation: 0,
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
            duration: const Duration(seconds: 2),
            // Bound the floating surface itself so the gallery on either
            // side stays visible and tappable.
            width: 256,
            content: WiredTheme(
              data: theme.inkOn(wash).copyWith(fillColor: wash),
              child: WiredSnackBarContent(
                child: Text(
                  'You pressed “$label”',
                  style: TextStyle(fontFamily: theme.qualifiedFontFamily),
                ),
              ),
            ),
          ),
        );
    };

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Buttons'),
      ),
      body: ShowcaseList(
        scene: PageScene.buttons,
        tagline: 'Big, friendly buttons that love a press.',
        children: [
          ShowcaseSection(
            index: 1,
            title: 'WiredFilledButton',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'The one loud action',
                description:
                    'Filled with the accent wash. Give each screen one.',
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    WiredFilledButton(
                      onPressed: demo('Ship it'),
                      inkInteraction: WiredInkInteraction.redraw,
                      child: const Text('Ship it'),
                    ),
                    WiredOutlinedButton(
                      onPressed: demo('Save draft'),
                      child: const Text('Save draft'),
                    ),
                    const WiredFilledButton(child: Text('Disabled')),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Colour-coded',
                description: 'Pass a wash from the theme for another colour.',
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (wash, label) in const [
                      (2, 'Sunshine'),
                      (3, 'Mint'),
                      (4, 'Grape'),
                    ])
                      WiredFilledButton(
                        onPressed: demo(label),
                        seed: wash,
                        fillColor: WiredTheme.of(context).accentAt(wash),
                        child: Text(label),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 35,
            title: 'WiredButton',
            children: [
              ComponentShowcase(
                title: 'Basic',
                description: 'Paper, ink, and a word.',
                child: WiredButton(
                  onPressed: demo('Press me'),
                  child: const Text('Press me'),
                ),
              ),
              ComponentShowcase(
                title: 'Keyboard focus',
                description:
                    'A ring shows which button the keyboard is on. Press Tab '
                    'to move it along.',
                child: Padding(
                  // The ring stands four pixels outside the button.
                  padding: const EdgeInsets.all(4),
                  child: _FocusSpecimen(
                    child: WiredButton(
                      onPressed: demo('In focus'),
                      child: const Text('In focus'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 30,
            title: 'WiredElevatedButton',
            children: [
              ComponentShowcase(
                title: 'Elevated',
                description: 'Stands off the page on a block of ink.',
                child: WiredElevatedButton(
                  onPressed: demo('Elevated'),
                  child: const Text('Elevated'),
                ),
              ),
              ComponentShowcase(
                title: 'Disabled',
                description: 'Lies flat, with a faded outline and label.',
                child: const WiredElevatedButton(child: Text('Disabled')),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredOutlinedButton',
            children: [
              ComponentShowcase(
                title: 'Outlined',
                description: 'A second choice, on bare paper.',
                child: WiredOutlinedButton(
                  onPressed: demo('Outlined'),
                  child: const Text('Outlined'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'WiredTextButton',
            visitor: MeadowFriend.rabbit,
            visitorPosition: .14,
            children: [
              ComponentShowcase(
                tail: 8,
                title: 'Text',
                description: 'Just a word and a line under it.',
                child: HangingInk(
                  by: 10,
                  child: WiredTextButton(
                    onPressed: demo('Text button'),
                    child: const Text('Text button'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredIcon',
            children: [
              for (final (fill, title, description) in [
                (
                  WiredIconFillStyle.marker,
                  'Coloured in',
                  'A swipe of marker inside each outline.',
                ),
                (
                  WiredIconFillStyle.solid,
                  'Solid ink',
                  'Filled to the edges, for the smallest sizes.',
                ),
                (
                  WiredIconFillStyle.hachure,
                  'Pencil shading',
                  'Quick strokes, for a sketchbook feel.',
                ),
              ])
                ComponentShowcase(
                  title: title,
                  description: description,
                  child: Column(
                    spacing: 14,
                    children: [
                      for (var row = 0; row < _icons.length; row += 6)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final (i, (icon, name))
                                in _icons.indexed.skip(row).take(6))
                              WiredIcon(
                                icon: icon,
                                size: 36,
                                fillStyle: fill,
                                markerColor: theme.accentAt(i),
                                semanticLabel: name,
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ComponentShowcase(
                title: 'Brand marks',
                description:
                    'GitHub, Dart, Flutter, and Figma, '
                    'coloured in all three ways.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final fill in [
                      WiredIconFillStyle.marker,
                      WiredIconFillStyle.solid,
                      WiredIconFillStyle.hachure,
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Wrap(
                          spacing: 24,
                          runSpacing: 16,
                          children: [
                            for (final (i, brand)
                                in WiredBrandIcon.values.indexed)
                              WiredSvgIcon(
                                data: brand.data,
                                size: 40,
                                fillStyle: fill,
                                markerColor: theme.accentAt(i),
                                semanticLabel: brand.name,
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 50,
            title: 'WiredIconButton',
            children: [
              ComponentShowcase(
                title: 'Icon button',
                description: 'One icon in one loop of ink.',
                child: Row(
                  children: [
                    WiredIconButton(
                      icon: Icons.favorite_border,
                      tooltip: 'Favourite',
                      onPressed: demo('Favourite'),
                    ),
                    const SizedBox(width: 16),
                    WiredIconButton(
                      icon: Icons.share_outlined,
                      tooltip: 'Share',
                      onPressed: demo('Share'),
                    ),
                    const SizedBox(width: 16),
                    WiredIconButton(
                      icon: Icons.delete_outline,
                      tooltip: 'Delete',
                      onPressed: demo('Delete'),
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Filled, tonal, and outlined',
                description:
                    'Accent and marker washes, a colour-coded fill, and a '
                    'disabled filled button.',
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    WiredIconButton.filled(
                      icon: Icons.send_outlined,
                      tooltip: 'Send',
                      onPressed: demo('Send'),
                    ),
                    WiredIconButton.filledTonal(
                      icon: Icons.share_outlined,
                      tooltip: 'Share',
                      onPressed: demo('Share'),
                    ),
                    WiredIconButton.outlined(
                      icon: Icons.edit_outlined,
                      tooltip: 'Edit',
                      onPressed: demo('Edit'),
                    ),
                    WiredIconButton.filled(
                      icon: Icons.palette_outlined,
                      fillColor: WiredTheme.of(context).accentAt(3),
                      tooltip: 'Colour',
                      onPressed: demo('Colour'),
                    ),
                    const WiredIconButton.filled(
                      icon: Icons.delete_outline,
                      tooltip: 'Delete',
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Toggle',
                description: 'Tap to keep one, and it colours in.',
                child: Wrap(
                  spacing: 16,
                  children: [
                    WiredIconButton(
                      icon: Icons.bookmark_border,
                      selectedIcon: Icons.bookmark,
                      isSelected: bookmarked.value,
                      tooltip: bookmarked.value
                          ? 'Remove bookmark'
                          : 'Bookmark',
                      onPressed: () => bookmarked.value = !bookmarked.value,
                    ),
                    WiredIconButton(
                      icon: Icons.favorite_border,
                      selectedIcon: Icons.favorite,
                      isSelected: liked.value,
                      tooltip: liked.value ? 'Unlike' : 'Like',
                      onPressed: () => liked.value = !liked.value,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredFloatingActionButton',
            banded: true,
            children: [
              ComponentShowcase(
                title: 'FAB',
                description: 'The screen’s main action, always in reach.',
                child: WiredFloatingActionButton(
                  icon: Icons.add,
                  tooltip: 'Add',
                  onPressed: demo('Add'),
                ),
              ),
              ComponentShowcase(
                title: 'Small, regular, and large',
                description: '40, 56, and 96 pixels, as in Material.',
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    WiredFloatingActionButton.small(
                      icon: Icons.local_florist,
                      tooltip: 'Plant',
                      backgroundColor: theme.accentAt(0),
                      onPressed: demo('Add'),
                    ),
                    WiredFloatingActionButton(
                      icon: Icons.water_drop,
                      tooltip: 'Water',
                      backgroundColor: theme.accentAt(3),
                      onPressed: demo('Water'),
                    ),
                    WiredFloatingActionButton.large(
                      icon: Icons.wb_sunny,
                      tooltip: 'Shine',
                      backgroundColor: theme.accentAt(4),
                      onPressed: demo('Add'),
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Extended',
                description:
                    'A pill with an icon and label. Tap it to spring back '
                    'to a circle.',
                child: WiredFloatingActionButton.extended(
                  icon: Icons.edit_outlined,
                  label: const Text('Compose'),
                  isExtended: fabExtended.value,
                  onPressed: () => fabExtended.value = !fabExtended.value,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredToggleButtons',
            children: [
              ComponentShowcase(
                title: 'Toggle buttons',
                description: 'Switch on as many as you like.',
                child: WiredToggleButtons(
                  isSelected: toggleSelected.value,
                  onPressed: (i) {
                    final next = [...toggleSelected.value];
                    next[i] = !next[i];
                    toggleSelected.value = next;
                  },
                  children: const [
                    WiredIcon(icon: Icons.format_bold),
                    WiredIcon(icon: Icons.format_italic),
                    WiredIcon(icon: Icons.format_underline),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 44,
            title: 'WiredCupertinoButton',
            children: [
              ComponentShowcase(
                title: 'Cupertino button',
                description: 'Fades a little while you press it, as on iOS.',
                child: WiredCupertinoButton(
                  onPressed: demo('Cupertino'),
                  child: const Text('Cupertino'),
                ),
              ),
              ComponentShowcase(
                title: 'Filled variant',
                child: WiredCupertinoButton.filled(
                  onPressed: demo('Filled'),
                  child: const Text('Filled'),
                ),
              ),
              ComponentShowcase(
                title: 'Disabled',
                child: const WiredCupertinoButton(
                  onPressed: null,
                  child: Text('Disabled'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 10,
            title: 'WiredSegmentedButton',
            children: [
              ComponentShowcase(
                title: 'Segmented',
                description: 'One choice from a row, marked in yellow.',
                child: WiredSegmentedButton<String>(
                  segments: const [
                    WiredButtonSegment(value: 'day', label: Text('Day')),
                    WiredButtonSegment(value: 'week', label: Text('Week')),
                    WiredButtonSegment(value: 'month', label: Text('Month')),
                  ],
                  selected: segmentSelected.value,
                  onSelectionChanged: (s) => segmentSelected.value = s,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Draws the ring of a focused button round [child], so the page shows it
/// without a keyboard.
class _FocusSpecimen extends StatelessWidget {
  const _FocusSpecimen({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned.fill(
          left: -4,
          top: -4,
          right: -4,
          bottom: -4,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: theme.borderColor, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A garden's worth of Material icons.
const List<(IconData, String)> _icons = [
  (Icons.favorite, 'Favourite'),
  (Icons.wb_sunny, 'Sunny'),
  (Icons.star, 'Star'),
  (Icons.park, 'Tree'),
  (Icons.umbrella, 'Umbrella'),
  (Icons.cake, 'Cake'),
  (Icons.camera_alt, 'Camera'),
  (Icons.home, 'Home'),
  (Icons.delete, 'Delete'),
  (Icons.cloud, 'Cloud'),
  (Icons.lightbulb, 'Idea'),
  (Icons.bookmark, 'Bookmark'),
];
