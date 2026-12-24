---
title: Quick start
description: Build, run, and test a minimal Flutter app with SkribbleApp and a handful of hand-drawn widgets.
order: 2
---

# Quick start

This page walks you through a minimal skribble app. By the end you will have a running Flutter app with a hand-drawn app bar, button, text input, and checkbox -- all styled by a single `WiredThemeData` -- and a widget test for it.

## Create the app

Start from any Flutter app. To make a new one and add skribble with its default hand-drawn typeface:

```bash
flutter create --empty my_sketchy_app
cd my_sketchy_app
flutter pub add skribble
```

[Installation](/getting-started/installation) covers the requirements, other typefaces, and optional packages.

## Minimal app

Replace the contents of `lib/main.dart` with:

<!-- {=docsMinimalAppSection} -->

```dart
// Static example: setup
import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

void main() {
  var pages = 3;
  runApp(
    SkribbleApp(
      title: 'My notebook',
      darkWiredTheme: WiredThemeData.cuddly(brightness: Brightness.dark),
      builder: (context, child) => WiredMaterialTheme(child: child!),
      home: WiredScaffold(
        appBar: const WiredAppBar(title: Text('My notebook')),
        body: StatefulBuilder(
          builder: (context, update) => Center(
            child: SizedBox(
              width: 560,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // A spring day, or a moonlit night in the dark theme.
                  const WiredMeadow(
                    trees: 2,
                    child: Text(
                      'Hello, spring!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      WiredFilledButton(
                        inkInteraction: WiredInkInteraction.redraw,
                        onPressed: () => update(() => pages++),
                        child: const Text('Add a page'),
                      ),
                      WiredTextButton(
                        onPressed: pages == 0
                            ? null
                            : () => update(() => pages--),
                        child: const Text('Undo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (var page = 1; page <= pages; page++)
                        WiredEntrance(
                          child: WiredCard(
                            height: null,
                            // The next colour of the theme.
                            color: WiredTheme.of(context).accentAt(page),
                            child: SizedBox(
                              width: 80,
                              height: 64,
                              child: Center(child: Text('Page $page')),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
```

<!-- {/docsMinimalAppSection} -->

<!-- {=docsNotebookStart|replace:"https://openbudgetfun.github.io/skribble/guides/":"/guides/"} -->

## Design your first screen

Notebook is built in. Start with `SkribbleApp`, keep plain skribble Noto for reading and choose one action that moves the task forward. In a note editor, **Save note** gets a `WiredFilledButton`. Put **Cancel** in a `WiredTextButton` and give **Preview** a `WiredOutlinedButton` if it needs a visible boundary.

Let each widget choose its pen. A 1 px card groups the fields, a 1.5 px outline invites input and a 2 px stroke shows focus. To change the palette, pass the same `WiredColorway` to the light and dark themes. An explicit `borderColor` requests uniform borders. Set `softenBorders: true` alongside it to keep the three widths.

