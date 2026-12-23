import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  group('WiredIconButton', () {
    testWidgets('renders the requested rough icon', (tester) async {
      final addIcon = roughIconFor('add');

      await pumpWired(tester, WiredIconButton(icon: addIcon, onPressed: () {}));

      expect(
        findWiredIn<WiredIcon>(findWired<WiredIconButton>()),
        findsOneWidget,
      );
      expect(tester.widget<WiredIcon>(findWired<WiredIcon>()).icon, addIcon);
      expectRenders(tester, findWired<WiredIconButton>());
      expectPaints(findWired<WiredIconButton>());
      expectRepaintIsolation(findWired<WiredIconButton>());
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var pressed = false;

      await pumpWired(
        tester,
        WiredIconButton(
          icon: roughIconFor('add'),
          onPressed: () => pressed = true,
        ),
      );

      await tapWired(tester, findWired<WiredIconButton>());

      expect(pressed, isTrue);
    });

    testWidgets('tracks rapid repeated taps', (tester) async {
      var tapCount = 0;

      await pumpWired(
        tester,
        WiredIconButton(
          icon: roughIconFor('add'),
          onPressed: () => tapCount++,
        ),
      );

      for (var i = 0; i < 3; i++) {
        await tapWired(tester, findWired<WiredIconButton>());
      }

      expect(tapCount, 3);
    });

    testWidgets('exposes a labelled button role', (tester) async {
      await pumpWired(
        tester,
        WiredIconButton(
          icon: roughIconFor('settings'),
          onPressed: () {},
          semanticLabel: 'Open settings',
        ),
      );

      expect(findWiredBySemanticsLabel('Open settings'), findsOneWidget);
      expectSemantics(
        tester,
        findWired<WiredIconButton>(),
        label: 'Open settings',
        isButton: true,
        isEnabled: true,
      );
    });

    testWidgets('disabled button ignores taps and reports disabled', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredIconButton(
          icon: roughIconFor('add'),
          onPressed: null,
          semanticLabel: 'Disabled',
        ),
      );

      await tapWired(tester, findWired<WiredIconButton>());

      expect(tester.takeException(), isNull);
      expectSemantics(
        tester,
        findWired<WiredIconButton>(),
        isButton: true,
        isEnabled: false,
        hasTapAction: false,
      );
      expectRenders(tester, findWired<WiredIconButton>());
      expectPaints(findWired<WiredIconButton>());
    });

    testWidgets('onPressed defaults to null', (tester) async {
      final addIcon = roughIconFor('add');
      final button = WiredIconButton(icon: addIcon);

      expect(button.onPressed, isNull);
      expect(button.size, 48.0);
      expect(button.iconColor, isNull);
    });

    testWidgets('renders at its default and custom sizes', (tester) async {
      final addIcon = roughIconFor('add');

      await pumpWired(tester, WiredIconButton(icon: addIcon, onPressed: () {}));
      expect(
        tester.getSize(findWired<WiredIconButton>()),
        const Size(48, 48),
      );

      await pumpWired(
        tester,
        WiredIconButton(icon: addIcon, onPressed: () {}, size: 64),
      );
      expect(
        tester.getSize(findWired<WiredIconButton>()),
        const Size(64, 64),
      );
      expectRenders(tester, findWired<WiredIconButton>());
    });

    testWidgets('a small button still takes taps across 48 pixels', (
      tester,
    ) async {
      var taps = 0;
      await pumpWired(
        tester,
        WiredIconButton(
          icon: roughIconFor('add'),
          size: 32,
          onPressed: () => taps++,
        ),
      );
      // The circle draws 32 wide, centred in a 48-pixel tap target.
      expect(
        tester.getSize(findWired<WiredIconButton>()),
        const Size(48, 48),
      );
      final target = tester.getRect(findWired<WiredIconButton>());
      // A tap in the padding, outside the drawn circle, still counts.
      await tester.tapAt(target.topLeft + const Offset(3, 3));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('passes a custom icon color through to the icon', (
      tester,
    ) async {
      const red = Color(0xFFFF0000);

      await pumpWired(
        tester,
        WiredIconButton(
          icon: roughIconFor('add'),
          onPressed: () {},
          iconColor: red,
        ),
      );

      expect(tester.widget<WiredIcon>(findWired<WiredIcon>()).color, red);
    });

    testWidgets('keeps its hit area in RTL', (tester) async {
      var pressed = false;

      await pumpWiredRtl(
        tester,
        WiredIconButton(
          icon: roughIconFor('add'),
          onPressed: () => pressed = true,
        ),
      );

      expectRenders(
        tester,
        findWired<WiredIconButton>(),
        size: const Size(48, 48),
      );
      expectPaints(findWired<WiredIconButton>());
      await tapWired(tester, findWired<WiredIconButton>());
      expect(pressed, isTrue);
    });

    testWidgets('renders and paints under small and zero constraints', (
      tester,
    ) async {
      final addIcon = roughIconFor('add');

      await pumpWired(
        tester,
        WiredIconButton(icon: addIcon, onPressed: () {}),
        surfaceSize: const Size(24, 24),
      );
      expectRenders(tester, findWired<WiredIconButton>());
      expectPaints(findWired<WiredIconButton>());
      expect(tester.takeException(), isNull);

      await pumpWired(
        tester,
        WiredIconButton(icon: addIcon, onPressed: () {}),
        surfaceSize: Size.zero,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('is unaffected by doubled text scale', (tester) async {
      await pumpWiredScaled(
        tester,
        WiredIconButton(
          icon: roughIconFor('add'),
          onPressed: () {},
        ),
      );

      expect(
        tester.getSize(findWired<WiredIconButton>()),
        const Size(48, 48),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('mirrors Material iconSize and color names', (tester) async {
    await pumpApp(
      tester,
      WiredIconButton(
        icon: roughIconFor('settings'),
        onPressed: null,
        iconSize: 30,
        color: Color(0xFF123456),
      ),
    );

    final wiredIcon = tester.widget<WiredIcon>(find.byType(WiredIcon));
    expect(wiredIcon.size, 30);
    expect(wiredIcon.color, const Color(0xFF123456));
  });

  testWidgets('iconSize defaults to half of size', (tester) async {
    await pumpApp(
      tester,
      WiredIconButton(
        icon: roughIconFor('settings'),
        onPressed: null,
        size: 60,
      ),
    );

    expect(tester.widget<WiredIcon>(find.byType(WiredIcon)).size, 30);
  });

  testWidgets('iconColor is used when color is not set', (tester) async {
    await pumpApp(
      tester,
      WiredIconButton(
        icon: roughIconFor('settings'),
        onPressed: null,
        iconColor: Color(0xFF654321),
      ),
    );

    expect(
      tester.widget<WiredIcon>(find.byType(WiredIcon)).color,
      const Color(0xFF654321),
    );
  });

  group('WiredIconButton variants', () {
    final theme = WiredThemeData();

    /// The wash the hand-drawn circle is filled with, or null for a bare
    /// ring.
    Color? washOf(WidgetTester tester) {
      final canvas = tester.widget<WiredCanvas>(
        findWiredCanvasIn(findWired<WiredIconButton>()),
      );
      if (canvas.fillerType == RoughFilter.noFiller) return null;
      return (canvas.painter as WiredCircleBase).fillColor;
    }

    Color glyphColor(WidgetTester tester) =>
        tester.widget<WiredIcon>(findWired<WiredIcon>()).color!;

    testWidgets('filled washes the circle with the accent', (tester) async {
      await pumpWired(
        tester,
        WiredIconButton.filled(icon: roughIconFor('add'), onPressed: () {}),
        theme: theme,
      );

      expect(washOf(tester), theme.accentColor);
      expect(glyphColor(tester), theme.onAccentColor);
      expectPaints(findWired<WiredIconButton>());
    });

    testWidgets('filledTonal washes the circle with the marker', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredIconButton.filledTonal(
          icon: roughIconFor('add'),
          onPressed: () {},
        ),
        theme: theme,
      );

      expect(washOf(tester), theme.markerColor);
      expect(glyphColor(tester), theme.onMarkerColor);
    });

    testWidgets('standard and outlined are a ring filled with paper', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredIconButton.outlined(icon: roughIconFor('add'), onPressed: () {}),
        theme: theme,
      );
      expect(washOf(tester), theme.fillColor);
      expect(glyphColor(tester), theme.textColor);

      await pumpWired(
        tester,
        WiredIconButton(icon: roughIconFor('add'), onPressed: () {}),
        theme: theme,
      );
      expect(washOf(tester), theme.fillColor);
    });

    testWidgets('fillColor colour-codes the wash', (tester) async {
      await pumpWired(
        tester,
        WiredIconButton.filled(
          icon: roughIconFor('add'),
          fillColor: theme.accentAt(3),
          onPressed: () {},
        ),
        theme: theme,
      );

      expect(washOf(tester), theme.accentAt(3));
      expect(glyphColor(tester), theme.onColor(theme.accentAt(3)));
    });

    testWidgets('toggles its icon, wash, and selected state', (tester) async {
      final semantics = tester.ensureSemantics();
      final heart = roughIconFor('star');
      final filledHeart = roughIconFor('check');
      Widget build({required bool selected}) => WiredIconButton(
        icon: heart,
        selectedIcon: filledHeart,
        isSelected: selected,
        semanticLabel: 'Favourite',
        onPressed: () {},
      );

      await pumpWired(tester, build(selected: false), theme: theme);
      expect(tester.widget<WiredIcon>(findWired<WiredIcon>()).icon, heart);
      expect(washOf(tester), theme.fillColor);
      expectSemantics(
        tester,
        findWired<WiredIconButton>(),
        label: 'Favourite',
        isSelected: false,
      );

      await pumpWired(tester, build(selected: true), theme: theme);
      expect(
        tester.widget<WiredIcon>(findWired<WiredIcon>()).icon,
        filledHeart,
      );
      expect(washOf(tester), theme.markerColor);
      expectSemantics(
        tester,
        findWired<WiredIconButton>(),
        label: 'Favourite',
        isSelected: true,
      );
      semantics.dispose();
    });

    testWidgets('a bare button draws no ring until it is toggled on', (
      tester,
    ) async {
      var taps = 0;
      Widget build({bool? selected}) => WiredIconButton.bare(
        icon: roughIconFor('add'),
        isSelected: selected,
        semanticLabel: 'Add',
        onPressed: () => taps++,
      );
      final canvas = find.descendant(
        of: findWired<WiredIconButton>(),
        matching: find.byType(WiredCanvas),
      );
      Future<int> sky() async =>
          (await screenPixels(tester)).count(theme.pressedColor());
      await pumpWired(tester, build(), theme: theme);
      // Its paper shows only while it is held.
      expect(await sky(), 0);
      final touch = await tester.startGesture(
        tester.getCenter(findWired<WiredIconButton>()),
      );
      await tester.pumpAndSettle();
      expect(await sky(), greaterThan(300));
      await touch.cancel();
      await tester.pumpAndSettle();
      expect(glyphColor(tester), theme.textColor);
      expectSemantics(tester, findWired<WiredIconButton>(), label: 'Add');

      await pumpWired(tester, build(selected: true), theme: theme);
      expect(canvas, findsOneWidget);
      expect(washOf(tester), theme.markerColor);
      expect(taps, 0);
    });

    testWidgets('a bare button takes a tap in the gaps round its drawing', (
      tester,
    ) async {
      var under = 0;
      var over = 0;
      Widget build(VoidCallback? onPressed) => Stack(
        alignment: Alignment.center,
        children: [
          GestureDetector(
            onTap: () => under++,
            child: const ColoredBox(
              color: Color(0xFFFFFFFF),
              child: SizedBox.square(dimension: 200),
            ),
          ),
          WiredIconButton.bare(
            icon: roughIconFor('add'),
            onPressed: onPressed,
          ),
        ],
      );
      await pumpWired(tester, build(() => over++), theme: theme);
      final box = tester.getRect(findWired<WiredIconButton>());
      await tester.tapAt(box.topLeft + const Offset(4, 4));
      expect((under, over), (0, 1));

      // Switched off, it still doesn't hand its taps to what is underneath.
      await pumpWired(tester, build(null), theme: theme);
      await tester.tapAt(box.topLeft + const Offset(4, 4));
      expect((under, over), (0, 1));
    });

    testWidgets('an unselected filled toggle is a ring filled with paper', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredIconButton.filled(
          icon: roughIconFor('add'),
          isSelected: false,
          onPressed: () {},
        ),
        theme: theme,
      );

      expect(washOf(tester), theme.fillColor);
      expect(glyphColor(tester), theme.textColor);
    });

    testWidgets('a disabled filled button has no wash and ignores taps', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredIconButton.filled(icon: roughIconFor('add')),
        theme: theme,
      );

      expect(washOf(tester), isNull);
      expect(glyphColor(tester), theme.disabledTextColor);
      expectSemantics(
        tester,
        findWired<WiredIconButton>(),
        isEnabled: false,
        hasTapAction: false,
      );
    });

    testWidgets('activates from the keyboard', (tester) async {
      var presses = 0;
      await pumpWired(
        tester,
        WiredIconButton.filledTonal(
          icon: roughIconFor('add'),
          autofocus: true,
          onPressed: () => presses++,
        ),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(presses, 2);
    });

    testWidgets('shows its tooltip on long press', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpWired(
        tester,
        WiredIconButton(
          icon: roughIconFor('settings'),
          tooltip: 'Share',
          onPressed: () {},
        ),
      );

      expect(
        tester.getSemantics(findWired<WiredIconButton>()).tooltip,
        'Share',
      );
      await tester.longPress(findWired<WiredIconButton>());
      await tester.pumpAndSettle();
      expect(find.text('Share'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('settles its press ink after a tap', (tester) async {
      await pumpWired(
        tester,
        WiredIconButton.filled(
          icon: roughIconFor('add'),
          inkInteraction: WiredInkInteraction.redraw,
          onPressed: () {},
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(findWired<WiredIconButton>()),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.hasRunningAnimations, isTrue);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('WiredIconButton paper', () {
    testWidgets('an unwashed button lifts off a coloured card', (
      tester,
    ) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        ColoredBox(
          color: WiredPalette.mint,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: WiredIconButton(
              icon: const IconData(0xe800),
              onPressed: () {},
            ),
          ),
        ),
        theme: theme,
      );
      final button = tester.getRect(find.byType(WiredIconButton));
      expect(
        pixels.count(theme.fillColor, within: button),
        greaterThan(button.width * button.height / 5),
      );
    });
  });
}
