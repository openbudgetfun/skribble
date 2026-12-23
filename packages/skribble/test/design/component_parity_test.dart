// Records and checks the component parity fixture in
// `design/component-parity.json`.
//
// Flutter is the reference implementation. This test pumps every reference
// widget and reads the paint properties the widget actually passes (outline
// colour and width, fill style and colour, corner radius, content colour),
// then compares them with the committed fixture. Re-record with:
//
//   UPDATE_COMPONENT_PARITY=1 flutter test test/design/component_parity_test.dart
//
// The Rust and Jaspr parity tests read the same fixture and must match it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

const String _fixtureRelativePath = 'design/component-parity.json';

/// One component recipe, in the shape stored in the fixture.
class _Recipe {
  const _Recipe({
    required this.outline,
    required this.outlineWidth,
    required this.fillStyle,
    required this.fill,
    required this.radius,
    required this.content,
    this.gap,
  });

  final String? outline;
  final double outlineWidth;
  final String fillStyle;
  final String? fill;
  final double radius;
  final String? content;

  /// Only focus rings carry the gap outside the control.
  final double? gap;

  Map<String, Object?> toJson() => {
    'outline': outline,
    'outlineWidth': _number(outlineWidth),
    if (gap != null) 'gap': _number(gap!),
    'fillStyle': fillStyle,
    'fill': fill,
    'radius': _number(radius),
    'content': content,
  };
}

class _KnownDifference {
  const _KnownDifference(
    this.caseName,
    this.property,
    this.current,
    this.reason,
  );

  final String caseName;
  final String property;
  final String current;
  final String reason;
}

/// Differences between Flutter (the fixture's source) and this platform.
///
/// Flutter is the reference, so only the focus-ring geometry boundary is
/// recorded: it is out of scope for the fixture (tone, width, gap, and radius
/// are in), but this test still asserts the crisp rounded-rectangle geometry
/// stays what Rust is compared against.
const List<_KnownDifference> _knownDifferences = [
  _KnownDifference(
    'focus_ring',
    'geometry',
    'crisp rounded rectangle',
    "Flutter's button focus ring is a crisp rounded rectangle while Rust's is hand-drawn; geometry is out of scope (tone, width, gap and radius are in).",
  ),
];

/// Fixture cases Flutter has no widget for, with the reason. Flutter is the
/// reference, so every fixture case is checked here.
const Map<String, String> _unsupported = {};

bool get _updateFixture =>
    const bool.fromEnvironment('UPDATE_COMPONENT_PARITY') ||
    Platform.environment['UPDATE_COMPONENT_PARITY'] == '1';

