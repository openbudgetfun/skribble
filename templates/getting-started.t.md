<!-- Shared content for the getting-started docs pages, the READMEs, and
     the contributor guides. Run `mdt list` to see every consumer. -->

<!-- Version requirement read from packages/skribble/pubspec.yaml through
     mdt.toml `[data]`, so it changes when the manifest does. -->
<!-- {@docsRequirements} -->

skribble needs Flutter {{ skribble.environment.flutter | replace(">=", "") }} or later (Dart {{ skribble.environment.sdk | replace("^", "") }} or later). Run `flutter --version` to check yours.

<!-- {/docsRequirements} -->

<!-- {@docsQuickInstallSection} -->

```bash
flutter pub add skribble
```

The package includes plain skribble Noto, so widgets and text share the Notebook style from the first frame. Import the library in your Dart files.

```dart
// Static example: setup
import 'package:skribble/skribble.dart';
```

<!-- {/docsQuickInstallSection} -->

<!-- {@docsInstallSection} -->

## Install in an app

From your Flutter app's directory, add the library and its default typeface in one step:

```bash
flutter pub add skribble
```

The Notebook theme uses white paper, indigo ink and the gentlest hand-drawn Noto face. Flutter registers the single Regular face from `skribble_font_noto` automatically. The font works offline.

Then import the library in your Dart files:

```dart
// Static example: setup
import 'package:skribble/skribble.dart';
```

<!-- {/docsInstallSection} -->

<!-- {@docsSetupSection} -->

```bash
# Clone the repository
git clone https://github.com/openbudgetfun/skribble.git
cd skribble

# With devenv (recommended): provides flutter, melos, mdt, dprint, and the git hooks
devenv shell

# Without devenv: install the pinned Flutter {{ fvm.flutter }} with FVM
fvm install
fvm use --force

# Install dependencies for the whole workspace
flutter pub get
```

<!-- {/docsSetupSection} -->

<!-- Everyday workspace commands. `lint:*`, `fix:*`, `test:*`, `docs:*`,
     and `site:*` are devenv scripts (devenv.nix); `melos run <name>`
     scripts live in the root pubspec.yaml. -->
<!-- {@docsCommandsSection} -->

```bash
# Install dependencies
flutter pub get

# Run every lint check: dprint formatting, dart analyze, MDT docs sync, generated token sync, and monochange
lint:all

# Fix everything fixable: MDT docs sync, generated tokens, dprint formatting, then dart fix
fix:all

# Sync the shared MDT documentation blocks, or check that they are in sync
fix:docs
lint:docs

# Sync the generated design token constants, or check them for drift
fix:tokens
lint:tokens

# Run dart analyze across all packages (infos are fatal)
melos run analyze

# Run the Flutter widget tests
melos run flutter-test

# Run every Flutter and pure-Dart test suite, or collect merged coverage
test:all
test:coverage

# Format all Dart code
melos run format

# Capture component screenshots
melos run screenshot

# Serve or build the documentation site
docs:site:serve
docs:site:build

# Build or serve the skribble.dev landing page (Jaspr)
site:build
site:serve

# Generate rough Material icon SVGs, or the icon font (TTF + Dart helpers)
melos run rough-icons
melos run rough-icons-font

# Run the CI rough icon checks, or verify every committed icon catalog
melos run rough-icons-ci-check
melos run icons-check

# Build, typecheck, and test the npm packages in js/
pnpm install && pnpm run check

# Format, lint, and test the Rust crates in rust/
cargo fmt --all && cargo clippy --workspace --all-targets --all-features -- -D warnings && cargo test --workspace --all-features
```

<!-- {/docsCommandsSection} -->

<!-- Release and cross-engine maintenance commands. -->
<!-- {@docsReleaseCommandsSection} -->

```bash
# Validate release configuration and changesets
monochange step validate
monochange check

# Preview release files without changing the workspace
monochange step prepare-release --dry-run --diff

# Publish commands: always use the `monochange publish` parent
# (packages | readiness | placeholder). The `monochange step publish-packages`,
# `monochange step publish-readiness`, and `monochange step placeholder-publish`
# forms are a fallback only, including where an older error hint still prints them.
monochange publish readiness --from HEAD
monochange publish placeholder --package <name> --otp <CODE>   # one-time 0.0.0 bootstrap

# Attach the bundled font zips to a GitHub release (--dry-run to preview)
publish:fonts

# Publish the packages a release tag owns, then verify their registries
publish:owned v<version>

# Re-dispatch any missing publish workflow runs for a release commit from GitHub
gh workflow run release.yml --ref <tag>

# Regenerate the Dart parity fixtures for @skribble.dev/rough and the Rust skribble_rough
dart run packages/skribble_rough/tool/js_parity_fixtures.dart > js/rough/test/fixtures/dart-parity.json
```

<!-- {/docsReleaseCommandsSection} -->

<!-- {@docsMinimalAppSection} -->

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

<!-- {@docsThemeSetupSection} -->

```dart
// Static example: setup
import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';

void main() {
  runApp(
    SkribbleApp(
      // Indigo ink on clean paper, with a vivid marker, accent, active
      // colour, and washes.
      wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
      darkWiredTheme: WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: Brightness.dark,
      ),
      themeMode: SkribbleThemeMode.system,
      title: 'My sketchy app',
      builder: (context, child) => WiredMaterialTheme(child: child!),
      home: WiredScaffold(
        appBar: WiredAppBar(title: Text('Bright ink, day and night')),
        body: Center(
          child: WiredFilledButton(
            onPressed: () {},
            child: Text('Press me'),
          ),
        ),
      ),
    ),
  );
}
```

<!-- {/docsThemeSetupSection} -->

<!-- {@docsFirstWidgetButton} -->

```dart
// Live example: button
WiredButton(
  borderRadius: BorderRadius.circular(8),
  onPressed: () {},
  inkInteraction: WiredInkInteraction.pressure,
  child: Text('Make something lovely'),
)
```

<!-- {/docsFirstWidgetButton} -->

<!-- {@docsFirstWidgetInput} -->

```dart
// Live example: input
WiredInput(
  labelText: 'Make something lovely',
  hintText: 'A tiny spark of an idea…',
)
```

<!-- {/docsFirstWidgetInput} -->

<!-- {@docsFirstWidgetCard} -->

```dart
// Live example: card
WiredCard(
  color: const Color(0xffff6b4a),
  child: Center(child: Text('Make something lovely')),
)
```

<!-- {/docsFirstWidgetCard} -->

<!-- {@docsFirstWidgetCheckbox} -->

```dart
// Live example: checkbox
HookBuilder(
  builder: (context) {
    final checked = useState(false);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        WiredCheckbox(
          value: checked.value,
          onChanged: (value) => checked.value = value ?? false,
          semanticLabel: 'Keep this idea',
        ),
        const SizedBox(width: 12),
        Flexible(child: Text('Make something lovely')),
      ],
    );
  },
)
```

<!-- {/docsFirstWidgetCheckbox} -->
