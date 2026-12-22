import 'package:jaspr/jaspr.dart';
import 'package:skribble_rough/skribble_rough.dart';

import 'package:skribble_site/src/html.dart';
import 'package:skribble_site/src/ink.dart';

/// A terminal command on a strip of inked paper, with a copy button.
///
/// The button is enhanced by `site.js`; without JavaScript the command is
/// still selectable text.
class InstallCommand extends StatelessComponent {
  /// Creates a strip that offers [command].
  const InstallCommand({
    this.command = 'flutter pub add skribble',
    this.seed = 640,
    this.followsFont = false,
    super.key,
  });

  /// The command to run.
  final String command;

  /// Which outline to draw.
  final int seed;

  /// Whether `site.js` swaps the command for the one that installs the font
  /// picked in the type tester.
  final bool followsFont;

  @override
  Component build(BuildContext context) {
    return el('div', [
      doodle(
        width: 340,
        height: 48,
        stretch: true,
        marks: [
          Mark(
            roughBox(
              Pen.gentle.generator(seed, fill: RoughFillStyle.solid),
              340,
              48,
              inset: 2,
              radius: 12,
            ),
            fill: Tone.paper,
            width: 1.5,
          ),
        ],
      ),
      el('span', [t(r'$')], 'install-prompt', {'aria-hidden': 'true'}),
      el(
        'code',
        [t(command)],
        'install-code',
        {
          if (followsFont) ...{'data-font-install': '', 'aria-live': 'polite'},
        },
      ),
      el(
        'button',
        [t('Copy')],
        'install-copy',
        {
          'type': 'button',
          'data-copy': command,
          'aria-label': 'Copy the install command',
        },
      ),
    ], 'install');
  }
}
