import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/docs_keys.dart';
import 'package:skribble_docs_site/src/docs_scene.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';

/// The home page's welcome: a spring morning, two small things to play with,
/// and a way into the documentation.
class Playground extends HookWidget {
  /// Creates the homepage's live component composition.
  const Playground({required this.onNavigate, super.key});

  /// Opens the page at a path.
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final replay = useState(0);
    // What the reader has done to the toys, which drawing them again keeps.
    final checked = useState(true);
    final saved = useState(false);
    final water = useState(.6);
    final theme = WiredTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final roomy = constraints.maxWidth >= 640;
        final toys = [
          _TinyPlan(
            roomy: roomy,
            checked: checked,
            saved: saved,
            water: water,
          ),
          _FlowerPot(roomy: roomy, water: water),
        ];
        final doors = [
          for (final (section, path, note, action) in const [
            (
              DocsSection.start,
              '/getting-started/installation',
              'Add skribble and draw your first screen.',
              'Install skribble',
            ),
            (
              DocsSection.widgets,
              '/widgets/buttons',
              'Every widget, live, with the code to copy.',
              'Browse the widgets',
            ),
            (
              DocsSection.showcase,
              '/showcase/overview',
              'The whole storybook, in your browser.',
              'See the storybook',
            ),
          ])
            _Door(
              roomy: roomy,
              section: section,
              note: note,
              action: action,
              onOpen: () => onNavigate(path),
            ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DocsHero(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A little less perfect.\nA lot more personality.',
                    style: TextStyle(
                      fontSize: roomy ? 46 : 30,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: roomy ? -1.6 : -.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    // Clear of the rainbow.
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Text(
                      'Hand-drawn Flutter components for apps that feel like '
                      'someone cared.',
                      style: TextStyle(fontSize: roomy ? 18 : 16, height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            WiredDraw(
              key: ValueKey(replay.value),
              child: _Shelf(roomy: roomy, children: toys),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Real widgets. Try them!',
                    style: TextStyle(fontSize: 14, color: theme.docsQuietInk),
                  ),
                ),
                WiredTextButton(
                  key: DocsKeys.replay,
                  onPressed: () => replay.value++,
                  child: const Text('Draw it again'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _Shelf(roomy: roomy, children: doors),
            const SizedBox(height: 28),
          ],
        );
      },
    );
  }
}

/// Cards side by side, or stacked where there is no room.
class _Shelf extends StatelessWidget {
  const _Shelf({required this.roomy, required this.children});

  final bool roomy;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => roomy
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [for (final child in children) Expanded(child: child)],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: children,
        );
}

/// A card on one of the theme's washes, by day and by night.
class _WashCard extends StatelessWidget {
  const _WashCard({
    required this.wash,
    required this.child,
    this.minHeight = 0,
  });

  final int wash;

  /// The least room for [child], so cards on one shelf are the same height.
  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final panel = theme.docsPanel(wash);
    return WiredTheme(
      data: theme.isNight
          ? theme.copyWith(
              borderColor: theme.accentAt(wash),
              strokeWidth: theme.surfaceStrokeWidth,
            )
          : theme,
      child: WiredCard(
        height: null,
        color: panel,
        seed: wash + 3,
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: WiredTheme(data: theme.inkOn(panel), child: child),
        ),
      ),
    );
  }
}

const TextStyle _cardTitle = TextStyle(
  fontSize: 20,
  height: 1.3,
  fontWeight: FontWeight.bold,
);

class _TinyPlan extends StatelessWidget {
  const _TinyPlan({
    required this.roomy,
    required this.checked,
    required this.saved,
    required this.water,
  });

  final bool roomy;
  final ValueNotifier<bool> checked;
  final ValueNotifier<bool> saved;

