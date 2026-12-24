import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/sticker_card.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

/// The link-preview image for skribble.dev and its docs, 1200 by 630
/// logical pixels, the size Open Graph and Twitter cards expect.
///
/// `tool/share_card_test.dart` renders it to `share-card.png` when the docs
/// are built, so the image always shows the current lettering and ink. It
/// draws in the theme's own typeface, Noto by default. Apps show it about a
/// third of its size, so everything on it is large.
class ShareCard extends StatelessWidget {
  /// Creates the share card.
  const ShareCard({super.key});

  /// The card's size in logical pixels.
  static const Size size = Size(1200, 630);

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    const lettering = TextStyle(fontWeight: FontWeight.bold, height: 1.15);

    return SizedBox.fromSize(
      size: size,
      child: DefaultTextStyle(
        style: TextStyle(
          fontFamily: theme.qualifiedFontFamily,
          fontFamilyFallback: theme.fontFamilyFallback,
          color: theme.textColor,
          decoration: TextDecoration.none,
        ),
        child: Stack(
          children: [
            // A little larger than the card, so the meadow's frame is out of
            // the picture.
            Positioned.fill(
              top: -4,
              left: -4,
              right: -4,
              bottom: -4,
              child: WiredMeadow(
                height: size.height + 8,
                groundHeight: 190,
                borderRadius: BorderRadius.zero,
                sunPosition: .44,
                flowerDensity: .8,
                clouds: false,
                visitors: false,
                guest: const WiredMeadowFriend(MeadowFriend.rabbit),
                guestPosition: .13,
                seed: 2,
              ),
            ),
            PositionedDirectional(
              start: 60,
              top: 48,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const WiredLogo(size: 100, semanticLabel: 'skribble'),
                      const SizedBox(width: 20),
                      WiredHighlight(
                        child: Text(
                          'skribble',
                          style: lettering.copyWith(fontSize: 92),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Hand-drawn widgets\nfor Flutter',
                    style: lettering.copyWith(fontSize: 56),
                  ),
                ],
              ),
            ),
            const PositionedDirectional(
              end: 52,
              top: 48,
              width: 484,
              child: StickerCard.poster(scale: 1.55),
            ),
            PositionedDirectional(
              end: 56,
              bottom: 28,
              child: Text(
                'skribble.dev',
                style: lettering.copyWith(fontSize: 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