See [Notebook patterns for forms, lists and multi-step tasks](/guides/vivid-design#choose-a-pattern) for examples you can use in your app.

<!-- {/docsNotebookStart} -->

Run `flutter run`. Tap **Add a page** a few times: each page springs in with the next colour of the theme. **Undo** takes the last one away, and is switched off when none are left. Set the device to dark mode, and the meadow turns to moonlight.

`SkribbleApp` is the recommended app shell for new apps. Keeping an existing `MaterialApp` is covered [below](#already-using-materialapp).

## How SkribbleApp works

`SkribbleApp` is an app shell built on Flutter's widgets-layer `WidgetsApp`. It does three things automatically:

1. **Installs the Wired theme** -- it places a `WiredThemeScope` at the top of the tree so every descendant Wired widget can call `WiredTheme.of(context)` to read theme values (border color, fill color, stroke width, roughness, text colors).

2. **Stays Material-free** -- nothing above your `home` widget imports Material or Cupertino, so a skribble app is a genuine peer of a Material or Cupertino app instead of a skin over one. `WiredScaffold` and `WiredAppBar` replace their Material counterparts.

3. **Localizes sensibly** -- it installs a widgets-only localization delegate that resolves left-to-right and right-to-left text direction. Add `flutter_localizations` delegates if you need translated Material or Cupertino strings; see [App shell](../core/app-shell#localization).

The `builder` line is the one piece of Material the minimal app still carries. Several Wired widgets, `WiredInput` among them, wrap a Material control while skribble rewrites them on `flutter/widgets`, and those controls need a Material theme and localizations above them. `WiredMaterialTheme` supplies both from your Wired theme without a `MaterialApp`, and your own code still imports only `package:flutter/widgets.dart`. Leave it out and a screen with a text field fails with `No MaterialLocalizations found`.

The app supports multiple theme variants. In this fragment, `lightTheme`, `darkTheme`, `highContrastTheme`, and `hcDarkTheme` stand for `WiredThemeData` values you define, and `MyHomePage` for your own page widget ([Theming](/getting-started/theming) builds a complete example):

```dart
// Static example: setup
SkribbleApp(
  wiredTheme: lightTheme,                      // optional -- light mode
  darkWiredTheme: darkTheme,                    // optional -- dark mode
  highContrastWiredTheme: highContrastTheme,    // optional -- accessibility
  highContrastDarkWiredTheme: hcDarkTheme,      // optional -- accessibility + dark
  themeMode: SkribbleThemeMode.system,          // follows platform brightness
  home: MyHomePage(),
)
```

If you omit `wiredTheme`, `WiredThemeData.defaultTheme` is used. If you omit `darkWiredTheme`, the light theme is used for both modes.

### Router variant

For apps using `go_router` or another `RouterConfig`, use the `.router` constructor. Here `goRouter` is your app's `RouterConfig<Object>`:

```dart
// Static example: setup
SkribbleApp.router(
  wiredTheme: WiredThemeData(),
  routerConfig: goRouter,
)
```

### Already using MaterialApp?

Keep it while you migrate and use `WiredMaterialApp`, the transitional compatibility bridge. It wraps `MaterialApp`, syncs the Wired palette into Material's `ThemeData`, and accepts the same `wiredTheme` parameters plus `ThemeMode`. See the [Material bridge](../core/material-bridge) for the full migration path.

## Adding more widgets

Now let's build a more complete page. It keeps its form state in [flutter_hooks](https://pub.dev/packages/flutter_hooks), the same hooks skribble's widgets use, so add that package first:

```bash
flutter pub add flutter_hooks
```

Then replace `lib/main.dart` with a dedicated page widget:

```dart
// Static example: setup
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';

void main() => runApp(const SketchyApp());

class SketchyApp extends StatelessWidget {
  const SketchyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SkribbleApp(
      title: 'Sketchy form',
      darkWiredTheme: WiredThemeData.cuddly(brightness: Brightness.dark),
      // Supplies the Material theme and localizations that some Wired
      // widgets, such as WiredInput, still need while they wrap Material.
      builder: (context, child) => WiredMaterialTheme(child: child!),
      home: const SketchyHomePage(),
    );
  }
}

class SketchyHomePage extends HookWidget {
  const SketchyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = useTextEditingController();
    final agreed = useState(false);
    final message = useState('');
    final theme = WiredTheme.of(context);

    return WiredScaffold(
      appBar: const WiredAppBar(title: Text('Workshop sign-up')),
      body: Center(
        child: ConstrainedBox(
          // As wide as a phone, and no wider than a form needs to be.
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const WiredMeadow(
                landmark: WiredMeadowLandmark.cottage,
                child: Text(
                  'Come and draw with us',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              WiredCard(
                height: null,
                color: theme.tintAt(1),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    WiredInput(
                      controller: name,
                      labelText: 'Name',
                      onChanged: (_) => message.value = '',
                    ),
                    WiredCheckboxListTile(
                      value: agreed.value,
                      onChanged: (value) {
                        agreed.value = value ?? false;
                        message.value = '';
                      },
                      title: const Text('I agree to the terms'),
                      showDivider: false,
                    ),
                    WiredFilledButton(
                      inkInteraction: WiredInkInteraction.redraw,
                      onPressed: () {
                        message.value = name.text.trim().isEmpty
                            ? 'Enter your name.'
                            : !agreed.value
                            ? 'Please agree to the terms.'
                            : 'Ready to sign up, ${name.text.trim()}!';
                      },
                      child: const Text('Check details'),
                    ),
                    if (message.value.isNotEmpty)
                      Semantics(liveRegion: true, child: Text(message.value)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

The meadow gives the page one focal place, and the tinted card groups the form and grows with its content. `WiredCheckboxListTile` lets someone tap the text or the box. The button checks the details locally and announces the result. A real submission would send the data after validation.

## Test it

Wired widgets work with the standard `flutter_test` finders. Save this as `test/widget_test.dart` and run `flutter test`:

```dart
// Static example: test
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_sketchy_app/main.dart';

void main() {
  testWidgets('the sign-up form takes a name and an agreement', (
    tester,
  ) async {
    await tester.pumpWidget(const SketchyApp());

    await tester.enterText(find.byType(EditableText), 'Ada');
    await tester.tap(find.text('Check details'));
    await tester.pumpAndSettle();
    expect(find.text('Please agree to the terms.'), findsOneWidget);

    await tester.tap(find.text('I agree to the terms'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check details'));
    await tester.pumpAndSettle();
    expect(find.text('Ready to sign up, Ada!'), findsOneWidget);
  });
}
```

Replace `my_sketchy_app` with your app's package name from `pubspec.yaml`. The [Testing guide](/guides/testing) covers skribble's own test helpers, semantics checks, and screenshot tests.

## What each widget does under the hood

Every Wired widget follows the same pattern:

1. It calls `WiredTheme.of(context)` to get the active `WiredThemeData`.
2. It uses the rough-drawing engine (`RoughBoxDecoration`, `WiredCanvas`, `WiredPainterBase`) to render sketchy borders and fills.
3. It wraps standard Flutter interaction widgets (such as `TextButton` and `TextField`) so gestures, focus, and accessibility work out of the box. That Material wrapping is transitional debt: the [decoupling plan](/core/architecture#rewrite-order) replaces each wrapper with a `flutter/widgets` equivalent, and each rewrite re-verifies the semantics the wrapper supplied.
4. It is a `HookWidget`, so local state uses `useState`, `useTextEditingController`, and other hooks instead of `setState`.

## Next steps

- [Your first widget](/getting-started/first-widget) -- deeper dive into individual widgets and event handling
- [Theming](/getting-started/theming) -- change colors, stroke width, and roughness
- [Widget Reference](/widgets/buttons) -- browse the full catalog of more than 100 widgets

## Bring the ink to life

Wrap a card or section in `WiredDraw(child: ...)` for a one-time drawing entrance. Use `WiredDrawTransition(progress: animation, child: ...)` to control the timing with standard Flutter animations. Set `motionEnabled: false` in `WiredThemeData` to disable decorative ink app-wide. Platform reduced motion is respected automatically. See [Ink motion](../core/motion).
