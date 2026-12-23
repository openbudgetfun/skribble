import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_docs_site/src/docs_scene.dart';
import 'package:skribble_docs_site/src/docs_surface.dart';
import 'package:skribble_emoji/skribble_emoji.dart';

/// A page of the storybook: its title, a note about who lives there, its
/// address, and the animal in its meadow.
typedef StorybookPostcard = ({
  String title,
  String note,
  String href,
  MeadowFriend friend,
});

/// Who lives on the storybook page that [href] opens, or null when it does
/// not open one.
MeadowFriend? storybookFriend(String? href) =>
    switch (href?.split('/storybook/#/')) {
      [_, final page] => switch (page) {
        'buttons' => MeadowFriend.rabbit,
        'inputs' => MeadowFriend.mailbox,
        'navigation' => MeadowFriend.snail,
        'selection' => MeadowFriend.squirrel,
        'feedback' => MeadowFriend.chick,
        'layout' => MeadowFriend.hedgehog,
        'glass' => MeadowFriend.frog,
        'data-display' => MeadowFriend.sheep,
        'loading' => MeadowFriend.tortoise,
        'drawing' => MeadowFriend.peacock,
        'emoji' => MeadowFriend.cat,
        'skribble-icons' => MeadowFriend.owl,
        'rough-icons' => MeadowFriend.rooster,
        'motion' => MeadowFriend.horse,
        'font-specimen' => MeadowFriend.flamingo,
        'variable-fonts' => MeadowFriend.giraffe,
        'charts' => MeadowFriend.bull,
        'maps' => MeadowFriend.dog,
        _ => null,
      },
      _ => null,
    };

/// The pages of the storybook, each a picture of its meadow to open it by.
class StorybookPostcards extends StatelessWidget {
  /// Creates a wall of [cards].
  const StorybookPostcards({
    required this.cards,
    required this.onOpen,
    super.key,
  });

  /// The pages, in order.
  final List<StorybookPostcard> cards;

  /// Called with the address of the page to open.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) => SelectionContainer.disabled(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 2 : 1;
        final each = [
          for (final (index, card) in cards.indexed)
            _Postcard(
              card: card,
              wash: index % 6,
              // Room beside the picture for a title on a phone.
              picture: columns == 1 ? 124 : 148,
              onOpen: onOpen,
            ),
        ];
        return Column(
          spacing: 14,
          children: [
            for (var start = 0; start < each.length; start += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    for (var index = start; index < start + columns; index++)
                      Expanded(
                        child: index < each.length
                            ? each[index]
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Postcard extends HookWidget {
  const _Postcard({
    required this.card,
    required this.wash,
    required this.picture,
    required this.onOpen,
  });

  final StorybookPostcard card;
  final int wash;

  /// How wide the picture is.
  final double picture;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return DecoratedBox(
      decoration: docsFrame(context, color: theme.docsPanel(wash)),
      child: DocsAction(
        link: true,
        onPressed: () => onOpen(card.href),
        child: Row(
          children: [
            DocsStamp(friend: card.friend, wash: wash, width: picture),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.title,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    card.note,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ],
              ),
            ),
            const ExcludeSemantics(
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: 8),
                child: Text('→', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
