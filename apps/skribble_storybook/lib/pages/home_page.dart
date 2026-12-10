import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/testing/chart_keys.dart';
import 'package:skribble_storybook/testing/map_keys.dart';

/// The storybook's front page: what skribble is, a few controls to play
/// with, and a door into every category.
class HomePage extends HookWidget {
  /// Creates the page.
  const HomePage({super.key});

  /// The key of the hero's headline, for tests that look for the page.
  static const Key titleKey = ValueKey('home-title');

  @override
  Widget build(BuildContext context) {
    return WiredScaffold(
      appBar: WiredAppBar(title: const Text('Skribble Storybook')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final columns = width >= 1040
              ? 3
              : width >= 640
              ? 2
              : 1;
          return ListView(
            padding: EdgeInsets.symmetric(
              horizontal: width >= 720 ? 32 : 16,
              vertical: 24,
            ),
            children: [
              const _Hero(),
              const SizedBox(height: 28),
              const _Playground(),
              const SizedBox(height: 36),
              const Text('Explore', style: _sectionTitle),
              const SizedBox(height: 12),
              _CategoryGrid(columns: columns),
            ],
          );
        },
      ),
    );
  }
}

const TextStyle _heroTitle = TextStyle(
  fontSize: 26,
  fontWeight: FontWeight.bold,
);

const TextStyle _sectionTitle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.bold,
);

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Column(
      children: [
        const WiredLogo(size: 84),
        const SizedBox(height: 12),
        Text.rich(
          key: HomePage.titleKey,
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: WiredHighlight(
                  child: const Text('Hand-drawn', style: _heroTitle),
                ),
              ),
              const TextSpan(text: '  UI components for  '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: WiredHighlight(
                  delay: const Duration(milliseconds: 500),
                  color: theme.accentAt(1),
                  seed: 7,
                  child: const Text('Flutter', style: _heroTitle),
                ),
              ),
            ],
          ),
          style: _heroTitle,
          textAlign: TextAlign.center,
          // The highlights split the line into spans; read it as one.
          semanticsLabel: 'Hand-drawn UI components for Flutter',
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            'Every line is inked by a pen and every emoji is drawn by hand. '
            'Change the ink, typeface, or paper above and watch it all '
            'redraw.',
            style: TextStyle(fontSize: 16, color: theme.disabledTextColor),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          children: [
            for (final emoji in const ['✏️', '❤️', '🎉', '👋', '🚀', '✨'])
              _HeroEmoji(emoji),
          ],
        ),
      ],
    );
  }
}

/// An emoji that plays twice on arrival, then again while it is hovered.
class _HeroEmoji extends HookWidget {
  const _HeroEmoji(this.emoji);

  final String emoji;

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    return MouseRegion(
      onEnter: (_) => hovered.value = true,
      onExit: (_) => hovered.value = false,
      child: WiredAnimatedEmoji(
        emoji,
        size: 40,
        loops: hovered.value ? null : 2,
      ),
    );
  }
}

/// A handful of live controls wired to each other, so the first thing a
/// visitor does is touch something.
class _Playground extends HookWidget {
  const _Playground();

  @override
  Widget build(BuildContext context) {
    final shipped = useState(0);
    final amount = useState(.4);
    final notify = useState(true);
    final remember = useState(false);

    Widget labelled(Widget control, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        control,
        const SizedBox(width: 8),
        Flexible(child: Text(label)),
      ],
    );

    // A soft tint carries colour across the whole card while the controls
    // inside show the theme's marker, accent, and active colours. On night
    // paper the tint would go plum, so the card stays indigo and the wash
    // glows in its outline.
    final theme = WiredTheme.of(context);
    final night = theme.fillColor.computeLuminance() < 0.2;
    final card = WiredCard(
      height: null,
      color: theme.tintAt(0, amount: night ? 0.1 : 0.3),
      child: WiredTheme(
        data: theme,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Have a go', style: _sectionTitle),
              const SizedBox(height: 16),
              Wrap(
                spacing: 24,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  WiredFilledButton(
                    onPressed: () => shipped.value++,
                    inkInteraction: WiredInkInteraction.redraw,
                    child: const WiredEmojiText('Ship it 🚀'),
                  ),
                  labelled(
                    WiredSwitch(
                      value: notify.value,
                      onChanged: (value) => notify.value = value,
                      semanticLabel: 'Notifications',
                    ),
                    'Notifications',
                  ),
                  labelled(
                    WiredCheckbox(
                      value: remember.value,
                      onChanged: (value) => remember.value = value ?? false,
                      semanticLabel: 'Remember me',
                    ),
                    'Remember me',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              WiredEmojiText(
                shipped.value == 0
                    ? 'Nothing shipped yet 🌱'
                    : 'Shipped ${shipped.value} '
                          '${shipped.value == 1 ? 'time' : 'times'} 🎉',
              ),
              const SizedBox(height: 20),
              WiredSlider(
                value: amount.value,
                semanticLabel: 'Progress',
                onChanged: (value) {
                  amount.value = value;
                  return true;
                },
              ),
              const SizedBox(height: 12),
              WiredProgress(value: amount.value, semanticLabel: 'Progress'),
            ],
          ),
        ),
      ),
    );
    return night
        ? WiredTheme(
            data: theme.copyWith(borderColor: theme.accentAt(0)),
            child: card,
          )
        : card;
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
    // Every card takes the next wash, so the grid reads as a sticker sheet.
    // A keyboard user needs to see which card Tab reached, so the focused
    // card swaps its solid wash for pencil strokes of the same colour.
    return WiredCard(
      height: null,
      color: theme.accentAt(index),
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
                      style: const TextStyle(fontSize: 14),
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
