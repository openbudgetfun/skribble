import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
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
          final inset = width >= 720 ? 24.0 : 16.0;
          final gutter = wide ? 28.0 : 14.0;
          final available = (width - 2 * (inset + gutter)).clamp(0.0, width);
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: inset, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WiredMeadow(
                  height: 0,
                  seed: 3,
                  groundHeight: wide ? 112 : 76,
                  // In the open sky under the words, clear of the card.
                  sunPosition: wide ? .385 : .82,
                  trees: wide ? 3 : 0,
                  landmark: wide ? WiredMeadowLandmark.cottage : null,
                  landmarkPosition: .8,
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    gutter,
                    gutter,
                    // On a phone the sun stands in the sky under the card.
                    wide ? 26 : 34,
                  ),
                  child: Wrap(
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
                ),
                for (final (heading, first, last) in _groups) ...[
                  SizedBox(height: wide ? 40 : 32),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 3),
                    child: Text(
                      heading,
                      style: _sectionTitle.copyWith(fontSize: wide ? 28 : 24),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CategoryGrid(
                    // Two ways in share the row between them.
                    columns: math.min(columns, last - first),
                    first: first,
                    last: last,
                  ),
                ],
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WiredEntrance(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              key: HomePage.titleKey,
              mainAxisSize: MainAxisSize.min,
              children: [
                WiredLogo(size: wide ? 88 : 52, semanticLabel: null),
                SizedBox(width: wide ? 26 : 16),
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
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Hand-drawn UI for', style: subtitle),
            WiredHighlight(
              color: theme.accentColor,
              style: WiredHighlightStyle.underline,
              child: Text('Flutter', style: subtitle),
            ),
          ],
        ),
        if (wide) ...[
          const SizedBox(height: 14),
          const Text(
            'Pick a size, add some sparkle, and stamp it down.',
            style: TextStyle(fontSize: 17),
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
      color: theme.fillColor,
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
              if (!roomy)
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: title,
                ),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (roomy) ...[title, const SizedBox(height: 12)],
                        // Over the start of the track, which is a little inside
                        // the slider's box.
                        const ExcludeSemantics(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(start: 4),
                            child: Text('Size'),
                          ),
                        ),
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
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            WiredSwitch(
                              value: sticker.sparkles,
                              onChanged: (value) => sparkles.value = value,
                              semanticLabel: 'Sparkles',
                            ),
                            const ExcludeSemantics(child: Text('Sparkles')),
                          ],
                        ),
                        if (roomy) ...[const SizedBox(height: 16), actions],
                      ],
                    ),
                  ),
                ],
              ),
              if (!roomy) ...[const SizedBox(height: 14), actions],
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
  const _CategoryGrid({
    required this.columns,
    required this.first,
    required this.last,
  });

  final int columns;

  /// The cards shown, from [first] up to but not including [last].
  final int first;
  final int last;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      // Cards in a row share the height of the tallest.
      return Column(
        spacing: gap,
        children: [
          for (var row = first; row < last; row += columns)
            IntrinsicHeight(
              child: Row(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = row; i < math.min(row + columns, last); i++)
                    SizedBox(
                      width: width,
                      child: _CategoryCard(
                        category: _categories[i],
                        // Only the ways in take their whole wash.
                        loud: first == 0,
                      ),
                    ),
                  // A short last row ends in the garden.
                  if (row + columns > last)
                    const Expanded(
                      child: WiredMeadow(height: 0, groundHeight: 72, seed: 5),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// One category, washed in its own colour: its emoji comes alive while the
/// card is hovered or focused.
class _CategoryCard extends HookWidget {
  const _CategoryCard({
    required this.category,
    this.loud = false,
  });

  final _Category category;

  /// Whether the whole card takes the wash, as one of the ways in.
  final bool loud;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final hovered = useState(false);
    final focused = useState(false);
    final wash = theme.accentAt(category.wash);
    // The emoji sits on the wash or, where that is the whole card, on paper.
    final disc = loud ? theme.inkOn(wash).fillColor : wash;
    final tile = InkWell(
      key: switch (category.route) {
        '/charts' => ChartDemoKeys.category,
        '/maps' => MapDemoKeys.category,
        _ => null,
      },
      onTap: () => Navigator.pushNamed(context, category.route),
      onHover: (value) => hovered.value = value,
      onFocusChange: (value) => focused.value = value,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // The title names the category; the emoji is decoration.
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: WiredCanvas(
                        painter: WiredCircleBase(
                          diameterRatio: .96,
                          strokeWidth: theme.surfaceStrokeWidth,
                          fillColor: disc,
                          borderColor: theme.surfaceBorderColor(disc),
                        ),
                        seed: category.title.length,
                        fillerType: RoughFilter.solidFiller,
                      ),
                    ),
                    WiredAnimatedEmoji(
                      category.emoji,
                      size: 44,
                      animating: hovered.value || focused.value,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  ShowcaseCaption(category.description),
                ],
              ),
            ),
            if (loud && MediaQuery.sizeOf(context).width >= 1040) ...[
              const SizedBox(width: 16),
              ExcludeSemantics(
                child: category.route == '/promo'
                    ? const _Film()
                    : const _Notes(),
              ),
            ],
          ],
        ),
      ),
    );

    // The ways in glow in a whole wash. Every other tile is a soft tint with
    // its wash gathered behind the emoji, so the page has somewhere to look
    // first. Keyboard focus redraws a tile in pencil strokes.
    if (loud) {
      return WiredCard(
        height: null,
        color: wash,
        fill: focused.value,
        seed: category.title.length,
        padding: EdgeInsets.zero,
        child: tile,
      );
    }
    return ShowcasePanel(
      index: category.wash,
      padding: EdgeInsets.zero,
      sketched: focused.value,
      child: tile,
    );
  }
}

