import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/day_leaf.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/components/picked_note.dart';
import 'package:skribble_storybook/components/spring_day.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Gallery of calendars, pickers, steppers, tables and other data display widgets.
class DataDisplayPage extends HookWidget {
  /// Creates the page.
  const DataDisplayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stepperIndex = useState(0);
    final calendarSelected = useState<String?>(_opened());
    final selectedRange = useState<DateTimeRange<DateTime>?>(null);
    final tableSource = useMemoized(_NotebookRows.new);
    useEffect(() => tableSource.dispose, [tableSource]);

    final pickedDay = useState(springDay);
    final dialogDay = useState(springDay);
    final pickedTime = useState(TimeOfDay.fromDateTime(springDay));

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Data display'),
      ),
      body: ShowcaseList(
        scene: PageScene.dataDisplay,
        tagline: 'Dates, steps, and tables, all in bloom.',
        children: [
          ShowcaseSection(
            index: 1,
            title: 'WiredCalendar',
            lead: true,
            aside: Padding(
              // Level with the calendar's own card, on the page's second column.
              padding: const EdgeInsetsDirectional.fromSTEB(15, 48, 15, 10),
              child: _DayAhead(day: calendarSelected.value),
            ),
            children: [
              ComponentShowcase(
                title: 'Calendar',
                description: 'A month at a glance. Tap a day to mark it.',
                // On paper, like the date picker beside it.
                child: Builder(
                  builder: (context) => WiredCard(
                    height: null,
                    color: WiredTheme.of(context).fillColor,
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                    child: SizedBox(
                      height: 364,
                      child: WiredCalendar(
                        selected: calendarSelected.value,
                        onSelected: (s) => calendarSelected.value = s,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 53,
            title: 'WiredCalendarDatePicker',
            children: [
              ComponentShowcase(
                title: 'Calendar date picker',
                description: 'Pick a day and the highlighter marks it.',
                child: BesideNote(
                  width: 360,
                  height: 360,
                  note: _dayNote(pickedDay.value),
                  child: WiredCalendarDatePicker(
                    initialDate: pickedDay.value,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                    onDateChanged: (day) => pickedDay.value = day,
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 24,
            title: 'WiredDatePicker',
            visitor: MeadowFriend.sheep,
            children: [
              ComponentShowcase(
                title: 'Date picker',
                description: 'The same calendar, in a dialog.',
                child: _BesideLeaves(
                  days: [dialogDay.value],
                  child: WiredButton(
                    onPressed: () async {
                      final date = await showWiredDatePicker(
                        context: context,
                        initialDate: dialogDay.value,
                      );
                      if (date != null) dialogDay.value = date;
                      if (date != null && context.mounted) {
                        showWiredSnackBar(
                          context,
                          content: Text('Selected: ${date.toLocal()}'),
                        );
                      }
                    },
                    child: const Text('Pick date'),
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredTimePicker',
            children: [
              ComponentShowcase(
                title: 'Time picker',
                tail: 12,
                description: 'Drag the hands to any hour.',
                child: BesideNote(
                  width: 360,
                  height: 320,
                  note: _timeNote(pickedTime.value),
                  child: WiredTimePicker(
                    initialTime: pickedTime.value,
                    onTimeSelected: (time) => pickedTime.value = time,
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 44,
            title: 'WiredStepper',
            children: [
              ComponentShowcase(
                title: 'Stepper',
                description: 'One pen line joins the steps.',
                child: WiredStepper(
                  currentStep: stepperIndex.value,
                  onStepTapped: (i) => stepperIndex.value = i,
                  steps: const [
                    WiredStep(
                      title: Text('Sow'),
                      subtitle: Text('A finger deep'),
                      content: BalancedText(
                        'Scatter the seeds and cover them lightly.',
                      ),
                    ),
                    WiredStep(
                      title: Text('Water'),
                      subtitle: Text('Every other morning'),
                      content: Text('Keep the soil damp, not soaked.'),
                    ),
                    WiredStep(
                      title: Text('Pick'),
                      subtitle: Text('Late spring'),
                      content: Text('Cut the stems at an angle.'),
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
                title: 'Data table',
                description: 'Ruled by hand, easy to scan.',
                child: WiredDataTable(
                  columns: const [
                    WiredDataColumn(label: Text('Flower')),
                    WiredDataColumn(label: Text('Blooms')),
                    WiredDataColumn(label: Text('Height')),
                  ],
                  rows: const [
                    WiredDataRow(
                      cells: [Text('Tulip'), Text('April'), Text('45 cm')],
                    ),
                    WiredDataRow(
                      cells: [Text('Bluebell'), Text('May'), Text('30 cm')],
                    ),
                    WiredDataRow(
                      cells: [Text('Daisy'), Text('June'), Text('20 cm')],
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
                tail: 11,
                title: 'Range slider',
                description: 'Two thumbs mark a range.',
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
                title: 'Selectable text',
                description: 'Text that can be selected and copied.',
                prose: true,
                child: const WiredSelectableText(
                  'Long press to select this text. '
                  'You can copy it to your clipboard.',
                ),
              ),
              ComponentShowcase(
                title: 'Styled',
                prose: true,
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
            index: 10,
            title: 'WiredDateRangePickerDialog',
            children: [
              ComponentShowcase(
                title: 'Date range picker',
                description: 'A first day and a last day, in one dialog.',
                child: _BesideLeaves(
                  days: [
                    selectedRange.value?.start ?? springDay,
                    selectedRange.value?.end ??
                        springDay.add(const Duration(days: 6)),
                  ],
                  child: WiredButton(
                    onPressed: () async {
                      final range = await showWiredDateRangePicker(
                        context: context,
                        initialDateRange: DateTimeRange<DateTime>(
                          start: springDay,
                          end: springDay.add(const Duration(days: 6)),
                        ),
                      );
                      if (range != null) {
                        selectedRange.value = range;
                      }
                    },
                    child: Text(
                      selectedRange.value == null
                          ? 'Pick a date range'
                          : '${selectedRange.value!.start.day}/'
                                '${selectedRange.value!.start.month} – '
                                '${selectedRange.value!.end.day}/'
                                '${selectedRange.value!.end.month}',
                    ),
                  ),
                ),
              ),
            ],
          ),

          ShowcaseSection(
            index: 15,
            title: 'WiredGridTile',
            children: [
              ComponentShowcase(
                title: 'Grid tiles with bars',
                description:
                    'Pictures with a caption bar, and a splash of ink on tap.',
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    WiredGridTile(
                      onTap: () {},
                      header: const WiredGridTileBar(
                        height: 40,
                        title: Text('First light'),
                      ),
                      child: const _Picture(seed: 6, sunPosition: .55),
                    ),
                    WiredGridTile(
                      onTap: () {},
                      footer: const WiredGridTileBar(
                        title: Text('Cherry hill'),
                        subtitle: Text('In blossom'),
                      ),
                      child: const _Picture(
                        seed: 3,
                        sunPosition: .16,
                        trees: 2,
                        lift: 48,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          ShowcaseSection(
            index: 30,
            title: 'WiredAboutListTile',
            children: [
              ComponentShowcase(
                title: 'About tile',
                description:
                    'Tap it for the name, the version, and the thanks.',
                edgeToEdge: true,
                child: WiredAboutListTile(
                  icon: const WiredSvgIcon(data: SkribbleGlyphs.info),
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
                title: 'Inset-grouped list',
                description: 'Rows in a card, with a word above and below.',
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
            index: 34,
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

/// What the calendar is set to.
Widget _dayNote(DateTime day) {
  final idea = monthIdea(day.month);
  return PickedNote(
    heading: weekdayName(day),
    value: '${day.day} ${monthName(day.month).substring(0, 3)}',
    caption: idea.caption,
    doodle: idea.doodle,
    wash: idea.wash,
  );
}

/// What the clock is set to.
Widget _timeNote(TimeOfDay time) {
  final idea = hourIdea(time.hour);
  String two(int n) => n.toString().padLeft(2, '0');
  return PickedNote(
    value: '${two(time.hour)}:${two(time.minute)}',
    caption: idea.caption,
    doodle: idea.doodle,
    wash: idea.wash,
  );
}

/// [springDay] as the calendar's `YYYYMMDD` value.
String _opened() {
  final now = springDay;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${now.year}${two(now.month)}${two(now.day)}';
}

/// The day picked on the calendar, torn off and pinned over a drawing of what
/// it is for.
class _DayAhead extends HookWidget {
  const _DayAhead({required this.day});

  /// The day as the calendar's `YYYYMMDD` value.
  final String? day;

  /// What each day is for: a heading, its drawing, its wash, and three things
  /// to do at nine, noon and four.
  static const List<(String, String, int, List<String>)> _plans = [
    (
      'Sow the sweet peas',
      '🌱',
      3,
      ['Dig over the bed', 'Lunch on the step', 'Water them in'],
    ),
    (
      'Bake for the picnic',
      '🧁',
      0,
      ['Buy the strawberries', 'Cakes in the oven', 'Ice them pink'],
    ),
    (
      'Paint the garden gate',
      '🎨',
      4,
      ['Sand it smooth', 'First coat of lilac', 'Second coat'],
    ),
    (
      'Pick strawberries',
      '🍓',
      3,
      ['Find the big basket', 'Eat every other one', 'Make the jam'],
    ),
    (
      'Watch the balloons',
      '🎈',
      5,
      ['Cycle to the hill', 'Sandwiches', 'Wave them off'],
    ),
    (
      'Pancakes in the sun',
      '🥞',
      5,
      ['Pancakes', 'More pancakes', 'A long walk'],
    ),
    (
      'Nap under the blossom',
      '🌸',
      4,
      ['Take the good blanket', 'Read one page', 'Sleep'],
    ),
  ];

  static const List<String> _hours = ['9:00', '12:00', '16:00'];

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(day ?? '') ?? springDay;
    final theme = WiredTheme.of(context);
    final (plan, drawing, wash, things) = _plans[date.day % _plans.length];
    return ConstrainedBox(
      // As tall as the calendar beside it, or taller with large text.
      constraints: const BoxConstraints(minHeight: 384),
      child: WiredCard(
        height: null,
        color: showcaseTint(theme, wash),
        seed: 4,
        padding: const EdgeInsets.all(20),
        child: WiredTheme(
          data: theme,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The day, and what it is for.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  DayLeaf(day: date),
                  ExcludeSemantics(
                    child: WiredEmoji(drawing, size: 112, weight: 200),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                plan,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final (i, thing) in things.indexed) ...[
                if (i > 0) const WiredDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.textScalerOf(context).scale(56),
                        child: Text(
                          _hours[i],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          thing,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What the days a dialog is set to come to, in words beside their leaves.
class _Plan extends StatelessWidget {
  const _Plan({required this.days});

  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final from = days.first;
    final length = days.last.difference(from).inDays + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          length > 1 ? '$length days' : weekdayName(from),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          length > 1
              ? 'by the sea'
              : '${from.day} ${monthName(from.month)} ${from.year}',
        ),
      ],
    );
  }
}

/// The days a dialog is set to, torn off a calendar, over the button that
/// opens it.
class _BesideLeaves extends StatelessWidget {
  const _BesideLeaves({required this.days, required this.child});

  final List<DateTime> days;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          for (final (i, day) in days.indexed) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('to'),
              ),
            DayLeaf(day: day),
          ],
          const SizedBox(width: 16),
          Expanded(child: _Plan(days: days)),
        ],
      ),
      const SizedBox(height: 16),
      child,
    ],
  );
}

/// A little landscape for a grid tile, painted past the tile's edges.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.seed,
    required this.sunPosition,
    this.trees = 0,
    this.lift = 0,
  });

  final int seed;
  final double sunPosition;
  final int trees;

  /// The room the tile's footer takes, which the hills stand clear of.
  final double lift;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(
        left: -6,
        right: -6,
        top: -6,
        bottom: -6,
        child: WiredMeadow(
          groundHeight: 70 + lift,
          seed: seed,
          sunPosition: sunPosition,
          trees: trees,
          clouds: false,
          visitors: false,
          borderRadius: BorderRadius.zero,
        ),
      ),
    ],
  );
}
