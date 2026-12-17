import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';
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
        leading: const StorybookBackButton(),
        title: const Text('Buttons'),
      ),
      body: ShowcaseList(
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredFilledButton',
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
                      (1, 'Sky'),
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
            index: 1,
            title: 'WiredButton',
            children: [
              ComponentShowcase(
                title: 'Basic',
                description: 'A standard hand-drawn button.',
                child: WiredButton(
                  onPressed: demo('Click Me'),
                  child: const Text('Click Me'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 2,
            title: 'WiredElevatedButton',
            children: [
              ComponentShowcase(
                title: 'Elevated',
                description: 'A paper face over a pencilled offset shadow.',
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
                description: 'A secondary action with a lighter outline.',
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
            children: [
              ComponentShowcase(
                title: 'Text',
                description: 'No border, hand-drawn underline.',
                child: WiredTextButton(
                  onPressed: demo('Text Button'),
                  child: const Text('Text Button'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredIcon',
            children: [
              for (final (fill, label) in [
                (WiredIconFillStyle.marker, 'coloured in with marker'),
                (WiredIconFillStyle.solid, 'solid ink'),
                (WiredIconFillStyle.hachure, 'pencil shading'),
              ])
                ComponentShowcase(
                  title: 'Material Icons · $label',
                  description: 'Smoothly wandering contours at everyday sizes.',
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 16,
                    children: [
                      WiredIcon(
                        icon: Icons.search,
                        size: 28,
                        fillStyle: fill,
                        markerColor: theme.accentAt(0),
                        semanticLabel: 'Search',
                      ),
                      WiredIcon(
                        icon: Icons.favorite,
                        size: 28,
                        fillStyle: fill,
                        markerColor: theme.accentAt(1),
                        semanticLabel: 'Favourite',
                      ),
                      WiredIcon(
                        icon: Icons.share,
                        size: 28,
                        fillStyle: fill,
                        markerColor: theme.accentAt(2),
                        semanticLabel: 'Share',
                      ),
                      WiredIcon(
                        icon: Icons.delete,
                        size: 28,
                        fillStyle: fill,
                        markerColor: theme.accentAt(3),
                        semanticLabel: 'Delete',
                      ),
                    ],
                  ),
                ),
              ComponentShowcase(
                title: 'Simple Icons · brand marks',
                description:
                    'GitHub, Dart, Flutter, and Figma coloured in with marker, '
                    'in solid ink, and in pencil shading.',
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
            index: 6,
            title: 'WiredIconButton',
            children: [
              ComponentShowcase(
                title: 'Icon Button',
                description: 'Icon in a hand-drawn circle.',
                child: Row(
                  children: [
                    WiredIconButton(
                      icon: Icons.favorite,
                      tooltip: 'Favourite',
                      onPressed: demo('Favourite'),
                    ),
                    const SizedBox(width: 16),
                    WiredIconButton(
                      icon: Icons.share,
                      tooltip: 'Share',
                      onPressed: demo('Share'),
                    ),
                    const SizedBox(width: 16),
                    WiredIconButton(
                      icon: Icons.delete,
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
                      icon: Icons.send,
                      tooltip: 'Send',
                      onPressed: demo('Send'),
                    ),
                    WiredIconButton.filledTonal(
                      icon: Icons.share,
                      tooltip: 'Share',
                      onPressed: demo('Share'),
                    ),
                    WiredIconButton.outlined(
                      icon: Icons.edit,
                      tooltip: 'Edit',
                      onPressed: demo('Edit'),
                    ),
                    WiredIconButton.filled(
                      icon: Icons.palette,
                      fillColor: WiredTheme.of(context).accentAt(3),
                      tooltip: 'Colour',
                      onPressed: demo('Colour'),
                    ),
                    const WiredIconButton.filled(
                      icon: Icons.delete,
                      tooltip: 'Delete',
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Toggle',
                description: 'isSelected swaps the icon and adds a wash.',
                child: WiredIconButton(
                  icon: Icons.bookmark_border,
                  selectedIcon: Icons.bookmark,
                  isSelected: bookmarked.value,
                  tooltip: bookmarked.value ? 'Remove bookmark' : 'Bookmark',
                  onPressed: () => bookmarked.value = !bookmarked.value,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredFloatingActionButton',
            children: [
              ComponentShowcase(
                title: 'FAB',
                description: 'Circle with icon, filled with hachure.',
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
                      icon: Icons.add,
                      tooltip: 'Add',
                      onPressed: demo('Add'),
                    ),
                    WiredFloatingActionButton(
                      icon: Icons.add,
                      tooltip: 'Add',
                      onPressed: demo('Add'),
                    ),
                    WiredFloatingActionButton.large(
                      icon: Icons.add,
                      tooltip: 'Add',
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
                  icon: Icons.edit,
                  label: const Text('Compose'),
                  isExtended: fabExtended.value,
                  onPressed: () => fabExtended.value = !fabExtended.value,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredToggleButtons',
            children: [
              ComponentShowcase(
                title: 'Toggle Buttons',
                description: 'Multi-toggle with hand-drawn borders.',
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
            index: 9,
            title: 'WiredCupertinoButton',
            children: [
              ComponentShowcase(
                title: 'Cupertino Button',
                description: 'iOS-style hand-drawn button with press opacity.',
                child: WiredCupertinoButton(
                  onPressed: demo('Cupertino'),
                  child: const Text('Cupertino'),
                ),
              ),
              ComponentShowcase(
                title: 'Filled Variant',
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
                description: 'Connected rounded rectangles.',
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
