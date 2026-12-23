import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Every bundled doodle and fill pattern with stable, changeable seeds.
class WiredDrawingPage extends HookWidget {
  /// Creates the drawing gallery.
  const WiredDrawingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = useState(1);
    final field = useState(1);
    final landmark = useState<WiredMeadowLandmark>(WiredMeadowLandmark.cottage);
    final theme = WiredTheme.of(context);
    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Doodles and fills'),
      ),
      body: ShowcaseList(
        scene: PageScene.drawing,
        tagline: 'A little drawing cheers up any page.',
        children: [
          ShowcaseSection(
            index: 1,
            title: 'WiredDoodle',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'Doodle',
                description:
                    'Nineteen drawings, each a little different every time '
                    'you ask.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredFilledButton(
                      onPressed: () => seed.value++,
                      child: const Text('Draw another'),
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, box) {
                        final roomy = box.maxWidth >= 640;
                        return Wrap(
                          runSpacing: 18,
                          children: [
                            for (final kind in WiredDoodleKind.values)
                              SizedBox(
                                width: box.maxWidth / (roomy ? 7 : 3) - .1,
                                child: Column(
                                  spacing: 4,
                                  children: [
                                    WiredDraw(
                                      key: ValueKey((kind, seed.value)),
                                      child: WiredDoodle(
                                        kind: kind,
                                        seed: seed.value,
                                        size: roomy ? 88 : 72,
                                        color: theme.borderColor,
                                        fillColor: theme.accentAt(_wash(kind)),
                                        semanticLabel: kind.name,
                                      ),
                                    ),
                                    Text(kind.name),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredMeadow',
            children: [
              ComponentShowcase(
                title: 'Meadow',
                description:
                    'A spring day by day, and fireflies by night. Tap it to '
                    'send a breeze through.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredMeadow(
                      seed: field.value + 30,
                      height: 150,
                      groundHeight: 62,
                      landmark: landmark.value,
                      landmarkPosition:
                          landmark.value == WiredMeadowLandmark.fence
                          ? .4
                          : .32,
                      sunPosition: .8,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (value, label) in const [
                          (WiredMeadowLandmark.cottage, 'Cottage'),
                          (WiredMeadowLandmark.windmill, 'Windmill'),
                          (WiredMeadowLandmark.pond, 'Pond'),
                          (WiredMeadowLandmark.balloon, 'Balloon'),
                        ])
                          WiredChoiceChip(
                            label: Text(label),
                            selected: landmark.value == value,
                            onSelected: (_) => landmark.value = value,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    WiredOutlinedButton(
                      onPressed: () => field.value++,
                      child: const Text('Plant another'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'RoughFilter',
            children: [
              ComponentShowcase(
                title: 'Fill patterns',
                description: 'Seven ways to colour a shape in.',
                child: LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 480 ? 4 : 2;
                    const gap = 16.0;
                    return Wrap(
                      spacing: gap,
                      runSpacing: 14,
                      children: [
                        for (final (fill, name) in const [
                          (RoughFilter.solidFiller, 'Solid'),
                          (RoughFilter.hachureFiller, 'Hachure'),
                          (RoughFilter.zigZagFiller, 'Zigzag'),
                          (RoughFilter.hatchFiller, 'Hatch'),
                          (RoughFilter.dotFiller, 'Dots'),
                          (RoughFilter.dashedFiller, 'Dashed'),
                          (RoughFilter.noFiller, 'None'),
                        ])
                          SizedBox(
                            width:
                                (box.maxWidth - gap * (columns - 1)) / columns -
                                .5,
                            child: Column(
                              spacing: 6,
                              children: [
                                SizedBox(
                                  height: 76,
                                  width: double.infinity,
                                  child: _Swatch(
                                    fill: fill,
                                    seed: seed.value,
                                  ),
                                ),
                                Text(name),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          const ShowcaseSection(
            index: 4,
            title: 'WiredRoughness',
            children: [
              ComponentShowcase(
                title: 'Roughness',
                description:
                    'How steady the hand is. One setting changes every line in '
                    'an app.',
                child: _Hands(),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredHighlight',
            children: [
              ComponentShowcase(
                title: 'Highlight',
                description: 'A swipe of marker under the words that matter.',
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 20, height: 1.6),
                    children: [
                      const TextSpan(text: 'Bring '),
                      _marked(context, 'the good biscuits', 2),
                      const TextSpan(text: ' and meet '),
                      _marked(context, 'by the willow', 3),
                      const TextSpan(text: ' at '),
                      _marked(context, 'noon', 0),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The colour a doodle is most at home in.
  static int _wash(WiredDoodleKind kind) => switch (kind) {
    WiredDoodleKind.sun ||
    WiredDoodleKind.moon ||
    WiredDoodleKind.smile ||
    WiredDoodleKind.sparkle => 2,
    WiredDoodleKind.leaf || WiredDoodleKind.sprout => 3,
    WiredDoodleKind.cloud || WiredDoodleKind.wave || WiredDoodleKind.bird => 1,
    WiredDoodleKind.butterfly || WiredDoodleKind.balloon => 4,
    WiredDoodleKind.mushroom || WiredDoodleKind.comet => 5,
    _ => 0,
  };

  static InlineSpan _marked(BuildContext context, String words, int wash) {
    final theme = WiredTheme.of(context);
    final mark = theme.accentAt(wash);
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      // The ends of the marker reach past its box, into the space between
      // words.
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: WiredHighlight(
          color: mark,
          seed: wash + 1,
          child: Text(
            words,
            style: TextStyle(fontSize: 20, color: theme.onColor(mark)),
          ),
        ),
      ),
    );
  }
}

/// The same card and bird, drawn by three different hands.
class _Hands extends StatelessWidget {
  const _Hands();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Column(
      spacing: 12,
      children: [
        for (final (level, name, wash) in const [
          (WiredRoughness.gentle, 'Gentle', 3),
          (WiredRoughness.playful, 'Playful', 2),
          (WiredRoughness.expressive, 'Expressive', 0),
        ])
          WiredTheme(
            data: theme.copyWith(roughnessLevel: level),
            child: WiredCard(
              height: null,
              color: theme.accentAt(wash),
              seed: wash + 1,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                spacing: 14,
                children: [
                  WiredDoodle(
                    kind: WiredDoodleKind.bird,
                    size: 52,
                    seed: 4,
                    fillColor: WiredPalette.paper,
                    color: theme.onColor(theme.accentAt(wash)),
                  ),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A piece of white paper, coloured in with [fill].
class _Swatch extends StatelessWidget {
  const _Swatch({required this.fill, required this.seed});

  final RoughFilter fill;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final config = theme.drawConfig.copyWith(seed: seed);
    WiredCanvas canvas(RoughFilter filler, Color color, Color border) =>
        WiredCanvas(
          drawConfig: config,
          painter: WiredRoundedRectangleBase(
            borderRadius: BorderRadius.circular(12),
            strokeWidth: theme.controlStrokeWidth,
            borderColor: border,
            fillColor: color,
          ),
          fillerType: filler,
        );
    // The paper goes under the pattern, or the panel would show through it.
    return Stack(
      fit: StackFit.expand,
      children: [
        canvas(RoughFilter.solidFiller, theme.fillColor, theme.fillColor),
        canvas(fill, theme.accentColor, theme.borderColor),
      ],
    );
  }
}
