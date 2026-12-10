import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of calendars, pickers, steppers, tables and other data display widgets.
class DataDisplayPage extends HookWidget {
  /// Creates the page.
  const DataDisplayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stepperIndex = useState(0);
    final calendarSelected = useState<String?>(_today());
    final selectedRange = useState<DateTimeRange<DateTime>?>(null);
    final tableSource = useMemoized(_NotebookRows.new);
    useEffect(() => tableSource.dispose, [tableSource]);

    return WiredScaffold(
      appBar: WiredAppBar(
        leading: const StorybookBackButton(),
        title: const Text('Data display'),
      ),
      body: ShowcaseList(
        children: [
          ShowcaseSection(
            index: 0,
            title: 'WiredCalendar',
            children: [
              ComponentShowcase(
                title: 'Calendar',
                description: 'Month calendar with hand-drawn day cells.',
                child: SizedBox(
                  height: 420,
                  child: WiredCalendar(
                    selected: calendarSelected.value,
                    onSelected: (s) => calendarSelected.value = s,
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'WiredCalendarDatePicker',
            children: [
              ComponentShowcase(
                title: 'Calendar Date Picker',
                description:
                    'A month to pick from, in a hand-drawn frame; the picked '
                    'day is marked with the highlighter.',
                child: SizedBox(
                  height: 360,
                  // A month reads best at a phone's width, even on a wide
                  // screen, centred in the card.
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: WiredCalendarDatePicker(
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                        onDateChanged: (_) {},
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 2,
            title: 'WiredDatePicker',
            children: [
              ComponentShowcase(
                title: 'Date Picker',
                description: 'Date picker dialog extending the calendar.',
                child: WiredButton(
                  onPressed: () async {
                    final date = await showWiredDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                    );
                    if (date != null && context.mounted) {
                      showWiredSnackBar(
                        context,
                        content: Text('Selected: ${date.toLocal()}'),
                      );
                    }
                  },
                  child: const Text('Pick Date'),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredTimePicker',
            children: [
              ComponentShowcase(
                title: 'Time Picker',
                description: 'Clock face with hour/minute hands.',
                child: const Center(
                  child: SizedBox(
                    height: 340,
                    width: 280,
                    child: WiredTimePicker(),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'WiredStepper',
            children: [
              ComponentShowcase(
                title: 'Stepper',
                description: 'Connected circles with lines.',
                child: WiredStepper(
                  currentStep: stepperIndex.value,
                  onStepTapped: (i) => stepperIndex.value = i,
                  steps: const [
                    WiredStep(
                      title: Text('Step 1'),
                      subtitle: Text('Basic info'),
                      content: Text('Enter your name and email.'),
                    ),
                    WiredStep(
                      title: Text('Step 2'),
                      subtitle: Text('Details'),
                      content: Text('Provide additional details.'),
                    ),
                    WiredStep(
                      title: Text('Step 3'),
                      subtitle: Text('Confirm'),
                      content: Text('Review and submit.'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredDataTable',
            children: [
              ComponentShowcase(
                title: 'Data Table',
                description: 'Table with hand-drawn grid lines.',
                child: WiredDataTable(
                  columns: const [
                    WiredDataColumn(label: Text('Name')),
                    WiredDataColumn(label: Text('Role')),
                    WiredDataColumn(label: Text('Score')),
                  ],
                  rows: const [
                    WiredDataRow(
                      cells: [Text('Alice'), Text('Engineer'), Text('95')],
                    ),
                    WiredDataRow(
                      cells: [Text('Bob'), Text('Designer'), Text('88')],
                    ),
                    WiredDataRow(
                      cells: [Text('Carol'), Text('Manager'), Text('92')],
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredRangeSlider',
            children: [
              ComponentShowcase(
                title: 'Range Slider',
                description: 'Dual-handle slider with hand-drawn track.',
                child: WiredRangeSlider(
                  values: const RangeValues(0.2, 0.8),
                  onChanged: (v) => true,
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 7,
            title: 'WiredSelectableText',
            children: [
              ComponentShowcase(
                title: 'Selectable Text',
                description: 'Text that can be selected and copied.',
                child: const WiredSelectableText(
                  'Long press to select this text. '
                  'You can copy it to your clipboard.',
                ),
              ),
              ComponentShowcase(
                title: 'Styled',
                child: const WiredSelectableText(
                  'Bold and blue selectable text',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredDateRangePickerDialog',
            children: [
              ComponentShowcase(
                title: 'Date Range Picker',
                description:
                    'Dialog for picking start and end dates, analogous to '
                    'showDateRangePicker.',
                child: WiredButton(
                  onPressed: () async {
                    final range = await showWiredDateRangePicker(
                      context: context,
                      initialDateRange: DateTimeRange<DateTime>(
                        start: DateTime.now(),
                        end: DateTime.now().add(const Duration(days: 6)),
                      ),
                    );
                    if (range != null) {
                      selectedRange.value = range;
                    }
                  },
                  child: Text(
                    selectedRange.value == null
                        ? 'Pick Date Range'
                        : '${selectedRange.value!.start.day}/'
                              '${selectedRange.value!.start.month} – '
                              '${selectedRange.value!.end.day}/'
                              '${selectedRange.value!.end.month}',
                  ),
                ),
              ),
            ],
          ),

          ShowcaseSection(
            index: 9,
            title: 'WiredGridTile',
            children: [
              ComponentShowcase(
                title: 'Grid tiles with bars',
                description: 'Hand-drawn grid tiles with header/footer bars and an ink splash on tap.',
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.4,
                  children: [
                    WiredGridTile(
                      onTap: () {},
                      header: const WiredGridTileBar(
                        title: Text('Header only'),
                      ),
                      child: ColoredBox(color: Colors.indigo.shade100),
                    ),
                    WiredGridTile(
                      onTap: () {},
                      footer: const WiredGridTileBar(
                        title: Text('Mountain'),
                        subtitle: Text('Footer with subtitle'),
                        leading: WiredIcon(icon: Icons.terrain),
                      ),
                      child: ColoredBox(color: Colors.teal.shade100),
                    ),
                  ],
                ),
              ),
            ],
          ),

          ShowcaseSection(
            index: 10,
            title: 'WiredAboutListTile',
            children: [
              ComponentShowcase(
                title: 'About tile',
                description: 'Opens a hand-drawn about dialog when tapped (via WiredListTile).',
                child: WiredAboutListTile(
                  icon: const WiredIcon(icon: Icons.info_outline),
                  applicationName: 'Skribble Storybook',
                  applicationVersion: '1.0.0',
                  applicationLegalese: 'Hand-drawn with care.',
                ),
              ),
            ],
          ),

          ShowcaseSection(
            index: 11,
            title: 'WiredCupertinoListSection',
            children: [
              ComponentShowcase(
                title: 'Inset-Grouped List',
                description:
                    'iOS-style grouped list with hand-drawn card, '
                    'separators, header, and footer.',
                child: WiredCupertinoListSection(
                  header: const Text('Documents'),
                  footer: const Text('Files shared with your team.'),
                  children: [
                    WiredCupertinoListTile(
                      leading: const Text('📄'),
                      title: const Text('Roadmap.pdf'),
                      subtitle: const Text('Updated yesterday'),
                      additionalTrailingText: '2 MB',
                      trailing: const Text('›'),
                      onTap: () {},
                    ),
                    WiredCupertinoListTile(
                      leading: const Text('📊'),
                      title: const Text('Budget Q3.key'),
                      subtitle: const Text('Shared with 4 people'),
                      additionalTrailingText: '8 MB',
                      trailing: const Text('›'),
                      onTap: () {},
                    ),
                    WiredCupertinoListTile(
                      leading: const Text('🖼️'),
                      title: const Text('Sketch.png'),
                      additionalTrailingText: '512 KB',
                      trailing: const Text('›'),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 12,
            title: 'WiredPaginatedDataTable',
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 560,
                  child: WiredPaginatedDataTable(
                    header: const Text('Notebook pages'),
                    columns: const [
                      DataColumn(label: Text('Page')),
                      DataColumn(label: Text('Status')),
                    ],
                    source: tableSource,
                    rowsPerPage: 5,
                    showCheckboxColumn: false,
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

class _NotebookRows extends DataTableSource {
  @override
  DataRow getRow(int index) => DataRow.byIndex(
    index: index,
    cells: [
      DataCell(Text('Sketch ${index + 1}')),
      const DataCell(Text('Ready')),
    ],
  );

  @override
  int get rowCount => 18;

  @override
  bool get isRowCountApproximate => false;

  @override
  int get selectedRowCount => 0;
}

/// Today as the calendar's `YYYYMMDD` value, so the demo opens with a day
/// marked.
String _today() {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${now.year}${two(now.month)}${two(now.day)}';
}
