import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// The letters of skribble's bundled fonts, across weights and sizes.
///
/// Covers Latin letters, digits, punctuation, currency, math, accents, and
/// assorted symbols: the ones every bundled font has drawn, so none here falls
/// back to a platform font.
class FontSpecimenPage extends HookWidget {
  /// Creates the page.
  const FontSpecimenPage({super.key});

  /// Latin alphabet, digits, punctuation, currency, math, accented letters,
  /// and common symbols.
  static const characterBlocks = <String, String>{
    'Uppercase': 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    'Lowercase': 'abcdefghijklmnopqrstuvwxyz',
    'Digits': '0123456789',
    'Punctuation': r""".,;:!?'"-–—()[]{}/\&@#*†‡§¶•¡¿’“”„""",
    'Currency': r'''$¢£¤¥€₿₽₹₺₩₴₸''',
    'Math': '+−×÷=<>±~%‰^|',
    'Accents': 'ÀÉÎÕÜŸÇÑØÅÆŒßàéîõüÿçñøåæœ',
    'Symbols': '©®™°µ¼½¾¹²³⁴',
  };

  /// Which wash and drawing each block of [characterBlocks] has.
  static const List<int> _indexes = [1, 9, 4, 8, 7, 5, 6, 10];

  /// Font sizes offered as choice chips, in logical pixels.
  static const sizes = <double>[16, 24, 36, 48];

  static const List<(FontWeight, String)> _weights = [
    (FontWeight.w300, 'Light'),
    (FontWeight.w400, 'Regular'),
    (FontWeight.w500, 'Medium'),
    (FontWeight.w600, 'Semibold'),
    (FontWeight.w700, 'Bold'),
    (FontWeight.w800, 'Extra bold'),
    (FontWeight.w900, 'Black'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final weight = useState(FontWeight.w400);
    final italic = useState(false);
    final size = useState<double>(24);
    final style = TextStyle(
      fontSize: size.value,
      fontWeight: weight.value,
      fontStyle: italic.value ? FontStyle.italic : null,
      height: 1.3,
    );

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Font specimen'),
      ),
      body: ShowcaseList(
        scene: PageScene.fontSpecimen,
        tagline: 'Say hello to the alphabet.',
        children: [
          ShowcaseSection(
            index: 0,
            title: 'Specimen',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'In a sentence',
                description:
                    'Switch between Casual, Linear, and Mono in the '
                    "storybook's toolbar.",
                child: WiredCard(
                  height: null,
                  color: theme.fillColor,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Text(
                        'The quick brown fox jumps over the lazy dog.',
                        style: style,
                      ),
                      Text(
                        'Pack my box with five dozen liquor jugs. 0123456789',
                        style: style.copyWith(
                          fontSize: size.value * .75,
                          color: theme.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ComponentShowcase(
                title: 'Weight, style, and size',
                description: 'They change every letter on this page.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (value, label) in _weights)
                          WiredChoiceChip(
                            label: Text(label),
                            selected: weight.value == value,
                            onSelected: (_) => weight.value = value,
                          ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (value, label) in const [
                          (false, 'Upright'),
                          (true, 'Italic'),
                        ])
                          WiredChoiceChip(
                            label: Text(label),
                            selected: italic.value == value,
                            onSelected: (_) => italic.value = value,
                          ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final value in sizes)
                          WiredChoiceChip(
                            label: Text('${value.round()} px'),
                            selected: size.value == value,
                            onSelected: (_) => size.value = value,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          for (final (i, MapEntry(key: name, value: characters))
              in characterBlocks.entries.indexed)
            ShowcaseSection(
              index: _indexes[i],
              title: name,
              children: [
                ComponentShowcase(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final scaler = MediaQuery.textScalerOf(context);
                      final across = (box.maxWidth / scaler.scale(58)).floor();
                      return Wrap(
                        runSpacing: 10,
                        children: [
                          for (final rune in characters.runes)
                            SizedBox(
                              width: box.maxWidth / across - .1,
                              child: _Glyph(rune, style: style),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// One character over its codepoint.
class _Glyph extends StatelessWidget {
  const _Glyph(this.codePoint, {required this.style});

  final int codePoint;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(String.fromCharCode(codePoint), style: style),
      Text(
        codePoint.toRadixString(16).toUpperCase().padLeft(4, '0'),
        style: TextStyle(
          fontSize: 13,
          color: WiredTheme.of(context).secondaryTextColor,
        ),
      ),
    ],
  );
}
