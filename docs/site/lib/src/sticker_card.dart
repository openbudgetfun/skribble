import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

/// The storybook's sticker maker, posed for a picture: real widgets, with
/// nothing behind them.
class StickerCard extends StatelessWidget {
  /// Creates the card.
  const StickerCard({super.key}) : scale = 1;

  /// Creates a card for a picture that people see small: only the sticker, a
  /// switch, and the button, with everything drawn [scale] times its size.
  const StickerCard.poster({required this.scale, super.key});

  /// How many times its usual size everything on the card is drawn.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final sparkles = Row(
      spacing: 8,
      children: [
        WiredSwitch(value: true, onChanged: (_) {}),
        Text(
          'Sparkles',
          style: scale == 1
              ? null
              : const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ],
    );
    final stamp = WiredFilledButton(
      onPressed: () {},
      child: const Text('Stamp it!'),
    );

    final card = WiredCard(
      height: null,
      color: theme.fillColor,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Make a sticker',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const _Sticker('🚀', wash: 1),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: scale == 1
                      ? [
                          const Padding(
                            padding: EdgeInsetsDirectional.only(start: 4),
                            child: Text('Size'),
                          ),
                          WiredSlider(value: .7, onChanged: (_) => true),
                          sparkles,
                        ]
                      : [sparkles, const SizedBox(height: 10), stamp],
                ),
              ),
            ],
          ),
          if (scale == 1) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                WiredOutlinedButton(
                  onPressed: () {},
                  child: const Text('Next design'),
                ),
                stamp,
              ],
            ),
          ],
        ],
      ),
    );

    if (scale == 1) return card;
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        child: SizedBox(width: constraints.maxWidth / scale, child: card),
      ),
    );
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker(this.emoji, {required this.wash});

  final String emoji;
  final int wash;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return SizedBox.square(
      dimension: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          WiredAvatar(radius: 48, backgroundColor: theme.accentAt(wash)),
          WiredEmoji(emoji, size: 68),
          PositionedDirectional(
            top: 0,
            start: 0,
            child: WiredDoodle(
              kind: WiredDoodleKind.sparkle,
              size: 34,
              fillColor: theme.markerColor,
            ),
          ),
          PositionedDirectional(
            bottom: 4,
            end: 2,
            child: WiredDoodle(
              kind: WiredDoodleKind.sparkle,
              size: 26,
              fillColor: theme.markerColor,
            ),
          ),
        ],
      ),
    );
  }
}