  /// How much the flower on the next card has had.
  final ValueNotifier<double> water;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return _WashCard(
      // Yellow paper is indigo at night, like the sky above it.
      wash: theme.isNight ? 5 : 2,
      minHeight: roomy ? 204 : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('A tiny plan for today', style: _cardTitle),
              ),
              WiredDoodle(
                kind: saved.value ? WiredDoodleKind.heart : WiredDoodleKind.sun,
                size: 36,
                seed: 4,
                fillColor: theme.accentAt(saved.value ? 0 : 5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          _Task(
            label: 'Make something delightful',
            done: checked.value,
            onChanged: (value) => checked.value = value,
          ),
          _Task(
            label: 'Water the flower',
            done: water.value >= .5,
            onChanged: (value) => water.value = value ? .8 : .1,
          ),
          const SizedBox(height: 14),
          WiredFilledButton(
            key: DocsKeys.saveIdea,
            inkInteraction: WiredInkInteraction.redraw,
            onPressed: () => saved.value = !saved.value,
            child: Text(
              saved.value ? 'Lovely. It’s saved!' : 'Keep this little idea',
            ),
          ),
        ],
      ),
    );
  }
}

/// Something to tick off.
class _Task extends StatelessWidget {
  const _Task({
    required this.label,
    required this.done,
    required this.onChanged,
  });

  final String label;
  final bool done;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      WiredCheckbox(
        semanticLabel: label,
        value: done,
        onChanged: (value) => onChanged(value ?? false),
      ),
      const SizedBox(width: 4),
      Expanded(child: ExcludeSemantics(child: Text(label))),
    ],
  );
}

/// A flower that grows with a slider.
class _FlowerPot extends StatelessWidget {
  const _FlowerPot({required this.roomy, required this.water});

  final bool roomy;
  final ValueNotifier<double> water;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return _WashCard(
      wash: 4,
      minHeight: roomy ? 204 : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('A little water', style: _cardTitle),
          SizedBox(
            height: 124,
            child: Center(
              child: WiredDoodle(
                kind: water.value < .25
                    ? WiredDoodleKind.sprout
                    : WiredDoodleKind.flower,
                size: 44 + 80 * water.value,
                seed: 5,
                fillColor: theme.accentAt(water.value < .25 ? 3 : 0),
              ),
            ),
          ),
          WiredSlider(
            value: water.value,
            semanticLabel: 'Water for the flower',
            onChanged: (value) {
              water.value = value;
              return true;
            },
          ),
        ],
      ),
    );
  }
}

/// A card that opens a part of the documentation.
class _Door extends HookWidget {
  const _Door({
    required this.roomy,
    required this.section,
    required this.note,
    required this.action,
    required this.onOpen,
  });

  final bool roomy;
  final DocsSection section;
  final String note;
  final String action;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return _WashCard(
      wash: section.wash,
      minHeight: roomy ? 188 : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WiredDoodle(
            kind: section.doodle,
            size: 44,
            seed: 2,
            fillColor: theme.accentAt(section.drawing),
          ),
          const SizedBox(height: 8),
          Text(section.title, style: _cardTitle),
          const SizedBox(height: 2),
          Text(note),
          const SizedBox(height: 12),
          WiredOutlinedButton(
            onPressed: onOpen,
            child: Text(action),
          ),
        ],
      ),
    );
  }
}

/// Replays ink without removing content or changing the layout.
class MotionPlayground extends HookWidget {
  /// Creates a live, accessible motion example.
  const MotionPlayground({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final replay = useState(0);
    final enabled = useState(true);

    return Column(
      children: [
        WiredMotion(
          enabled: enabled.value,
          child: WiredDraw(
            key: ValueKey(replay.value),
            child: WiredCard(
              fill: true,
              // Marker that lets the words lead.
              color: WiredPalette.mix(theme.accentAt(3), theme.fillColor, .6),
              child: Center(
                // Its own paper, clear of the strokes.
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: docsFrame(context, color: theme.fillColor),
                  child: const Text(
                    'Watch the ink find its way.',
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              ),
            ),
          ),
        ),
        Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            WiredButton(
              onPressed: () => replay.value++,
              child: const Text('Replay the drawing'),
            ),
            WiredCheckbox(
              semanticLabel: 'Allow decorative motion',
              value: enabled.value,
              onChanged: (value) => enabled.value = value ?? false,
            ),
            const ExcludeSemantics(child: Text('Allow decorative motion')),
          ],
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}
