# skribble — Hand-Drawn Flutter Design System

## Project Rules

<!-- Text between mdt consumer tags is synced from templates/*.t.md by
     `mdt update` (fix:docs). Edit the template, not the synced copy. -->

### Brand and casing

<!-- {=docsBrandCasingRules} -->

- The brand word is always lowercase **skribble** — in READMEs, docs site pages and frontmatter, and source comments. Sentence position does not change it: a heading reads `# skribble`, and a page title reads `title: skribble — Hand-Drawn Flutter Design System`.
- Keep machine-readable names as they are: identifiers (`SkribbleIcons`), bundled font families (`Skribble`, `SkribbleGentle`), asset names (`Skribble-Bold.ttf`), the Figma URL slug (`Skribble-Design-System`), and runtime strings such as app titles, page names, and semantic labels.
- The root `README.md` keeps a centered header: the logo (240px, linked to the docs site), `<h1 align="center">skribble</h1>`, a one-line tagline, centered links into the documentation, then the badges. Those links point at `https://openbudgetfun.github.io/skribble/`.

<!-- {/docsBrandCasingRules} -->

### Widget Development

- UI components use `HookWidget` (or `HookConsumerWidget` if Riverpod is needed).
- Motion lifecycle code in `packages/skribble/lib/src/motion/` and its controller examples use standard Flutter `State` and ticker providers; motion scopes use `InheritedWidget`. Their public API accepts `Animation<double>` and remains independent of hooks. See `docs/site/content/core/motion.md` when changing animation ownership or policy.
- All widgets use the "Wired" prefix (e.g., `WiredButton`, `WiredAppBar`)
- Follow existing patterns:
  - `WiredPainterBase` for painting rough shapes
  - `WiredCanvas` for composing painters with fillers
  - `WiredBaseWidget` for repaint isolation via `RepaintBoundary`

<!-- {=docsInkPaddingRule} -->

Give the ink room to breathe. Content keeps at least `kWiredInkPadding` (8 pixels above and below, 12 at the sides) from any hand-drawn line around it; buttons and chips use `kWiredButtonPadding` (16 at the sides). Heights are minimums (`BoxConstraints(minHeight: kWiredButtonHeight)`), never fixed, so controls grow with larger fonts and text scaling instead of squeezing their text against the ink. `package:skribble/testing.dart` (`crampedText`, `squeezedText`) checks this; `crampedText(root, lines: true, icons: true)` also catches a hand-drawn line crossing text and an icon crowding its circle. The storybook and example app run all three checks on every page at 360, 768, and 1280 pixels and at 1.3× text, and the docs site runs them on every example at 340 and 720 pixels.

<!-- {/docsInkPaddingRule} -->

### Design direction: vivid and alive

Everything skribble draws for people to see, from the storybook, the example app, the docs examples, and both sites to the apps agents build with it, follows these rules. Muted, grey, single-hue designs are a bug. See `docs/site/content/guides/vivid-design.md`.

<!-- {=docsVividDesignRules} -->

Notebook is the default across skribble. Start with white paper, deep indigo text and plain skribble Noto. The night theme uses white ink on indigo. Keep the handwriting subtle on labels, data and paragraphs. Save Sketch for a short note and Recursive Mono for code.

**Ink**

- Use the theme's surface pen for cards, bars and rules (1 logical pixel), the control pen for idle fields, secondary actions, and paper that floats over the page, such as an open menu, a dialog or a sheet (1.5), and the full pen for selection, focus and primary actions (2). A larger base pen scales all three. Keep the same text padding when a line gets stronger.
- In a long list, use one boundary between rows. Keep hand-drawn icons legible by giving their labels room. Group related content with a tint or whitespace before adding more ink.
- Give motion a destination. Keep one `WiredGuide.butterfly` in the margin and change its `position` as the next step moves. Keep a visible step label and let the reader keep keyboard focus.

**Colour**

- Start from a colourway: `WiredThemeData.colorway(WiredColorway.sunny)` (the default), `berry`, `ocean`, or `citrus`, and pass the same colourway with `brightness: Brightness.dark` as the dark theme. Use `WiredColorway.quiet` only when the brief asks for a calm, muted look.
- Give each screen one loud action: `WiredFilledButton` fills with the theme's `accentColor`. Secondary actions use `WiredOutlinedButton` or `WiredTextButton`.
- Each colour role takes its own colour, so a screen never collapses into one hue: the `markerColor` (sunshine yellow in sunny) marks selected chips, segments, and navigation; the `accentColor` (tomato) fills the primary action; and the `activeColor` (sky blue) fills switched-on switches, checked boxes, radios, sliders, and progress.
- Colour-code content. Cards, chips, tags, and chart series take `theme.accentAt(index)`, as in `WiredCard(color: theme.accentAt(i), ...)`. Five cards should be five colours, not five beige boxes.
- Give big surfaces, such as page sections, panels, and banners, a soft tint with `theme.tintAt(index)` (the wash mixed into the paper in OKLab, like CSS `color-mix(in oklab, …)`, and lifted to glow on night paper) instead of leaving a whole screen on bare paper.
- Mark the words that matter with `WiredHighlight`, and fill empty space with a `WiredDoodle` (sun, sparkle, rainbow, confetti) in an accent colour. Give one focal place per screen, such as a header or an empty state, a `WiredMeadow`: a hand-drawn spring day that turns to moon and fireflies at night.
- Keep indigo ink on paper for running text, and put the colour in fills, washes, highlights, and doodles. Labels on a wash use `theme.onColor(wash)`, or `theme.inkOn(wash)` for a whole subtree, which keeps 4.5:1 contrast in light and dark themes.
- Don't reach for greys, beiges, or washed-out pastels to look tasteful, don't fade a wash with opacity (a translucent marker turns muddy on night paper), and don't hardcode hex colours: use the theme and `WiredPalette`.
- Dark mode is a deep indigo night, not grey: the same vivid washes glow on it, with night-coloured labels.

**Motion**

- Bring screens in. `WiredCascade` springs a column of cards in one after another, `WiredEntrance.staggered(index: i, ...)` does the same for lazily built list items, and `WiredEntrance` brings in a single hero. Their ink draws itself on as they land.
- Let a few focal drawings boil with `WiredBoil`: a logo, an empty-state doodle, a celebration. Wrap a handful of elements, never a whole screen.
- Time your own animations with `WiredCurves.springy`, `snappy`, or `bouncy`, and anything that draws with `WiredCurves.pen`: `AnimatedContainer(curve: WiredCurves.springy, ...)`.
- Give the one or two most important buttons `inkInteraction: WiredInkInteraction.redraw`.
- Motion is decoration, so never hide content behind it. skribble settles everything when motion is off or the platform asks for reduced motion; check `WiredMotion.enabledOf(context)` in animations of your own.

**On the web**, `skribble_jaspr`'s stylesheet uses the same sunny colours, written as modern CSS colour: hex values that upgrade to wider-gamut `oklch()` on Display P3 screens, light and dark pairs in `light-dark()`, and tints mixed with `color-mix(in oklab, …)`. Colour-code boxes with the `skribble-wash-1` to `skribble-wash-6` classes, tint big surfaces with `skribble-tint-1` to `skribble-tint-6`, stagger entrances with `skribble-pop` and an inline `--i`, draw ink on with `skribble-draw`, and lift cards on hover with `skribble-lift`.

**In Rust**, `skribble_core`'s default `Theme` is the same sunny colourway, and skribble's `leptoskit_skribble` draws with it. Colour-code cards with `theme.accent_at(i)`, fill switched-on controls with `theme.active()`, keep `ButtonVariant::Primary` for the one loud action, tint large surfaces with `theme.tint_at(i)`, give one focal place a `WiredMeadow`, and pick another colourway with `Theme::colorway(Colorway::Berry)`.

<!-- {/docsVividDesignRules} -->

### Design tokens

<!-- {=docsDesignTokens} -->

Platform design constants come from one authored file, `design/tokens.json`: the named sRGB swatches (with the Display P3 `oklch()` upgrades Jaspr uses), the five colourways and their light and dark roles, the base stroke width and pen role factors, outline softening weights, tint amounts and night-tint parameters, roughness presets, the default font family name, shared corner radii, the card hachure gap, the edge contrast and tick size of checkboxes and radios, Flutter's ink and button padding, and the shared motion durations. Generated constants live in `packages/skribble/lib/src/design_tokens.g.dart`, `packages/skribble_jaspr/lib/src/design_tokens.g.dart`, `rust/core/src/tokens.rs`, and `js/rough/src/tokens.ts`.

Run `dart run tool/sync_design_tokens.dart` (or `fix:tokens`) to regenerate them, and `--check` (or `lint:tokens`, part of `lint:all` and `fix:all`) to verify they are current. A look change starts in `design/tokens.json`: change the value there, regenerate, and commit the generated files. Never edit a generated constants file by hand. Where a platform deliberately differs from Flutter, such as Jaspr's CSS spacing units, the value stays hand-written beside that platform's code. A swatch with a `p3` value needs both its `hex` and `p3` changed together; the generator rejects a `p3` lightness, hue, or chroma that no longer matches its `hex`.

The lettering web pages embed is generated too. `dart run tool/sync_web_font.dart` (also part of `fix:tokens` and `lint:tokens`) reads `SkribbleNoto-Regular.ttf` and `design/fonts/SkribbleNoto-core.woff2`, and writes the font constants for Jaspr, Rust, and JavaScript and the block in the documentation's and the storybook's `web/index.html`. The same command copies the loading screen that visitors see before Flutter's first frame from `docs/site/web/index.html` to the storybook's page, so change it in the documentation's page only. When the TTF changes, run it with `--subset` inside `devenv shell` to rebuild the WOFF2 first; the check fails until you do.

<!-- {/docsDesignTokens} -->

### First paint on the web

<!-- {=docsFirstPaintRule} -->

A server-rendered page is finished in its first frame. Keep it that way in every web package, both sites, and the examples:

- Draw ink while rendering, from a fixed seed. Never measure the DOM, or wait for an effect or a font, before drawing or showing something.
- Put `SkribbleHead`, `SkribbleFonts`, `skribbleFontHead()`, or `web_font::head_html` in the `<head>` of every page (a leptoskit app declares the font under `[theme.fonts]` instead), and list `"SkribbleNoto Fallback"` after `"SkribbleNoto"` wherever you write a font stack by hand.
- Don't hide content until a script or a font arrives. Start an entrance from the finished page, and only when the script that ends it is running.
- When you change a page's head, record its load with the fonts slowed down: the first frame with text must be lettered in skribble Noto, and the layout shift must stay at 0.

<!-- {/docsFirstPaintRule} -->

### Component parity

<!-- {=docsComponentParity} -->

Every platform draws the same component recipe. Flutter is the reference; `design/component-parity.json` records what its real widgets pass to the painter (outline colour and width, fill style and colour, corner radius, content colour, and the focus-ring gap) for Notebook's light and dark themes, plus `tintAt`, `mix`, and `onColor` samples for the sunny, berry, and quiet colourways.

To change a component's look:

1. Change shared values in `design/tokens.json` first and run `fix:tokens` (or `dart run tool/sync_design_tokens.dart`). Never edit a generated token file by hand.
2. Make the change in Flutter (`packages/skribble`). Run `flutter test test/design/component_parity_test.dart` in `packages/skribble`; it fails until the fixture is re-recorded.
3. Re-record the fixture from Flutter's widgets with `UPDATE_COMPONENT_PARITY=1 flutter test test/design/component_parity_test.dart` in `packages/skribble`, and commit `design/component-parity.json`.
4. Update `packages/skribble_jaspr`, the Rust crates, and `@skribble.dev/rough`'s theme until their parity tests pass:
   - `packages/skribble_jaspr/test/component_parity_test.dart` checks the stylesheet and rendered markup;
   - `rust/core/tests/component_parity.rs` checks the public recipes and theme maths;
   - `rust/leptoskit/tests/component_parity.rs` checks rendered output for representative components;
   - `js/rough/test/theme.test.ts` checks `skribbleTheme()`'s card, field, and button pens and its theme maths.
5. Update the documentation and any known differences as described below.

The tests allow at most one 8-bit step per channel for OKLab rounding; everything else must match exactly. Each parity test has one explicit known-differences list of case, property, the platform's current value, and a one-line reason. The test asserts that each listed difference still has its current value, so fixing a difference fails until its entry is removed, and an entry for a case the test does not check fails too. Each test also has an explicit unsupported list with a reason for fixture cases the platform has no component for, and an accounting check that every fixture case is checked, a known difference, unsupported, or (for Rust) checked in the other crate; an unaccounted case fails the test. Do not loosen the comparison to hide a new difference: either match Flutter or add a documented entry and call it out in the pull request. Do not change any platform's rendering in a test-only change.

<!-- {/docsComponentParity} -->

### Material decoupling direction (hard target)

skribble's endgame is a **standalone design system library** — a peer of `package:material_ui` / `package:cupertino_ui`, depending only on `flutter/widgets` and below, not a hand-drawn skin over Material widgets.

- **New code MUST NOT import `package:flutter/material.dart` or `package:flutter/cupertino.dart`.**
- Existing Material usage is transitional debt. The current state is tracked in `docs/material-dependency-audit.txt` (regenerate with `dart run tool/audit_material_dependencies.dart > docs/material-dependency-audit.txt`; CI fails if this file goes stale): <!-- {~materialSkinDebt:"{{ materialDebt.skin }}"} -->53<!-- {/materialSkinDebt} --> core files wrap a Material or Cupertino widget ("skin" debt — the real rewrite work), <!-- {~materialHelperDebt:"{{ materialDebt.helpers }}"} -->10<!-- {/materialHelperDebt} --> core files only use helpers/constants (mechanical import swaps, do these opportunistically).
- `packages/skribble/lib/src/compat/` is the sanctioned compatibility layer and the only place allowed to import material/cupertino. Its job is interop and migration (theme conversion both ways, hosting Material widgets in a Skribble app, hosting Wired widgets in a Material or Cupertino app), not parity. Nothing in the core may depend on it, and it must not grow new `MaterialApp` passthroughs.
- New Skribble apps use `SkribbleApp` (built on `WidgetsApp`, no Material ancestor). `WiredMaterialApp` (`lib/src/compat/wired_material_app.dart`) is the transitional bridge for apps that still need `MaterialApp`.
- Rewrite order for skin-debt: leaf input widgets first (buttons, checkbox, switch, slider, text field), then containers/navigation (scaffold, app bar, tabs), keeping `WiredMaterialApp`/`WiredTheme`/`WiredMaterialTheme` as the compatibility bridge for consuming apps until the last PR.
- Debt is ratcheted, not just tracked: the `material-debt-ratchet` steps in the `fast-checks` CI job fail any PR whose audit counts exceed `docs/material-dependency-baseline.json`. Counts may drop freely; an increase requires refreshing the baseline (`dart run tool/audit_material_dependencies.dart --write-baseline docs/material-dependency-baseline.json`) and explaining the increase in the PR. When the core count reaches 0, this hardens into a plain import ban on `packages/skribble/lib` outside `src/compat`.

### Testing

Every widget MUST have comprehensive widget tests.

<!-- {=docsTestingRequirements} -->

Every widget test file has at least 6 `testWidgets`, written against skribble's public API, covering:

1. **Rendering**: renders without error, child content appears, rough paint is reached.
2. **Dimensions**: correct default size, custom size respected, sensible non-zero size.
3. **Interaction**: taps and input fire callbacks; a disabled widget ignores them.
4. **State**: rebuilds when values change; animations settle.
5. **Edge cases**: null values, empty strings, rapid interactions, overflow, and large, zero, or small constraints.
6. **Accessibility and direction**: semantic label, role, and state where applicable; RTL layout; scaled text.

Widget tests go in `packages/skribble/test/`, with one `test/widgets/wired_<name>_test.dart` per widget. Integration tests go in `apps/skribble_storybook/integration_test/`. Never assert on the Material or Cupertino control a widget currently wraps; `test/tool/no_material_test_coupling_test.dart` enforces this.

<!-- {/docsTestingRequirements} -->

### Screenshots

- Screenshots saved to `.screenshots/` (gitignored)
- Organized by category: `.screenshots/<category>/<widget>.png`

<!-- {=docsImagesOutOfGit} -->

- **Keep image files out of Git**, including screenshots, design exports, and golden snapshots. Save them in gitignored local output directories, upload review images with `gh pr create/edit/comment --attach`, or use external file storage. Put the resulting attachment or download URL in the PR or a README. Prefer pixel assertions against in-memory renders when a visual test can express the expected behavior without a committed image.
- Before pushing, check staged additions and the branch's commits for image files. Remove newly introduced images from an unmerged branch's history before publishing the corrected branch; deleting them only in a later commit still leaves the repository bloated.

<!-- {/docsImagesOutOfGit} -->

### Design changes ship with screenshots on the pull request

<!-- {=docsDesignScreenshotsRule} -->

- Every pull request that changes what skribble draws or how it lays out must show the change. That covers widget appearance, the rough engine, pens and fillers, icons and emoji, fonts, theme defaults, spacing, and the storybook or docs visuals.
- Capture **before and after** screenshots from the same harness: the storybook, `melos run screenshot`, or an in-memory render. Include both light and dark themes, and narrow and wide widths when layout changes.
- Upload them to the pull request itself with the GitHub CLI's `--attach` flag, never by committing them:
  - when opening: `gh pr create --attach './before.png#Before' --attach './after.png#After'`;
  - later captures: `gh pr edit <n> --attach ...` or `gh pr comment <n> --attach ...`.
- Text after `#` is the image's alt text. A local path already referenced in the body (`![Before](./before.png)`) is replaced with the uploaded URL; anything else is appended.
- Put the images in a collapsible `<details>` section of the description, and say what the captures do not cover. Inspect every image first so it exposes no secrets or personal data.

<!-- {/docsDesignScreenshotsRule} -->

### Documentation

<!-- {=docsFigmaReleaseRule} -->

**Figma exports belong on the latest GitHub release, never in Git**, including renamed or archived copies. Save `.fig` files outside the checkout, publish them as `skribble-design-system.fig` on the release marked Latest, and verify the uploaded size and SHA-256 digest; `docs/design/README.md` describes the upload and verification. Link downloads through `releases/latest/download/skribble-design-system.fig`. The `design-asset-policy` CI job rejects tracked Figma exports.

<!-- {/docsFigmaReleaseRule} -->

- **Every change must be documented.** No PR should be merged without documentation for what was changed or added. This is a hard rule.
- Documentation MUST be updated whenever APIs change, features are added, or behavior is modified
- Update the relevant widget catalog page in `docs/site/content/widgets/` when adding or modifying widgets
- Update getting-started guides in `docs/site/content/getting-started/` when changing fundamental APIs
- Update core concept pages in `docs/site/content/core/` when modifying the theme system, rough engine, or painting infrastructure
- Update `docs/site/content/reference/agents.md` when agent workflows or conventions change
- Update `docs/site/content/reference/api-overview.md` when public exports change
- Update MDT template blocks in `templates/*.t.md` when reusable patterns change, then run `mdt update` (`fix:docs`). Text duplicated across files belongs in one provider; see "Shared documentation with MDT" in `CONTRIBUTING.md`
- Add dartdoc `///` comments on all public classes and parameters
- See `docs/site/content/reference/agents.md` section "Documentation update requirements" for the complete checklist

### Code Style

- Follow existing lint rules from `skribble_lints`
- When lint issues are reported, run `fix:all` before making manual lint-only edits
- Use `dart format` for formatting
- Run `dart analyze --fatal-infos .` before committing

### Workspace Structure

<!-- {=docsRepoLayout} -->

```
skribble/
├── packages/
│   ├── skribble/              # Main UI library: Wired widgets, SkribbleApp, theme, painting layer
│   │   ├── lib/src/           # Widget, theme, and rough painting source (lib/src/compat/ holds the Material bridge)
│   │   ├── test/              # Widget tests in test/widgets/, engine tests in test/rough/, helpers in test/helpers/
│   │   ├── example/           # pub.dev example
│   │   └── tool/              # Icon generation, design kit, and audit tools
│   ├── skribble_rough/        # Pure-Dart rough engine with SVG output (no Flutter)
│   ├── skribble_font_*/       # Hand-drawn fonts (Noto Sketch, Noto, Noto Lively, Recursive) and the font roughener
│   ├── skribble_icons*/       # Icon sets (Material, Lucide, Boxicons, Simple Icons, CoreUI) and the umbrella package
│   ├── skribble_emoji*/       # Hand-drawn emoji and the catalog generator
│   ├── skribble_maps/         # MapLibre maps with hand-drawn overlays
│   ├── skribble_charts/       # Hand-drawn financial charts
│   ├── skribble_jaspr/        # Server-rendered components for Jaspr sites
│   └── skribble_lints/        # Shared lint rules
├── apps/
│   ├── skribble_storybook/    # Interactive demo of every widget, plus screenshot integration tests
│   ├── skribble_example/      # A hand-drawn notes app
│   ├── skribble_benchmark/    # Rendering benchmarks
│   └── skribble_site/         # skribble.dev landing page (Jaspr, static HTML)
├── docs/site/                 # Documentation site (Flutter); pages live in docs/site/content/
├── templates/                 # MDT providers for documentation shared across files
├── js/                        # npm packages: @skribble.dev/rough + React, React Native, Vue, Svelte
└── rust/                      # Cargo workspace: skribble_rough (Rust engine) + skribble_core (framework-free design system) + leptoskit_skribble (leptoskit integration)
```

<!-- {/docsRepoLayout} -->

### Commands

<!-- {=docsCommandsSection} -->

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

Release and cross-engine maintenance:

<!-- {=docsReleaseCommandsSection} -->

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

## Cursor cloud agents

<!-- {=docsCloudAgentSetup} -->

Cursor cloud agents install this repo with `.cursor/install.sh` (wired from `.cursor/environment.json`). The script is idempotent. It installs single-user Nix with `nix-command` and `flakes` (the VM has no systemd, so a multi-user daemon is not used), puts `nix` and `devenv` on the default `PATH` for login and non-login shells, configures the public `devenv.cachix.org` binary cache, and evaluates `devenv shell` once so the Nix store is warm. Inside that shell it installs the Flutter SDK pinned in `.fvmrc`, then resolves the pub workspace, the pnpm workspace, and the Cargo lockfile. CI's `lint:all` and `test:all` are devenv scripts, so run them the same way:

```bash
devenv shell -- lint:all
devenv shell -- dart format --set-exit-if-changed -o none .
devenv shell -- test:all
devenv shell -- pnpm run check
devenv shell -- bash -lc 'cargo fmt --all --check && cargo clippy --workspace --all-targets --all-features -- -D warnings && cargo test --workspace --all-features'
```

macOS and iOS builds cannot run on that VM. Linux desktop, web, widget tests, the npm packages, and the Rust crates can.

<!-- {/docsCloudAgentSetup} -->
