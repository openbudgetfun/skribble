import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// A scrolling page that ends in a spring meadow.
///
/// The hills sit at the foot of the window when [children] leave room below
/// them, and at the end of the page when they do not, so the flowers never
/// grow over anything there is to read.
class MeadowPage extends HookWidget {
  /// Creates a page of [children] with a meadow at its foot.
  const MeadowPage({
    required this.children,
    required this.maxWidth,
    super.key,
    this.padding = const EdgeInsets.all(16),
    this.seed = 1,
  });

  /// The page's content, stacked from the top and stretched to [maxWidth].
  final List<Widget> children;

  /// The widest the content grows. The meadow always spans the window.
  final double maxWidth;

  /// The space around the content.
  final EdgeInsets padding;

  /// Which meadow grows here.
  final int seed;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: padding,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
      SliverFillRemaining(
        hasScrollBody: false,
        child: WiredMeadow(
          sky: false,
          height: 116,
          // A sparser field than a page's own banner. What is left of the
          // window above it is open air: clouds by day, stars by night.
          flowerDensity: .6,
          groundHeight: 76,
          borderRadius: BorderRadius.zero,
          seed: seed,
        ),
      ),
    ],
  );
}