void main() {
  testWidgets('component recipes match the parity fixture', (tester) async {
    final cases = <String, Map<String, Map<String, Object?>>>{};
    final observedExtras = <String, String>{};

    Future<void> record(
      String name,
      Future<_Recipe> Function(WiredThemeData theme) read,
    ) async {
      final byBrightness = <String, Map<String, Object?>>{};
      for (final brightness in Brightness.values) {
        final theme = WiredThemeData.colorway(
          WiredColorway.sunny,
          brightness: brightness,
        );
        byBrightness[brightness.name] = (await read(theme)).toJson();
      }
      cases[name] = byBrightness;
    }

    await record('card_bare', (theme) async {
      await pumpWired(
        tester,
        const WiredCard(child: Text('Card')),
        theme: theme,
      );
      await _settle(tester);
      return _fromCanvas(
        tester.widget<WiredCanvas>(findWiredCanvas),
        content: _textColor(tester, 'Card'),
      );
    });

    await record('card_washed', (theme) async {
      await pumpWired(
        tester,
        WiredCard(color: theme.accentAt(0), child: const Text('Card')),
        theme: theme,
      );
      await _settle(tester);
      return _fromCanvas(
        tester.widget<WiredCanvas>(findWiredCanvas),
        content: _textColor(tester, 'Card'),
      );
    });

    await record('card_hatched', (theme) async {
      await pumpWired(
        tester,
        WiredCard(
          color: theme.accentAt(0),
          fill: true,
          child: const Text('Card'),
        ),
        theme: theme,
      );
      await _settle(tester);
      return _fromCanvas(
        tester.widget<WiredCanvas>(findWiredCanvas),
        content: _textColor(tester, 'Card'),
      );
    });

    await record('divider', (theme) async {
      await pumpWired(tester, const WiredDivider(), theme: theme);
      await _settle(tester);
      return _fromCanvas(
        tester.widget<WiredCanvas>(findWiredCanvas),
      );
    });

    await record('button_primary', (theme) async {
      await pumpWired(
        tester,
        WiredFilledButton(
          onPressed: () {},
          child: const Text('Save'),
        ),
        theme: theme,
      );
      await _settle(tester);
      return _fromDecoration(
        tester,
        content: _textColor(tester, 'Save'),
      );
    });

    await record('button_outlined', (theme) async {
      await pumpWired(
        tester,
        WiredOutlinedButton(
          onPressed: () {},
          child: const Text('Cancel'),
        ),
        theme: theme,
      );
      await _settle(tester);
      return _fromDecoration(
        tester,
        content: _textColor(tester, 'Cancel'),
      );
    });

    await record('button_disabled', (theme) async {
      await pumpWired(
        tester,
        const WiredFilledButton(
          child: Text('Save'),
        ),
        theme: theme,
      );
      await _settle(tester);
      return _fromDecoration(
        tester,
        content: _textColor(tester, 'Save'),
      );
    });

    await record('input_idle', (theme) async {
      await pumpWired(tester, const WiredInput(), theme: theme);
      await _settle(tester);
      return _fromCanvas(
        tester.widget<WiredCanvas>(findWiredCanvas),
        content: _editableTextColor(tester),
      );
    });

    await record('input_focused', (theme) async {
      await pumpWired(tester, const WiredInput(), theme: theme);
      await _settle(tester);
      await tester.tap(findWired<WiredInput>());
      await _settle(tester);
      final recipe = _fromCanvas(
        // The focus ring round the field has no paper; `focus_ring` covers it.
        tester
            .widgetList<WiredCanvas>(findWiredCanvas)
            .singleWhere((canvas) => canvas.fillerType != RoughFilter.noFiller),
        content: _editableTextColor(tester),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await _settle(tester);
      return recipe;
    });

    await record('input_disabled', (theme) async {
      await pumpWired(
        tester,
        const WiredInput(enabled: false),
        theme: theme,
      );
      await _settle(tester);
      return _fromCanvas(
        tester.widget<WiredCanvas>(findWiredCanvas),
        content: _editableTextColor(tester),
      );
    });

    await record('checkbox_off', (theme) async {
      await pumpWired(
        tester,
        WiredCheckbox(value: false, onChanged: (_) {}),
        theme: theme,
      );
      await _settle(tester);
      return _fromDecoration(tester);
    });

    await record('checkbox_on', (theme) async {
      await pumpWired(
        tester,
        WiredCheckbox(value: true, onChanged: (_) {}),
        theme: theme,
      );
      await _settle(tester);
      return _fromDecoration(
        tester,
        content: _checkboxTickColor(tester),
      );
    });

    await record('checkbox_disabled', (theme) async {
      await pumpWired(
        tester,
        const WiredCheckbox(value: true),
        theme: theme,
      );
      await _settle(tester);
      return _fromDecoration(
        tester,
        content: _checkboxTickColor(tester),
      );
    });

    await record('radio_off', (theme) async {
      await pumpWired(
        tester,
        WiredRadio<int>(
          value: 1,
          groupValue: 0,
          onChanged: (_) {},
        ),
        theme: theme,
      );
      await _settle(tester);
      return _fromCanvas(
        tester.widget<WiredCanvas>(findWiredCanvas),
      );
    });

    await record('radio_on', (theme) async {
      await pumpWired(
        tester,
        WiredRadio<int>(
          value: 1,
          groupValue: 1,
          onChanged: (_) {},
        ),
        theme: theme,
      );
      await _settle(tester);
      final canvases = tester.widgetList<WiredCanvas>(findWiredCanvas).toList();
      return _fromCanvas(
        canvases.first,
        content: (canvases.last.painter as WiredCircleBase).fillColor,
      );
    });

    await record('radio_disabled', (theme) async {
      await pumpWired(
        tester,
        const WiredRadio<int>(value: 1, groupValue: 1),
        theme: theme,
      );
      await _settle(tester);
      final canvases = tester.widgetList<WiredCanvas>(findWiredCanvas).toList();
      return _fromCanvas(
        canvases.first,
        content: (canvases.last.painter as WiredCircleBase).fillColor,
      );
    });

    await record('switch_off', (theme) async {
      await pumpWired(
        tester,
        WiredSwitch(value: false, onChanged: (_) {}),
        theme: theme,
      );
      await _settle(tester);
      return _switchRecipe(tester);
    });

    await record('switch_on', (theme) async {
      await pumpWired(
        tester,
        WiredSwitch(value: true, onChanged: (_) {}),
        theme: theme,
      );
      await _settle(tester);
      return _switchRecipe(tester);
    });

    await record('switch_disabled', (theme) async {
      await pumpWired(
        tester,
        const WiredSwitch(value: true),
        theme: theme,
      );
      await _settle(tester);
      return _switchRecipe(tester);
    });

    await record('progress', (theme) async {
      await pumpWired(
        tester,
        const WiredProgress(value: 0.5),
        theme: theme,
      );
      await _settle(tester);
      final canvases = tester
          .widgetList<WiredCanvas>(findWiredCanvas)
          .where((canvas) => canvas.painter is WiredRoundedRectangleBase)
          .toList();
      // The ink over the fill, then the fill itself. A sheet of paper lies
      // under them both.
      final track = canvases.firstWhere(
        (canvas) => canvas.fillerType == RoughFilter.noFiller,
      );
      final marker = canvases.firstWhere(
        (canvas) =>
            canvas.fillerType == RoughFilter.solidFiller &&
            (canvas.painter as WiredRoundedRectangleBase).fillColor !=
                theme.fillColor,
      );
      final trackPainter = track.painter as WiredRoundedRectangleBase;
      final markerPainter = marker.painter as WiredRoundedRectangleBase;
      final fillStyle = _fillStyleOfFilter(marker.fillerType);
      return _Recipe(
        outline: _hex(trackPainter.borderColor),
        outlineWidth: trackPainter.strokeWidth,
        fillStyle: fillStyle,
        fill: fillStyle == 'none' ? null : _hex(markerPainter.fillColor),
        radius: trackPainter.borderRadius.topLeft.x,
        content: null,
      );
    });

    await record('highlight_underline', (theme) async {
      await pumpWired(
        tester,
        const WiredHighlight(
          style: WiredHighlightStyle.underline,
          animate: false,
          child: Text('mark'),
        ),
        theme: theme,
      );
      await _settle(tester);
      return _highlightRecipe(tester);
    });

    await record('highlight_marker', (theme) async {
      await pumpWired(
        tester,
        const WiredHighlight(
          style: WiredHighlightStyle.marker,
          animate: false,
          child: Text('mark'),
        ),
        theme: theme,
      );
      await _settle(tester);
      return _highlightRecipe(tester);
    });

    await record('focus_ring', (theme) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await pumpWired(
        tester,
        WiredFilledButton(
          onPressed: () {},
          child: const Text('Focus'),
        ),
        theme: theme,
      );
      await _settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final paintFinder = find.descendant(
        of: findWired<WiredFilledButton>(),
        matching: find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.foregroundPainter != null,
        ),
      );
      expect(paintFinder, findsOneWidget);
      final customPaint = tester.widget<CustomPaint>(paintFinder);
      final size = tester.getSize(paintFinder);
      final canvas = TestRecordingCanvas();
      customPaint.foregroundPainter!.paint(canvas, size);
      final draw = canvas.invocations
          .where((call) => call.invocation.memberName == #drawRRect)
          .single;
      observedExtras['focus_ring.geometry'] = 'crisp rounded rectangle';
      final rrect = draw.invocation.positionalArguments[0] as RRect;
      final paint = draw.invocation.positionalArguments[1] as Paint;
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      return _Recipe(
        outline: _hex(paint.color),
        outlineWidth: paint.strokeWidth,
        fillStyle: 'none',
        fill: null,
        radius: rrect.tlRadiusX,
        content: null,
        gap: -rrect.outerRect.left,
      );
    });

    final colorways = <String, Map<String, Map<String, Object?>>>{};
    for (final colorway in [
      WiredColorway.sunny,
      WiredColorway.berry,
      WiredColorway.quiet,
    ]) {
      final byBrightness = <String, Map<String, Object?>>{};
      for (final brightness in Brightness.values) {
        final theme = WiredThemeData.colorway(
          colorway,
          brightness: brightness,
        );
        byBrightness[brightness.name] = {
          'tintAt': [
            for (var index = 0; index < 6; index++) _hex(theme.tintAt(index)),
          ],
          'mix': {
            'accentIntoFill30': _hex(
              WiredPalette.mix(theme.accentColor, theme.fillColor, 0.3),
            ),
            'markerIntoFill46': _hex(
              WiredPalette.mix(theme.markerColor, theme.fillColor, 0.46),
            ),
            'activeIntoFill70': _hex(
              WiredPalette.mix(theme.activeColor, theme.fillColor, 0.7),
            ),
            'wash0IntoFill85': _hex(
              WiredPalette.mix(theme.accentAt(0), theme.fillColor, 0.85),
            ),
          },
          'onColor': {
            'marker': _hex(theme.onColor(theme.markerColor)),
            'accent': _hex(theme.onColor(theme.accentColor)),
            'active': _hex(theme.onColor(theme.activeColor)),
            for (var index = 0; index < 6; index++)
              'wash$index': _hex(theme.onColor(theme.accentAt(index))),
          },
        };
      }
      colorways[colorway.name] = byBrightness;
    }

    final recorded = <String, Object?>{
      'cases': _sorted(cases),
      'colorways': _sorted(colorways),
    };
    final file = File(_fixturePath());

    if (_updateFixture) {
      file.writeAsStringSync(_encodeFixture(recorded));
      return;
    }

    expect(
      file.existsSync(),
      isTrue,
      reason:
          'Missing ${file.path}. Record it with '
          'UPDATE_COMPONENT_PARITY=1 flutter test '
          'test/design/component_parity_test.dart',
    );
    final expected =
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final failures = _compare(expected, recorded);
    final fixtureCases = (expected['cases'] as Map<String, dynamic>).keys
        .toSet();
    final colorwayCases = <String>{
      for (final entry
          in (expected['colorways'] as Map<String, dynamic>).entries)
        for (final mode in (entry.value as Map<String, dynamic>).keys)
          '${entry.key}.$mode',
    };
    final allowedCases = {...fixtureCases, ...colorwayCases};
    final checkedCases = cases.keys.toSet();
    expect(
      checkedCases.difference(allowedCases),
      isEmpty,
      reason: 'Checked cases missing from the fixture',
    );

    // Known differences must name real cases, still carry the documented
    // current value, and fail once the platform matches Flutter.
    for (final difference in _knownDifferences) {
      expect(
        allowedCases,
        contains(difference.caseName),
        reason: 'Known difference names unknown case "${difference.caseName}"',
      );
      expect(
        checkedCases,
        contains(difference.caseName),
        reason:
            'Known difference names unchecked case "${difference.caseName}"',
      );
      final key = '${difference.caseName}.${difference.property}';
      expect(
        observedExtras,
        contains(key),
        reason: 'Known difference $key was never observed',
      );
      expect(
        observedExtras[key],
        difference.current,
        reason:
            'Known difference $key changed: Flutter is '
            '"${observedExtras[key]}", documented as "${difference.current}" '
            '(${difference.reason})',
      );
    }
    for (final caseName in _unsupported.keys) {
      expect(
        fixtureCases,
        contains(caseName),
        reason: 'Unsupported entry names unknown case "$caseName"',
      );
      expect(
        checkedCases,
        isNot(contains(caseName)),
        reason: 'Case "$caseName" is both checked and unsupported',
      );
    }
    final accounted = <String>{
      ...checkedCases.where(fixtureCases.contains),
      ..._knownDifferences
          .map((difference) => difference.caseName)
          .where(fixtureCases.contains),
      ..._unsupported.keys,
    };
    final missing = fixtureCases.difference(accounted).toList()..sort();
    expect(
      missing,
      isEmpty,
      reason:
          'Fixture cases not accounted for as checked, known difference, or '
          'unsupported: ${missing.join(', ')}',
    );

    expect(
      failures,
      isEmpty,
      reason:
          'design/component-parity.json is out of date with Flutter.\n'
          '${failures.join('\n')}\n'
          'If this change is intended, re-record with '
          'UPDATE_COMPONENT_PARITY=1 flutter test '
          'test/design/component_parity_test.dart, then update the other '
          'platforms until their parity tests pass.',
    );
  });
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

_Recipe _fromCanvas(
  WiredCanvas canvas, {
  Color? content,
}) {
  final painter = canvas.painter;
  final String? outline;
  final double outlineWidth;
  final double radius;
  if (painter is WiredRoundedRectangleBase) {
    outline = _hex(painter.borderColor);
    outlineWidth = painter.strokeWidth;
    radius = painter.borderRadius.topLeft.x;
  } else if (painter is WiredLineBase) {
    outline = _hex(painter.borderColor);
    outlineWidth = painter.strokeWidth;
    radius = 0;
  } else if (painter is WiredRectangleBase) {
    outline = _hex(painter.borderColor);
    outlineWidth = painter.strokeWidth;
    radius = 0;
  } else if (painter is WiredCircleBase) {
    outline = _hex(painter.borderColor);
    outlineWidth = painter.strokeWidth;
    radius = 0;
  } else {
    throw StateError('Unsupported painter ${painter.runtimeType}');
  }
  final fillStyle = _fillStyleOfFilter(canvas.fillerType);
  final fillColor = switch (painter) {
    WiredRoundedRectangleBase(:final fillColor) => fillColor,
    WiredRectangleBase(:final fillColor) => fillColor,
    WiredCircleBase(:final fillColor) => fillColor,
    _ => null,
  };
  return _Recipe(
    outline: outline,
    outlineWidth: outlineWidth,
    fillStyle: fillStyle,
    fill: fillStyle == 'none' ? null : _hex(fillColor!),
    radius: radius,
    content: content == null ? null : _hex(content),
  );
}

_Recipe _fromDecoration(WidgetTester tester, {Color? content}) {
  final decorated = tester
      .widgetList<DecoratedBox>(
        find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox && widget.decoration is RoughBoxDecoration,
        ),
      )
      .single;
  final decoration = decorated.decoration as RoughBoxDecoration;
  final String fillStyle;
  final String? fill;
  if (decoration.color != null) {
    fillStyle = 'solid';
    fill = _hex(decoration.color!);
  } else if (decoration.filler != null && decoration.filler is! NoFiller) {
    fillStyle = _fillStyleOfFiller(decoration.filler!);
    fill = _hex(decoration.fillStyle!.color!);
  } else {
    fillStyle = 'none';
    fill = null;
  }
  return _Recipe(
    outline: decoration.borderStyle?.color == null
        ? null
        : _hex(decoration.borderStyle!.color!),
    outlineWidth: decoration.borderStyle?.width ?? 0,
    fillStyle: fillStyle,
    fill: fill,
    radius: decoration.borderRadius?.topLeft.x ?? 0,
    content: content == null ? null : _hex(content),
  );
}

