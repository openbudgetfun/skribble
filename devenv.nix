{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

let
  ifi = inputs.ifiokjr-nixpkgs.packages.${pkgs.stdenv.system};
  monoPkgs = inputs.ifiokjr-nixpkgs-monochange.packages.${pkgs.stdenv.system};
  # Absolute path of this devenv root, baked at evaluation time. Git hooks run
  # outside the devenv shell, so scripts resolve the workspace root from
  # $DEVENV_ROOT with this path as fallback.
  currentDir = builtins.dirOf __curPos.file;
in

{
  packages =
    with pkgs;
    [
      ifi.mdt
      monoPkgs.monochange
      ifi.melos
      dprint
      fontforge
      python3Packages.fonttools
      # WOFF2 output for the landing page fonts.
      python3Packages.brotli
      fvm
      gitleaks
      # hb-shape is in dev. The ICU variant removes its core library on Linux.
      harfbuzz.dev
      libiconv
      nixfmt
      nodejs_24
      pnpm
      ripgrep
      # Reads rust-toolchain.toml for the Rust crates in rust/.
      rustup
      shfmt
    ]
    ++ lib.optionals stdenv.isDarwin [
      coreutils
    ];

  dotenv.disableHint = true;

  # Rely on the global sdk for now as the nix apple sdk is not working for me.
  apple.sdk = null;

  # Git hooks installed by devenv on shell entry (run `devenv shell` once after
  # cloning, or reload direnv). prek drives the hooks; the generated config
  # lives at .pre-commit-config.yaml (gitignored).
  git-hooks = {
    package = pkgs.prek;
    hooks = {
      "lint:commit" = {
        enable = true;
        name = "lint:commit";
        description = "Check formatting on every commit.";
        entry = "${config.env.DEVENV_PROFILE}/bin/lint:format";
        pass_filenames = true;
        always_run = true;
        stages = [ "pre-commit" ];
      };
      "lint:push" = {
        enable = true;
        name = "lint:push";
        description = "Run CI-parity lint checks before `git push`.";
        entry = "${config.env.DEVENV_PROFILE}/bin/lint:push";
        pass_filenames = false;
        always_run = true;
        stages = [ "pre-push" ];
      };
      "secrets:commit" = {
        enable = true;
        name = "secrets:commit";
        description = "Scan staged changes for leaked secrets with gitleaks.";
        entry = "${pkgs.gitleaks}/bin/gitleaks protect --staged --verbose --redact --config .gitleaks.toml";
        pass_filenames = false;
        stages = [ "pre-commit" ];
      };
      "secrets:push" = {
        enable = true;
        name = "secrets:push";
        description = "Check entire git history for leaked secrets with gitleaks.";
        entry = "${pkgs.gitleaks}/bin/gitleaks detect --verbose --redact --config .gitleaks.toml";
        pass_filenames = false;
        stages = [ "pre-push" ];
      };
    };
  };

  scripts = {
    "flutter" = {
      exec = ''
        # Unset Nix toolchain variables that conflict with Xcode builds
        unset CC CXX LD AR NM RANLIB STRIP OBJCOPY OBJDUMP SIZE STRINGS
        unset NIX_CC NIX_BINTOOLS NIX_CFLAGS_COMPILE NIX_LDFLAGS
        unset NIX_HARDENING_ENABLE NIX_ENFORCE_NO_NATIVE
        unset NIX_DONT_SET_RPATH NIX_DONT_SET_RPATH_FOR_BUILD NIX_NO_SELF_RPATH
        unset NIX_IGNORE_LD_THROUGH_GCC
        unset NIX_BINTOOLS_WRAPPER_TARGET_HOST_arm64_apple_darwin
        unset NIX_CC_WRAPPER_TARGET_HOST_arm64_apple_darwin
        unset NIX_PKG_CONFIG_WRAPPER_TARGET_HOST_arm64_apple_darwin
        unset SDKROOT MACOSX_DEPLOYMENT_TARGET
        unset CFLAGS CXXFLAGS LDFLAGS ARCHFLAGS
        unset PKG_CONFIG PKG_CONFIG_PATH
        unset LD_LIBRARY_PATH LD_DYLD_PATH
        unset cmakeFlags
        set -e
        fvm flutter "$@"
      '';
      description = "Run flutter commands.";
    };
    "dart" = {
      exec = ''
        set -e
        fvm dart "$@"
      '';
      description = "Run dart commands.";
    };
    "melos" = {
      exec = ''
        set -e
        # Melos otherwise requires the gitignored `.fvm/flutter_sdk` symlink
        # whenever `.fvmrc` is present, which breaks in fresh clones,
        # worktrees, and hook contexts that run outside the devenv shell.
        # "auto" makes Melos use the dart/flutter already resolved on PATH
        # (the profile scripts pin fvm's SDK).
        export MELOS_SDK_PATH=auto
        dart run melos "$@"
      '';
      description = "Run the melos cli.";
    };
    # NOTE: no devenv script for `mc` — the monochange nix package already
    # provides the real binary; a same-named script here would shadow it and
    # recurse into itself (fork bomb) inside devenv shells.
    "dartfmt" = {
      exec = ''
        set -e
        dart format -o show "$@" | head -n -1
      '';
      description = "The dart format executable for formatting the workspace.";
      binary = "bash";
    };
    "install:all" = {
      exec = ''
        set -e
        install:dart
      '';
      description = "Run all install scripts.";
      binary = "bash";
    };
    "install:dart" = {
      exec = ''
        set -e
        dart pub get
        flutter pub get
      '';
      description = "Install dart dependencies";
      binary = "bash";
    };
    # NOTE: fix:docs runs before fix:format so dprint normalizes any markdown
    # freshly synced by mdt update (no mdt/dprint formatter convergence issue).
    "fix:all" = {
      exec = ''
        set -e
        fix:docs
        fix:tokens
        fix:format
        fix:lint
      '';
      description = "Fix all fixable issues.";
      binary = "bash";
    };
    "fix:format" = {
      exec = ''
        set -e
        dprint fmt --config "$DEVENV_ROOT/dprint.json"
      '';
      description = "Fix formatting for entire project.";
    };
    "fix:lint" = {
      exec = ''
        set -e
        melos exec -- dart fix --apply
      '';
      description = "Fix lint issues across all packages.";
      binary = "bash";
    };
    "fix:docs" = {
      exec = ''
        set -e
        mdt update
      '';
      description = "Sync MDT template blocks to fix documentation drift.";
    };
    "fix:tokens" = {
      exec = ''
        set -e
        dart run tool/sync_design_tokens.dart
        dart run tool/sync_web_font.dart
      '';
      description = "Sync the generated design token and web font constants.";
    };
    "lint:all" = {
      exec = ''
        set -e
        lint:format
        lint:analyze
        lint:docs
        lint:tokens
        # Workspace validation plus every configured lint rule: changeset
        # summary/heading/body policy and Dart manifest hygiene. `monochange
        # check --fix` repairs the fixable ones.
        monochange check
      '';
      description = "Run all lint checks.";
      binary = "bash";
    };
    "lint:format" = {
      exec = ''
        set -e
        workspace_root="''${DEVENV_ROOT:-${currentDir}}"
        # Hooks run outside the devenv shell; the profile bin provides dprint.
        export PATH="$workspace_root/.devenv/profile/bin:$PATH"
        dprint check --config "$workspace_root/dprint.json"
      '';
      description = "Check all formatting is correct.";
    };
    "lint:push" = {
      exec = ''
        set -e
        workspace_root="''${DEVENV_ROOT:-${currentDir}}"
        export DEVENV_ROOT="$workspace_root"
        export PATH="$workspace_root/.devenv/profile/bin:$PATH"
        cd "$workspace_root"

        # Mirrors the CI lint job: refresh resolution, format, analyze, docs,
        # and release configuration.
        install:dart
        lint:all
        monochange step validate
      '';
      description = "Run all lint checks before `git push`.";
      binary = "bash";
    };
    "lint:analyze" = {
      exec = ''
        set -e
        melos exec -- dart analyze --fatal-infos .
      '';
      description = "Run dart analyze across all packages (infos are fatal).";
      binary = "bash";
    };
    "lint:docs" = {
      exec = ''
        set -e
        mdt check
      '';
      description = "Check MDT template blocks are up to date.";
    };
    "lint:tokens" = {
      exec = ''
        set -e
        dart run tool/sync_design_tokens.dart --check
        dart run tool/sync_web_font.dart --check
      '';
      description = "Check the generated design token and web font constants are current.";
    };
    "test:dart" = {
      exec = ''
        set -e
        # Pure-Dart packages that ship to apps and sites. The font and emoji
        # generators run their own suites in dedicated CI jobs. --no-depends-on
        # picks up new pure-Dart packages automatically, and the bounded
        # concurrency keeps test runs from oversubscribing workers.
        melos exec --dir-exists=test --no-depends-on=flutter \
          --ignore=skribble_emoji_gen --ignore=skribble_font_roughen \
          --concurrency="''${MELOS_TEST_CONCURRENCY:-1}" \
          -- dart test
      '';
      description = "Run pure-Dart tests covered by test:all.";
      binary = "bash";
    };
    "test:all" = {
      exec = ''
        set -e
        # One package at a time keeps CI's 2-vCPU runners stable; local machines
        # can parallelize packages with MELOS_TEST_CONCURRENCY=<cores>.
        melos exec --dir-exists=test --depends-on=flutter --concurrency="''${MELOS_TEST_CONCURRENCY:-1}" -- flutter test --concurrency=4
        test:dart
      '';
      description = "Run all unit and widget tests in Flutter packages, plus the rough engine and Jaspr suites.";
      binary = "bash";
    };
    "test:coverage" = {
      exec = ''
        set -e
        repo_root="$DEVENV_ROOT"
        cd "$repo_root"

        rm -rf coverage
        mkdir -p coverage

        echo "Generating coverage for Flutter packages..."
        # Match test:all's bounded package and test-worker concurrency so
        # coverage does not oversubscribe a small CI runner.
        melos exec --dir-exists=test --depends-on=flutter --concurrency="''${MELOS_TEST_CONCURRENCY:-1}" -- \
          'rm -rf coverage && flutter test --coverage --concurrency=4'

        echo "Merging LCOV reports..."
        : > coverage/lcov.info

        lcov_files="$(find packages -type f -path "*/coverage/lcov.info" | sort)"
        if [[ -z "$lcov_files" ]]; then
          echo "No package coverage reports were generated." >&2
          exit 1
        fi

        while IFS= read -r lcov_file; do
          sed -e "s|SF:$repo_root/|SF:|g" "$lcov_file" >> coverage/lcov.info
        done <<< "$lcov_files"

        echo "Merged coverage report: $repo_root/coverage/lcov.info"
      '';
      description = "Generate merged LCOV coverage for all packages.";
      binary = "bash";
    };
    "update:deps" = {
      exec = ''
        set -e
        devenv update
        flutter pub upgrade
      '';
      description = "Update devenv and pub dependencies.";
      binary = "bash";
    };
    "docs:site:serve" = {
      exec = ''
        set -e
        cd "$DEVENV_ROOT/docs/site"
        dart pub get
        flutter run -d web-server "$@"
      '';
      description = "Serve the docs site locally.";
      binary = "bash";
    };
    "docs:site:build" = {
      exec = ''
        set -e
        cd "$DEVENV_ROOT/docs/site"
        dart pub get
        flutter build web --release --no-web-resources-cdn --pwa-strategy=none --dart-define=DOCS_DEFER_FONTS=true "$@"
        dart run tool/prepare_pages.dart --defer-fonts --subset-fonts
        flutter test tool/share_card_test.dart --dart-define=SHARE_CARD_OUT=build/web/share-card.png
      '';
      description = "Build static docs output for GitHub Pages, with its link-preview image. Set DOCS_SITE_URL for share links (default https://skribble.dev).";
      binary = "bash";
    };
    "site:build" = {
      exec = ''
        set -e
        cd "$DEVENV_ROOT"
        dart run apps/skribble_site/bin/build.dart --output=apps/skribble_site/build/web "$@"
      '';
      description = "Build the skribble.dev landing page (Jaspr) into apps/skribble_site/build/web.";
      binary = "bash";
    };
    "site:serve" = {
      exec = ''
        set -e
        cd "$DEVENV_ROOT"
        dart run apps/skribble_site/bin/build.dart --output=apps/skribble_site/build/web
        echo "Serving http://localhost:''${PORT:-8080}/"
        python3 -m http.server "''${PORT:-8080}" --directory apps/skribble_site/build/web
      '';
      description = "Build the landing page and serve it locally (PORT, default 8080).";
      binary = "bash";
    };
    # Releases are prepared on a developer machine, so the font zips (including
    # the SkribbleMono Nerd Font archives built with FontForge) that the publish
    # workflow attaches on tag pushes are uploaded from here.
    "publish:fonts" = {
      exec = ''
        set -e
        cd "$DEVENV_ROOT"
        ./scripts/release/publish_fonts.sh "$@"
      '';
      description = "Package the bundled fonts and SkribbleMono Nerd Font archives and attach them to a GitHub release (--dry-run to preview).";
      binary = "bash";
    };
    # Animated emoji as Lottie files, exported from the tag's own sources.
    "publish:emoji-lottie" = {
      exec = ''
        set -e
        cd "$DEVENV_ROOT"
        ./scripts/release/publish_emoji_lottie.sh "$@"
      '';
      description = "Export the animated emoji as Lottie files and attach the zip to a GitHub release (--dry-run to preview).";
      binary = "bash";
    };
    # The same tag-scoped publish the publish workflow runs: each package in its
    # own monochange invocation so one rejection cannot strand the rest, then a
    # registry check that names whatever is still missing.
    "publish:owned" = {
      exec = ''
        set -e
        cd "$DEVENV_ROOT"
        ./scripts/release/publish_owned_packages.sh "$@"
      '';
      description = "Publish the packages a release tag owns in dependency order (<tag> [--dry-run]).";
      binary = "bash";
    };
  };
}
