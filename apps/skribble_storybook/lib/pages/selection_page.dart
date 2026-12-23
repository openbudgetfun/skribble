import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/meadow_friend.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/components/picked_note.dart';
import 'package:skribble_storybook/components/spring_day.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of chips, pickers, segmented controls and the colour picker.
class SelectionPage extends HookWidget {
  /// Creates the page.
  const SelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final filters = useState(<String>{'Vegetarian'});
    final choice = useState('Medium');
    final inputChipSelected = useState(true);
    final pickerIndex = useState(3);
    final segmentedValue = useState(0);
    final slidingValue = useState('a');
    final timerDuration = useState(const Duration(hours: 1, minutes: 30));
    final pickedColor = useState<Color>(WiredPalette.sky);
    final moment = useState(springDay);
    final day = useState(springDay);
    final hour = useState(springDay);
    final wheel = useState(0);
    // Three sets of wheels, one over another, would fill a phone twice over.
    final narrow = MediaQuery.sizeOf(context).width < kShowcaseTwoColumnWidth;

    final wheels = [
      ComponentShowcase(
        title: 'Date and time picker',
        description: 'Down to the minute.',
        child: _Wheels(
          note: PickedNote(
            heading: weekdayName(moment.value),
            value: _clock(moment.value),
            caption: hourIdea(moment.value.hour).caption,
            doodle: hourIdea(moment.value.hour).doodle,
            wash: hourIdea(moment.value.hour).wash,
          ),
          child: WiredCupertinoDatePicker(
            use24hFormat: true,
            initialDateTime: moment.value,
            onDateTimeChanged: (value) => moment.value = value,
          ),
        ),
      ),
      ComponentShowcase(
        title: 'Date only',
        description: 'For birthdays and bulbs.',
        child: _Wheels(
          note: PickedNote(
            heading: weekdayName(day.value),
            value:
                '${day.value.day} '
                '${monthName(day.value.month).substring(0, 3)}',
            caption: monthIdea(day.value.month).caption,
            doodle: monthIdea(day.value.month).doodle,
            wash: monthIdea(day.value.month).wash,
          ),
          child: WiredCupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: day.value,
            onDateTimeChanged: (value) => day.value = value,
          ),
        ),
      ),
      ComponentShowcase(
        title: 'Time only',
        description: 'For trains and tea.',
        child: _Wheels(
          note: PickedNote(
            value: _clock(hour.value),
            caption: hourIdea(hour.value.hour).caption,
            doodle: hourIdea(hour.value.hour).doodle,
            wash: hourIdea(hour.value.hour).wash,
          ),
          child: WiredCupertinoDatePicker(
            mode: CupertinoDatePickerMode.time,
            use24hFormat: true,
            initialDateTime: hour.value,
            onDateTimeChanged: (value) => hour.value = value,
          ),
        ),
      ),
    ];

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Selection'),
      ),
      body: ShowcaseList(
        seed: 5,
        guest: MeadowFriend.squirrel,
        landmark: WiredMeadowLandmark.pines,
        sky: 0,
        tagline: 'Pick a few of your favourites.',
        children: [
          ShowcaseSection(
            index: 27,
            title: 'WiredCupertinoDatePicker',
            lead: true,
            children: narrow
                ? [
                    ComponentShowcase(
                      title: wheels[wheel.value].title,
                      description: wheels[wheel.value].description,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 16,
                        children: [
                          WiredSlidingSegmentedControl<int>(
                            children: const {
                              1: Text('Date'),
                              2: Text('Time'),
                              0: Text('Both'),
                            },
                            groupValue: wheel.value,
                            onValueChanged: (value) => wheel.value = value,
                          ),
                          KeyedSubtree(
                            key: ValueKey(wheel.value),
                            child: wheels[wheel.value].child,
                          ),
                        ],
                      ),
                    ),
                  ]
                : wheels,
          ),
          ShowcaseSection(
            index: 28,
            title: 'WiredChip',
            children: [
              ComponentShowcase(
                title: 'Basic chip',
                description: 'A little label, with an avatar or a close mark if you like.',
                child: Wrap(
                  spacing: 8,
                  // Each chip brings its own tap room above and below.
                  children: [
                    const WiredChip(label: Text('Tulips')),
                    WiredChip(label: const Text('Poppies'), onDeleted: () {}),
                    const WiredChip(
                      avatar: WiredIcon(icon: Icons.person_outline, size: 18),
                      label: Text('Mia'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 47,
            title: 'WiredFilterChip',
            children: [
              ComponentShowcase(
                title: 'Filter chip',
                description: 'Tick as many as you want.',
                child: Wrap(
                  spacing: 8,
                  // Each chip brings its own tap room above and below.
                  children: [
                    for (final diet in const [
                      'Vegetarian',
                      'Vegan',
                      'Nut free',
                    ])
                      WiredFilterChip(
                        label: Text(diet),
                        selected: filters.value.contains(diet),
                        onSelected: (on) => filters.value = on
                            ? {...filters.value, diet}
                            : ({...filters.value}..remove(diet)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 37,
            title: 'WiredChoiceChip',
            banded: true,
            children: [
              ComponentShowcase(
                title: 'Choice chip',
                description: 'Exactly one is marked with the highlighter.',
                child: Wrap(
                  spacing: 8,
                  // Each chip brings its own tap room above and below.
                  children: [
                    for (final size in const ['Small', 'Medium', 'Large'])
                      WiredChoiceChip(
                        label: Text(size),
                        selected: choice.value == size,
                        onSelected: (_) => choice.value = size,
                      ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 0,
            title: 'WiredInputChip',
            children: [
              ComponentShowcase(
                title: 'Input chip',
                description: 'Someone or something you can pick, then let go.',
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    WiredInputChip(
                      label: const Text('Fern'),
                      selected: inputChipSelected.value,
                      onSelected: (v) => inputChipSelected.value = v,
                      onDeleted: () => inputChipSelected.value = false,
                      avatar: WiredAvatar(
                        radius: 12,
                        backgroundColor: WiredTheme.of(context).accentAt(3),
                        child: const Text(
                          'F',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    WiredInputChip(
                      label: const Text('Disabled'),
                      enabled: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 10,
            title: 'WiredCupertinoTimerPicker',
            children: [
              ComponentShowcase(
                title: 'Hours and minutes',
                description: 'How long until the bread is out of the oven?',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredCupertinoTimerPicker(
                      height: 200,
                      initialTimerDuration: timerDuration.value,
                      onTimerDurationChanged: (d) => timerDuration.value = d,
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 3),
                      child: Text(
                        'Selected: '
                        '${timerDuration.value.toString().split('.')[0]}',
                      ),
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Minutes and seconds',
                child: WiredCupertinoTimerPicker(
                  mode: WiredCupertinoTimerPickerMode.ms,
                  initialTimerDuration: const Duration(
                    minutes: 15,
                    seconds: 30,
                  ),
                  height: 200,
                  secondInterval: 15,
                  onTimerDurationChanged: (_) {},
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 57,
            title: 'WiredActionChip',
            visitor: MeadowFriend.squirrel,
            visitorPosition: .46,
            children: [
              ComponentShowcase(
                title: 'Action chip',
                description: 'A small button in a chip’s clothes.',
                child: Wrap(
                  spacing: 8,
                  children: [
                    WiredActionChip(
                      label: const Text('Share'),
                      avatar: const WiredIcon(
                        icon: Icons.share_outlined,
                        size: 16,
                      ),
                      onPressed: () {},
                    ),
                    WiredActionChip(
                      label: const Text('Copy'),
                      avatar: const WiredIcon(
                        icon: Icons.copy_outlined,
                        size: 16,
                      ),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 23,
            title: 'WiredCupertinoPicker',
            children: [
              ComponentShowcase(
                title: 'Picker wheel',
                description: 'Spin the wheel; the marker shows your pick.',
                child: BesideNote(
                  width: 344,
                  note: PickedNote(
                    value: _months[pickerIndex.value],
                    caption: monthIdea(pickerIndex.value + 1).caption,
                    doodle: monthIdea(pickerIndex.value + 1).doodle,
                    wash: monthIdea(pickerIndex.value + 1).wash,
                  ),
                  child: WiredCupertinoPicker(
                    initialItem: pickerIndex.value,
                    onSelectedItemChanged: (i) => pickerIndex.value = i,
                    children: [for (final month in _months) Text(month)],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 19,
            title: 'WiredCupertinoSegmentedControl',
            children: [
              ComponentShowcase(
                title: 'Segmented control',
                description: 'One of a few, side by side.',
                child: WiredCupertinoSegmentedControl<int>(
                  children: const {
                    0: Text('Day'),
                    1: Text('Week'),
                    2: Text('Month'),
                  },
                  groupValue: segmentedValue.value,
                  onValueChanged: (v) => segmentedValue.value = v,
                ),
              ),
              ComponentShowcase(
                title: 'Custom colour',
                child: WiredCupertinoSegmentedControl<int>(
                  children: const {
                    0: Text('Small'),
                    1: Text('Medium'),
                    2: Text('Large'),
                  },
                  groupValue: 1,
                  onValueChanged: (_) {},
                  selectedColor: WiredTheme.of(context).accentAt(3),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 42,
            title: 'WiredSlidingSegmentedControl',
            children: [
              ComponentShowcase(
                title: 'Sliding segmented control',
                description: 'The marked thumb slides to your choice.',
                child: WiredSlidingSegmentedControl<String>(
                  children: const {
                    'a': Text('All'),
                    'b': Text('Favourites'),
                    'c': Text('Recent'),
                  },
                  groupValue: slidingValue.value,
                  onValueChanged: (v) => slidingValue.value = v,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 62,
            title: 'WiredColorPicker',
            children: [
              ComponentShowcase(
                title: 'Colour picker',
                description: 'A paintbox of swatches to pick from.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredColorPicker(
                      selectedColor: pickedColor.value,
                      colors: _paintbox,
                      onColorChanged: (c) => pickedColor.value = c,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox.square(
                          dimension: 32,
                          child: WiredCanvas(
                            painter: WiredCircleBase(
                              strokeWidth: WiredTheme.of(
                                context,
                              ).controlStrokeWidth,
                              fillColor: pickedColor.value,
                              borderColor: WiredTheme.of(context).borderColor,
                            ),
                            fillerType: RoughFilter.solidFiller,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '#${pickedColor.value.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The paintbox, from the vivid end of `WiredPalette` to its pastels.
const List<Color> _paintbox = [
  WiredPalette.tomato,
  WiredPalette.tangerine,
  WiredPalette.sunshine,
  WiredPalette.lime,
  WiredPalette.mint,
  WiredPalette.aqua,
  WiredPalette.sky,
  WiredPalette.cobalt,
  WiredPalette.grape,
  WiredPalette.magenta,
  WiredPalette.bubblegum,
  WiredPalette.blush,
  WiredPalette.peach,
  WiredPalette.sage,
  WiredPalette.lilac,
];

final List<String> _months = [
  for (var month = 1; month <= 12; month++) monthName(month),
];

/// [moment]'s time of day, as `08:05`.
String _clock(DateTime moment) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(moment.hour)}:${two(moment.minute)}';
}

/// A set of date wheels, one width on every demo, beside a [note] of what
/// they are set to.
class _Wheels extends HookWidget {
  const _Wheels({required this.note, required this.child});

  final Widget note;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BesideNote(width: 344, height: 216, note: note, child: child);
}