_Recipe _switchRecipe(WidgetTester tester) {
  final canvases = tester.widgetList<WiredCanvas>(findWiredCanvas).toList();
  final track = canvases.singleWhere(
    (canvas) => canvas.painter is WiredRoundedRectangleBase,
  );
  final knob = canvases.singleWhere(
    (canvas) => canvas.painter is WiredCircleBase,
  );
  return _fromCanvas(
    track,
    content: (knob.painter as WiredCircleBase).fillColor,
  );
}

_Recipe _highlightRecipe(WidgetTester tester) {
  final style = tester
      .widget<WiredHighlight>(findWired<WiredHighlight>())
      .style;
  final paintFinder = find.descendant(
    of: findWired<WiredHighlight>(),
    matching: find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter != null,
    ),
  );
  final customPaint = tester.widget<CustomPaint>(paintFinder);
  final size = tester.getSize(paintFinder);
  final canvas = TestRecordingCanvas();
  customPaint.painter!.paint(canvas, size);
  final draws = canvas.invocations
      .where((call) => call.invocation.memberName == #drawPath)
      .toList();
  expect(draws, isNotEmpty);
  final paint = draws.first.invocation.positionalArguments[1] as Paint;
  final content = _textColor(tester, 'mark');
  if (style == WiredHighlightStyle.marker) {
    return _Recipe(
      outline: null,
      outlineWidth: 0,
      fillStyle: 'solid',
      fill: _hex(paint.color.withValues(alpha: 1)),
      radius: 0,
      content: _hex(content),
    );
  }
  return _Recipe(
    outline: _hex(paint.color),
    outlineWidth: paint.strokeWidth,
    fillStyle: 'none',
    fill: null,
    radius: 0,
    content: _hex(content),
  );
}

