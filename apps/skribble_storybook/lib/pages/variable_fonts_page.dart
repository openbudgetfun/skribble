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
    final weight = useState<double>(400);
    final casual = useState<double>(1);
    final mono = useState<double>(0);
    final slant = useState<double>(0);
    final cursive = useState(0.5);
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
                        weight: weight.value,
                        casual: casual.value,
                        mono: mono.value,
                        slant: slant.value,
                        cursive: cursive.value,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Cursive letterforms'),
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
                            selected: cursive.value == value,
                            onSelected: (_) => cursive.value = value,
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
                    for (final (label, state, min, max, digits) in [
                      ('Weight', weight, 300.0, 900.0, 0),
                      ('Casualness', casual, 0.0, 1.0, 2),
                      ('Monospace', mono, 0.0, 1.0, 2),
                      ('Slant', slant, -15.0, 0.0, 0),
                    ]) ...[
                      Text('$label: ${state.value.toStringAsFixed(digits)}'),
                      WiredSlider(
                        value: state.value,
                        min: min,
                        max: max,
                        semanticLabel: label,
                        onChanged: (value) {
                          state.value = value;
                          return true;
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    WiredOutlinedButton(
                      onPressed: () {
                        weight.value = 400;
                        casual.value = 1;
                        mono.value = 0;
                        slant.value = 0;
                        cursive.value = 0.5;
                      },
                      child: const Text('Reset axes'),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    for (final (weight, word) in const [
                      (300.0, 'Snowdrop'),
                      (450.0, 'Primrose'),
                      (600.0, 'Bluebell'),
                      (750.0, 'Cowslip'),
                      (900.0, 'Tulip'),
                    ])
                      _Specimen(word, size: 28, weight: weight),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 4,
            title: 'Casualness',
            children: [
              ComponentShowcase(
                description: 'Best handwriting, or straight-backed print.',
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    _Specimen('Dear Grandma', size: 28),
                    _Specimen('Dear Grandma', size: 28, casual: .5),
                    _Specimen('Dear Grandma', size: 28, casual: 0),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'Monospace',
            children: [
              ComponentShowcase(
                description: 'Every letter as wide as the next, for code.',
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    _Specimen('illuminate()', size: 28),
                    _Specimen('illuminate()', size: 28, mono: .3),
                    _Specimen('illuminate()', size: 28, mono: .6),
                    _Specimen('illuminate()', size: 28, mono: 1),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'Slant',
            children: [
              ComponentShowcase(
                description: 'Lean into it, with cursive letters if you like.',
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    _Specimen('a soft breeze', size: 28),
                    _Specimen('a soft breeze', size: 28, slant: -8, cursive: 0),
                    _Specimen('a soft breeze', size: 28, slant: -15),
                    _Specimen(
                      'a soft breeze',
                      size: 28,
                      slant: -15,
                      cursive: 1,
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

/// [text] in the variable font, with each axis where it is put.
class _Specimen extends StatelessWidget {
  const _Specimen(
    this.text, {
    required this.size,
    super.key,
    this.weight = 500,
    this.casual = 1,
    this.mono = 0,
    this.slant = 0,
    this.cursive = .5,
  });

  final String text;
  final double size;
  final double weight;
  final double casual;
  final double mono;
  final double slant;
  final double cursive;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: WiredFont.variableFamilyFor(
        WiredTheme.of(context).roughnessLevel,
      ),
      fontSize: size,
      height: 1.3,
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('CASL', casual),
        FontVariation('MONO', mono),
        FontVariation('slnt', slant),
        FontVariation('CRSV', cursive),
      ],
    ),
  );
}
