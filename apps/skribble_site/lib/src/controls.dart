import 'package:jaspr/dom.dart' show RawText;
import 'package:jaspr/jaspr.dart';
import 'package:skribble_rough/skribble_rough.dart';

import 'package:skribble_site/src/html.dart';
import 'package:skribble_site/src/ink.dart';

/// Hand-drawn form controls built on native inputs.
///
/// Each control keeps a real `<input>` for keyboard, form, and screen-reader
/// behaviour, visually hidden behind server-drawn ink. Checked, focused, and
/// hovered states are pure CSS, so the controls work without JavaScript.

/// A checkbox with a rough box and a tick that draws itself on when checked.
///
/// With [strike], the label is crossed out when the box is checked.
Component sketchCheckbox(
  String label, {
  required int seed,
  bool checked = false,
  bool strike = false,
  List<Pen> pens = const [Pen.playful],
}) {
  return el('label', [
    el('input', const [], 'control', {
      'type': 'checkbox',
      if (checked) 'checked': '',
    }),
    el('span', [
      penDoodle(
        width: 28,
        height: 28,
        pens: pens,
        classes: 'check-box',
        marks: (pen) => [
          // Idle, the box is bare paper in the lighter control pen.
          Mark(
            roughBox(
              pen.generator(seed, fill: RoughFillStyle.solid),
              28,
              28,
              inset: 2.5,
              radius: 4,
            ),
            fill: Tone.paper,
            width: 1.5,
          ),
        ],
      ),
      penDoodle(
        width: 28,
        height: 28,
        pens: pens,
        classes: 'check-tick',
        // Checked, the box fills with the active colour, as skribble's
        // checkboxes do, and an ink tick is drawn over it.
        marks: (pen) => [
          Mark(
            roughBox(
              pen.generator(seed + 41, fill: RoughFillStyle.solid),
              28,
              28,
              inset: 2.5,
              radius: 4,
            ),
            fill: Tone.sky,
          ),
          Mark(
            roughTick(),
            width: 3,
            classes: 'tick',
          ),
        ],
      ),
    ], 'check'),
    el('span', [
      t(label),
      if (strike)
        penDoodle(
          width: 200,
          height: 12,
          stretch: true,
          pens: pens,
          classes: 'task-strike',
          marks: (pen) => [
            Mark(pen.generator(seed + 80).line(2, 7, 198, 5)),
          ],
        ),
    ], 'task-label'),
  ], 'task');
}

/// A switch: a round-ended track with a knob inside it that slides across
/// when on.
Component sketchSwitch(
  String label, {
  required int seed,
  bool checked = false,
  List<Pen> pens = const [Pen.playful],
  String? classes,
}) {
  return el('label', [
    el('span', [t(label)], 'row-label'),
    el('input', const [], 'control', {
      'type': 'checkbox',
      'role': 'switch',
      if (checked) 'checked': '',
    }),
    el('span', [
      penDoodle(
        width: 60,
        height: 28,
        pens: pens,
        classes: 'switch-track',
        marks: (pen) => [
          Mark(
            pen
                .generator(seed, fill: RoughFillStyle.solid)
                .roundedRectangle(3, 5, 54, 18, 9, 9, 9, 9),
            // Paper while off. Switched on, the track fills with the active
            // colour.
            fill: Tone.sky,
            width: 1.6,
          ),
        ],
      ),
      penDoodle(
        width: 24,
        height: 24,
        pens: pens,
        classes: 'switch-knob',
        marks: (pen) => [
          Mark(
            roughDisc(
              pen.generator(seed + 1, fill: RoughFillStyle.solid),
              24,
              inset: 2.4,
            ),
            // A paper knob a little taller than its track, as in skribble's
            // Flutter switch; the track carries the active colour.
            fill: Tone.paper,
            width: 1.6,
          ),
        ],
      ),
    ], 'switch'),
  ], ['switch-row', ?classes].join(' '));
}

/// A radio button whose dot is scribbled in when selected.
Component sketchRadio(
  String label, {
  required String name,
  required int seed,
  bool checked = false,
}) {
  final g = Pen.gentle.generator(seed, fill: RoughFillStyle.solid);

  return el('label', [
    el('input', const [], 'control', {
      'type': 'radio',
      'name': name,
      'value': label,
      if (checked) 'checked': '',
    }),
    el('span', [
      doodle(
        width: 28,
        height: 28,
        classes: 'check-box',
        marks: [
          Mark(
            roughDisc(g, 28, inset: 2),
            fill: Tone.paper,
            width: 1.5,
          ),
        ],
      ),
      doodle(
        width: 28,
        height: 28,
        classes: 'check-tick',
        // As WiredRadio draws it: the ring filled with the sky active
        // colour, and an ink dot in the middle.
        marks: [
          Mark(
            roughDisc(
              Pen.gentle.generator(seed + 1, fill: RoughFillStyle.solid),
              28,
              inset: 2,
            ),
            fill: Tone.sky,
          ),
          Mark(
            roughDisc(
              Pen.gentle.generator(seed + 2, fill: RoughFillStyle.solid),
              28,
              inset: 9,
            ),
            fill: Tone.ink,
            width: 1,
            classes: 'radio-dot',
          ),
        ],
      ),
    ], 'check'),
    el('span', [t(label)], 'task-label'),
  ], 'task');
}

