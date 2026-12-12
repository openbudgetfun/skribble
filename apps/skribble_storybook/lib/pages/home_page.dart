import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/testing/chart_keys.dart';
import 'package:skribble_storybook/testing/map_keys.dart';

/// The storybook's sticker maker and category gallery.
class HomePage extends HookWidget {
  /// Creates the page.
  const HomePage({super.key});

  /// The key of the hero's headline, for tests that look for the page.
  static const Key titleKey = ValueKey('home-title');

  @override
  Widget build(BuildContext context) {
    return WiredScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final columns = width >= 1040
              ? 3
              : width >= 640
              ? 2
              : 1;
          final wide = width >= 880;
          final inset = width >= 720 ? 32.0 : 16.0;
          final available = (width - 2 * inset).clamp(0.0, width);
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: inset, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 24,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: wide ? (available - 24) * .44 : available,
                      child: _Hero(wide: wide),
                    ),
                    SizedBox(
                      width: wide ? (available - 24) * .56 : available,
                      child: const _Playground(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Explore', style: _sectionTitle),
                const SizedBox(height: 10),
                _CategoryGrid(columns: columns),
              ],
            ),
          );
        },
      ),
    );
  }
}

const TextStyle _sectionTitle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.bold,
);

class _Hero extends HookWidget {
  const _Hero({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final subtitle = _sectionTitle.copyWith(fontSize: wide ? 28 : 19);
    return Column(
      children: [
        WiredEntrance(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              key: HomePage.titleKey,
              mainAxisSize: MainAxisSize.min,
              children: [
                WiredLogo(size: wide ? 88 : 52, semanticLabel: null),
                const SizedBox(width: 12),
                WiredHighlight(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Semantics(
                    container: true,
                    header: true,
                    child: Text.rich(
                      const TextSpan(
                        text: 'skribble',
                        semanticsLabel: 'Skribble Storybook',
                      ),
                      style: TextStyle(
                        fontSize: wide ? 64 : 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: wide ? 16 : 4),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Hand-drawn UI for',
              style: subtitle,
              textAlign: TextAlign.center,
            ),
            WiredHighlight(
              color: theme.activeColor,
              style: WiredHighlightStyle.underline,
              child: Text('Flutter', style: subtitle),
            ),
          ],
        ),
        if (wide) ...[
          const SizedBox(height: 14),
          const Text(
            'Change the ink, type or paper and watch it redraw.',
            style: TextStyle(fontSize: 17),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

const List<({String emoji, String name})> _designs = [
  (emoji: '🚀', name: 'Rocket'),
  (emoji: '🌈', name: 'Rainbow'),
  (emoji: '🍓', name: 'Strawberry'),
  (emoji: '🐳', name: 'Whale'),
  (emoji: '🦋', name: 'Butterfly'),
];

typedef _Sticker = ({int design, int size, bool sparkles});

class _Playground extends HookWidget {
  const _Playground();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final design = useState(0);
    final size = useState(3);
    final sparkles = useState(true);
    final sheet = useState(<_Sticker>[]);
    final total = useState(0);
    final sticker = (
      design: design.value,
      size: size.value,
      sparkles: sparkles.value,
    );
    final actions = Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        WiredOutlinedButton(
          onPressed: () => design.value = (design.value + 1) % _designs.length,
          child: const Text('Next design'),
        ),
        WiredFilledButton(
          onPressed: () {
            sheet.value = [sticker, ...sheet.value.take(3)];
            total.value++;
          },
          inkInteraction: WiredInkInteraction.redraw,
          child: const Text('Stamp it!'),
        ),
      ],
    );

    return WiredCard(
      height: null,
      color: theme.tintAt(0, amount: .22),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          final roomy = width >= 204 + 276 * scale;
          final stack = width < 136 + 120 * scale;
          final side = roomy ? 188.0 : 120.0;
          const title = Text('Make a sticker', style: _sectionTitle);
          return Column(
            children: [
              if (!roomy) title,
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                children: [
                  SizedBox.square(
                    dimension: side,
                    child: WiredEntrance(
                      key: ValueKey(sticker.design),
                      child: _StickerArt(sticker),
                    ),
                  ),
                  SizedBox(
                    width: stack ? width : width - side - 16,
                    child: Column(
                      children: [
                        if (roomy) ...[title, const SizedBox(height: 12)],
                        const ExcludeSemantics(child: Text('Size')),
                        const SizedBox(height: 8),
                        WiredSlider(
                          value: sticker.size.toDouble(),
                          min: 1,
                          max: 4,
                          divisions: 3,
                          semanticLabel: 'Sticker size',
                          onChanged: (value) {
                            size.value = value.round();
                            return true;
                          },
                        ),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.center,
                          children: [
                            WiredSwitch(
                              value: sticker.sparkles,
                              onChanged: (value) => sparkles.value = value,
                              semanticLabel: 'Sparkles',
                            ),
                            const ExcludeSemantics(child: Text('Sparkles')),
                          ],
                        ),
                        if (roomy) ...[const SizedBox(height: 12), actions],
                      ],
                    ),
                  ),
                ],
              ),
              if (!roomy) ...[const SizedBox(height: 8), actions],
              if (sheet.value.isNotEmpty) ...[
                const SizedBox(height: 12),
                Semantics(
                  container: true,
                  liveRegion: true,
                  label: 'Stamped ${total.value}. Newest first.',
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      for (final (index, saved) in sheet.value.indexed)
                        WiredEntrance(
                          key: ValueKey(total.value - index),
                          duration: const Duration(milliseconds: 400),
                          scale: 1.3,
                          offset: Offset.zero,
                          child: SizedBox.square(
                            dimension: 60,
                            child: _StickerArt(saved),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StickerArt extends HookWidget {
  const _StickerArt(this.sticker);

  final _Sticker sticker;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final design = _designs[sticker.design];
    return Semantics(
      container: true,
      image: true,
      excludeSemantics: true,
      label:
          '${design.name}, size ${sticker.size}'
          '${sticker.sparkles ? ', with sparkles' : ''}',
      child: FittedBox(
        child: SizedBox.square(
          dimension: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              WiredAvatar(
                radius: 68,
                backgroundColor: theme.accentAt(sticker.design + 1),
              ),
              WiredEmoji(design.emoji, size: 40 + 20.0 * sticker.size),
              if (sticker.sparkles) ...[
                Positioned(
                  top: 4,
                  left: 4,
                  child: WiredDoodle(
                    kind: WiredDoodleKind.sparkle,
                    size: 48,
                    fillColor: theme.markerColor,
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 8,
                  child: WiredDoodle(
                    kind: WiredDoodleKind.sparkle,
                    size: 36,
                    fillColor: theme.markerColor,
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

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (index, category) in _categories.indexed)
            SizedBox(
              width: width,
              child: _CategoryCard(category: category, index: index),
            ),
        ],
      );
    },
  );
}

/// One category, washed in its own colour: its emoji comes alive while the
/// card is hovered or focused.
class _CategoryCard extends HookWidget {
  const _CategoryCard({required this.category, required this.index});

  final _Category category;

  /// The card's place in the grid, which picks its wash.
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final hovered = useState(false);
    final focused = useState(false);
    // Leave more night paper in the wash so light ink stays readable.
    // Keyboard focus brings back the full colour in pencil strokes.
    final night = theme.fillColor.computeLuminance() < .2;
    return WiredCard(
      height: null,
      color: focused.value
          ? theme.accentAt(index)
          : theme.tintAt(index, amount: night ? .4 : .6),
      fill: focused.value,
      seed: index + 1,
      child: InkWell(
        key: switch (category.route) {
          '/charts' => ChartDemoKeys.category,
          '/maps' => MapDemoKeys.category,
          _ => null,
        },
        onTap: () => Navigator.pushNamed(context, category.route),
        onHover: (value) => hovered.value = value,
        onFocusChange: (value) => focused.value = value,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // The title names the category; the emoji is decoration.
              ExcludeSemantics(
                child: WiredAnimatedEmoji(
                  category.emoji,
                  size: 40,
                  animating: hovered.value || focused.value,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.description,
                      style: const TextStyle(fontSize: 16),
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

class _Category {
  const _Category({
    required this.title,
    required this.description,
    required this.route,
    required this.emoji,
  });

  final String title;
  final String description;
  final String route;
  final String emoji;
}

const _categories = [
  _Category(
    title: 'The reel',
    description: 'skribble in 34 seconds, drawn with its own widgets.',
    route: '/promo',
    emoji: '🎞️',
  ),
  _Category(
    title: 'The sketchbook',
    description: 'A working notebook in morning paper and evening ink.',
    route: '/studio',
    emoji: '📓',
  ),
  _Category(
    title: 'Buttons',
    description: 'Filled, outlined, text, icon, and floating buttons.',
    route: '/buttons',
    emoji: '👆',
  ),
  _Category(
    title: 'Inputs',
    description: 'Text fields, checkboxes, radios, sliders, and switches.',
    route: '/inputs',
    emoji: '✍️',
  ),
  _Category(
    title: 'Navigation',
    description: 'App bars, tabs, drawers, and navigation rails.',
    route: '/navigation',
    emoji: '🧭',
  ),
  _Category(
    title: 'Selection',
    description: 'Chips, filters, and choice pickers.',
    route: '/selection',
    emoji: '✅',
  ),
  _Category(
    title: 'Feedback',
    description: 'Progress, dialogs, banners, and snack bars.',
    route: '/feedback',
    emoji: '💬',
  ),
  _Category(
    title: 'Layout',
    description: 'Cards, dividers, list tiles, and expansion tiles.',
    route: '/layout',
    emoji: '📐',
  ),
  _Category(
    title: 'Glass',
    description: 'Hand-drawn glass for bars, sidebars, and floating controls.',
    route: '/glass',
    emoji: '🫧',
  ),
  _Category(
    title: 'Data display',
    description: 'Calendars, date and time pickers, steppers, and tables.',
    route: '/data-display',
    emoji: '📅',
  ),
  _Category(
    title: 'Financial charts',
    description: 'Precise candles, inked indicators, and your own notes.',
    route: '/charts',
    emoji: '📈',
  ),
  _Category(
    title: 'Maps',
    description: 'Clear maps with hand-drawn routes, areas, and pins.',
    route: '/maps',
    emoji: '🗺️',
  ),
  _Category(
    title: 'Emoji',
    description: 'Every Unicode emoji, drawn for skribble and inked live.',
    route: '/emoji',
    emoji: '😀',
  ),
  _Category(
    title: 'skribble icons',
    description: 'Glyphs, Material, Lucide, Simple Icons, and more, inked.',
    route: '/skribble-icons',
    emoji: '⭐',
  ),
  _Category(
    title: 'Rough icons',
    description: 'Every generated Material icon in one gallery.',
    route: '/rough-icons',
    emoji: '✏️',
  ),
  _Category(
    title: 'Ink in motion',
    description: 'Borders that draw themselves and ink that responds.',
    route: '/motion',
    emoji: '🎬',
  ),
  _Category(
    title: 'Loading and skeletons',
    description: 'Loaders, skeletons, and a sketched loading screen.',
    route: '/loading',
    emoji: '⏳',
  ),
  _Category(
    title: 'Doodles and fills',
    description: 'Hatching, cross-hatching, dots, and freehand doodles.',
    route: '/drawing',
    emoji: '🖍️',
  ),
  _Category(
    title: 'Font specimen',
    description: 'Every glyph of the bundled hand-drawn typeface.',
    route: '/font-specimen',
    emoji: '🔤',
  ),
  _Category(
    title: 'Variable fonts',
    description: 'Casual, linear, and mono, on every axis.',
    route: '/variable-fonts',
    emoji: '🎚️',
  ),
];
