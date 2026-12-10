import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';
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
    final pickerIndex = useState(0);
    final segmentedValue = useState(0);
    final slidingValue = useState('a');
    final timerDuration = useState(const Duration(hours: 1, minutes: 30));
    final pickedColor = useState<Color>(Colors.blue);

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: const StorybookBackButton(),
        title: const Text('Selection'),
      ),
      body: ShowcaseList(
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredChip',
            children: [
              ComponentShowcase(
                title: 'Basic Chip',
                description:
                    'Rounded rectangle with optional avatar and delete.',
                child: Wrap(
                  spacing: 8,
                  children: [
                    const WiredChip(label: Text('Flutter')),
                    const WiredChip(label: Text('Dart')),
                    WiredChip(label: const Text('Deletable'), onDeleted: () {}),
                    const WiredChip(
                      avatar: WiredIcon(icon: Icons.person, size: 16),
                      label: Text('With Avatar'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'WiredFilterChip',
            children: [
              ComponentShowcase(
                title: 'Filter Chip',
                description: 'Chip with checkmark for filtering.',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final diet in const [
                      'Vegetarian',
                      'Vegan',
                      'Gluten free',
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
            index: 2,
            title: 'WiredChoiceChip',
            children: [
              ComponentShowcase(
                title: 'Choice Chip',
                description: 'Exactly one is marked with the highlighter.',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
            index: 3,
            title: 'WiredInputChip',
            children: [
              ComponentShowcase(
                title: 'Input Chip',
                description: 'Selectable chip with delete and avatar.',
                child: Wrap(
                  spacing: 8,
                  children: [
                    WiredInputChip(
                      label: const Text('Flutter'),
                      selected: inputChipSelected.value,
                      onSelected: (v) => inputChipSelected.value = v,
                      onDeleted: () => inputChipSelected.value = false,
                      avatar: const CircleAvatar(
                        radius: 10,
                        child: Text('F', style: TextStyle(fontSize: 10)),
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
            index: 4,
            title: 'WiredActionChip',
            children: [
              ComponentShowcase(
                title: 'Action Chip',
                description: 'Tappable chip with optional icon.',
                child: Wrap(
                  spacing: 8,
                  children: [
                    WiredActionChip(
                      label: const Text('Share'),
                      avatar: const WiredIcon(icon: Icons.share, size: 16),
                      onPressed: () {},
                    ),
                    WiredActionChip(
                      label: const Text('Copy'),
                      avatar: const WiredIcon(icon: Icons.copy, size: 16),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredCupertinoPicker',
            children: [
              ComponentShowcase(
                title: 'Picker Wheel',
                description:
                    'Cupertino-style scroll picker with sketchy border.',
                child: Column(
                  children: [
                    SizedBox(
                      width: 200,
                      child: WiredCupertinoPicker(
                        height: 160,
                        onSelectedItemChanged: (i) => pickerIndex.value = i,
                        children: [for (final month in _months) Text(month)],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Picked: ${_months[pickerIndex.value]}'),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredCupertinoDatePicker',
            children: [
              ComponentShowcase(
                title: 'Date & Time Picker',
                description: 'iOS-style date/time picker with sketchy border.',
                child: SizedBox(
                  height: 216,
                  child: WiredCupertinoDatePicker(onDateTimeChanged: (_) {}),
                ),
              ),
              ComponentShowcase(
                title: 'Date Only',
                child: SizedBox(
                  height: 216,
                  child: WiredCupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    onDateTimeChanged: (_) {},
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'Time Only (24h)',
                child: SizedBox(
                  height: 216,
                  child: WiredCupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    use24hFormat: true,
                    onDateTimeChanged: (_) {},
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredCupertinoSegmentedControl',
            children: [
              ComponentShowcase(
                title: 'Segmented Control',
                description:
                    'iOS-style segmented control with sketchy borders.',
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
                title: 'Custom Color',
                child: WiredCupertinoSegmentedControl<int>(
                  children: const {
                    0: Text('Small'),
                    1: Text('Medium'),
                    2: Text('Large'),
                  },
                  groupValue: 1,
                  onValueChanged: (_) {},
                  selectedColor: WiredTheme.of(context).accentColor,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredSlidingSegmentedControl',
            children: [
              ComponentShowcase(
                title: 'Sliding Segmented Control',
                description: 'iOS-style sliding control with sketchy thumb.',
                child: WiredSlidingSegmentedControl<String>(
                  children: const {
                    'a': Text('All'),
                    'b': Text('Favorites'),
                    'c': Text('Recent'),
                  },
                  groupValue: slidingValue.value,
                  onValueChanged: (v) => slidingValue.value = v,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 9,
            title: 'WiredColorPicker',
            children: [
              ComponentShowcase(
                title: 'Color Picker',
                description: 'Grid of sketchy circle swatches to pick a color.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredColorPicker(
                      selectedColor: pickedColor.value,
                      onColorChanged: (c) => pickedColor.value = c,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: pickedColor.value,
                            shape: BoxShape.circle,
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
          ShowcaseSection(
            index: 10,
            title: 'WiredCupertinoTimerPicker',
            children: [
              ComponentShowcase(
                title: 'Hours & Minutes',
                description:
                    'iOS timer wheels composed on the sketchy picker '
                    'internals.',
                child: Column(
                  children: [
                    SizedBox(
                      width: 300,
                      child: WiredCupertinoTimerPicker(
                        initialTimerDuration: timerDuration.value,
                        onTimerDurationChanged: (d) => timerDuration.value = d,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Selected: ${timerDuration.value.toString().split('.')[0]}',
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'Minutes & Seconds',
                child: SizedBox(
                  width: 240,
                  child: WiredCupertinoTimerPicker(
                    mode: WiredCupertinoTimerPickerMode.ms,
                    height: 160,
                    secondInterval: 15,
                    onTimerDurationChanged: (_) {},
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

const _months = ['January', 'February', 'March', 'April', 'May', 'June'];
