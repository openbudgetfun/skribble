import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

/// A mood diary: pick an emoji, and it comes to life.
void main() => runApp(
  SkribbleApp(
    title: 'Mood diary',
    wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
    darkWiredTheme: WiredThemeData.colorway(
      WiredColorway.sunny,
      brightness: Brightness.dark,
    ),
    home: const EmojiExample(),
  ),
);

/// Emoji on their own, inside running text, and animated.
class EmojiExample extends StatefulWidget {
  /// Creates the example screen.
  const EmojiExample({super.key});

  @override
  State<EmojiExample> createState() => _EmojiExampleState();
}

class _EmojiExampleState extends State<EmojiExample> {
  static const _moods = [
    ('😊', 'Happy', 'A walk in the sun ☀️ and a good book 📚'),
    ('🥳', 'Brilliant', 'Ship it 🚀 then celebrate 🎉'),
    ('😌', 'Calm', 'Tea 🍵 and nowhere to be'),
    ('😴', 'Sleepy', 'An early night 🌙 will fix it'),
    ('🌧️', 'Grey', 'Tomorrow is another day 🌈'),
  ];

  var _picked = 0;

  @override
  Widget build(BuildContext context) {
    final (emoji, _, note) = _moods[_picked];

    return WiredScaffold(
      appBar: const WiredAppBar(title: Text('Mood diary')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: 640,
            child: Column(
              spacing: 24,
              children: [
                WiredMeadow(
                  height: 280,
                  groundHeight: 120,
                  trees: 1,
                  // Each emoji has a motion, and reduced-motion settings keep
                  // it still. Tap the meadow to make it jump.
                  // A thin pen suits a drawing this big.
                  guest: WiredAnimatedEmoji(emoji, size: 128, weight: 200),
                  guestPosition: .5,
                  child: const Align(
                    alignment: Alignment.topCenter,
                    child: Text(
                      'How was today?',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // Emoji inside text follow its size and the reader's text
                // scale.
                WiredEmojiText(
                  note,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 12,
                  children: [
                    for (final (i, (emoji, mood, _)) in _moods.indexed)
                      WiredChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            ExcludeSemantics(child: WiredEmoji(emoji)),
                            Text(mood),
                          ],
                        ),
                        selected: _picked == i,
                        onSelected: (_) => setState(() => _picked = i),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
