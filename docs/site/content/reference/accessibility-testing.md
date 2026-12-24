---
title: Accessibility testing
description: Guide for testing skribble widgets with screen readers and accessibility tools.
---

# Accessibility testing

This guide covers how to test skribble widgets for accessibility, including screen reader testing, semantic tree inspection, and keyboard navigation.

## Overview

Many Wired widgets currently expose accessibility semantics because the Material or Cupertino widget they wrap provides them, not because they render their own. An explicit `Semantics` construction appears in 45 of 112 widget files today. Accessibility is therefore **per-widget work with a verification step**, not a library-wide guarantee: as each widget is [rewritten onto `flutter/widgets`](/core/architecture#rewrite-order), the semantics supplied by the removed wrapper must be replaced and re-tested.

Use this guide to inspect a widget's semantics, label interactive controls, and check both the migrated widget and its states (enabled, disabled, selected, error) with a screen reader.

In widget tests, assert semantics with `expectSemantics()` from `test/helpers/` so failures read as behavioural claims (`isButton: true`, `isEnabled: false`, `isChecked: true`, `hasTapAction: true`) and name the Skribble widget rather than the Material control underneath. See `test/helpers/README.md` for the helper table and the migration pattern.

## Testing Tools

### 1. Flutter Accessibility Inspector

Flutter DevTools includes an accessibility inspector that shows the semantic tree:

```bash
# Run your app with DevTools
flutter run --debug

# Open DevTools in browser
# Navigate to "Inspector" tab → "Accessibility" section
```

### 2. Screen Readers

#### iOS (VoiceOver)

- **Enable**: Settings → Accessibility → VoiceOver
- **Test**: Swipe left/right to navigate, double-tap to activate
- **Verify**: Widget labels, states, and actions are announced correctly

#### Android (TalkBack)

- **Enable**: Settings → Accessibility → TalkBack
- **Test**: Swipe left/right to navigate, double-tap to activate
- **Verify**: Widget labels, states, and actions are announced correctly

#### Web (Screen Readers)

- **macOS**: VoiceOver (Cmd + F5)
- **Windows**: NVDA or JAWS
- **Linux**: Orca

### 3. Flutter Semantics Debugger

Use the `SemanticsDebugger` widget to visualize semantics:

```dart
// Static example: test
import 'package:flutter/material.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SemanticsDebugger(
      child: MaterialApp(
        home: MyHomePage(),
      ),
    );
  }
}
```

## Testing Checklist

### Interactive Widgets

For each interactive widget, verify:

- [ ] **Label**: Widget has a descriptive label
- [ ] **State**: Current state is announced (checked, selected, expanded, etc.)
- [ ] **Action**: Available actions are announced (tap, swipe, etc.)
- [ ] **Value**: Current value is announced (for sliders, inputs, etc.)

### Example Test Cases

#### WiredCheckbox

```dart
// Static example: test
testWidgets('checkbox has correct semantics', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: WiredCheckbox(
          value: true,
          onChanged: (_) {},
          semanticLabel: 'Accept terms',
        ),
      ),
    ),
  );

  final semantics = tester.getSemantics(find.byType(WiredCheckbox));
  expect(semantics.label, 'Accept terms');
  expect(semantics.hasFlag(SemanticsFlag.isChecked), isTrue);
});
```

#### WiredSlider

```dart
// Static example: test
testWidgets('slider has correct semantics', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: WiredSlider(
          value: 0.5,
          onChanged: (_) => true,
          semanticLabel: 'Volume',
        ),
      ),
    ),
  );

  final semantics = tester.getSemantics(find.byType(WiredSlider));
  expect(semantics.label, 'Volume');
  expect(semantics.value, '0.5');
});
```

#### WiredInput

```dart
// Static example: test
testWidgets('input has correct semantics', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: WiredInput(
          labelText: 'Email',
          semanticLabel: 'Email address',
        ),
      ),
    ),
  );

  final semantics = tester.getSemantics(find.byType(WiredInput));
  expect(semantics.label, 'Email address');
  expect(semantics.hasFlag(SemanticsFlag.isTextField), isTrue);
});
```

## Common Issues

### Missing Labels

If a widget doesn't have a label:

```dart
// Static example: test
// Bad - no label
WiredButton(
  onPressed: () {},
  child: Icon(Icons.save),
)

// Good - with label
WiredButton(
  onPressed: () {},
  semanticLabel: 'Save document',
  child: Icon(Icons.save),
)
```

### Missing State Announcements

If state changes aren't announced:

```dart
// Static example: test
// Bad - state not announced
WiredCheckbox(
  value: true,
  onChanged: (_) {},
)

// Good - state announced
WiredCheckbox(
  value: true,
  onChanged: (_) {},
  semanticLabel: 'Accept terms and conditions',
)
```

### Missing Action Announcements

If actions aren't announced:

```dart
// Static example: test
// Bad - action not clear
WiredIconButton(
  icon: Icons.delete,
  onPressed: () {},
)

// Good - action clear
WiredIconButton(
  icon: Icons.delete,
  onPressed: () {},
  semanticLabel: 'Delete item',
)
```

## Automated Testing

### Flutter's guidelines

Flutter's test package has [ready-made checks](https://docs.flutter.dev/ui/accessibility/accessibility-testing) for a whole screen. Two of them find the most common faults, a control with no name and one too small for a finger:

```dart
// Static example: test
testWidgets('every control says its name and fits a finger', (tester) async {
  final semantics = tester.ensureSemantics();
  await tester.pumpWidget(const GardenApp());

  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  semantics.dispose();
});
```

skribble's switches, checkboxes, radios, sliders, and icon buttons have no words of their own, so they need a `semanticLabel` or a `tooltip` to pass. When the words stand beside the control, give it those words and wrap the visible ones in `ExcludeSemantics`, or use a list tile, such as `WiredSwitchListTile`, which joins the two for you.

A month of days on a phone is the exception: seven columns leave each day about 38 pixels wide.

### Semantic Tests

Create semantic tests for all widgets:

```dart
// Static example: test
testWidgets('all interactive widgets have semantics', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            WiredButton(
              onPressed: () {},
              semanticLabel: 'Test button',
              child: Text('Click'),
            ),
            WiredCheckbox(
              value: false,
              onChanged: (_) {},
              semanticLabel: 'Test checkbox',
            ),
            WiredSlider(
              value: 0.5,
              onChanged: (_) => true,
              semanticLabel: 'Test slider',
            ),
          ],
        ),
      ),
    ),
  );

  // Verify all widgets have semantics
  expect(
    tester.getSemantics(find.byType(WiredButton)).label,
    'Test button',
  );
  expect(
    tester.getSemantics(find.byType(WiredCheckbox)).label,
    'Test checkbox',
  );
  expect(
    tester.getSemantics(find.byType(WiredSlider)).label,
    'Test slider',
  );
});
```

### Integration Tests

Run accessibility tests in CI:

```yaml
# .github/workflows/accessibility.yml
name: Accessibility Tests
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter test test/accessibility/
```

## Best Practices

1. **Always provide semantic labels** for interactive widgets
2. **Test with real screen readers** periodically
3. **Use the Semantics debugger** during development
4. **Include accessibility tests** in your test suite
5. **Follow Flutter's accessibility guidelines** for custom widgets

## Resources

- [Flutter Accessibility Guide](https://docs.flutter.dev/accessibility-and-localization/accessibility)
- [Semantics Widget Documentation](https://api.flutter.dev/flutter/widgets/Semantics-class.html)
- [Flutter Accessibility Checklist](https://docs.flutter.dev/accessibility-and-localization/accessibility)
