import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble/src/wired_choice_ink.dart';
import 'package:skribble/src/wired_palette.dart' show wiredContrast;

import '../helpers/skribble_test_support.dart';

/// Every built-in theme, by day and by night.
final List<(String, WiredThemeData)> _themes = [
  for (final colorway in WiredColorway.values)
    for (final brightness in Brightness.values)
      (
        '${colorway.name} ${brightness.name}',
        WiredThemeData.colorway(colorway, brightness: brightness),
      ),
];

/// Colours no colourway has: near white, near black, and between.
const List<Color> _custom = [
  Color(0xfff7f2ff),
  Color(0xff1a1530),
  Color(0xff5b3fe0),
  Color(0xffa48bff),
  Color(0xff777777),
  Color(0xff006400),
];

RoughBoxDecoration _box(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      findWiredIn<DecoratedBox>(findWired<WiredCheckbox>()),
    )
    .map((box) => box.decoration)
    .whereType<RoughBoxDecoration>()
    .single;

/// The stroke and the bounds of the tick, in a 30 by 30 box.
(Color, Rect) _tick(WidgetTester tester) {
  for (final paint in tester.widgetList<CustomPaint>(
    findWiredIn<CustomPaint>(findWired<WiredCheckbox>()),
  )) {
    final painter = paint.painter;
    if (painter == null) continue;
    final canvas = TestRecordingCanvas();
    painter.paint(canvas, const Size(30, 30));
    for (final call in canvas.invocations) {
      if (call.invocation.memberName != #drawPath) continue;
      final [Path path, Paint pen, ...] = call.invocation.positionalArguments;
      if (pen.style != PaintingStyle.stroke) continue;
      return (pen.color, path.getBounds().inflate(pen.strokeWidth / 2));
    }
  }
  throw StateError('No tick');
}

WiredCircleBase _ring(WidgetTester tester) =>
    tester
            .widgetList<WiredCanvas>(
              findWiredIn<WiredCanvas>(findWired<WiredRadio<int>>()),
            )
            .first
            .painter
        as WiredCircleBase;

void main() {
  group('WiredChoiceEdge', () {
    test('keeps the mark at 4.5:1 on its fill in every built-in theme', () {
      for (final (name, theme) in _themes) {
        for (final edge in WiredChoiceEdge.values) {
          for (final color in [theme.activeColor, ...theme.accents]) {
            final ink = wiredChoiceInk(
              theme,
              chosen: true,
              activeColor: color,
              edge: edge,
            );
            expect(
              wiredContrast(ink.mark, ink.fill!),
              greaterThanOrEqualTo(4.5),
              reason: '$name ${edge.name} $color',
            );
          }
        }
      }
    });

    test('keeps the edge at 3:1 on paper and on every tint', () {
      for (final (name, theme) in _themes) {
        final grounds = [
          theme.fillColor,
          theme.paperBackgroundColor,
          for (var i = 0; i < theme.accents.length; i++) theme.tintAt(i),
        ];
        for (final edge in WiredChoiceEdge.values) {
          for (final color in [
            theme.activeColor,
            ...theme.accents,
            ..._custom,
          ]) {
            for (final chosen in [true, false]) {
              final ink = wiredChoiceInk(
                theme,
                chosen: chosen,
                activeColor: color,
                edge: edge,
              );
              for (final ground in grounds) {
                expect(
                  wiredContrast(ink.edge, ground),
                  greaterThanOrEqualTo(3),
                  reason:
                      '$name ${edge.name} chosen: $chosen $color on $ground',
                );
              }
            }
          }
        }
      }
    });

    test('stays at 3:1 on a card washed with any accent', () {
      for (final (name, theme) in _themes) {
        for (final style in WiredChoiceEdge.values) {
          final app = theme.copyWith(choiceEdge: style, softenBorders: true);
          for (final wash in app.accents) {
            final onCard = app.inkOn(wash);
            for (final chosen in [true, false]) {
              expect(
                wiredContrast(
                  wiredChoiceInk(onCard, chosen: chosen).edge,
                  wash,
                ),
                greaterThanOrEqualTo(3),
                reason: '$name ${style.name} chosen: $chosen on $wash',
              );
            }
          }
        }
      }
    });

    test('shades by day and turns to light ink by night', () {
      for (final brightness in Brightness.values) {
        final theme = WiredThemeData.colorway(
          WiredColorway.sunny,
          brightness: brightness,
        );
        final ink = wiredChoiceInk(theme, chosen: true);
        expect(ink.fill, theme.activeColor);
        if (brightness == Brightness.dark) {
          expect(ink.edge, theme.borderColor);
        } else {
          final (edge, fill) = (
            HSLColor.fromColor(ink.edge),
            HSLColor.fromColor(ink.fill!),
          );
          expect(edge.lightness, lessThan(fill.lightness - .2));
          expect(edge.hue, closeTo(fill.hue, 15));
        }
        expect(
          wiredChoiceInk(theme, chosen: false).edge,
          theme.controlBorderColor,
        );
      }
    });

    test('always leaves a shaded edge apart from a fill that is deep', () {
      final theme = WiredThemeData();
      const violet = Color(0xff5b3fe0);
      final ink = wiredChoiceInk(theme, chosen: true, activeColor: violet);
      expect(ink.fill, violet);
      expect(
        ink.edge.computeLuminance(),
        lessThan(violet.computeLuminance() * .7),
      );
      // One solid shape keeps a colour that stands out already as it is.
      final solid = wiredChoiceInk(
        theme,
        chosen: true,
        activeColor: violet,
        edge: WiredChoiceEdge.solid,
      );
      expect((solid.fill, solid.edge), (violet, violet));
    });

    test('is part of a theme and its equality', () {
      final theme = WiredThemeData();
      expect(theme.choiceEdge, WiredChoiceEdge.shaded);
      expect(theme.tickSize, WiredTickSize.small);
      final other = theme.copyWith(
        choiceEdge: WiredChoiceEdge.ink,
        tickSize: WiredTickSize.full,
      );
      expect(other, isNot(theme));
      expect(other.copyWith(), other);
      expect(other.copyWith().hashCode, other.hashCode);
      expect(theme.copyWith(choiceEdge: WiredChoiceEdge.ink), isNot(theme));
      expect(theme.copyWith(tickSize: WiredTickSize.full), isNot(theme));
    });
  });

  group('checkbox and radio', () {
    for (final brightness in Brightness.values) {
      for (final edge in WiredChoiceEdge.values) {
        for (final tickSize in WiredTickSize.values) {
          testWidgets(
            'draw ${edge.name} edges with a ${tickSize.name} tick, '
            '${brightness.name}',
            (tester) async {
              final theme = WiredThemeData.colorway(
                WiredColorway.sunny,
                brightness: brightness,
              );
              final mint = theme.accentAt(3);

              for (final own in [true, false]) {
                // The control's own options, then the theme's.
                await pumpWired(
                  tester,
                  Column(
                    children: [
                      WiredCheckbox(
                        value: true,
                        onChanged: (_) {},
                        activeColor: mint,
                        edge: own ? edge : null,
                        tickSize: own ? tickSize : null,
                      ),
                      WiredRadio<int>(
                        value: 1,
                        groupValue: 1,
                        onChanged: (_) {},
                        activeColor: mint,
                        edge: own ? edge : null,
                      ),
                    ],
                  ),
                  theme: own
                      ? theme
                      : theme.copyWith(
                          softenBorders: true,
                          choiceEdge: edge,
                          tickSize: tickSize,
                        ),
                );
                await tester.pump(const Duration(seconds: 1));

                final ink = wiredChoiceInk(
                  theme,
                  chosen: true,
                  activeColor: mint,
                  edge: edge,
                );
                final box = _box(tester);
                expect(box.color, ink.fill);
                expect(box.borderStyle!.color, ink.edge);
                final (tick, bounds) = _tick(tester);
                expect(tick.toARGB32(), ink.mark.toARGB32());
                final ring = _ring(tester);
                expect(
                  (ring.fillColor, ring.borderColor),
                  (ink.fill, ink.edge),
                  reason: 'A radio is the checkbox\u2019s pair.',
                );

                final clear = const Rect.fromLTWH(0, 0, 30, 30).deflate(6.5);
                expect(
                  clear.expandToInclude(bounds) == clear,
                  tickSize == WiredTickSize.small,
                  reason: '$bounds',
                );
              }
            },
          );
        }
      }
    }

    testWidgets('list tiles pass their options on', (tester) async {
      await pumpWired(
        tester,
        Column(
          children: [
            WiredCheckboxListTile(
              value: true,
              onChanged: (_) {},
              title: const Text('Groceries'),
              activeColor: WiredPalette.mint,
              edge: WiredChoiceEdge.ink,
              tickSize: WiredTickSize.full,
            ),
            WiredRadioListTile<int>(
              value: 1,
              groupValue: 1,
              onChanged: (_) => true,
              title: const Text('Weekly'),
              activeColor: WiredPalette.mint,
              edge: WiredChoiceEdge.solid,
            ),
          ],
        ),
      );

      final box = tester.widget<WiredCheckbox>(findWired<WiredCheckbox>());
      expect(
        (box.activeColor, box.edge, box.tickSize),
        (WiredPalette.mint, WiredChoiceEdge.ink, WiredTickSize.full),
      );
      final radio = tester.widget<WiredRadio<int>>(
        findWired<WiredRadio<int>>(),
      );
      expect(
        (radio.activeColor, radio.edge),
        (WiredPalette.mint, WiredChoiceEdge.solid),
      );
    });

    testWidgets('no option changes a disabled one', (tester) async {
      final theme = WiredThemeData();
      for (final checked in [true, false]) {
        await pumpWired(
          tester,
          WiredCheckbox(
            value: checked,
            activeColor: WiredPalette.mint,
            edge: WiredChoiceEdge.solid,
          ),
          theme: theme,
        );
        final box = _box(tester);
        expect(box.color, isNull);
        expect(
          box.borderStyle!.color,
          checked ? theme.disabledTextColor : theme.disabledBorderColor,
        );
      }
    });

    testWidgets('options leave the size, the role and taps alone', (
      tester,
    ) async {
      for (final edge in WiredChoiceEdge.values) {
        bool? value;
        await pumpWired(
          tester,
          WiredCheckbox(
            value: true,
            onChanged: (next) => value = next,
            edge: edge,
            tickSize: WiredTickSize.full,
            semanticLabel: 'Groceries',
          ),
        );
        expectRenders(
          tester,
          findWired<WiredCheckbox>(),
          size: const Size(48, 48),
        );
        expectSemantics(
          tester,
          findWired<WiredCheckbox>(),
          label: 'Groceries',
          isChecked: true,
          hasTapAction: true,
        );
        await tapWired(tester, findWired<WiredCheckbox>());
        expect(value, isFalse);
      }
    });
  });
}
