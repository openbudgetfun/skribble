import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/testing/motion_keys.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// An interactive pen study driven entirely by standard Flutter animations.
class WiredMotionPage extends StatefulWidget {
  /// Creates the page.
  const WiredMotionPage({super.key});

  @override
  State<WiredMotionPage> createState() => _WiredMotionPageState();
}

class _WiredMotionPageState extends State<WiredMotionPage>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
    value: 1,
  );
  late final Animation<double> _ink = _controller.drive(
    CurveTween(curve: Curves.easeInOutCubic),
  );
  bool _enabled = true;
  bool _slow = false;
  int _notes = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final systemReduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final motion = _enabled && !systemReduced;
    return WiredMotion(
      enabled: _enabled,
      child: WiredScaffold(
        appBar: WiredAppBar(
          contentWidth: kShowcaseBarWidth,
          leading: const StorybookBackButton(),
          title: const PageTitle('Ink in motion'),
        ),
        body: ShowcaseList(
          scene: PageScene.motion,
          tagline: 'A little ink, a little life.',
          children: [
            ShowcaseSection(
              key: MotionKeys.title,
              index: 0,
              title: 'WiredDrawTransition',
              lead: true,
              children: [
                ComponentShowcase(
                  title: 'Draw transition',
                  description:
                      'Watch the outline find its way. Then the shading '
                      'settles in.',
                  child: RepaintBoundary(
                    key: MotionKeys.preview,
                    child: WiredDrawTransition(
                      progress: _ink,
                      child: _Note(
                        onKeep: () => setState(() {
                          _notes++;
                        }),
                      ),
                    ),
                  ),
                ),
                ComponentShowcase(
                  title: 'Hold the pen',
                  description: 'Play it, unwind it, or drag it along.',
                  child: _controls(motion: motion),
                ),
              ],
            ),
            ShowcaseSection(
              index: 8,
              title: 'WiredInkInteraction',
              children: [
                ComponentShowcase(
                  title: 'Ink interaction',
                  description:
                      'Hover, focus, or press one. Its pen leans in a little, '
                      'then relaxes.',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      WiredButton(
                        onPressed: () {},
                        child: const Text('A small hello'),
                      ),
                      WiredElevatedButton(
                        onPressed: () {},
                        child: const Text('Paper & pencil'),
                      ),
                      WiredOutlinedButton(
                        inkInteraction: WiredInkInteraction.redraw,
                        onPressed: () {},
                        child: const Text('Draw me again'),
                      ),
                      const WiredOutlinedButton(child: Text('Resting pen')),
                    ],
                  ),
                ),
              ],
            ),
            const ShowcaseSection(
              index: 3,
              title: 'WiredCurves',
              children: [
                ComponentShowcase(
                  title: 'Curves',
                  description:
                      'Four ways to get from here to there. Send the '
                      'butterflies off to see each one.',
                  child: _Race(),
                ),
              ],
            ),
            const ShowcaseSection(
              index: 1,
              title: 'WiredCascade',
              children: [
                ComponentShowcase(
                  title: 'Cascade',
                  description: 'Cards spring in one after another.',
                  child: _Cascade(),
                ),
              ],
            ),
            const ShowcaseSection(
              index: 4,
              title: 'WiredBoil',
              children: [
                ComponentShowcase(
                  title: 'Boil',
                  description:
                      'Redraws the same shape by a fresh hand, eight times a '
                      'second.',
                  child: _Boil(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _controls({required bool motion}) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            WiredFilledButton(
              key: MotionKeys.replay,
              onPressed: motion ? () => _controller.forward(from: 0) : null,
              child: const Text('Draw it again'),
            ),
            WiredOutlinedButton(
              key: MotionKeys.reverse,
              onPressed: motion ? () => _controller.reverse(from: 1) : null,
              child: const Text('Unwind the ink'),
            ),
            WiredOutlinedButton(
              key: MotionKeys.half,
              onPressed: motion ? () => _controller.value = .5 : null,
              child: const Text('Hold halfway'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        WiredSlider(
          key: MotionKeys.scrub,
          value: _controller.value,
          semanticLabel: 'Pen progress',
          onChanged: motion
              ? (value) {
                  _controller.value = value;
                  return true;
                }
              : null,
        ),
        Padding(
          padding: _besideInk,
          child: Text(
            key: MotionKeys.status,
            !motion
                ? 'Motion off · every line is complete'
                : 'Pen ${(100 * _controller.value).round()}% · '
                      '$_notes ideas kept',
          ),
        ),
        const SizedBox(height: 8),
        HangingInk(
          by: 12,
          child: Wrap(
            spacing: 20,
            children: [
              _Choice(
                boxKey: MotionKeys.enabled,
                label: 'Animate ink',
                value: _enabled,
                onChanged: (value) => setState(() {
                  _enabled = value;
                  if (!value) _controller.value = 1;
                }),
              ),
              _Choice(
                boxKey: MotionKeys.slow,
                label: 'Slow pen',
                value: _slow,
                onChanged: (value) => setState(() {
                  _slow = value;
                  _controller.duration = Duration(
                    milliseconds: value ? 2400 : 850,
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A checkbox and what it does.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.boxKey,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Key boxKey;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      WiredCheckbox(
        key: boxKey,
        value: value,
        semanticLabel: label,
        onChanged: (value) => onChanged(value ?? false),
      ),
      Flexible(child: Text(label)),
    ],
  );
}

/// The note that draws itself: white paper with a sun coming up beside it.
class _Note extends StatelessWidget {
  const _Note({required this.onKeep});

  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final roomy = box.maxWidth >= 320;
        return SizedBox(
          width: double.infinity,
          child: WiredCard(
            height: null,
            color: theme.fillColor,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        'Make something\nworth keeping.',
                        style: TextStyle(
                          fontSize: roomy ? 22 : 20,
                          height: 1.3,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox.square(
                      dimension: roomy ? 96 : 60,
                      child: WiredCanvas(
                        painter: WiredCircleBase(
                          borderColor: theme.borderColor,
                          fillColor: theme.accentAt(2),
                          strokeWidth: theme.controlStrokeWidth,
                        ),
                        fillerType: RoughFilter.hatchFiller,
                        fillerConfig: FillerConfig.build(hachureGap: 6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Small ideas deserve a good beginning.'),
                const SizedBox(height: 16),
                WiredOutlinedButton(
                  key: MotionKeys.action,
                  onPressed: onKeep,
                  child: const Text('Keep this idea'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Words under a control start where its ink does, a little inside its box.
const EdgeInsetsDirectional _besideInk = EdgeInsetsDirectional.only(start: 3);

/// Four butterflies crossing the same field, each on a curve of its own.
class _Race extends HookWidget {
  const _Race();

  static const List<(Curve, String)> _lanes = [
    (WiredCurves.pen, 'pen'),
    (WiredCurves.snappy, 'snappy'),
    (WiredCurves.springy, 'springy'),
    (WiredCurves.bouncy, 'bouncy'),
  ];

  @override
  Widget build(BuildContext context) {
    final across = useState(false);
    final theme = WiredTheme.of(context);
    void go() => across.value = !across.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (curve, name)) in _lanes.indexed)
          Row(
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(70),
                child: Padding(padding: _besideInk, child: Text(name)),
              ),
              Expanded(
                child: ExcludeSemantics(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: go,
                    child: SizedBox(
                      height: 46,
                      child: Padding(
                        // Room for a curve to overshoot.
                        padding: const EdgeInsetsDirectional.only(start: 14),
                        child: AnimatedAlign(
                          alignment: across.value
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          curve: curve,
                          duration: WiredMotion.enabledOf(context)
                              ? const Duration(milliseconds: 1100)
                              : Duration.zero,
                          child: WiredDoodle(
                            kind: WiredDoodleKind.butterfly,
                            size: 38,
                            seed: i + 1,
                            strokeWidth: theme.controlStrokeWidth,
                            color: theme.borderColor,
                            fillColor: theme.accentAt(const [0, 1, 4, 5][i]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Somewhere to be going.
              WiredDoodle(
                kind: WiredDoodleKind.flower,
                size: 34,
                seed: i + 5,
                strokeWidth: theme.controlStrokeWidth,
                color: theme.borderColor,
                fillColor: theme.accentAt(2),
              ),
            ],
          ),
        const SizedBox(height: 10),
        WiredOutlinedButton(
          onPressed: go,
          child: Text(across.value ? 'Fly back' : 'Fly across'),
        ),
      ],
    );
  }
}

/// Three cards that land one after another, as often as they are asked.
class _Cascade extends HookWidget {
  const _Cascade();

  @override
  Widget build(BuildContext context) {
    final round = useState(0);
    final theme = WiredTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WiredCascade(
          key: ValueKey(round.value),
          spacing: 8,
          children: [
            for (final (words, wash) in const [
              ('Sow the sweet peas', 3),
              ('Water the ferns', 4),
              ('Sit in the sun', 2),
            ])
              WiredCard(
                height: null,
                color: theme.accentAt(wash),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Text(words, style: const TextStyle(fontSize: 16)),
              ),
          ],
        ),
        const SizedBox(height: 14),
        WiredOutlinedButton(
          onPressed: () => round.value++,
          child: const Text('Deal them again'),
        ),
      ],
    );
  }
}

/// Two doodles whose ink simmers while the switch is on.
class _Boil extends HookWidget {
  const _Boil();

  @override
  Widget build(BuildContext context) {
    final on = useState(false);
    final theme = WiredTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WiredBoil(
          enabled: on.value,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final (kind, wash) in const [
                (WiredDoodleKind.sun, 2),
                (WiredDoodleKind.bird, 1),
                (WiredDoodleKind.flower, 0),
              ])
                WiredDoodle(
                  kind: kind,
                  size: 76,
                  color: theme.borderColor,
                  fillColor: theme.accentAt(wash),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        WiredOutlinedButton(
          onPressed: () => on.value = !on.value,
          child: Text(on.value ? 'Let it settle' : 'Bring it to the boil'),
        ),
      ],
    );
  }
}