/// A filter chip that fills with a solid marker wash when selected, so no
/// stroke crosses its label.
Component sketchChip(String label, {required int seed, bool checked = false}) {
  // Drawn close to the size it is shown at, so stretching never squashes its
  // round ends.
  final width = 34.0 + label.length * 9 + (checked ? 22 : 0);

  return el('label', [
    el('input', const [], 'control', {
      'type': 'checkbox',
      if (checked) 'checked': '',
    }),
    doodle(
      width: width,
      height: 40,
      stretch: true,
      classes: 'chip-fill',
      marks: [
        Mark(
          roughBox(
            Pen.gentle.generator(seed, fill: RoughFillStyle.solid),
            width,
            40,
            radius: 17,
          ),
          stroke: Tone.paper,
          fill: Tone.sun,
          width: 0.01,
        ),
      ],
    ),
    doodle(
      width: width,
      height: 40,
      stretch: true,
      classes: 'chip-line',
      marks: [
        Mark(
          // Bare paper until the marker wash is swiped over it.
          roughBox(
            Pen.gentle.generator(seed + 1, fill: RoughFillStyle.solid),
            width,
            40,
            radius: 17,
          ),
          fill: Tone.paper,
          width: 1.5,
        ),
      ],
    ),
    el('span', [
      doodle(
        width: 16,
        height: 16,
        classes: 'chip-tick',
        marks: [
          Mark(
            // One tick for every chip, so none is ticked harder.
            roughCurve(Pen.playful.generator(242), [
              (2, 9),
              (6, 13),
              (14, 3),
            ]),
          ),
        ],
      ),
      t(label),
    ], 'chip-label'),
  ], 'chip');
}

/// One stroke of the finest pen from edge to edge, as WiredAppBar and
/// WiredTabBar rule it.
Component ruledLine(String classes) => RawText(
  '<svg class="ruled-line $classes" viewBox="0 0 300 6" '
  'preserveAspectRatio="none" aria-hidden="true" focusable="false"> '
  '<path d="M0 3.2Q60 2 124 3T230 3.4 300 2.6"/></svg>',
);

/// A single-line text field with a rough frame that redraws on focus.
Component sketchField(
  String label, {
  required String id,
  required int seed,
  String? placeholder,
}) {
  return el('div', [
    el('label', [t(label)], 'field-label', {'for': id}),
    el('div', [
      doodle(
        width: 260,
        height: 48,
        stretch: true,
        classes: 'field-ink',
        marks: [
          // Paper inside, so the field stands off the card's wash.
          Mark(
            roughBox(
              Pen.playful.generator(seed, fill: RoughFillStyle.solid),
              260,
              48,
            ),
            fill: Tone.paper,
            width: 1.3,
          ),
        ],
      ),
      doodle(
        width: 260,
        height: 48,
        stretch: true,
        classes: 'field-focus',
        marks: [
          Mark(
            roughBox(Pen.playful.generator(seed + 1), 260, 48),
          ),
        ],
      ),
      el('input', const [], 'field-input', {
        'id': id,
        'type': 'text',
        'autocomplete': 'off',
        'placeholder': ?placeholder,
      }),
    ], 'field-box'),
  ], 'field');
}

/// A range slider over a rough track. `site.js` shows the live value.
Component sketchSlider(
  String label, {
  required String id,
  required int seed,
  int value = 60,
}) {
  return el('div', [
    el('div', [
      el('label', [t(label)], 'field-label', {'for': id}),
      el('output', [t('$value')], 'slider-value', {'for': id}),
    ], 'slider-head'),
    el(
      'div',
      [
        // One stroke, even to its far end, as skribble's Flutter sliders draw
        // it.
        const RawText(
          '<svg class="ink ink--stretch slider-track" viewBox="0 0 260 20" '
          'preserveAspectRatio="none" aria-hidden="true" focusable="false"> '
          '<path d="M3 10c0-1.1 67-1.3 127-.9s100-.1 126-.2c1.6 .5 1.6 1.5 0 '
          '2-26 .1-66 .2-126 .3s-127-.1-127-1.2z"/></svg>',
        ),
        el('input', const [], 'range', {
          'id': id,
          'type': 'range',
          'min': '0',
          'max': '100',
          'value': '$value',
        }),
      ],
      'slider',
      {'style': '--v:$value'},
    ),
  ], 'field');
}

/// The rough knob drawn on every range thumb, as a CSS `url()` value: paper
/// with an ink edge, as skribble's sliders draw it. An image cannot read the
/// page's colours, so [night] paper has a knob of its own.
String sliderThumbDataUri({bool night = false}) {
  final ink = RoughSvg.fromDrawable(
    roughDisc(Pen.gentle.generator(91, fill: RoughFillStyle.solid), 28),
  );
  final (paper, line) = night ? ('#181232', '#ffffff') : ('#ffffff', '#2a1a40');
  final svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 28 28">',
    '<path d="${ink.solid}" fill="$paper"/>',
    '<path d="${ink.outline}" fill="none" stroke="$line" ',
    'stroke-width="2" stroke-linecap="round"/></svg>',
  ].join();

  return 'url("data:image/svg+xml,${Uri.encodeComponent(svg)}")';
}

/// The outline of a large card, as a CSS `border-image` source.
///
/// A drawing stretched over a big card squashes its corners into ellipses,
/// so this one is cut in nine: the corners keep their shape and only the
/// sides stretch. [night] paper has a frame of its own, because an image
/// cannot read the page's colours. Its corners are 40 units square.
String sheetFrameDataUri({bool night = false}) {
  final ink = RoughSvg.fromDrawable(
    Pen.gentle.generator(96).roundedRectangle(3, 3, 394, 394, 18, 18, 18, 18),
  ).compact(fractionDigits: 1);
  final line = night ? '#8f87b8' : '#7b6f8c';
  final svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400" ',
    'width="400" height="400">',
    '<path d="${ink.outline}" fill="none" stroke="$line" ',
    'stroke-width="1.4" stroke-linecap="round"/></svg>',
  ].join();

  return 'url("data:image/svg+xml,${Uri.encodeComponent(svg)}")';
}
