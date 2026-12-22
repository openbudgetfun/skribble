import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/skribble_jaspr.dart';

import 'package:skribble_site/src/config.dart';
import 'package:skribble_site/src/controls.dart';
import 'package:skribble_site/src/html.dart';
import 'package:skribble_site/src/ink.dart';
import 'package:skribble_site/src/install_command.dart';
import 'package:skribble_site/src/sections/notebook_art.dart';

/// The opening pitch, install command and interactive notebook.
class Hero extends StatelessComponent {
  /// Creates the hero.
  const Hero({super.key});

  @override
  Component build(BuildContext context) {
    return el(
      'section',
      [
        el('div', [
          el('p', [t('A hand-drawn design system for Flutter')], 'hero-kicker'),
          el(
            'h1',
            [
              t('Ship apps '),
              el('br'),
              t('that look '),
              el('br'),
              el('span', [
                t('drawn by hand.'),
                const RawText(
                  '<svg viewBox="0 0 360 26" preserveAspectRatio="none" aria-hidden="true"><path d="M3 19Q132 -3 348 7Q367 12 354 13Q158 7 8 24Q-2 24 3 19Z"/></svg>',
                ),
              ], 'hero-highlight'),
            ],
            'hero-title',
            {'id': 'hero-title'},
          ),
          el('p', [
            t('Every border, fill, icon, and letter, drawn by a seeded pen.'),
          ], 'hero-lede'),
          el('div', [
            WiredButton(
              href: SiteLinks.install,
              seed: 7,
              child: t('Get started'),
            ),
            anchor(SiteLinks.storybook, [t('Try the widgets')]),
          ], 'hero-actions'),
          const InstallCommand(),
        ], 'hero-copy'),
        _notebook(),
      ],
      'hero',
      {'aria-labelledby': 'hero-title'},
    );
  }
}

const _tasks = [
  ('Sketch the onboarding', true, 31),
  ('Water the cactus', false, 32),
  ('Call grandma back', false, 33),
];

Component _notebook() {
  return el('div', [
    const RawText(notebookSun),
    const RawText(notebookMoon),
    const RawText(notebookRays),
    el('div', [
      el('div', const [], 'note-tape', {'aria-hidden': 'true'}),
      el('div', [
        el('h2', [t('My sketchbook')]),
        el('output', [t('1/3')], 'note-count'),
      ], 'note-head'),
      el('progress', const [], 'note-progress', {
        'max': '${_tasks.length}',
        'value': '1',
        'aria-label': 'Tasks complete',
      }),
      el('ul', [
        for (final (label, done, seed) in _tasks)
          el('li', [
            sketchCheckbox(label, seed: seed, checked: done, strike: true),
          ]),
      ], 'note-tasks'),
      const WiredGuide.butterfly(),
    ], 'note-paper'),
    const RawText(notebookCactus),
    el(
      'div',
      [
        const RawText(notebookArrow),
        el('span', [t('Try a checkbox')]),
      ],
      'note-hint',
      {'aria-hidden': 'true'},
    ),
  ], 'notebook');
}

/// A phone-sized sketch of a to-do app made of real, working form controls.
///
/// Checkboxes, the switch, and the radio-free pen slider need no JavaScript
/// to look right; `site.js` only wires the slider to the phone's `data-pen`.
class Phone extends StatelessComponent {
  /// Creates the phone.
  const Phone({super.key});

  @override
  Component build(BuildContext context) {
    return el(
      'div',
      [
        penDoodle(
          width: 320,
          height: 640,
          stretch: true,
          classes: 'phone-frame',
          marks: (pen) {
            final g = pen.generator(3);

            return [
              Mark(
                g.roundedRectangle(6, 6, 308, 628, 38, 38, 38, 38),
                width: 2.6,
              ),
              Mark(g.line(128, 24, 192, 24), width: 4),
            ];
          },
        ),
        el('div', [
          el('div', [
            el('span', [t('9:41')]),
            el('span', [t('● ● ●')], null, {'aria-hidden': 'true'}),
          ], 'phone-status'),
          el('div', [
            penDoodle(
              width: 284,
              height: 60,
              stretch: true,
              marks: (pen) => [
                Mark(
                  // A solid wash, so no hatch line ever crosses the title.
                  roughBox(
                    pen.generator(8, fill: RoughFillStyle.solid),
                    284,
                    60,
                  ),
                  fill: Tone.lilac,
                ),
              ],
            ),
            el('span', [t('My sketchbook')], 'phone-title'),
          ], 'phone-bar'),
          el('ul', [
            for (final (label, done, seed) in _tasks)
              el('li', [
                sketchCheckbox(
                  label,
                  seed: seed,
                  checked: done,
                  strike: true,
                  pens: Pen.values,
                ),
              ]),
          ], 'phone-tasks'),
          sketchSwitch(
            'Flip the paper',
            seed: 41,
            pens: Pen.values,
            classes: 'phone-row phone-dark',
          ),
          el('div', [
            el('label', [t('Pen')], 'row-label', {'for': 'hero-pen'}),
            el('div', [
              penDoodle(
                width: 200,
                height: 20,
                stretch: true,
                classes: 'slider-track',
                marks: (pen) => [
                  Mark(
                    roughCurve(pen.generator(51), [
                      (4, 11),
                      (100, 9),
                      (196, 11),
                    ]),
                  ),
                ],
              ),
              el('input', const [], 'pen-slider', {
                'id': 'hero-pen',
                'type': 'range',
                'min': '0',
                'max': '2',
                'step': '1',
                'value': '1',
                'aria-valuetext': 'Playful',
              }),
            ], 'slider'),
            el('output', [t('Playful')], 'pen-name', {'for': 'hero-pen'}),
          ], 'phone-row phone-row--slider'),
          el('div', [
            penDoodle(
              width: 284,
              height: 92,
              stretch: true,
              marks: (pen) => [
                Mark(roughBox(pen.generator(61), 284, 92)),
              ],
            ),
            el('p', [t('Weekly streak')], 'streak-title'),
            el(
              'div',
              [
                penDoodle(
                  width: 248,
                  height: 22,
                  stretch: true,
                  marks: (pen) => [
                    Mark(
                      // Progress is an "on" state: the sky active colour,
                      // as in WiredProgress, never the action's tomato.
                      roughBox(
                        pen.generator(71, fill: RoughFillStyle.solid),
                        170,
                        22,
                      ),
                      fill: Tone.sky,
                      classes: 'streak-fill',
                    ),
                    Mark(roughBox(pen.generator(72), 248, 22)),
                  ],
                ),
              ],
              'streak-bar',
              {
                'role': 'img',
                'aria-label': 'Five of seven days done',
              },
            ),
          ], 'phone-card'),
          el(
            'span',
            [
              penDoodle(
                width: 60,
                height: 60,
                marks: (pen) => [
                  Mark(
                    roughOval(
                      pen.generator(81, fill: RoughFillStyle.solid),
                      60,
                      60,
                    ),
                  ),
                  Mark(pen.generator(82).line(30, 18, 30, 42), width: 3),
                  Mark(pen.generator(83).line(18, 30, 42, 30), width: 3),
                ],
              ),
            ],
            'phone-fab',
            {'aria-hidden': 'true'},
          ),
        ], 'phone-screen'),
      ],
      'phone draw',
      {
        'data-pen': 'playful',
        'role': 'group',
        'aria-label': 'Sketched to-do app',
      },
    );
  }
}