Color _textColor(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final color = paragraph.text.style?.color;
  if (color == null) {
    throw StateError('No text colour for "$text"');
  }
  return color;
}

Color _editableTextColor(WidgetTester tester) {
  final editable = tester.widget<EditableText>(find.byType(EditableText));
  final color = editable.style.color;
  if (color == null) {
    throw StateError('No editable text colour');
  }
  return color;
}

Color? _checkboxTickColor(WidgetTester tester) {
  final paints = find.descendant(
    of: findWired<WiredCheckbox>(),
    matching: find.byType(CustomPaint),
  );
  for (final element in paints.evaluate()) {
    final customPaint = element.widget as CustomPaint;
    final painter = customPaint.painter;
    if (painter == null) continue;
    if (element.findAncestorWidgetOfExactType<WiredCanvas>() != null) {
      continue;
    }
    final canvas = TestRecordingCanvas();
    painter.paint(canvas, const Size(27, 27));
    for (final call in canvas.invocations.reversed) {
      if (call.invocation.memberName != #drawPath) continue;
      final paint = call.invocation.positionalArguments[1] as Paint;
      if (paint.style == PaintingStyle.stroke) return paint.color;
    }
  }
  return null;
}

String _fillStyleOfFilter(RoughFilter filter) => switch (filter) {
  RoughFilter.noFiller => 'none',
  RoughFilter.solidFiller => 'solid',
  RoughFilter.hachureFiller => 'hachure',
  _ => throw StateError('Unsupported filler $filter'),
};

String _fillStyleOfFiller(Filler filler) => switch (filler) {
  SolidFiller() => 'solid',
  HachureFiller() => 'hachure',
  NoFiller() => 'none',
  _ => throw StateError('Unsupported filler ${filler.runtimeType}'),
};

String _hex(Color color) {
  final argb = color.toARGB32();
  final rgb = (argb & 0xffffff).toRadixString(16).padLeft(6, '0');
  final alpha = (argb >> 24) & 0xff;
  return alpha == 0xff
      ? '#$rgb'
      : '#$rgb${alpha.toRadixString(16).padLeft(2, '0')}';
}

Object _number(double value) =>
    value == value.roundToDouble() ? value.toInt() : value;

String _fixturePath() => '${_repoRoot().path}/$_fixtureRelativePath';

Directory _repoRoot() {
  var dir = Directory.current.absolute;
  while (true) {
    if (File('${dir.path}/design/tokens.json').existsSync()) return dir;
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }
  throw StateError(
    'Could not find the repository root (design/tokens.json) from '
    '${Directory.current.path}.',
  );
}

Map<String, T> _sorted<T>(Map<String, T> values) {
  final keys = values.keys.toList()..sort();
  return {for (final key in keys) key: values[key] as T};
}

String _encodeFixture(Object? value) =>
    '${const JsonEncoder.withIndent('  ').convert(value)}\n';

List<String> _compare(
  Map<String, dynamic> expected,
  Map<String, Object?> recorded,
) {
  final failures = <String>[];
  void compareMaps(
    Map<String, dynamic> want,
    Map<String, dynamic> got,
    String path,
  ) {
    final keys = {...want.keys, ...got.keys}.toList()..sort();
    for (final key in keys) {
      final next = path.isEmpty ? key : '$path.$key';
      final a = want[key];
      final b = got[key];
      if (a is Map<String, dynamic> && b is Map) {
        compareMaps(a, b.cast<String, dynamic>(), next);
      } else if (a is Map && b is Map) {
        compareMaps(
          a.cast<String, dynamic>(),
          b.cast<String, dynamic>(),
          next,
        );
      } else if (jsonEncode(a) != jsonEncode(b)) {
        failures.add(
          '$next: fixture ${jsonEncode(a)} != Flutter ${jsonEncode(b)}',
        );
      }
    }
  }

  final expectedCases = expected['cases'] as Map<String, dynamic>;
  final recordedCases = (recorded['cases']! as Map).cast<String, dynamic>();
  compareMaps(expectedCases, recordedCases, 'cases');
  final expectedColorways = expected['colorways'] as Map<String, dynamic>;
  final recordedColorways = (recorded['colorways']! as Map)
      .cast<String, dynamic>();
  compareMaps(expectedColorways, recordedColorways, 'colorways');
  return failures;
}
