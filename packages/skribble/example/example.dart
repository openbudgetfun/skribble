import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

/// A garden planner: tick off a job, or add one of your own.
///
/// Copy this file over `lib/main.dart` in a new Flutter app, then run:
/// ```sh
/// flutter pub add skribble
/// flutter run
/// ```
void main() => runApp(const GardenApp());

class GardenApp extends StatelessWidget {
  const GardenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SkribbleApp(
      title: 'My garden',
      // Sunny by day and indigo at night. Swap `sunny` for `berry`, `ocean`,
      // or `citrus` to change every colour in the app.
      wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
      darkWiredTheme: WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: Brightness.dark,
      ),
      // Text fields still need Material's theme and translations above them.
      builder: (context, child) => WiredMaterialTheme(child: child!),
      home: const GardenPage(),
    );
  }
}

class GardenPage extends StatefulWidget {
  const GardenPage({super.key});

  @override
  State<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends State<GardenPage> {
  final _newJob = TextEditingController();
  final _jobs = {
    'Sow the sweet peas': true,
    'Feed the roses': false,
    'Tidy the shed': false,
    'Plant out the beans': false,
    'Top up the bird bath': true,
  };
  var _hideDone = false;

  @override
  void dispose() {
    _newJob.dispose();
    super.dispose();
  }

  void _addJob() {
    final job = _newJob.text.trim();
    if (job.isEmpty) return;
    setState(() => _jobs.putIfAbsent(job, () => false));
    _newJob.clear();
  }

  void _clearDone() =>
      setState(() => _jobs.removeWhere((_, finished) => finished));

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final left = _jobs.values.where((done) => !done).length;

    return WiredScaffold(
      appBar: const WiredAppBar(title: Text('My garden')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        // One column on a phone, and two where there is room.
        child: Center(
          child: Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              SizedBox(
                width: 480,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    // A spring morning that turns to moonlight at night.
                    WiredMeadow(
                      height: 210,
                      trees: 2,
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: WiredHighlight(
                          child: Text(
                            left == 0 ? 'All done!' : '$left left to do today',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    WiredInput(
                      controller: _newJob,
                      labelText: 'Add a job',
                      hintText: 'Water the tulips',
                      onSubmitted: (_) => _addJob(),
                    ),
                    WiredFilledButton(
                      inkInteraction: WiredInkInteraction.redraw,
                      onPressed: _addJob,
                      child: const Text('Add to the list'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 480,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        WiredChoiceChip(
                          label: const Text('All jobs'),
                          selected: !_hideDone,
                          onSelected: (_) => setState(() => _hideDone = false),
                        ),
                        WiredChoiceChip(
                          label: const Text('Still to do'),
                          selected: _hideDone,
                          onSelected: (_) => setState(() => _hideDone = true),
                        ),
                      ],
                    ),
                    // Springs the cards in one after another.
                    WiredCascade(
                      spacing: 12,
                      children: [
                        for (final (i, job) in _jobs.keys.indexed)
                          if (!_hideDone || !_jobs[job]!)
                            WiredCard(
                              key: ValueKey(job),
                              height: null,
                              color: theme.accentAt(i),
                              child: WiredCheckboxListTile(
                                title: Text(job),
                                value: _jobs[job],
                                showDivider: false,
                                onChanged: (done) =>
                                    setState(() => _jobs[job] = done ?? false),
                              ),
                            ),
                      ],
                    ),
                    WiredOutlinedButton(
                      // A button without a callback is drawn switched off.
                      onPressed: left == _jobs.length ? null : _clearDone,
                      child: const Text('Clear finished jobs'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
