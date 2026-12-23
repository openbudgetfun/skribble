import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

/// A card in a soft tint of one of the theme's washes, for the app's larger
/// panels. The notes themselves keep the whole wash.
///
/// On night paper the tint is [WiredPalette.nightTint], which glows in the
/// wash's hue instead of greying, and the outline takes the wash too.
class TintedCard extends HookWidget {
  /// Creates a card tinted with the theme's accent [wash].
  const TintedCard({
    required this.wash,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(4, 16, 4, 8),
    super.key,
  });

  /// Which of the theme's washes tints the card.
  final int wash;

  /// The room around [child].
  final EdgeInsets padding;

  /// The card's content. The page's own ink reads on every tint.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final night = theme.fillColor.computeLuminance() < 0.2;
    final colour = theme.accentAt(wash);
    final tint = night
        ? WiredPalette.nightTint(colour, theme.fillColor)
        : theme.tintAt(wash);
    final card = WiredCard(
      height: null,
      color: tint,
      seed: wash + 1,
      padding: padding,
      child: WiredTheme(
        data: night ? theme.inkOn(tint) : theme,
        child: child,
      ),
    );
    if (!night) return card;
    return WiredTheme(
      // After dark the outline is what says which wash the card is, so it is
      // drawn in the whole wash, with the fine pen that cards have by day.
      data: theme.copyWith(
        borderColor: colour,
        strokeWidth: theme.surfaceStrokeWidth,
      ),
      child: card,
    );
  }
}
