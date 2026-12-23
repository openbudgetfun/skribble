part of 'catalog.dart';

/// @docs-example emoji
Widget _emoji(ExampleSettings settings) => Wrap(
  spacing: 20,
  runSpacing: 20,
  children: [
    for (final emoji in ['😀', '🎉', '👩🏽‍💻', '🐱', '🍕', '🚀', '🇯🇵'])
      WiredEmoji(emoji, size: 56, weight: settings.weight),
  ],
);

/// @docs-example emoji-tones
Widget _emojiTones(ExampleSettings settings) => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    for (final tone in EmojiSkinTone.values)
      WiredEmoji(
        SkribbleEmoji.withTone(SkribbleEmoji.lookup('👋')!, tone)!.emoji,
        size: 48,
      ),
  ],
);

/// @docs-example emoji-text
Widget _emojiText(ExampleSettings settings) => const WiredEmojiText(
  'Shipped it 🚀 and the whole team ❤️ it 🎉',
  style: TextStyle(fontSize: 24),
);

/// @docs-example emoji-animated
Widget _emojiAnimated(ExampleSettings settings) => Wrap(
  spacing: 20,
  runSpacing: 20,
  children: [
    for (final emoji in ['❤️', '😂', '👋', '🔥', '🎉', '🚀'])
      WiredAnimatedEmoji(emoji, size: 56),
  ],
);

/// @docs-example meadow-friends
Widget _meadowFriends(ExampleSettings settings) => Wrap(
  spacing: 12,
  runSpacing: 12,
  alignment: WrapAlignment.center,
  children: [
    for (final friend in MeadowFriend.values)
      WiredMeadowFriend(friend, semanticLabel: friend.name),
  ],
);

/// @docs-example meadow-friend
Widget _meadowFriend(ExampleSettings settings) => const WiredMeadow(
  guest: WiredMeadowFriend(MeadowFriend.owl),
  guestPosition: .75,
  child: Text('A quiet evening', style: TextStyle(fontSize: 22)),
);
