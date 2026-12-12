import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_storybook/app.dart';
import 'package:skribble_storybook/widgets/roughness_picker.dart';

import '../support/skribble_fonts.dart';

void main() {
  setUpAll(loadSkribbleFonts);
  final toggle = find.byKey(const ValueKey('appearance-toggle'));
  final picker = find.byType(WiredRoughnessPicker);

  testWidgets('the phone bar keeps paper one tap away and remembers choices', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SkribbleStorybookApp());
    await tester.pumpAndSettle();
    final night = find.byKey(const ValueKey('paper-Night'));
    final day = find.byKey(const ValueKey('paper-Day'));
    expect(tester.getSize(picker).height, lessThanOrEqualTo(80));
    expect(
      find.descendant(of: picker, matching: find.byType(Scrollable)),
      findsNothing,
    );
    expect(find.text('Ink style'), findsNothing);
    for (final control in [toggle, day, night]) {
      expect(control.hitTestable(), findsOneWidget);
      final size = tester.getSize(control);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    expect(
      tester.getSemantics(toggle),
      isSemantics(
        label: 'Ink and typeface',
        value: 'Playful · Sketch',
        isButton: true,
        hasTapAction: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );
    await tester.tap(night);
    await tester.pumpAndSettle();
    expect(tester.widget<WiredChoiceChip>(night).selected, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(toggle), isSemantics(isExpanded: true));
    for (final family in WiredFont.values) {
      expect(
        find.byKey(ValueKey('font-${family.name}')).hitTestable(),
        findsOneWidget,
      );
    }
    await tester.tap(find.text('Gentle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mono'));
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('Gentle · Mono'), findsOneWidget);
    await tester.tap(day);
    await tester.pumpAndSettle();
    expect(tester.widget<WiredChoiceChip>(day).selected, isTrue);
    expect(
      tester.widget<WiredRoughnessPicker>(picker).value,
      WiredRoughness.gentle,
    );
    expect(tester.widget<WiredRoughnessPicker>(picker).font, WiredFont.mono);
  });

  testWidgets('wide screens expose all groups without a disclosure', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SkribbleStorybookApp());
    await tester.pumpAndSettle();
    expect(toggle, findsNothing);
    for (final label in ['Ink style', 'Typeface', 'Paper']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      find
          .descendant(of: picker, matching: find.byType(WiredChoiceChip))
          .hitTestable(),
      findsNWidgets(11),
    );
  });

  testWidgets('keyboard activation toggles the disclosure in RTL', (
    tester,
  ) async {
    await tester.pumpWidget(
      WiredMaterialApp(
        wiredTheme: WiredThemeData(),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: WiredRoughnessPicker(
              value: WiredRoughness.playful,
              onChanged: (_) {},
              onFontChanged: (_) {},
              onNightChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Typeface'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Typeface'), findsNothing);
  });

  testWidgets('app toolbar stays named and themed alongside route semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(const SkribbleStorybookApp());
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byKey(const ValueKey('roughness-playful'))),
        matchesSemantics(
          label: 'Playful',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          // Chips are keyboard-focusable and report their enabled state.
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(
        DefaultTextStyle.of(tester.element(find.text('Ink style')))
            .style
            .fontFamily,
        'packages/skribble_font_noto_sketch/SkribbleNotoSketch',
      );
      await tester.tap(find.text('Expressive'));
      await tester.pumpAndSettle();
      expect(
        DefaultTextStyle.of(tester.element(find.text('Ink style')))
            .style
            .fontFamily,
        // Noto Sketch is a fixed level: the ink changes, the lettering stays.
        'packages/skribble_font_noto_sketch/SkribbleNotoSketch',
      );
      expect(tester.takeException(), isNull);
    } finally {
      handle.dispose();
    }
  });

  Future<void> pump(
    WidgetTester tester, {
    WiredRoughness value = WiredRoughness.expressive,
    ValueChanged<WiredRoughness>? onChanged,
  }) => tester.pumpWidget(
    WiredMaterialApp(
      wiredTheme: WiredThemeData(roughnessLevel: value),
      home: Center(
        child: WiredRoughnessPicker(
          value: value,
          onChanged: onChanged ?? (_) {},
        ),
      ),
    ),
  );
  testWidgets('shows the three level names', (tester) async {
    await pump(tester);
    for (final label in ['Gentle', 'Playful', 'Expressive']) {
      expect(find.text(label), findsOneWidget);
    }
  });
  testWidgets('reports the selected level', (tester) async {
    WiredRoughness? selected;
    await pump(tester, onChanged: (value) => selected = value);
    await tester.tap(find.text('Gentle'));
    expect(selected, WiredRoughness.gentle);
  });
  testWidgets('follows external selection changes', (tester) async {
    await pump(tester, value: WiredRoughness.gentle);
    expect(
      tester
          .widget<WiredChoiceChip>(
            find.byKey(const ValueKey('roughness-gentle')),
          )
          .selected,
      isTrue,
    );
    await pump(tester, value: WiredRoughness.playful);
    expect(
      tester
          .widget<WiredChoiceChip>(
            find.byKey(const ValueKey('roughness-gentle')),
          )
          .selected,
      isFalse,
    );
    expect(
      tester
          .widget<WiredChoiceChip>(
            find.byKey(const ValueKey('roughness-playful')),
          )
          .selected,
      isTrue,
    );
  });
  testWidgets('wraps at 320 pixels without overflowing', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pump(tester);
    expect(tester.takeException(), isNull);
    for (final label in ['Gentle', 'Playful', 'Expressive']) {
      expect(tester.getRect(find.text(label)).right, lessThanOrEqualTo(320));
    }
  });
  testWidgets('keeps labels visible with larger text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Expressive'), findsOneWidget);
  });
  testWidgets('exposes the active choice to accessibility', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await pump(tester, value: WiredRoughness.gentle);
      expect(
        tester.getSemantics(find.byKey(const ValueKey('roughness-gentle'))),
        matchesSemantics(
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasTapAction: true,
          // Chips are keyboard-focusable and report their enabled state.
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          label: 'Gentle',
        ),
      );
    } finally {
      handle.dispose();
    }
  });
  testWidgets('rapid choices report each requested level', (tester) async {
    final values = <WiredRoughness>[];
    await pump(tester, onChanged: values.add);
    for (final label in ['Gentle', 'Playful', 'Expressive', 'Gentle']) {
      await tester.tap(find.text(label));
    }

    expect(values, [
      WiredRoughness.gentle,
      WiredRoughness.playful,
      WiredRoughness.expressive,
      WiredRoughness.gentle,
    ]);
  });
}
