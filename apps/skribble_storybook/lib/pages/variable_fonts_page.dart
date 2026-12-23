import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Interactive controls for every axis of the bundled variable font.
class WiredVariableFontsPage extends HookWidget {
  /// Creates the variable font specimen.
  const WiredVariableFontsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sample = useTextEditingController(
      text: 'A little ink. A lot of possibility.\nHamburgefontsiv 0123456789',
    );
    final chosen = useState(const _Axes());
    final axes = chosen.value;
    final theme = WiredTheme.of(context);
    useListenable(sample);

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Variable fonts'),
      ),
      body: ShowcaseList(
        scene: PageScene.variableFonts,
        tagline: 'One font, with plenty of stretch.',
        children: [
          ShowcaseSection(
            index: 0,
            title: 'Try it yourself',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'Your words',
                description: 'Type something, then stretch it.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WiredTextArea(
                      controller: sample,
                      semanticLabel: 'Variable specimen text',
                      minLines: 2,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),
                    WiredCard(
                      height: null,
                      color: theme.fillColor,
                      padding: const EdgeInsets.all(16),
                      child: _Specimen(
                        sample.text,
                        key: const ValueKey('variable-specimen'),
                        size: 28,
                        axes: axes,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _Label('Start from'),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (label, axes) in _starts)
                          WiredChoiceChip(
                            label: Text(label),
                            selected: chosen.value == axes,
                            onSelected: (_) => chosen.value = axes,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              ComponentShowcase(
                title: 'The axes',
                description: 'Recursive has five to play with.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (label, shown, value, min, max, change) in [
                      (
                        'Weight',
                        '${axes.weight.round()}',
                        axes.weight,
                        300.0,
                        900.0,
                        (double to) => axes.copyWith(weight: to),
                      ),
                      (
                        'Casualness',
                        axes.casual.toStringAsFixed(2),
                        axes.casual,
                        0.0,
                        1.0,
                        (double to) => axes.copyWith(casual: to),
                      ),
                      (
                        'Monospace',
                        axes.mono.toStringAsFixed(2),
                        axes.mono,
                        0.0,
                        1.0,
                        (double to) => axes.copyWith(mono: to),
                      ),
                      // The font leans by a negative angle. The slider counts
                      // up from upright.
                      (
                        'Slant',
                        '${axes.slant.round().abs()}°',
                        axes.slant.abs(),
                        0.0,
                        15.0,
                        (double to) => axes.copyWith(slant: 0 - to),
                      ),
                    ]) ...[
                      _Label('$label: $shown'),
                      WiredSlider(
                        value: value,
                        min: min,
                        max: max,
                        semanticLabel: label,
                        onChanged: (to) {
                          chosen.value = change(to);
                          return true;
                        },
                      ),
                    ],
                    const _Label('Cursive letterforms'),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (value, label) in const [
                          (0.0, 'Roman'),
                          (0.5, 'Auto'),
                          (1.0, 'Cursive'),
                        ])
                          WiredChoiceChip(
                            label: Text(label),
                            selected: axes.cursive == value,
                            onSelected: (_) =>
                                chosen.value = axes.copyWith(cursive: value),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'Weight',
            children: [
              ComponentShowcase(
                description: 'From a fine nib to a fat marker.',
                prose: true,
                child: const _Samples([
                  ('Snowdrop', '300', _Axes(weight: 300)),
                  ('Primrose', '450', _Axes(weight: 450)),
                  ('Bluebell', '600', _Axes(weight: 600)),
                  ('Cowslip', '750', _Axes(weight: 750)),
                  ('Tulip', '900', _Axes(weight: 900)),
                ]),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'Casualness',
            children: [
              ComponentShowcase(
                description: 'Best handwriting, or straight-backed print.',
                prose: true,
                // Big and bold, because this axis is in the ends of the
                // strokes.
                child: const _Samples(size: 38, [
                  ('Dear Gran', '1', _Axes(weight: 800)),
                  ('Dear Gran', '0.5', _Axes(weight: 800, casual: .5)),
                  ('Dear Gran', '0', _Axes(weight: 800, casual: 0)),
                ]),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'Monospace',
            children: [
              ComponentShowcase(
                description: 'Every letter as wide as the next, for code.',
                prose: true,
                child: const _Samples([
                  ('illuminate()', '0', _Axes(weight: 500)),
                  ('illuminate()', '0.3', _Axes(weight: 500, mono: .3)),
                  ('illuminate()', '0.6', _Axes(weight: 500, mono: .6)),
                  ('illuminate()', '1', _Axes(weight: 500, mono: 1)),
                ]),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'Slant',
            children: [
              ComponentShowcase(
                description: 'Lean into it, with cursive letters if you like.',
                prose: true,
                child: const _Samples([
                  ('a soft breeze', '0°', _Axes(weight: 500)),
                  (
                    'a soft breeze',
                    '8°',
                    _Axes(weight: 500, slant: -8, cursive: 0),
                  ),
                  (
                    'a soft breeze',
                    '15°',
                    _Axes(weight: 500, slant: -15, cursive: 0),
                  ),
                  (
                    'a soft breeze',
                    'cursive',
                    _Axes(weight: 500, slant: -15, cursive: 1),
                  ),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Where to put the axes for a few kinds of writing.
const List<(String, _Axes)> _starts = [
  ('Plain', _Axes()),
  ('Postcard', _Axes(weight: 350, slant: -12, cursive: 1)),
  ('Poster', _Axes(weight: 900, cursive: 0)),
  ('Code', _Axes(weight: 450, casual: 0, mono: 1, cursive: 0)),
];

/// A place on each of the font's axes.
@immutable
class _Axes {
  const _Axes({
    this.weight = 400,
    this.casual = 1,
    this.mono = 0,
    this.slant = 0,
    this.cursive = .5,
  });

  final double weight;
  final double casual;
  final double mono;
  final double slant;
  final double cursive;

  _Axes copyWith({
    double? weight,
    double? casual,
    double? mono,
    double? slant,
    double? cursive,
  }) => _Axes(
    weight: weight ?? this.weight,
    casual: casual ?? this.casual,
    mono: mono ?? this.mono,
    slant: slant ?? this.slant,
    cursive: cursive ?? this.cursive,
  );

  List<FontVariation> get variations => [
    FontVariation('wght', weight),
    FontVariation('CASL', casual),
    FontVariation('MONO', mono),
    FontVariation('slnt', slant),
    FontVariation('CRSV', cursive),
  ];

  @override
  bool operator ==(Object other) =>
      other is _Axes &&
      weight == other.weight &&
      casual == other.casual &&
      mono == other.mono &&
      slant == other.slant &&
      cursive == other.cursive;

  @override
  int get hashCode => Object.hash(weight, casual, mono, slant, cursive);
}

/// A name over a control, which starts where the control's ink does.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 3),
    child: Text(text),
  );
}

/// A few words at different places on one axis, each with its place beside it.
class _Samples extends StatelessWidget {
  const _Samples(this.samples, {this.size = 28});

  /// The words, the place as it is written, and the axes.
  final List<(String, String, _Axes)> samples;

  /// How big the words are.
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 2,
    children: [
      for (final (words, place, axes) in samples)
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: _Specimen(words, size: size, axes: axes),
            ),
            ShowcaseCaption(place),
          ],
        ),
    ],
  );
}

/// [text] in the variable font, with each axis where it is put.
class _Specimen extends StatelessWidget {
  const _Specimen(
    this.text, {
    required this.size,
    required this.axes,
    super.key,
  });

  final String text;
  final double size;
  final _Axes axes;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: WiredFont.variableFamilyFor(
        WiredTheme.of(context).roughnessLevel,
      ),
      fontSize: size,
      height: 1.3,
      fontVariations: axes.variations,
    ),
  );
}
