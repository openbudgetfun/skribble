import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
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
        leading: const StorybookBackButton(),
        title: const Text('Glass'),
      ),
      body: WiredGlassTheme(
        data: WiredGlassStyle(reduceTransparency: frosted.value),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Glass floats '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    // The marker bleeds past the word, so it keeps a little
                    // room from its neighbours.
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: WiredHighlight(child: Text('over')),
                    ),
                  ),
                  TextSpan(
                    text:
                        ' the page: bars, sidebars, and floating controls. '
                        'Content stays colourful stickers underneath.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                WiredSwitch(
                  value: frosted.value,
                  semanticLabel: 'Reduce transparency',
                  onChanged: (value) => frosted.value = value,
                ),
                const SizedBox(width: 12),
                const Flexible(child: Text('Reduce transparency')),
              ],
            ),
            const SizedBox(height: 16),
            const _GlassWindow(),
            const SizedBox(height: 32),
            const Text('Variants', style: TextStyle(fontSize: 20)),
            const SizedBox(height: 12),
            const _Variants(),
          ],
        ),
      ),
    );
  }
}

/// A desktop-style window: a sketched hero and colour-coded cards, with
/// glass floating above them.
class _GlassWindow extends HookWidget {
  const _GlassWindow();

  static const _plans = [
    ('Farmers market', 'Sat 9:00'),
    ('Bike to the coast', 'Sat 11:30'),
    ('Pottery class', 'Sat 4:00'),
    ('Picnic in the park', 'Sat 1:00'),
    ('Gig at the Roundhouse', 'Sun 8:00'),
    ("Brunch at Lina's", 'Sun 11:00'),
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
        // plans end above the floating action bar, even with larger text.
        final plans = wide ? _plans : _plans.take(4).toList();
        final rows = (plans.length / columns).ceil();
        final height = max(600, 240 + rows * 120 + 96).toDouble();
        return ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                // A meadow tint below the hero, so the sidebar's glass has
                // colour behind it all the way down, not bare paper.
                Positioned.fill(
                  child: ColoredBox(color: showcaseTint(theme, 3)),
                ),
                // The hero runs under the sidebar and the toolbar, so the
                // glass has colour to show through.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 220,
                  child: ColoredBox(
                    color: theme.accentAt(1),
                    child: Stack(
                      children: [
                        Positioned(
                          right: wide ? 120 : 24,
                          top: 64,
                          child: WiredBoil(
                            child: WiredDoodle(
                              kind: WiredDoodleKind.sun,
                              size: 96,
                              color: theme.borderColor,
                              fillColor: theme.accentAt(0),
                            ),
                          ),
                        ),
                        Positioned(
                          left: wide ? 560 : 16,
                          top: 96,
                          child: WiredDoodle(
                            kind: WiredDoodleKind.rainbow,
                            size: 120,
                            color: theme.borderColor,
                            fillColor: theme.accentAt(2),
                          ),
                        ),
                        Positioned(
                          left: wide ? 420 : 150,
                          top: 70,
                          child: WiredDoodle(
                            kind: WiredDoodleKind.cloud,
                            size: 80,
                            color: WiredPalette.ink,
                            fillColor: WiredPalette.paper,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 44,
                          child: ColoredBox(color: theme.accentAt(3)),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: left,
                  right: 12,
                  top: 240,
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
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                  Text(time),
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
                    left: 10,
                    top: 10,
                    bottom: 10,
                    width: 240,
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
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 16,
                  child: Center(child: _ActionBar()),
                ),
              ],
            ),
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
    Widget row(WiredSvgIconData icon, String label) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          WiredSvgIcon(data: icon, size: 18),
          const SizedBox(width: 12),
          Flexible(child: Text(label)),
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
          WiredCard(
            height: null,
            color: theme.markerColor,
            padding: EdgeInsets.zero,
            child: row(SkribbleGlyphs.calendar, 'Weekend'),
          ),
          row(SkribbleGlyphs.send, 'Trips'),
          row(SkribbleGlyphs.bookmark, 'Someday'),
        ],
      ),
    );
  }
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WiredSvgIcon(
                  data: SkribbleGlyphs.chevronLeft,
                  size: 18,
                  semanticLabel: 'Back',
                ),
                SizedBox(width: 12),
                WiredSvgIcon(
                  data: SkribbleGlyphs.chevronRight,
                  size: 18,
                  semanticLabel: 'Forward',
                ),
              ],
            ),
          ),
          if (wide) ...[
            const SizedBox(width: 12),
            const WiredGlass(
              padding: kWiredButtonPadding,
              child: Text('Weekend'),
            ),
          ],
          const Spacer(),
          if (roomy) ...[
            const Flexible(
              child: WiredGlass(
                padding: kWiredButtonPadding,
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
            const SizedBox(width: 12),
          ] else if (wide) ...[
            const WiredGlass(
              child: WiredSvgIcon(
                data: SkribbleGlyphs.search,
                size: 18,
                semanticLabel: 'Search plans',
              ),
            ),
            const SizedBox(width: 12),
          ],
          const WiredGlass(
            variant: WiredGlassVariant.prominent,
            padding: kWiredButtonPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WiredSvgIcon(data: SkribbleGlyphs.plus, size: 18),
                SizedBox(width: 8),
                Text('New plan'),
              ],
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          WiredTextButton(onPressed: () {}, child: const Text('Move')),
          WiredTextButton(onPressed: () {}, child: const Text('Share')),
          WiredTextButton(onPressed: () {}, child: const Text('Delete')),
        ],
      ),
    );
  }
}

/// Each variant over a small sketched scene: a sky, a sun and a meadow.
///
/// Wide colour fields rather than thin stripes, so the blur shows one or
/// two colours through the glass instead of averaging six into mud.
class _Variants extends HookWidget {
  const _Variants();

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final variants = [
      (WiredGlassVariant.regular, 'Regular', null),
      (WiredGlassVariant.clear, 'Clear', null),
      (WiredGlassVariant.tinted, 'Tinted', theme.accentAt(2)),
      (WiredGlassVariant.prominent, 'Prominent', null),
    ];
    // Sky, bubblegum, grape and sky again behind each pane; mint meadows.
    const skies = [1, 0, 4, 1];
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= 900 ? 4 : 2;
        final width = (box.maxWidth - (columns - 1) * 16) / columns;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final (i, (variant, label, tint)) in variants.indexed)
              SizedBox(
                width: width,
                height: 132,
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(18)),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ColoredBox(color: theme.accentAt(skies[i])),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 40,
                        child: ColoredBox(color: theme.accentAt(3)),
                      ),
                      Positioned(
                        right: 10,
                        top: 8,
                        child: WiredDoodle(
                          kind: WiredDoodleKind.sun,
                          size: 48,
                          seed: i + 1,
                          color: theme.borderColor,
                          fillColor: theme.accentAt(i == 1 ? 5 : 2),
                        ),
                      ),
                      Center(
                        child: WiredGlass(
                          variant: variant,
                          tint: tint,
                          seed: i + 1,
                          padding: kWiredButtonPadding,
                          child: Text(label),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
