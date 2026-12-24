import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Hand-drawn glass: a floating sidebar, toolbar, and action bar over a
/// colourful page, and every glass variant over the same stripes.
class GlassPage extends HookWidget {
  /// Creates the glass gallery.
  const GlassPage({super.key});

  @override
  Widget build(BuildContext context) {
    final frosted = useState(false);
    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Glass'),
      ),
      body: WiredGlassTheme(
        data: WiredGlassStyle(reduceTransparency: frosted.value),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 768;
            final toggle = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WiredSwitch(
                  value: frosted.value,
                  semanticLabel: 'Reduce transparency',
                  onChanged: (value) => frosted.value = value,
                ),
                const SizedBox(width: 12),
                const Flexible(
                  child: Text(
                    'Reduce transparency',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                // Ends over the window's own edge.
                if (wide) const SizedBox(width: 5),
              ],
            );
            return ShowcasePage(
              seed: 12,
              // The window has a landscape already.
              padding: EdgeInsets.all(wide ? 24 : 16),
              children: [
                const ShowcaseMeadow(
                  tagline: 'Glass for the brightest days.',
                  scene: PageScene.glass,
                ),
                SizedBox(height: wide ? 24 : 20),
                _GlassPanel(
                  title: 'WiredGlass',
                  lead: true,
                  wash: 0,
                  trailing: wide ? toggle : null,
                  words: const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: 'Glass floats '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          // The marker bleeds past the word, so it keeps a
                          // little room from its neighbours.
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: WiredHighlight(
                              child: Text(
                                'over',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ),
                        TextSpan(
                          text:
                              ' the page: bars, sidebars, and floating '
                              'controls. The page stays bright underneath.',
                        ),
                      ],
                    ),
                    style: TextStyle(fontSize: 16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!wide) ...[toggle, const SizedBox(height: 16)],
                      DefaultTextStyle.merge(
                        style: _label,
                        child: const _GlassWindow(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const _GlassPanel(
                  title: 'Variants',
                  wash: 4,
                  words: Text(
                    'Four ways to let the sun through.',
                    style: TextStyle(fontSize: 16),
                  ),
                  child: _Variants(),
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A panel headed and inset as every other page's sections are.
class _GlassPanel extends HookWidget {
  const _GlassPanel({
    required this.title,
    required this.wash,
    required this.words,
    required this.child,
    this.trailing,
    this.lead = false,
  });

  final String title;

  /// Whether it is the page's feature, under a band of its full wash.
  final bool lead;

  /// Which of the theme's washes colours it.
  final int wash;

  /// A line or two under the title.
  final Widget words;

  /// A control at the far end of the [words].
  final Widget? trailing;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mark = WiredTheme.of(context).accentAt(wash);
    return ShowcasePanel(
      index: wash,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lead)
            ShowcaseBand(title: title, index: wash)
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 16, 19, 0),
              child: ShowcaseTitle(
                title,
                mark: mark,
                doodle: WiredDoodleKind.butterfly,
                seed: wash,
              ),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(23, 12, 19, 16),
            child: Row(
              children: [
                Expanded(child: words),
                ?trailing,
              ],
            ),
          ),
          // The scenes' frames start where the words over them do.
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Words on glass are a touch heavier than words on paper, so they hold
/// their own against the scene behind.
const _label = TextStyle(fontSize: 15, fontWeight: FontWeight.w500);

/// A desktop-style window: a sketched hero and colour-coded cards, with
/// glass floating above them.
class _GlassWindow extends HookWidget {
  const _GlassWindow();

  /// How far the hills reach up the window.
  static const double _ground = 148;

  static const _plans = [
    ('Farmers market', 'Sat 9:00'),
    ('Bike to the coast', 'Sat 11:30'),
    ('Picnic in the park', 'Sat 13:00'),
    ('Pottery class', 'Sat 16:00'),
    ('Brunch at Lina’s', 'Sun 11:00'),
    ('Gig at the Roundhouse', 'Sun 20:00'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        final left = wide ? 262.0 : 12.0;
        final columns = constraints.maxWidth >= 1000 ? 3 : (wide ? 2 : 1);
        final cardWidth =
            (constraints.maxWidth - left - 12 - (columns - 1) * 12) / columns;
        // A phone shows fewer plans. The window is tall enough that the
        // plans hang in the sky, above the hills and the action bar, with
        // the moon between them.
        final plans = wide ? _plans : _plans.take(4).toList();
        final rows = (plans.length / columns).ceil();
        final height = max(
          560,
          84 + rows * 112 + _ground * (wide ? 1.05 : 1.7),
        ).toDouble();
        return SizedBox(
          height: height,
          child: Stack(
            children: [
              // One spring morning: the sky holds the plans, and the
              // hills roll along the foot of the window.
              Positioned.fill(
                child: WiredMeadow(
                  height: height,
                  groundHeight: _ground,
                  seed: 12,
                  sunPosition: .86,
                  clouds: false,
                  trees: wide ? 2 : 1,
                  borderRadius: const BorderRadius.all(Radius.circular(24)),
                ),
              ),
              Positioned(
                left: left,
                right: 12,
                top: 84,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (i, (title, time)) in plans.indexed)
                      SizedBox(
                        width: cardWidth,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 96),
                          child: WiredCard(
                            height: null,
                            color: theme.accentAt(i),
                            seed: i + 3,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  time,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (wide)
                const Positioned(
                  left: 12,
                  top: 12,
                  bottom: 12,
                  width: 238,
                  child: _Sidebar(),
                ),
              Positioned(
                left: left,
                right: 12,
                top: 12,
                child: _Toolbar(
                  wide: wide,
                  roomy: constraints.maxWidth >= 1000,
                ),
              ),
              Positioned(
                left: left,
                right: 12,
                bottom: 16,
                child: const Center(child: _ActionBar()),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Sidebar extends HookWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    Widget row(
      WiredSvgIconData icon,
      String label, {
      bool selected = false,
    }) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          WiredSvgIcon(
            data: icon,
            size: 18,
            color: selected ? theme.onMarkerColor : null,
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              label,
              // On its solid marker the chosen name needs no halo, and takes
              // the bold every selected label has.
              style: selected
                  ? const TextStyle(shadows: [], fontWeight: FontWeight.bold)
                  : null,
            ),
          ),
        ],
      ),
    );
    return WiredGlass(
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(SkribbleGlyphs.home, 'Inbox'),
          row(SkribbleGlyphs.sun, 'Today'),
          // The selection is a marker wash inside the glass, never a second
          // pane of glass.
          Stack(
            children: [
              Positioned.fill(
                child: WiredCanvas(
                  painter: WiredRoundedRectangleBase(
                    strokeWidth: theme.strokeWidth,
                    borderRadius: BorderRadius.circular(20),
                    fillColor: theme.markerColor,
                    borderColor: theme.borderColor,
                  ),
                  fillerType: RoughFilter.solidFiller,
                ),
              ),
              WiredTheme(
                data: theme.inkOn(theme.markerColor),
                child: row(
                  SkribbleGlyphs.calendar,
                  'Weekend',
                  selected: true,
                ),
              ),
            ],
          ),
          row(SkribbleGlyphs.send, 'Trips'),
          row(SkribbleGlyphs.bookmark, 'Someday'),
          const Spacer(),
          row(SkribbleGlyphs.settings, 'Settings'),
        ],
      ),
    );
  }
}

/// The least height of everything in the toolbar, enough to tap.
const double _barHeight = 44;

const _barPadding = EdgeInsets.symmetric(horizontal: 16);

/// Centres a label in a toolbar control at least [_barHeight] tall.
class _BarContent extends StatelessWidget {
  const _BarContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _barHeight),
    child: Align(widthFactor: 1, heightFactor: 1, child: child),
  );
}

class _Toolbar extends HookWidget {
  const _Toolbar({required this.wide, required this.roomy});

  final bool wide;

  /// Whether there is room for the search field as well.
  final bool roomy;

  @override
  Widget build(BuildContext context) {
    return WiredGlassGroup(
      child: Row(
        children: [
          const WiredGlass(
            padding: EdgeInsets.zero,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: _barHeight,
                  child: Center(
                    child: WiredSvgIcon(
                      data: SkribbleGlyphs.chevronLeft,
                      size: 20,
                      semanticLabel: 'Back',
                    ),
                  ),
                ),
                SizedBox.square(
                  dimension: _barHeight,
                  child: Center(
                    child: WiredSvgIcon(
                      data: SkribbleGlyphs.chevronRight,
                      size: 20,
                      semanticLabel: 'Forward',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (wide) ...[
            const SizedBox(width: 12),
            const WiredGlass(
              padding: _barPadding,
              child: _BarContent(child: Text('Weekend')),
            ),
          ],
          const Spacer(),
          if (roomy) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: const WiredGlass(
                padding: _barPadding,
                child: _BarContent(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      WiredSvgIcon(data: SkribbleGlyphs.search, size: 18),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Search plans',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ] else if (wide) ...[
            const WiredGlass(
              padding: EdgeInsets.zero,
              child: SizedBox.square(
                dimension: _barHeight,
                child: Center(
                  child: WiredSvgIcon(
                    data: SkribbleGlyphs.search,
                    size: 20,
                    semanticLabel: 'Search plans',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          const WiredGlass(
            variant: WiredGlassVariant.prominent,
            padding: _barPadding,
            child: _BarContent(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WiredSvgIcon(data: SkribbleGlyphs.plus, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'New plan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends HookWidget {
  const _ActionBar();

  @override
  Widget build(BuildContext context) {
    return WiredGlass(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          WiredTextButton(onPressed: () {}, child: const Text('Move')),
          WiredTextButton(onPressed: () {}, child: const Text('Share')),
          WiredTextButton(onPressed: () {}, child: const Text('Delete')),
        ],
      ),
    );
  }
}

/// The four variants floating over one flower bed, seen close up.
///
/// Every pane has a bloom under each end, so the same petals show how much
/// each kind of glass lets through, and clear sky behind its name. The blooms
/// are big, so the blur shows one or two colours instead of averaging six
/// into mud.
class _Variants extends HookWidget {
  const _Variants();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final variants = [
      (WiredGlassVariant.regular, 'Regular', null),
      (WiredGlassVariant.clear, 'Clear', null),
      (WiredGlassVariant.tinted, 'Tinted', theme.accentAt(4)),
      (WiredGlassVariant.prominent, 'Prominent', null),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= 900 ? 4 : 2;
        final cell = box.maxWidth / columns;
        // Rows stand closer on a phone, where the blooms are smaller. There
        // they stand further above and below the pane, to show past it.
        final row = columns == 4 ? 168.0 : 116.0;
        final rise = columns == 4 ? .1 : .34;
        final bloom = min<double>(cell * .34, 96);
        final pane = cell * .66;
        return SizedBox(
          height: row * variants.length / columns,
          child: WiredCard(
            height: null,
            seed: 4,
            color: showcaseTint(theme, 1),
            padding: EdgeInsets.zero,
            child: Stack(
              children: [
                for (final (i, (variant, label, tint)) in variants.indexed)
                  Positioned(
                    left: cell * (i % columns),
                    top: row * (i ~/ columns),
                    width: cell,
                    height: row,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // A flower behind each end of the pane, clear of its
                        // label and of the next pane's.
                        for (final (side, size, wash) in [
                          (-1, bloom, const [0, 5, 2, 3][i]),
                          (1, bloom * .7, const [2, 0, 1, 5][i]),
                        ])
                          Transform.translate(
                            offset: Offset(
                              side * pane * .5,
                              side * -bloom * rise,
                            ),
                            child: Transform.rotate(
                              angle: .35 * i + side * .4,
                              child: WiredDoodle(
                                kind: WiredDoodleKind.flower,
                                size: size,
                                seed: i * 2 + side + 3,
                                color: theme.borderColor,
                                fillColor: theme.accentAt(wash),
                              ),
                            ),
                          ),
                        WiredGlass(
                          variant: variant,
                          tint: tint,
                          seed: i + 1,
                          padding: _barPadding,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: pane - _barPadding.horizontal,
                            ),
                            child: _BarContent(
                              child: Text(
                                label,
                                softWrap: false,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
