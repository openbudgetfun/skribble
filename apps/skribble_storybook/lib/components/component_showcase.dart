import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// A reusable showcase wrapper that displays a component with a title
/// and optional description.
class ComponentShowcase extends HookWidget {
  /// Bold heading shown above the component.
  final String title;

  /// Optional caption under the [title], in the theme's muted ink.
  final String? description;

  /// The component being shown.
  final Widget child;

  /// Creates a showcase for [child] headed by [title].
  const ComponentShowcase({
    required this.title,
    required this.child,
    super.key,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // Captions step up a size on tablets and desktops, where 14 pixels
    // reads as timid beside the demos.
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: wide ? 19 : 17,
              fontWeight: FontWeight.bold,
              letterSpacing: 0,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 4),
            Text(
              description!,
              style: TextStyle(
                fontSize: wide ? 16 : 15,
                letterSpacing: 0,
                color: theme.disabledTextColor,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// The widest a [ShowcaseSection] grows, so demos stay grouped on a wide
/// screen instead of stretching from edge to edge.
const double kShowcaseMaxWidth = 960;

/// The width at which a [ShowcaseList] sets its sections in two columns.
const double kShowcaseTwoColumnWidth = 1000;

/// A page of [ShowcaseSection]s: one column on a phone or tablet, two
/// balanced columns on a wide screen so no panel is mostly empty paper.
class ShowcaseList extends HookWidget {
  /// The sections, in reading order.
  final List<Widget> children;

  /// Creates a page of sections.
  const ShowcaseList({required this.children, super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < kShowcaseTwoColumnWidth) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: children,
          );
        }
        // Each section goes to the shorter column, measured by how many
        // demos it holds, so the columns end near the same place.
        final columns = [<Widget>[], <Widget>[]];
        final weights = [0, 0];
        for (final child in children) {
          final weight = child is ShowcaseSection
              ? child.children.length + 1
              : 1;
          final column = weights[0] <= weights[1] ? 0 : 1;
          columns[column].add(child);
          weights[column] += weight;
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, column) in columns.indexed) ...[
                    if (i > 0) const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: column,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Whether [theme] draws on night paper.
bool isNightTheme(WiredThemeData theme) =>
    theme.fillColor.computeLuminance() < 0.2;

/// The storybook's one recipe for a tinted surface (a section panel, a
/// demo pane, a scene's floor) coloured by wash [index].
///
/// On day paper it is `theme.tintAt(index)`. On night paper it is
/// [WiredPalette.nightTint], which glows faintly in the wash's hue instead
/// of greying (or, for warm washes, turning olive).
Color showcaseTint(WiredThemeData theme, int index, {double amount = 0.22}) =>
    isNightTheme(theme)
    ? WiredPalette.nightTint(theme.accentAt(index), theme.fillColor)
    : theme.tintAt(index, amount: amount);

/// Groups multiple showcases under a section heading, on a panel coloured
/// with one of the theme's washes so every page carries colour.
///
/// The heading can wrap between words in a class name. Enlarged text uses
/// page ink directly on the panel because a tilted marker swipe can miss
/// letters on the first and last lines. On night paper the outline mixes
/// 40% of the wash into the panel tint.
class ShowcaseSection extends HookWidget {
  static final _wordBoundary = RegExp('([a-z0-9])([A-Z])');

  /// Section heading, usually the widget's class name.
  final String title;

  /// Which of the theme's washes colours the section. Neighbouring sections
  /// on a page take consecutive indexes so their colours differ.
  final int index;

  /// The showcases in this section.
  final List<Widget> children;

  /// Creates a section headed by [title].
  const ShowcaseSection({
    required this.title,
    required this.children,
    required this.index,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final night = isNightTheme(theme);
    final wash = theme.accentAt(index);
    final panel = showcaseTint(theme, index);
    const headingSize = 20.0;
    final enlarged =
        MediaQuery.textScalerOf(context).scale(headingSize) > headingSize;
    final heading = Text.rich(
      TextSpan(
        // Offer breaks without changing the spoken class name.
        text: title.replaceAllMapped(
          _wordBoundary,
          (match) => '${match[1]}\u200B${match[2]}',
        ),
        semanticsLabel: title,
      ),
      style: const TextStyle(
        fontSize: headingSize,
        fontWeight: FontWeight.bold,
      ),
    );
    final card = WiredCard(
      height: 0,
      color: panel,
      seed: index + 1,
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
      // The demos inside keep the page's own ink.
      child: WiredTheme(
        data: theme,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: enlarged
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      child: heading,
                    )
                  : WiredHighlight(color: wash, seed: index, child: heading),
            ),
            ...children,
          ],
        ),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kShowcaseMaxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: night
              ? WiredTheme(
                  data: theme.copyWith(
                    borderColor: WiredPalette.mix(wash, panel, 0.4),
                  ),
                  child: card,
                )
              : card,
        ),
      ),
    );
  }
}