/// Two frames of the reel, by day and by night.
class _Film extends StatelessWidget {
  const _Film();

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      for (final brightness in Brightness.values.reversed)
        SizedBox(
          width: 104,
          child: WiredTheme(
            data: WiredThemeData.cuddly(brightness: brightness),
            child: WiredMeadow(
              height: 80,
              groundHeight: 34,
              seed: brightness == Brightness.light ? 4 : 7,
              sunPosition: brightness == Brightness.light ? .3 : .72,
              visitors: false,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
    ],
  );
}

/// A few pages of the sketchbook, dropped on its card.
class _Notes extends StatelessWidget {
  const _Notes();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 206,
      height: 80,
      child: Stack(
        children: [
          for (final (i, (wash, kind, turn)) in const [
            (2, WiredDoodleKind.sun, -.06),
            (3, WiredDoodleKind.flower, .05),
            (0, WiredDoodleKind.butterfly, -.03),
          ].indexed)
            Positioned(
              left: i * 66,
              top: 6,
              child: Transform.rotate(
                angle: turn,
                child: SizedBox(
                  width: 72,
                  child: WiredCard(
                    height: 68,
                    color: theme.accentAt(wash),
                    seed: i + 1,
                    padding: EdgeInsets.zero,
                    child: Center(
                      child: WiredDoodle(
                        kind: kind,
                        size: 42,
                        seed: i + 2,
                        color: WiredPalette.ink,
                        fillColor: WiredPalette.paper,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Category {
  const _Category({
    required this.title,
    required this.description,
    required this.route,
    required this.wash,
    required this.emoji,
  });

  final String title;
  final String description;
  final String route;

  /// Which of the theme's washes colours its card, and the sky of the meadow
  /// on its page.
  final int wash;
  final String emoji;
}

/// The headings over [_categories], each with the range it covers.
const _groups = [
  ('Start here', 0, 2),
  ('Widgets', 2, 11),
  ('Drawing, type, and data', 11, 20),
];

const _categories = [
  _Category(
    title: 'The reel',
    description: 'A short film, drawn with skribble’s own widgets.',
    route: '/promo',
    wash: 0,
    emoji: '🎞️',
  ),
  _Category(
    title: 'The sketchbook',
    description: 'A working notebook, by day and by night.',
    route: '/studio',
    wash: 1,
    emoji: '📓',
  ),
  _Category(
    title: 'Buttons',
    description: 'Filled, outlined, text, icon, and floating buttons.',
    route: '/buttons',
    wash: 1,
    emoji: '👆',
  ),
  _Category(
    title: 'Inputs',
    description: 'Text fields, sliders, radios, and switches.',
    route: '/inputs',
    wash: 5,
    emoji: '✍️',
  ),
  _Category(
    title: 'Navigation',
    description: 'App bars, tabs, drawers, and navigation rails.',
    route: '/navigation',
    wash: 4,
    emoji: '🧭',
  ),
  _Category(
    title: 'Selection',
    description: 'Chips, segments, and date and colour pickers.',
    route: '/selection',
    wash: 0,
    emoji: '✅',
  ),
  _Category(
    title: 'Feedback',
    description: 'Progress, dialogs, banners, and snack bars.',
    route: '/feedback',
    wash: 3,
    emoji: '💬',
  ),
  _Category(
    title: 'Layout',
    description: 'Cards, dividers, list tiles, and expansion tiles.',
    route: '/layout',
    wash: 2,
    emoji: '📐',
  ),
  _Category(
    title: 'Glass',
    description: 'Hand-drawn glass for bars, sidebars, and floating controls.',
    route: '/glass',
    wash: 1,
    emoji: '🫧',
  ),
  _Category(
    title: 'Data display',
    description: 'Calendars, time pickers, steppers, and tables.',
    route: '/data-display',
    wash: 4,
    emoji: '📅',
  ),
  _Category(
    title: 'Loading and skeletons',
    description: 'Loaders, skeletons, and a sketched loading screen.',
    route: '/loading',
    wash: 3,
    emoji: '⏳',
  ),
  _Category(
    title: 'Doodles and fills',
    description: 'Hatching, dots, and freehand doodles.',
    route: '/drawing',
    wash: 0,
    emoji: '🖍️',
  ),
  _Category(
    title: 'Emoji',
    description: 'Every Unicode emoji, drawn for skribble and inked live.',
    route: '/emoji',
    wash: 3,
    emoji: '😀',
  ),
  _Category(
    title: 'skribble icons',
    description: 'Glyphs, Material, Lucide, Simple Icons, and more, inked.',
    route: '/skribble-icons',
    wash: 5,
    emoji: '⭐',
  ),
  _Category(
    title: 'Rough icons',
    description: 'Every generated Material icon in one gallery.',
    route: '/rough-icons',
    wash: 4,
    emoji: '✏️',
  ),
  _Category(
    title: 'Ink in motion',
    description: 'Borders that draw themselves and ink that responds.',
    route: '/motion',
    wash: 2,
    emoji: '🎬',
  ),
  _Category(
    title: 'Font specimen',
    description: 'Every glyph of the bundled hand-drawn typeface.',
    route: '/font-specimen',
    wash: 3,
    emoji: '🔤',
  ),
  _Category(
    title: 'Variable fonts',
    description: 'Casual, linear, and mono, on every axis.',
    route: '/variable-fonts',
    wash: 5,
    emoji: '🎚️',
  ),
  _Category(
    title: 'Financial charts',
    description: 'Precise candles, inked indicators, and your own notes.',
    route: '/charts',
    wash: 4,
    emoji: '📈',
  ),
  _Category(
    title: 'Maps',
    description: 'Clear maps with hand-drawn routes, areas, and pins.',
    route: '/maps',
    wash: 1,
    emoji: '🗺️',
  ),
];
