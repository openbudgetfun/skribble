import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

/// Loading rhythms, progress, and placeholders with live motion controls.
class WiredLoadingPage extends HookWidget {
  /// Creates the loading gallery.
  const WiredLoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final moving = useState(true);
    final loading = useState(true);
    final progress = useState(0.6);
    final theme = WiredTheme.of(context);
    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('Loading and skeletons'),
      ),
      body: ShowcaseList(
        scene: PageScene.loading,
        tagline: 'Good things take a moment.',
        children: [
          ShowcaseSection(
            index: 4,
            title: 'WiredLoader',
            lead: true,
            children: [
              ComponentShowcase(
                title: 'Loader',
                description:
                    'Seven ink rhythms, for when nobody knows how long it '
                    'will take.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredMotion(
                      enabled: moving.value && WiredMotion.enabledOf(context),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final roomy = box.maxWidth >= 640;
                          final across = roomy
                              ? WiredLoaderStyle.values.length
                              : 3;
                          return Wrap(
                            runSpacing: 16,
                            children: [
                              for (final style in WiredLoaderStyle.values)
                                SizedBox(
                                  width: box.maxWidth / across - .1,
                                  child: _Rhythm(
                                    style,
                                    size: roomy ? 58 : 50,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    WiredOutlinedButton(
                      onPressed: () => moving.value = !moving.value,
                      child: Text(
                        moving.value ? 'Pause motion' : 'Play motion',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 8,
            title: 'WiredSkeletonOverlay',
            children: [
              ComponentShowcase(
                title: 'Skeleton overlay',
                description:
                    'Stands in for a component at the size it will be, so '
                    'nothing jumps when it arrives.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredCard(
                      height: null,
                      color: theme.fillColor,
                      padding: const EdgeInsets.all(16),
                      child: WiredSkeletonOverlay(
                        loading: loading.value,
                        skeleton: const _SkeletonLines([1, .92, .97, .6]),
                        child: const WiredSelectionArea(
                          child: Text(
                            'Your notebook is ready. Select these words to '
                            'try the hand-drawn selection.',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    WiredOutlinedButton(
                      onPressed: () => loading.value = !loading.value,
                      child: Text(
                        loading.value ? 'Show content' : 'Show skeleton',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 6,
            title: 'WiredCircularProgressIndicator',
            children: [
              ComponentShowcase(
                title: 'Circular progress indicator',
                description: 'Drag the slider to fill the ring.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 20,
                      children: [
                        WiredCircularProgressIndicator(
                          value: progress.value,
                          size: 72,
                        ),
                        Flexible(
                          child: Text(
                            '${(100 * progress.value).round()}% packed',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    WiredSlider(
                      value: progress.value,
                      semanticLabel: 'Loading progress',
                      onChanged: (value) {
                        progress.value = value;
                        return true;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 3,
            title: 'WiredSkeleton',
            children: [
              ComponentShowcase(
                title: 'Skeleton',
                description:
                    'One pencilled block. Line a few up in the shape of what '
                    'is coming.',
                child: WiredCard(
                  height: null,
                  color: theme.fillColor,
                  seed: 3,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    spacing: 16,
                    children: [
                      for (final lines in const [
                        [.7, .95],
                        [.5, .8],
                        [.62, .9],
                      ])
                        Row(
                          spacing: 14,
                          children: [
                            const WiredSkeleton(
                              width: 44,
                              height: 44,
                              borderRadius: BorderRadius.all(
                                Radius.circular(22),
                              ),
                            ),
                            Expanded(
                              child: SizedBox(
                                height: 38,
                                child: _SkeletonLines(lines),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 1,
            title: 'WiredLoadingScreen',
            children: [
              ComponentShowcase(
                title: 'Loading screen',
                description: 'The whole window, while an app wakes up.',
                child: const DemoPage(
                  height: 240,
                  child: WiredLoadingScreen(
                    message: 'Getting the pens ready…',
                  ),
                ),
              ),
            ],
          ),
          ShowcaseSection(
            index: 5,
            title: 'WiredLoadingIndicator',
            children: [
              ComponentShowcase(
                title: 'Loading indicator',
                description: 'One quiet ring, at home beside a line of words.',
                child: const Row(
                  spacing: 12,
                  children: [
                    WiredLoadingIndicator(size: 28),
                    Flexible(child: Text('Saving your picnic list')),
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

/// One loader on a blot of colour, with its name.
class _Rhythm extends StatelessWidget {
  const _Rhythm(this.style, {required this.size});

  final WiredLoaderStyle style;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final wash = theme.accentAt(style.index);
    return Column(
      spacing: 6,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: wash),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: WiredLoader(
              style: style,
              size: size,
              color: theme.onColor(wash),
            ),
          ),
        ),
        Text(style.name),
      ],
    );
  }
}

/// Lines of pencilled writing, as many as fit over whatever they stand in for,
/// each as long as its share of the measure.
class _SkeletonLines extends StatelessWidget {
  const _SkeletonLines(this.lines);

  final List<double> lines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final line in lines.take(box.maxHeight ~/ 18))
          FractionallySizedBox(
            widthFactor: line,
            child: const WiredSkeleton(height: 13),
          ),
      ],
    ),
  );
}
