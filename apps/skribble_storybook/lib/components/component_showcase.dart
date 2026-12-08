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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          if (description != null) ...[
            const SizedBox(height: 4),
            Text(
              description!,
              style: TextStyle(fontSize: 14, color: theme.disabledTextColor),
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

/// Groups multiple showcases under a section heading, on a panel tinted
/// with one of the theme's washes so every page carries colour.
///
/// The heading is marked with the full wash and shrinks to fit a narrow
/// screen rather than breaking a class name mid-word.
class ShowcaseSection extends HookWidget {
  /// Section heading, usually the widget's class name.
  final String title;

  /// The showcases in this section.
  final List<Widget> children;

  /// Creates a section headed by [title].
  const ShowcaseSection({
    required this.title,
    required this.children,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    // The same title always takes the same wash, and neighbouring sections
    // usually differ.
    final index = title.codeUnits.fold(0, (sum, unit) => sum + unit);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kShowcaseMaxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: WiredCard(
            height: 0,
            color: theme.tintAt(index, amount: 0.22),
            seed: index,
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: WiredHighlight(
                    color: theme.accentAt(index),
                    seed: index,
                    child: WiredFitText(
                      title,
                      minScale: 0.6,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
