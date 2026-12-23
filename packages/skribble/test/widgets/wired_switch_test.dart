import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredSwitch', () {
    testWidgets('has the documented track size and paints', (tester) async {
      await pumpWired(tester, WiredSwitch(value: false, onChanged: (_) {}));

      // The 60 by 24 track sits in a tap target at least 48 tall.
      expectRenders(tester, findWired<WiredSwitch>(), size: const Size(60, 48));
      expectPaints(findWired<WiredSwitch>());
    });

    testWidgets('takes a tap in the padding around the track', (tester) async {
      var toggled = false;
      await pumpWired(
        tester,
        WiredSwitch(value: false, onChanged: (value) => toggled = value),
      );

      final box = tester.getRect(findWired<WiredSwitch>());
      await tester.tapAt(box.topCenter + const Offset(0, 4));
      await tester.pump();

      expect(toggled, isTrue);
    });

    testWidgets('shrink-wraps to the track when asked', (tester) async {
      await pumpWired(
        tester,
        WiredSwitch(
          value: false,
          onChanged: (_) {},
          tapTargetSize: WiredTapTargetSize.shrinkWrap,
        ),
      );

      expectRenders(tester, findWired<WiredSwitch>(), size: const Size(60, 24));
    });

    testWidgets('rebuilding a disabled switch leaves its focus node alone', (
      tester,
    ) async {
      // The focus node of a control that cannot be activated has two
      // writers: the hook that creates it and the detector that makes it
      // unfocusable. When they disagree, every rebuild flips the node and
      // notifies its listeners, which schedules another frame, and a screen
      // that rebuilds in response never settles.
      final rebuilds = ValueNotifier<int>(0);
      addTearDown(rebuilds.dispose);
      await pumpWired(
        tester,
        ValueListenableBuilder<int>(
          valueListenable: rebuilds,
          // A new label each time makes every rebuild a new widget.
          builder: (context, count, _) =>
              WiredSwitch(value: true, semanticLabel: 'Share $count'),
        ),
      );
      final node = tester
          .widgetList<Focus>(
            find.descendant(
              of: find.byType(WiredSwitch),
              matching: find.byType(Focus),
            ),
          )
          .map((focus) => focus.focusNode)
          .nonNulls
          .single;
      var notifications = 0;
      node.addListener(() => notifications++);

      rebuilds.value++;
      await tester.pump();
      await tester.pump();

      expect(node.canRequestFocus, isFalse);
      expect(notifications, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('activates from the keyboard (Space) when focused', (
      tester,
    ) async {
      final state = ValueNotifier<bool>(false);
      addTearDown(state.dispose);
      await pumpWired(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: state,
          builder: (context, value, _) => WiredSwitch(
            value: value,
            onChanged: (next) => state.value = next,
          ),
        ),
      );

      // Move focus onto the switch, then toggle it with Space.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(state.value, isTrue);
    });

    testWidgets('disabled switch is not focusable or keyboard-activatable', (
      tester,
    ) async {
      await pumpWired(tester, const WiredSwitch(value: false, onChanged: null));

      // No focusable target exists, so Space is a no-op (nothing to activate).
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      // The control is unfocusable and unchanged (still reports off, disabled).
      expectSemantics(
        tester,
        findWired<WiredSwitch>(),
        isToggled: false,
        isEnabled: false,
      );
    });

    testWidgets('reports its toggled state to assistive technology', (
      tester,
    ) async {
      await pumpWired(tester, WiredSwitch(value: true, onChanged: (_) {}));
      expectSemantics(
        tester,
        findWired<WiredSwitch>(),
        isToggled: true,
        isEnabled: true,
        hasTapAction: true,
      );

      await pumpWired(tester, WiredSwitch(value: false, onChanged: (_) {}));
      expectSemantics(
        tester,
        findWired<WiredSwitch>(),
        isToggled: false,
        isEnabled: true,
      );
    });

    testWidgets('exposes the supplied semantics label', (tester) async {
      await pumpWired(
        tester,
        WiredSwitch(
          value: false,
          onChanged: (_) {},
          semanticLabel: 'Enable notifications',
        ),
      );

      expect(findWiredBySemanticsLabel('Enable notifications'), findsOneWidget);
    });

    testWidgets('calls onChanged with the negated value when tapped', (
      tester,
    ) async {
      bool? receivedValue;

      await pumpWired(
        tester,
        WiredSwitch(value: false, onChanged: (value) => receivedValue = value),
      );

      await tapWired(tester, findWired<WiredSwitch>());

      expect(receivedValue, isTrue);
    });

    testWidgets('toggles back to false from the on state', (tester) async {
      bool? receivedValue;

      await pumpWired(
        tester,
        WiredSwitch(value: true, onChanged: (value) => receivedValue = value),
      );

      await tapWired(tester, findWired<WiredSwitch>());

      expect(receivedValue, isFalse);
    });

    testWidgets('activates through the semantics tap action', (tester) async {
      bool? receivedValue;

      await pumpWired(
        tester,
        WiredSwitch(value: false, onChanged: (value) => receivedValue = value),
      );

      await semanticTapWired(tester, findWired<WiredSwitch>());

      expect(receivedValue, isTrue);
    });

    testWidgets('disabled switch reports disabled and is not tappable', (
      tester,
    ) async {
      await pumpWired(tester, const WiredSwitch(value: false));

      expectSemantics(
        tester,
        findWired<WiredSwitch>(),
        isEnabled: false,
        isToggled: false,
        hasTapAction: false,
        reason: 'A disabled switch must not advertise a tap action.',
      );
      await tapWired(tester, findWired<WiredSwitch>());
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'disabled switch paints a muted track and knob in light and dark themes',
      (tester) async {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            WiredColorway.sunny,
            brightness: brightness,
          );
          final muted = brightness == Brightness.light
              ? WiredPalette.mutedInk
              : WiredPalette.mutedPaper;
          expect(theme.disabledTextColor, muted);

          for (final on in [false, true]) {
            await pumpWired(
              tester,
              WiredSwitch(value: on, onChanged: null),
              theme: theme,
            );
            await tester.pumpAndSettle();

            final canvases = tester
                .widgetList<WiredCanvas>(
                  findWiredIn<WiredCanvas>(findWired<WiredSwitch>()),
                )
                .toList();
            expect(canvases, hasLength(2));

            final trackCanvas = canvases.firstWhere(
              (canvas) => canvas.painter is WiredRoundedRectangleBase,
            );
            final track = trackCanvas.painter as WiredRoundedRectangleBase;
            final line = on ? muted : theme.disabledBorderColor;
            expect(track.borderColor, line);
            expect(
              track.strokeWidth,
              on ? theme.strokeWidth : theme.controlStrokeWidth,
            );
            expect(
              trackCanvas.fillerType,
              RoughFilter.noFiller,
              reason: 'A disabled switched-on track draws no active wash.',
            );

            final knobCanvas = canvases.firstWhere(
              (canvas) => canvas.painter is WiredCircleBase,
            );
            final knob = knobCanvas.painter as WiredCircleBase;
            expect(knob.borderColor, line);
            expect(knob.fillColor, theme.fillColor);
            expect(
              knob.strokeWidth,
              on ? theme.strokeWidth : theme.controlStrokeWidth,
            );
            expect(knobCanvas.fillerType, RoughFilter.solidFiller);
          }
        }
      },
    );

    testWidgets('disabled switch drops a custom track wash', (tester) async {
      const custom = Color(0xFF00FF00);
      for (final on in [false, true]) {
        await pumpWired(
          tester,
          WiredSwitch(
            value: on,
            activeColor: on ? custom : null,
            inactiveColor: on ? null : custom,
          ),
        );
        await tester.pumpAndSettle();

        final trackCanvas = tester
            .widgetList<WiredCanvas>(
              findWiredIn<WiredCanvas>(findWired<WiredSwitch>()),
            )
            .firstWhere(
              (canvas) => canvas.painter is WiredRoundedRectangleBase,
            );
        expect(
          trackCanvas.fillerType,
          RoughFilter.noFiller,
          reason: 'A disabled switch shows no track wash.',
        );
      }
    });

    testWidgets(
      'enabled switch keeps its active wash and inks in light and dark themes',
      (tester) async {
        for (final brightness in Brightness.values) {
          final theme = WiredThemeData.colorway(
            WiredColorway.sunny,
            brightness: brightness,
          );
          for (final on in [false, true]) {
            await pumpWired(
              tester,
              WiredSwitch(value: on, onChanged: (_) {}),
              theme: theme,
            );
            await tester.pumpAndSettle();

            final canvases = tester
                .widgetList<WiredCanvas>(
                  findWiredIn<WiredCanvas>(findWired<WiredSwitch>()),
                )
                .toList();
            final trackCanvas = canvases.firstWhere(
              (canvas) => canvas.painter is WiredRoundedRectangleBase,
            );
            final track = trackCanvas.painter as WiredRoundedRectangleBase;
            expect(
              track.borderColor,
              on ? theme.borderColor : theme.controlBorderColor,
            );
            // Off, the track is filled with paper, so it stands out on a
            // tinted card.
            expect(trackCanvas.fillerType, RoughFilter.solidFiller);
            expect(
              track.fillColor,
              on ? theme.activeColor : theme.fillColor,
            );

            final knobCanvas = canvases.firstWhere(
              (canvas) => canvas.painter is WiredCircleBase,
            );
            final knob = knobCanvas.painter as WiredCircleBase;
            expect(knob.borderColor, theme.borderColor);
            expect(knob.fillColor, theme.fillColor);
          }
        }
      },
    );

    testWidgets('keeps custom colors on the public API', (tester) async {
      const active = Color(0xFF00FF00);
      const inactive = Color(0xFFFF0000);

      await pumpWired(
        tester,
        WiredSwitch(
          value: true,
          activeColor: active,
          inactiveColor: inactive,
          onChanged: (_) {},
        ),
      );

      final widget = tester.widget<WiredSwitch>(findWired<WiredSwitch>());
      expect(widget.activeColor, active);
      expect(widget.inactiveColor, inactive);
      expectPaints(findWired<WiredSwitch>());
    });

    testWidgets('follows external value changes', (tester) async {
      await pumpWired(tester, WiredSwitch(value: false, onChanged: (_) {}));
      expectSemantics(tester, findWired<WiredSwitch>(), isToggled: false);

      await pumpWired(tester, WiredSwitch(value: true, onChanged: (_) {}));
      await tester.pumpAndSettle();

      expectSemantics(tester, findWired<WiredSwitch>(), isToggled: true);
      expectPaints(findWired<WiredSwitch>());
    });

    testWidgets('mirrors the thumb travel in RTL', (tester) async {
      await pumpWired(tester, WiredSwitch(value: false, onChanged: (_) {}));
      await tester.pumpAndSettle();
      final ltrOff = _thumbCenterX(tester) - _switchCenterX(tester);

      await pumpWired(tester, WiredSwitch(value: true, onChanged: (_) {}));
      await tester.pumpAndSettle();
      final ltrOn = _thumbCenterX(tester) - _switchCenterX(tester);

      await pumpWiredRtl(tester, WiredSwitch(value: false, onChanged: (_) {}));
      await tester.pumpAndSettle();
      final rtlOff = _thumbCenterX(tester) - _switchCenterX(tester);

      await pumpWiredRtl(tester, WiredSwitch(value: true, onChanged: (_) {}));
      await tester.pumpAndSettle();
      final rtlOn = _thumbCenterX(tester) - _switchCenterX(tester);

      expect(ltrOff, lessThan(0), reason: 'LTR off rests at the start edge.');
      expect(ltrOn, greaterThan(0), reason: 'LTR on rests at the end edge.');
      expect(
        rtlOff,
        greaterThan(0),
        reason: 'RTL off rests at the start edge.',
      );
      expect(rtlOn, lessThan(0), reason: 'RTL on rests at the end edge.');
    });

    testWidgets('renders and paints under small and zero constraints', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredSwitch(value: true, onChanged: (_) {}),
        surfaceSize: const Size(60, 24),
      );
      expectPaints(findWired<WiredSwitch>());
      expect(tester.takeException(), isNull);

      await pumpWired(
        tester,
        WiredSwitch(value: true, onChanged: (_) {}),
        surfaceSize: Size.zero,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('grows with doubled text, but only so far', (tester) async {
      await pumpWiredScaled(
        tester,
        WiredSwitch(value: true, onChanged: (_) {}),
      );

      expectRenders(tester, findWired<WiredSwitch>(), size: const Size(84, 48));
      expect(tester.takeException(), isNull);
    });
  });
}

/// Horizontal centre of the switch's thumb canvas, in global coordinates.
///
/// Identifies the thumb by shape (the only square canvas beneath the switch)
/// rather than by position in the tree or painter class, so it survives a
/// repaint or layer-order change.
double _thumbCenterX(WidgetTester tester) {
  final rects = findWiredIn<WiredCanvas>(findWired<WiredSwitch>())
      .evaluate()
      .map((element) {
        final box = element.renderObject! as RenderBox;
        return box.localToGlobal(Offset.zero) & box.size;
      })
      .where((rect) => rect.width == rect.height)
      .toList();

  expect(rects, hasLength(1), reason: 'Expected exactly one square thumb.');

  return rects.single.center.dx;
}

/// Horizontal centre of the whole switch, in global coordinates.
double _switchCenterX(WidgetTester tester) =>
    tester.getRect(findWired<WiredSwitch>()).center.dx;
