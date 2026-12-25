#!/usr/bin/env bash
# Unit tests for the release automation scripts under scripts/release/.
#
# Uses stubbed `gh`, `monochange`, `curl`, and a temporary git repository so
# every script can be tested without touching GitHub or any package registry.
# Exercises the exact 0.4.1 release record from PR #284 (5 tags, 21
# publications) alongside synthetic multi-ecosystem, partial-failure, and
# recovery fixtures.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

DISPATCH_SCRIPT="$SCRIPT_DIR/dispatch_publish_runs.sh"
PUBLISH_OWNED_SCRIPT="$SCRIPT_DIR/publish_owned_packages.sh"
PUBLISH_RELEASE_SCRIPT="$SCRIPT_DIR/publish_github_release.sh"
DEPLOY_WEBSITE_SCRIPT="$SCRIPT_DIR/deploy_website.sh"
ATTRIBUTE_SCRIPT="$SCRIPT_DIR/attribute_release_pr.sh"

for tool in jq git awk; do
	command -v "$tool" >/dev/null || {
		echo "Error: '$tool' is required to run release script tests." >&2
		exit 1
	}
done

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

PASSED=0
FAILED=0

pass() {
	PASSED=$((PASSED + 1))
	printf '  PASS  %s\n' "$1"
}

fail() {
	FAILED=$((FAILED + 1))
	printf '  FAIL  %s\n' "$1" >&2
	if [[ $# -gt 1 ]]; then
		printf '        %s\n' "$2" >&2
	fi
}

assert_eq() {
	local name="$1"
	local expected="$2"
	local actual="$3"
	if [[ "$expected" == "$actual" ]]; then
		pass "$name"
	else
		fail "$name" "expected: [$expected], actual: [$actual]"
	fi
}

assert_contains() {
	local name="$1"
	local needle="$2"
	local haystack="$3"
	if grep -Fq -- "$needle" <<<"$haystack"; then
		pass "$name"
	else
		fail "$name" "expected output to contain: [$needle]"
	fi
}

assert_not_contains() {
	local name="$1"
	local needle="$2"
	local haystack="$3"
	if ! grep -Fq -- "$needle" <<<"$haystack"; then
		pass "$name"
	else
		fail "$name" "expected output NOT to contain: [$needle]"
	fi
}

# ---------------------------------------------------------------------------
# Fixtures
# ---------------------------------------------------------------------------

PR284_COMMIT="0548512301acafdc1292baae4cd821b630338760"
PR284_RECORD="$TMP_ROOT/pr284-record.json"
cat >"$PR284_RECORD" <<'EOF'
{
  "record_commit": "0548512301acafdc1292baae4cd821b630338760",
  "resolved_commit": "0548512301acafdc1292baae4cd821b630338760",
  "record": {
    "release_targets": [
      {
        "id": "main",
        "kind": "group",
        "version": "0.4.1",
        "version_format": "primary",
        "tag": true,
        "release": true,
        "tag_name": "v0.4.1",
        "members": [
          "skribble",
          "skribble_icons",
          "skribble_icons_simple",
          "skribble_icons_material",
          "skribble_icons_lucide",
          "skribble_icons_bxs",
          "skribble_icons_cib",
          "skribble_emoji",
          "skribble_emoji_gen",
          "skribble_font_noto",
          "skribble_font_noto_sketch",
          "skribble_font_noto_lively",
          "skribble_font_recursive",
          "skribble_font_roughen",
          "skribble_lints",
          "dart:skribble_rough",
          "skribble_jaspr"
        ]
      },
      {
        "id": "rust",
        "kind": "group",
        "version": "0.1.1",
        "version_format": "namespaced",
        "tag": true,
        "release": true,
        "tag_name": "rust/v0.1.1",
        "members": [
          "rust:skribble_rough",
          "skribble_core"
        ]
      },
      {
        "id": "skribble_charts",
        "kind": "package",
        "version": "0.4.1",
        "version_format": "namespaced",
        "tag": true,
        "release": true,
        "tag_name": "skribble_charts/v0.4.1",
        "members": [
          "skribble_charts"
        ]
      },
      {
        "id": "skribble_maps",
        "kind": "package",
        "version": "0.4.1",
        "version_format": "namespaced",
        "tag": true,
        "release": true,
        "tag_name": "skribble_maps/v0.4.1",
        "members": [
          "skribble_maps"
        ]
      },
      {
        "id": "skribble_site",
        "kind": "package",
        "version": "1.1.0",
        "version_format": "namespaced",
        "tag": true,
        "release": true,
        "tag_name": "skribble_site/v1.1.0",
        "members": [
          "skribble_site"
        ]
      }
    ],
    "package_publications": [
      { "package": "dart:skribble_rough", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "rust:skribble_rough", "ecosystem": "cargo", "registry": "crates_io", "version": "0.1.1" },
      { "package": "skribble", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_charts", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_core", "ecosystem": "cargo", "registry": "crates_io", "version": "0.1.1" },
      { "package": "skribble_emoji", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_emoji_gen", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_font_noto", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_font_noto_lively", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_font_noto_sketch", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_font_recursive", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_font_roughen", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_icons", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_icons_bxs", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_icons_cib", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_icons_lucide", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_icons_material", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_icons_simple", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_jaspr", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_lints", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" },
      { "package": "skribble_maps", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.1" }
    ]
  }
}
EOF

PR284_CONFIG="$TMP_ROOT/pr284-config.json"
cat >"$PR284_CONFIG" <<'EOF'
{
  "config": {
    "packages": [
      { "id": "skribble", "path": "packages/skribble", "publish": { "enabled": true } },
      { "id": "skribble_icons", "path": "packages/skribble_icons", "publish": { "enabled": true } },
      { "id": "skribble_icons_simple", "path": "packages/skribble_icons_simple", "publish": { "enabled": true } },
      { "id": "skribble_icons_material", "path": "packages/skribble_icons_material", "publish": { "enabled": true } },
      { "id": "skribble_icons_lucide", "path": "packages/skribble_icons_lucide", "publish": { "enabled": true } },
      { "id": "skribble_icons_bxs", "path": "packages/skribble_icons_bxs", "publish": { "enabled": true } },
      { "id": "skribble_icons_cib", "path": "packages/skribble_icons_cib", "publish": { "enabled": true } },
      { "id": "skribble_emoji", "path": "packages/skribble_emoji", "publish": { "enabled": true } },
      { "id": "skribble_emoji_gen", "path": "packages/skribble_emoji_gen", "publish": { "enabled": true } },
      { "id": "skribble_font_noto", "path": "packages/skribble_font_noto", "publish": { "enabled": true } },
      { "id": "skribble_font_noto_sketch", "path": "packages/skribble_font_noto_sketch", "publish": { "enabled": true } },
      { "id": "skribble_font_noto_lively", "path": "packages/skribble_font_noto_lively", "publish": { "enabled": true } },
      { "id": "skribble_font_recursive", "path": "packages/skribble_font_recursive", "publish": { "enabled": true } },
      { "id": "skribble_font_roughen", "path": "packages/skribble_font_roughen", "publish": { "enabled": true } },
      { "id": "skribble_lints", "path": "packages/skribble_lints", "publish": { "enabled": true } },
      { "id": "dart:skribble_rough", "path": "packages/skribble_rough", "publish": { "enabled": true } },
      { "id": "skribble_jaspr", "path": "packages/skribble_jaspr", "publish": { "enabled": true } },
      { "id": "skribble_maps", "path": "packages/skribble_maps", "publish": { "enabled": true } },
      { "id": "skribble_charts", "path": "packages/skribble_charts", "publish": { "enabled": true } },
      { "id": "skribble_site", "path": "apps/skribble_site", "publish": { "enabled": false } },
      { "id": "rust:skribble_rough", "path": "rust/rough", "publish": { "enabled": true } },
      { "id": "skribble_core", "path": "rust/core", "publish": { "enabled": true } },
      { "id": "@skribble.dev/rough", "path": "js/rough", "publish": { "enabled": true } },
      { "id": "@skribble.dev/react", "path": "js/react", "publish": { "enabled": true } },
      { "id": "skribble-cli", "path": "js/cli", "publish": { "enabled": true } }
    ]
  }
}
EOF

PR284_READINESS="$TMP_ROOT/pr284-readiness.json"
cat >"$PR284_READINESS" <<'EOF'
{
  "publish_order": [
    "rust:skribble_rough",
    "skribble_core",
    "dart:skribble_rough",
    "skribble_lints",
    "skribble_emoji_gen",
    "skribble_font_noto",
    "skribble_font_noto_lively",
    "skribble_font_noto_sketch",
    "skribble_font_recursive",
    "skribble_font_roughen",
    "skribble",
    "skribble_jaspr",
    "skribble_emoji",
    "skribble_icons_bxs",
    "skribble_icons_cib",
    "skribble_icons_lucide",
    "skribble_icons_material",
    "skribble_icons_simple",
    "skribble_icons",
    "skribble_charts",
    "skribble_maps"
  ]
}
EOF

echo "=== 1. dispatch_publish_runs.sh: tag ordering and wave classification ==="

all_tags="$("$DISPATCH_SCRIPT" --record "$PR284_RECORD" --list)"
expected_all=$'v0.4.1\nrust/v0.1.1\nskribble_site/v1.1.0\nskribble_charts/v0.4.1\nskribble_maps/v0.4.1'
assert_eq "PR #284 --list returns all 5 tags in dependency order" "$expected_all" "$all_tags"

wave1_tags="$("$DISPATCH_SCRIPT" --record "$PR284_RECORD" --wave initial --list)"
expected_wave1=$'v0.4.1\nrust/v0.1.1\nskribble_site/v1.1.0'
assert_eq "PR #284 Wave 1 contains main, rust, and site" "$expected_wave1" "$wave1_tags"

wave2_tags="$("$DISPATCH_SCRIPT" --record "$PR284_RECORD" --wave dependents --list)"
expected_wave2=$'skribble_charts/v0.4.1\nskribble_maps/v0.4.1'
assert_eq "PR #284 Wave 2 contains charts and maps" "$expected_wave2" "$wave2_tags"

plan_json="$("$DISPATCH_SCRIPT" --record "$PR284_RECORD" --plan)"
assert_eq "PR #284 --plan sets record_commit" "$PR284_COMMIT" "$(jq -r '.record_commit' <<<"$plan_json")"
assert_eq "PR #284 --plan sets main_tag" "v0.4.1" "$(jq -r '.main_tag' <<<"$plan_json")"

# 6-target release including js/v0.1.0.
SIX_TAG_RECORD="$TMP_ROOT/six-tag-record.json"
jq '.record.release_targets += [{
	"id": "js",
	"kind": "group",
	"version": "0.1.0",
	"version_format": "namespaced",
	"tag": true,
	"release": true,
	"tag_name": "js/v0.1.0",
	"members": ["@skribble.dev/rough"]
}] | .record.package_publications += [{
	"package": "@skribble.dev/rough",
	"ecosystem": "npm",
	"registry": "npm",
	"version": "0.1.0"
}]' "$PR284_RECORD" >"$SIX_TAG_RECORD"

six_wave1="$("$DISPATCH_SCRIPT" --record "$SIX_TAG_RECORD" --wave initial --list)"
assert_eq "6-target Wave 1 includes js/v0.1.0 before site" $'v0.4.1\nrust/v0.1.1\njs/v0.1.0\nskribble_site/v1.1.0' "$six_wave1"
six_wave2="$("$DISPATCH_SCRIPT" --record "$SIX_TAG_RECORD" --wave dependents --list)"
assert_eq "6-target Wave 2 keeps only Dart companions" $'skribble_charts/v0.4.1\nskribble_maps/v0.4.1' "$six_wave2"

# Companion-only release (no main group): companions run immediately in Wave 1.
COMPANION_ONLY_RECORD="$TMP_ROOT/companion-only-record.json"
cat >"$COMPANION_ONLY_RECORD" <<'EOF'
{
  "record_commit": "1111111111111111111111111111111111111111",
  "record": {
    "release_targets": [
      { "id": "skribble_maps", "kind": "package", "version": "0.4.2", "version_format": "namespaced", "tag": true, "release": true, "tag_name": "skribble_maps/v0.4.2", "members": ["skribble_maps"] },
      { "id": "skribble_charts", "kind": "package", "version": "0.4.2", "version_format": "namespaced", "tag": true, "release": true, "tag_name": "skribble_charts/v0.4.2", "members": ["skribble_charts"] }
    ],
    "package_publications": [
      { "package": "skribble_maps", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.2" },
      { "package": "skribble_charts", "ecosystem": "dart", "registry": "pub_dev", "version": "0.4.2" }
    ]
  }
}
EOF
assert_eq "Companion-only Wave 1 runs both companions immediately" \
	$'skribble_charts/v0.4.2\nskribble_maps/v0.4.2' \
	"$("$DISPATCH_SCRIPT" --record "$COMPANION_ONLY_RECORD" --wave initial --list)"
assert_eq "Companion-only Wave 2 is empty" \
	"" \
	"$("$DISPATCH_SCRIPT" --record "$COMPANION_ONLY_RECORD" --wave dependents --list)"

# Rust-only and site-only releases.
RUST_ONLY_RECORD="$TMP_ROOT/rust-only-record.json"
cat >"$RUST_ONLY_RECORD" <<'EOF'
{
  "record_commit": "2222222222222222222222222222222222222222",
  "record": {
    "release_targets": [
      { "id": "rust", "kind": "group", "version": "0.1.2", "version_format": "namespaced", "tag": true, "release": true, "tag_name": "rust/v0.1.2", "members": ["rust:skribble_rough", "skribble_core"] }
    ],
    "package_publications": [
      { "package": "rust:skribble_rough", "ecosystem": "cargo", "registry": "crates_io", "version": "0.1.2" },
      { "package": "skribble_core", "ecosystem": "cargo", "registry": "crates_io", "version": "0.1.2" }
    ]
  }
}
EOF
assert_eq "Rust-only Wave 1 contains rust/v0.1.2" "rust/v0.1.2" "$("$DISPATCH_SCRIPT" --record "$RUST_ONLY_RECORD" --wave initial --list)"

echo "=== 2. dispatch_publish_runs.sh: reconcile & idempotent dispatch ==="

STUB_BIN="$TMP_ROOT/stub-bin"
mkdir -p "$STUB_BIN"
GH_LOG="$TMP_ROOT/gh-dispatch.log"
GH_RUNS_JSON="$TMP_ROOT/gh-runs.json"
GH_JOBS_JSON="$TMP_ROOT/gh-jobs.json"
printf '{}\n' >"$GH_JOBS_JSON"

cat >"$STUB_BIN/gh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "$1" == "api" ]]; then
	url="$2"
	if [[ "$url" == *"/actions/runs/"*"/jobs"* ]]; then
		run_id="$(printf '%s' "$url" | sed -n 's|.*/actions/runs/\([0-9]*\)/jobs.*|\1|p')"
		jq -c --arg id "$run_id" '{jobs: (.[$id] // [])}' "$STUB_GH_JOBS_FILE"
		exit 0
	fi
	# Extract URL-encoded branch query param and decode %2F -> /.
	branch="$(printf '%s' "$url" | sed -n 's/.*branch=\([^&]*\).*/\1/p' | sed 's/%2F/\//gi; s/%2f/\//gi')"
	jq -c --arg b "$branch" '{workflow_runs: (.[$b] // [])}' "$STUB_GH_RUNS_FILE"
	exit 0
fi
if [[ "$1" == "workflow" && "$2" == "run" ]]; then
	printf '%s\n' "$*" >>"$STUB_GH_LOG"
	exit 0
fi
echo "Unexpected gh invocation: $*" >&2
exit 1
EOF
chmod +x "$STUB_BIN/gh"

# Scenario A: fresh release — no existing runs.
cat >"$GH_RUNS_JSON" <<'EOF'
{}
EOF
: >"$GH_LOG"
out="$(PATH="$STUB_BIN:$PATH" STUB_GH_RUNS_FILE="$GH_RUNS_JSON" STUB_GH_JOBS_FILE="$GH_JOBS_JSON" STUB_GH_LOG="$GH_LOG" \
	"$DISPATCH_SCRIPT" --plan-json "$plan_json" --wave reconcile --skip-remote-check --repo openbudgetfun/skribble)"
expected_dispatches=$'workflow run publish.yml --repo openbudgetfun/skribble --ref v0.4.1 -f tag=v0.4.1 -f dispatch_dependents=true\nworkflow run publish.yml --repo openbudgetfun/skribble --ref rust/v0.1.1 -f tag=rust/v0.1.1 -f dispatch_dependents=false\nworkflow run publish.yml --repo openbudgetfun/skribble --ref skribble_site/v1.1.0 -f tag=skribble_site/v1.1.0 -f dispatch_dependents=false'
assert_eq "Fresh reconcile dispatches Wave 1 only with --ref <tag>" "$expected_dispatches" "$(cat "$GH_LOG")"
assert_contains "Fresh reconcile defers skribble_charts/v0.4.1" "Deferring skribble_charts/v0.4.1" "$out"
assert_contains "Fresh reconcile defers skribble_maps/v0.4.1" "Deferring skribble_maps/v0.4.1" "$out"

# Scenario B: partial Wave 1 (v0.4.1 waiting, rust succeeded, site failed).
cat >"$GH_RUNS_JSON" <<EOF
{
  "v0.4.1": [{ "id": 101, "head_sha": "$PR284_COMMIT", "status": "waiting", "conclusion": null }],
  "rust/v0.1.1": [{ "id": 102, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "success" }],
  "skribble_site/v1.1.0": [{ "id": 103, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "failure" }]
}
EOF
cat >"$GH_JOBS_JSON" <<'EOF'
{
  "103": [{ "name": "publish", "status": "completed", "conclusion": "failure" }]
}
EOF
: >"$GH_LOG"
PATH="$STUB_BIN:$PATH" STUB_GH_RUNS_FILE="$GH_RUNS_JSON" STUB_GH_JOBS_FILE="$GH_JOBS_JSON" STUB_GH_LOG="$GH_LOG" \
	"$DISPATCH_SCRIPT" --plan-json "$plan_json" --wave reconcile --skip-remote-check --repo openbudgetfun/skribble >/dev/null
assert_eq "Reconcile during Wave 1 re-dispatches only failed site tag" \
	"workflow run publish.yml --repo openbudgetfun/skribble --ref skribble_site/v1.1.0 -f tag=skribble_site/v1.1.0 -f dispatch_dependents=false" \
	"$(cat "$GH_LOG")"

# Scenario C: recovery after v0.4.1 succeeded; charts already active, maps missing.
cat >"$GH_RUNS_JSON" <<EOF
{
  "v0.4.1": [{ "id": 201, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "success" }],
  "rust/v0.1.1": [{ "id": 202, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "success" }],
  "skribble_site/v1.1.0": [{ "id": 203, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "success" }],
  "skribble_charts/v0.4.1": [{ "id": 204, "head_sha": "$PR284_COMMIT", "status": "in_progress", "conclusion": null }]
}
EOF
printf '{}\n' >"$GH_JOBS_JSON"
: >"$GH_LOG"
PATH="$STUB_BIN:$PATH" STUB_GH_RUNS_FILE="$GH_RUNS_JSON" STUB_GH_JOBS_FILE="$GH_JOBS_JSON" STUB_GH_LOG="$GH_LOG" \
	"$DISPATCH_SCRIPT" --plan-json "$plan_json" --wave reconcile --skip-remote-check --repo openbudgetfun/skribble >/dev/null
assert_eq "Reconcile after main succeeds dispatches only missing Wave 2 tag" \
	"workflow run publish.yml --repo openbudgetfun/skribble --ref skribble_maps/v0.4.1 -f tag=skribble_maps/v0.4.1 -f dispatch_dependents=false" \
	"$(cat "$GH_LOG")"

# Scenario D: publish.yml dispatch_dependents handoff via --tags-json.
: >"$GH_LOG"
PATH="$STUB_BIN:$PATH" STUB_GH_RUNS_FILE="$GH_RUNS_JSON" STUB_GH_JOBS_FILE="$GH_JOBS_JSON" STUB_GH_LOG="$GH_LOG" \
	"$DISPATCH_SCRIPT" --tags-json '["skribble_charts/v0.4.1","skribble_maps/v0.4.1"]' \
	--commit "$PR284_COMMIT" --wave initial --dispatch-dependents false \
	--skip-remote-check --repo openbudgetfun/skribble >/dev/null
assert_eq "Wave 2 --tags-json handoff skips active charts and dispatches maps" \
	"workflow run publish.yml --repo openbudgetfun/skribble --ref skribble_maps/v0.4.1 -f tag=skribble_maps/v0.4.1 -f dispatch_dependents=false" \
	"$(cat "$GH_LOG")"

# Scenario E: v0.4.1 publish job succeeded while website job failed -> overall
# workflow run concluded failure, yet reconcile treats main as succeeded:
# dispatches Wave 2 and does NOT re-dispatch v0.4.1.
cat >"$GH_RUNS_JSON" <<EOF
{
  "v0.4.1": [{ "id": 301, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "failure" }],
  "rust/v0.1.1": [{ "id": 302, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "success" }],
  "skribble_site/v1.1.0": [{ "id": 303, "head_sha": "$PR284_COMMIT", "status": "completed", "conclusion": "success" }]
}
EOF
cat >"$GH_JOBS_JSON" <<'EOF'
{
  "301": [
    { "name": "publish", "status": "completed", "conclusion": "success" },
    { "name": "website", "status": "completed", "conclusion": "failure" }
  ]
}
EOF
: >"$GH_LOG"
PATH="$STUB_BIN:$PATH" STUB_GH_RUNS_FILE="$GH_RUNS_JSON" STUB_GH_JOBS_FILE="$GH_JOBS_JSON" STUB_GH_LOG="$GH_LOG" \
	"$DISPATCH_SCRIPT" --plan-json "$plan_json" --wave reconcile --skip-remote-check --repo openbudgetfun/skribble >/dev/null
expected_wave2_dispatches=$'workflow run publish.yml --repo openbudgetfun/skribble --ref skribble_charts/v0.4.1 -f tag=skribble_charts/v0.4.1 -f dispatch_dependents=false\nworkflow run publish.yml --repo openbudgetfun/skribble --ref skribble_maps/v0.4.1 -f tag=skribble_maps/v0.4.1 -f dispatch_dependents=false'
assert_eq "Publish succeeded + website failed dispatches Wave 2 without re-dispatching v0.4.1" \
	"$expected_wave2_dispatches" \
	"$(cat "$GH_LOG")"

# Scenario F: v0.4.1 publish job failed while website job succeeded -> reconcile
# re-dispatches v0.4.1 and keeps Wave 2 deferred.
cat >"$GH_JOBS_JSON" <<'EOF'
{
  "301": [
    { "name": "publish", "status": "completed", "conclusion": "failure" },
    { "name": "website", "status": "completed", "conclusion": "success" }
  ]
}
EOF
: >"$GH_LOG"
out="$(PATH="$STUB_BIN:$PATH" STUB_GH_RUNS_FILE="$GH_RUNS_JSON" STUB_GH_JOBS_FILE="$GH_JOBS_JSON" STUB_GH_LOG="$GH_LOG" \
	"$DISPATCH_SCRIPT" --plan-json "$plan_json" --wave reconcile --skip-remote-check --repo openbudgetfun/skribble)"
assert_eq "Publish failed + website succeeded re-dispatches v0.4.1 only" \
	"workflow run publish.yml --repo openbudgetfun/skribble --ref v0.4.1 -f tag=v0.4.1 -f dispatch_dependents=true" \
	"$(cat "$GH_LOG")"
assert_contains "Publish failed keeps skribble_charts/v0.4.1 deferred" "Deferring skribble_charts/v0.4.1" "$out"

echo "=== 3. publish_owned_packages.sh: registry routing for all 21 PR #284 publications + npm ==="

# Each simulated run supplies its own Actions context, even when tested in CI.
unset GITHUB_ACTIONS GITHUB_WORKFLOW_REF GITHUB_REF
PUB_STUB_BIN="$TMP_ROOT/pub-stub-bin"
mkdir -p "$PUB_STUB_BIN"
CURL_LOG="$TMP_ROOT/curl.log"
MC_LOG="$TMP_ROOT/monochange.log"

cat >"$PUB_STUB_BIN/monochange" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "$1" == "step" && "$2" == "release-record" ]]; then
	cat "$STUB_RECORD_FILE"
	exit 0
fi
if [[ "$1" == "step" && "$2" == "config" ]]; then
	cat "$STUB_CONFIG_FILE"
	exit 0
fi
if [[ "$1" == "publish" && "$2" == "readiness" ]]; then
	cat "$STUB_READINESS_FILE"
	exit 0
fi
if [[ "$1" == "publish" && "$2" == "packages" ]]; then
	pkg=""
	shift 2
	while [[ $# -gt 0 ]]; do
		if [[ "$1" == "--package" ]]; then
			pkg="$2"
			shift 2
		else
			shift
		fi
	done
	if [[ "${GITHUB_ACTIONS:-}" == true ]]; then
		# Monochange 0.26.0 returns success without an upload when a Cargo or
		# npm tag is visible in a release with trusted pub.dev packages.
		if [[ ( "$GITHUB_REF_NAME" == rust/* || "$GITHUB_REF_NAME" == leptoskit_skribble/* || "$GITHUB_REF_NAME" == js/* ) && -n "${GITHUB_REF:-}" ]]; then
			echo '{"status":"skipped_out_of_scope"}'
			exit 0
		fi
		[[ ( "$GITHUB_REF_NAME" == rust/* || "$GITHUB_REF_NAME" == leptoskit_skribble/* || "$GITHUB_REF_NAME" == js/* ) || "$GITHUB_REF" == "refs/tags/$GITHUB_REF_NAME" ]] || exit 1
		if [[ "$GITHUB_REF_NAME" == js/* ]]; then
			# The real publish runs pnpm, which signs provenance for the tag.
			pnpm publish --access public
		fi
	fi
	printf '%s\n' "$pkg" >>"$STUB_MC_LOG"
	if [[ -n "${STUB_FAIL_ONCE_PACKAGE:-}" && "$pkg" == "$STUB_FAIL_ONCE_PACKAGE" && -n "${STUB_FAIL_ONCE_FLAG:-}" && -f "$STUB_FAIL_ONCE_FLAG" ]]; then
		rm -f "$STUB_FAIL_ONCE_FLAG"
		echo "simulated transient index-lag failure for $pkg" >&2
		exit 1
	fi
	if [[ -n "${STUB_FAIL_PACKAGE:-}" && "$pkg" == "$STUB_FAIL_PACKAGE" ]]; then
		echo "simulated publish failure for $pkg" >&2
		exit 1
	fi
	exit 0
fi
echo "Unexpected monochange invocation: $*" >&2
exit 1
EOF
chmod +x "$PUB_STUB_BIN/monochange"

cat >"$PUB_STUB_BIN/curl" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
out_file=""
ua=""
url=""
while [[ $# -gt 0 ]]; do
	case "$1" in
	-o)
		out_file="$2"
		shift 2
		;;
	-H)
		if [[ "$2" == User-Agent:* ]]; then
			ua="$2"
		fi
		shift 2
		;;
	-w)
		shift 2
		;;
	-s)
		shift
		;;
	*)
		url="$1"
		shift
		;;
	esac
done

printf '%s|%s\n' "$url" "$ua" >>"$STUB_CURL_LOG"

if [[ -n "${STUB_FLAKY_ONCE_FILE:-}" && -f "$STUB_FLAKY_ONCE_FILE" ]]; then
	rm -f "$STUB_FLAKY_ONCE_FILE"
	printf '{}' >"$out_file"
	printf '404'
	exit 0
fi

if [[ -n "${STUB_MISSING_URL_SUBSTR:-}" && "$url" == *"$STUB_MISSING_URL_SUBSTR"* ]]; then
	printf '{"versions":[]}' >"$out_file"
	printf '200'
	exit 0
fi

if [[ "$url" == https://pub.dev/api/packages/* ]]; then
	printf '{"versions":[{"version":"0.4.1"}]}' >"$out_file"
	printf '200'
elif [[ "$url" == https://crates.io/api/v1/crates/* ]]; then
	if [[ -z "$ua" ]]; then
		printf '{}' >"$out_file"
		printf '403'
	else
		printf '{"versions":[{"num":"0.1.1"}]}' >"$out_file"
		printf '200'
	fi
elif [[ "$url" == https://registry.npmjs.org/* ]]; then
	printf '{"versions":{"0.1.0":{}}}' >"$out_file"
	printf '200'
else
	printf '{}' >"$out_file"
	printf '404'
fi
EOF
chmod +x "$PUB_STUB_BIN/curl"

cat >"$PUB_STUB_BIN/pnpm" <<'EOF'
#!/usr/bin/env bash
printf '%s|%s\n' "$*" "${GITHUB_REF:-}" >>"$STUB_PNPM_LOG"
EOF
chmod +x "$PUB_STUB_BIN/pnpm"
PNPM_LOG="$TMP_ROOT/pnpm.log"

# Run against every one of the 5 PR #284 tags and collect all 21 registry requests.
ALL_CURL_LOG="$TMP_ROOT/all-pr284-curl.log"
: >"$ALL_CURL_LOG"

# 3a. v0.4.1 (17 Dart packages in main group)
: >"$CURL_LOG"
: >"$MC_LOG"
out="$(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
	GITHUB_ACTIONS=true GITHUB_REF_TYPE=tag GITHUB_REF_NAME=v0.4.1 GITHUB_REF=refs/tags/v0.4.1 \
	STUB_RECORD_FILE="$PR284_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
	STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
	"$PUBLISH_OWNED_SCRIPT" v0.4.1 --readiness "$PR284_READINESS")"
assert_eq "v0.4.1 publishes all 17 main Dart packages" "17" "$(wc -l <"$MC_LOG" | tr -d ' ')"
assert_eq "v0.4.1 verifies all 17 packages against pub.dev" "17" "$(grep -c '^https://pub\.dev/api/packages/' "$CURL_LOG")"
assert_contains "dart:skribble_rough verifies pub.dev/api/packages/skribble_rough (no dart: prefix)" \
	"https://pub.dev/api/packages/skribble_rough|" "$(cat "$CURL_LOG")"
assert_not_contains "v0.4.1 never queries dart:skribble_rough literally" \
	"dart:skribble_rough" "$(cat "$CURL_LOG")"
assert_contains "v0.4.1 reports ok on pub.dev" "ok          dart:skribble_rough (0.4.1 on pub.dev)" "$out"
cat "$CURL_LOG" >>"$ALL_CURL_LOG"

# 3b. rust/v0.1.1 (2 Cargo crates)
run_rust_tag() (
	cd "$ROOT_DIR"
	PATH="$PUB_STUB_BIN:$PATH" GITHUB_ACTIONS=true GITHUB_REF_TYPE=tag \
		GITHUB_REF_NAME=rust/v0.1.1 GITHUB_REF="${1:-refs/tags/rust/v0.1.1}" GITHUB_SHA="${2:-$PR284_COMMIT}" \
		STUB_RECORD_FILE="${3:-$PR284_RECORD}" STUB_CONFIG_FILE="$PR284_CONFIG" \
		STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
		CARGO_RETRY_DELAY_SECONDS=0 PUBLISH_VERIFY_TIMEOUT_SECONDS=0 \
		"$PUBLISH_OWNED_SCRIPT" rust/v0.1.1 --readiness "$PR284_READINESS"
)

: >"$CURL_LOG"
: >"$MC_LOG"
out="$(run_rust_tag)"
assert_eq "rust/v0.1.1 publishes rust:skribble_rough then skribble_core" \
	$'rust:skribble_rough\nskribble_core' "$(cat "$MC_LOG")"
assert_contains "rust:skribble_rough verifies crates.io/api/v1/crates/skribble_rough with User-Agent" \
	"https://crates.io/api/v1/crates/skribble_rough|User-Agent:" "$(cat "$CURL_LOG")"
assert_contains "skribble_core verifies crates.io/api/v1/crates/skribble_core with User-Agent" \
	"https://crates.io/api/v1/crates/skribble_core|User-Agent:" "$(cat "$CURL_LOG")"
assert_not_contains "rust/v0.1.1 never queries pub.dev" "pub.dev" "$(cat "$CURL_LOG")"
assert_not_contains "rust/v0.1.1 never queries rust:skribble_rough literally" "rust:skribble_rough" "$(cat "$CURL_LOG")"
assert_contains "rust/v0.1.1 reports ok on crates.io" "ok          rust:skribble_rough (0.1.1 on crates.io)" "$out"
cat "$CURL_LOG" >>"$ALL_CURL_LOG"

bad_record="$TMP_ROOT/wrong-registry.json"
jq '(.record.package_publications[] | select(.package == "skribble_core")).registry = "pub_dev"' \
	"$PR284_RECORD" >"$bad_record"
: >"$MC_LOG"
: >"$CURL_LOG"
if run_rust_tag refs/tags/v0.4.1 >/dev/null 2>&1 ||
	run_rust_tag "" 1111111111111111111111111111111111111111 >/dev/null 2>&1 ||
	run_rust_tag "" "" "$bad_record" >/dev/null 2>&1; then
	fail "Rust publishing rejects mismatched refs, commits and registries"
else
	pass "Rust publishing rejects mismatched refs, commits and registries"
fi
assert_eq "Invalid Rust runs attempt no uploads or verification" "" "$(cat "$MC_LOG" "$CURL_LOG")"

# Independent Cargo package follows the same authenticated routing guard.
LEPTOS_RECORD="$TMP_ROOT/leptos-record.json"
LEPTOS_CONFIG="$TMP_ROOT/leptos-config.json"
LEPTOS_READINESS="$TMP_ROOT/leptos-readiness.json"
jq '.record.release_targets += [{"id":"leptoskit_skribble", "kind":"package", "version":"0.1.1", "version_format":"namespaced", "tag":true, "release":true, "tag_name":"leptoskit_skribble/v0.1.1", "members":["leptoskit_skribble"]}] | .record.package_publications += [{"package":"leptoskit_skribble", "ecosystem":"cargo", "registry":"crates_io", "version":"0.1.1"}]' "$PR284_RECORD" >"$LEPTOS_RECORD"
jq '.config.packages += [{"id":"leptoskit_skribble", "path":"rust/leptoskit", "publish":{"enabled":true}}]' "$PR284_CONFIG" >"$LEPTOS_CONFIG"
jq '.publish_order += ["leptoskit_skribble"]' "$PR284_READINESS" >"$LEPTOS_READINESS"
assert_contains "Independent Cargo tag dispatches in initial wave" "leptoskit_skribble/v0.1.1" "$("$DISPATCH_SCRIPT" --record "$LEPTOS_RECORD" --wave initial --list)"
run_leptos_tag() (
 cd "$ROOT_DIR"
 PATH="$PUB_STUB_BIN:$PATH" GITHUB_ACTIONS=true GITHUB_REF_TYPE=tag \
 GITHUB_REF_NAME=leptoskit_skribble/v0.1.1 GITHUB_REF="${1:-refs/tags/leptoskit_skribble/v0.1.1}" GITHUB_SHA="${2:-$PR284_COMMIT}" \
 STUB_RECORD_FILE="${3:-$LEPTOS_RECORD}" STUB_CONFIG_FILE="$LEPTOS_CONFIG" STUB_READINESS_FILE="$LEPTOS_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
 CARGO_RETRY_DELAY_SECONDS=0 PUBLISH_VERIFY_TIMEOUT_SECONDS=0 \
 "$PUBLISH_OWNED_SCRIPT" leptoskit_skribble/v0.1.1 --readiness "$LEPTOS_READINESS"
)
: >"$MC_LOG"
: >"$CURL_LOG"
out="$(run_leptos_tag)"
assert_eq "Independent Cargo tag publishes its own package" "leptoskit_skribble" "$(cat "$MC_LOG")"
assert_contains "Independent Cargo tag verifies crates.io" "https://crates.io/api/v1/crates/leptoskit_skribble|User-Agent:" "$(cat "$CURL_LOG")"
jq '(.record.package_publications[] | select(.package == "leptoskit_skribble")).registry = "pub_dev"' "$LEPTOS_RECORD" >"$TMP_ROOT/leptos-bad.json"
: >"$MC_LOG"
: >"$CURL_LOG"
if run_leptos_tag refs/tags/rust/v0.1.1 >/dev/null 2>&1 || run_leptos_tag "" 1111111111111111111111111111111111111111 >/dev/null 2>&1 || run_leptos_tag "" "" "$TMP_ROOT/leptos-bad.json" >/dev/null 2>&1; then
 fail "Independent Cargo tag rejects mismatched refs, commits and registries"
else
 pass "Independent Cargo tag rejects mismatched refs, commits and registries"
fi
assert_eq "Invalid independent Cargo runs attempt no uploads or verification" "" "$(cat "$MC_LOG" "$CURL_LOG")"

# 3c. skribble_charts/v0.4.1 and skribble_maps/v0.4.1
for companion in skribble_charts skribble_maps; do
	: >"$CURL_LOG"
	: >"$MC_LOG"
	(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
		STUB_RECORD_FILE="$PR284_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
		STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
		"$PUBLISH_OWNED_SCRIPT" "${companion}/v0.4.1" --readiness "$PR284_READINESS") >/dev/null
	assert_eq "${companion}/v0.4.1 publishes only ${companion}" "$companion" "$(cat "$MC_LOG")"
	assert_eq "${companion}/v0.4.1 verifies against pub.dev" \
		"https://pub.dev/api/packages/${companion}|" "$(cat "$CURL_LOG")"
	cat "$CURL_LOG" >>"$ALL_CURL_LOG"
done

# 3d. skribble_site/v1.1.0 (no registry packages)
: >"$CURL_LOG"
: >"$MC_LOG"
out="$(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
	STUB_RECORD_FILE="$PR284_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
	STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
	"$PUBLISH_OWNED_SCRIPT" skribble_site/v1.1.0 --readiness "$PR284_READINESS")"
assert_contains "skribble_site/v1.1.0 skips registry publishing" "owns no package that is published to a registry" "$out"
assert_eq "skribble_site/v1.1.0 makes zero registry calls" "0" "$(wc -l <"$CURL_LOG" | tr -d ' ')"

# Combined check across all 21 publications in PR #284: 19 pub.dev + 2 crates.io = 21.
assert_eq "PR #284 routes all 21 publications (19 pub.dev + 2 crates.io)" \
	"21" "$(wc -l <"$ALL_CURL_LOG" | tr -d ' ')"
assert_eq "PR #284 routes exactly 19 publications to pub.dev" \
	"19" "$(grep -c '^https://pub\.dev/api/packages/' "$ALL_CURL_LOG")"
assert_eq "PR #284 routes exactly 2 publications to crates.io" \
	"2" "$(grep -c '^https://crates\.io/api/v1/crates/' "$ALL_CURL_LOG")"

# 3e. npm routing by record.package_publications[].registry (both scoped and unscoped!).
NPM_RECORD="$TMP_ROOT/npm-record.json"
cat >"$NPM_RECORD" <<'EOF'
{
  "record_commit": "3333333333333333333333333333333333333333",
  "record": {
    "release_targets": [
      {
        "id": "js",
        "kind": "group",
        "version": "0.1.0",
        "version_format": "namespaced",
        "tag": true,
        "release": true,
        "tag_name": "js/v0.1.0",
        "members": ["@skribble.dev/rough", "skribble-cli"]
      }
    ],
    "package_publications": [
      { "package": "@skribble.dev/rough", "ecosystem": "npm", "registry": "npm", "version": "0.1.0" },
      { "package": "skribble-cli", "ecosystem": "npm", "registry": "npm", "version": "0.1.0" }
    ]
  }
}
EOF
NPM_READINESS="$TMP_ROOT/npm-readiness.json"
cat >"$NPM_READINESS" <<'EOF'
{"publish_order": ["@skribble.dev/rough", "skribble-cli"]}
EOF
: >"$CURL_LOG"
: >"$MC_LOG"
(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
	STUB_RECORD_FILE="$NPM_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
	STUB_READINESS_FILE="$NPM_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
	"$PUBLISH_OWNED_SCRIPT" js/v0.1.0 --readiness "$NPM_READINESS") >/dev/null
assert_contains "Scoped npm package routes to registry.npmjs.org" \
	"https://registry.npmjs.org/@skribble.dev%2frough|" "$(cat "$CURL_LOG")"
assert_contains "Unscoped npm package routes to registry.npmjs.org (not pub.dev)" \
	"https://registry.npmjs.org/skribble-cli|" "$(cat "$CURL_LOG")"

# The npm tag of a release that also publishes trusted pub.dev packages
# hides its ref from Monochange's planner, and gives it back to pnpm.
NPM_ACTIONS_RECORD="$TMP_ROOT/npm-actions-record.json"
jq --arg sha "$PR284_COMMIT" '.resolved_commit = $sha | .record_commit = $sha' "$NPM_RECORD" >"$NPM_ACTIONS_RECORD"
NPM_CONFIG="$TMP_ROOT/npm-config.json"
jq '.config.packages += [{"id":"@skribble.dev/rough", "path":"js/rough", "publish":{"enabled":true}}, {"id":"skribble-cli", "path":"js/cli", "publish":{"enabled":true}}]' "$PR284_CONFIG" >"$NPM_CONFIG"
run_npm_tag() (
	cd "$ROOT_DIR"
	PATH="$PUB_STUB_BIN:$PATH" GITHUB_ACTIONS=true GITHUB_REF_TYPE=tag \
		GITHUB_REF_NAME=js/v0.1.0 GITHUB_REF="${1:-refs/tags/js/v0.1.0}" GITHUB_SHA="${2:-$PR284_COMMIT}" \
		STUB_RECORD_FILE="${3:-$NPM_ACTIONS_RECORD}" STUB_CONFIG_FILE="$NPM_CONFIG" \
		STUB_READINESS_FILE="$NPM_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" STUB_PNPM_LOG="$PNPM_LOG" \
		PUBLISH_VERIFY_TIMEOUT_SECONDS=0 \
		"$PUBLISH_OWNED_SCRIPT" js/v0.1.0 --readiness "$NPM_READINESS"
)
: >"$CURL_LOG"
: >"$MC_LOG"
: >"$PNPM_LOG"
run_npm_tag >/dev/null
assert_eq "npm tag publishes its own packages in a pub.dev release" \
	$'@skribble.dev/rough\nskribble-cli' "$(cat "$MC_LOG")"
assert_eq "pnpm publishes with the npm tag's ref for provenance" \
	$'publish --access public|refs/tags/js/v0.1.0\npublish --access public|refs/tags/js/v0.1.0' "$(cat "$PNPM_LOG")"
jq '(.record.package_publications[] | select(.package == "skribble-cli")).registry = "pub_dev"' "$NPM_ACTIONS_RECORD" >"$TMP_ROOT/npm-bad.json"
: >"$MC_LOG"
: >"$CURL_LOG"
if run_npm_tag refs/tags/v0.4.1 >/dev/null 2>&1 || run_npm_tag "" 1111111111111111111111111111111111111111 >/dev/null 2>&1 || run_npm_tag "" "" "$TMP_ROOT/npm-bad.json" >/dev/null 2>&1; then
	fail "npm tag rejects mismatched refs, commits and registries"
else
	pass "npm tag rejects mismatched refs, commits and registries"
fi
assert_eq "Invalid npm runs attempt no uploads or verification" "" "$(cat "$MC_LOG" "$CURL_LOG")"

# 3f. Cargo fail-twice + failure isolation: failing rust:skribble_rough retries
# once (2 attempts total), still attempts skribble_core, and exits 1.
: >"$CURL_LOG"
: >"$MC_LOG"
set +e
out="$(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
	STUB_RECORD_FILE="$PR284_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
	STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
	STUB_FAIL_PACKAGE="rust:skribble_rough" STUB_MISSING_URL_SUBSTR="/crates/skribble_rough" \
	CARGO_RETRY_DELAY_SECONDS=0 \
	"$PUBLISH_OWNED_SCRIPT" rust/v0.1.1 --readiness "$PR284_READINESS" 2>&1)"
rc=$?
set -e
assert_eq "Cargo fail-twice exits non-zero when retry also fails" "1" "$rc"
assert_eq "Cargo fail-twice retries once then continues to sibling crate" \
	$'rust:skribble_rough\nrust:skribble_rough\nskribble_core' "$(cat "$MC_LOG")"
assert_contains "Cargo fail-twice logs retry warning" \
	"failed to publish to crates.io; waiting 0s and retrying once" "$out"
assert_contains "Failure isolation reports missing crate on crates.io" \
	"MISSING     rust:skribble_rough (0.1.1 is not on crates.io)" "$out"
assert_contains "Failure isolation reports ok for sibling crate" \
	"ok          skribble_core (0.1.1 on crates.io)" "$out"

# 3f2. Cargo fail-once then succeed on retry (e.g. skribble_core waiting on
# crates.io index propagation after skribble_rough).
CARGO_RETRY_FLAG="$TMP_ROOT/cargo-retry-once"
touch "$CARGO_RETRY_FLAG"
: >"$CURL_LOG"
: >"$MC_LOG"
out="$(STUB_FAIL_ONCE_PACKAGE=skribble_core STUB_FAIL_ONCE_FLAG="$CARGO_RETRY_FLAG" run_rust_tag 2>&1)"
assert_eq "Cargo fail-once then succeed retries skribble_core once and passes" \
	$'rust:skribble_rough\nskribble_core\nskribble_core' "$(cat "$MC_LOG")"
assert_contains "Cargo fail-once logs retry warning" \
	"skribble_core failed to publish to crates.io; waiting 0s and retrying once" "$out"
assert_contains "Cargo fail-once verifies skribble_core ok on crates.io" \
	"ok          skribble_core (0.1.1 on crates.io)" "$out"
assert_not_contains "Cargo fail-once does not record publish failure after retry succeeds" \
	"publish failures this run" "$out"

# 3f3. Non-Cargo (pub_dev) failure does NOT retry.
: >"$CURL_LOG"
: >"$MC_LOG"
set +e
out="$(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
	STUB_RECORD_FILE="$PR284_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
	STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
	STUB_FAIL_PACKAGE="skribble_charts" STUB_MISSING_URL_SUBSTR="/packages/skribble_charts" \
	CARGO_RETRY_DELAY_SECONDS=0 \
	"$PUBLISH_OWNED_SCRIPT" skribble_charts/v0.4.1 --readiness "$PR284_READINESS" 2>&1)"
rc=$?
set -e
assert_eq "pub_dev failure exits non-zero" "1" "$rc"
assert_eq "pub_dev failure is attempted once (never retried)" "skribble_charts" "$(cat "$MC_LOG")"

# 3g. Delayed registry visibility polling for a just-uploaded crate.
FLAKY_FLAG="$TMP_ROOT/flaky-once"
touch "$FLAKY_FLAG"
: >"$CURL_LOG"
: >"$MC_LOG"
out="$(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
	STUB_RECORD_FILE="$PR284_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
	STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
	STUB_FLAKY_ONCE_FILE="$FLAKY_FLAG" PUBLISH_POLL_INTERVAL_SECONDS=0 \
	"$PUBLISH_OWNED_SCRIPT" rust/v0.1.1 --readiness "$PR284_READINESS")"
assert_contains "Delayed crates.io indexing prints waiting message for crates.io" \
	"crates.io has not listed it yet" "$out"
assert_contains "Delayed crates.io indexing succeeds on retry" \
	"ok          rust:skribble_rough (0.1.1 on crates.io)" "$out"

# 3h. Unknown registry fails loudly instead of falling back to pub.dev.
UNKNOWN_REG_RECORD="$TMP_ROOT/unknown-reg-record.json"
cat >"$UNKNOWN_REG_RECORD" <<'EOF'
{
  "record_commit": "4444444444444444444444444444444444444444",
  "record": {
    "release_targets": [
      { "id": "rust", "kind": "group", "version": "0.1.1", "version_format": "namespaced", "tag": true, "release": true, "tag_name": "rust/v0.1.1", "members": ["skribble_core"] }
    ],
    "package_publications": [
      { "package": "skribble_core", "ecosystem": "cargo", "registry": "unknown_registry", "version": "0.1.1" }
    ]
  }
}
EOF
: >"$CURL_LOG"
: >"$MC_LOG"
set +e
out="$(cd "$ROOT_DIR" && PATH="$PUB_STUB_BIN:$PATH" \
	STUB_RECORD_FILE="$UNKNOWN_REG_RECORD" STUB_CONFIG_FILE="$PR284_CONFIG" \
	STUB_READINESS_FILE="$PR284_READINESS" STUB_CURL_LOG="$CURL_LOG" STUB_MC_LOG="$MC_LOG" \
	"$PUBLISH_OWNED_SCRIPT" rust/v0.1.1 --readiness "$PR284_READINESS" 2>&1)"
rc=$?
set -e
assert_eq "Unknown registry exits non-zero" "1" "$rc"
assert_contains "Unknown registry reports unsupported registry" "unsupported registry 'unknown_registry'" "$out"
assert_eq "Unknown registry makes zero HTTP calls" "0" "$(wc -l <"$CURL_LOG" | tr -d ' ')"

echo "=== 4. publish_github_release.sh: per-tag GitHub release creation & idempotency ==="

GH_REL_PLAN="$TMP_ROOT/release-plan.json"
cat >"$GH_REL_PLAN" <<'EOF'
{
  "releases": [
    { "tag_name": "v0.4.1", "name": "v0.4.1 (2026-11-24)", "body": "Main release notes", "prerelease": false, "draft": false, "generate_release_notes": false },
    { "tag_name": "leptoskit_skribble/v0.1.1", "name": "leptoskit_skribble v0.1.1", "body": "Integration notes", "prerelease": false, "draft": false, "generate_release_notes": false },
    { "tag_name": "rust/v0.1.1", "name": "rust v0.1.1 (2026-11-24)", "body": "Rust release notes", "prerelease": false, "draft": false, "generate_release_notes": false },
    { "tag_name": "skribble_charts/v0.4.1", "name": "skribble_charts v0.4.1 (2026-11-24)", "body": "Charts release notes", "prerelease": false, "draft": false, "generate_release_notes": false },
    { "tag_name": "skribble_maps/v0.4.1", "name": "skribble_maps v0.4.1 (2026-11-24)", "body": "Maps release notes", "prerelease": false, "draft": false, "generate_release_notes": false },
    { "tag_name": "skribble_site/v1.1.0", "name": "skribble.dev v1.1.0 (2026-11-24)", "body": "Site release notes", "prerelease": false, "draft": false, "generate_release_notes": false }
  ]
}
EOF

REL_STUB_BIN="$TMP_ROOT/rel-stub-bin"
mkdir -p "$REL_STUB_BIN"
REL_GH_LOG="$TMP_ROOT/rel-gh.log"

cat >"$REL_STUB_BIN/gh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ "$1" == "release" && "$2" == "view" ]]; then
	case "${STUB_RELEASE_STATE:-missing}" in
	published)
		printf 'false\n'
		exit 0
		;;
	draft)
		printf 'true\n'
		exit 0
		;;
	*)
		exit 1
		;;
	esac
fi
printf '%s\n' "$*" >>"$STUB_REL_GH_LOG"
EOF
chmod +x "$REL_STUB_BIN/gh"

# Main tag creates ONLY v0.4.1 with --verify-tag and --latest=true.
: >"$REL_GH_LOG"
PATH="$REL_STUB_BIN:$PATH" STUB_REL_GH_LOG="$REL_GH_LOG" STUB_RELEASE_STATE="missing" \
	"$PUBLISH_RELEASE_SCRIPT" v0.4.1 --plan "$GH_REL_PLAN" --output "$TMP_ROOT/rel-main.json" --repo openbudgetfun/skribble >/dev/null
assert_eq "v0.4.1 calls gh release create once" "1" "$(wc -l <"$REL_GH_LOG" | tr -d ' ')"
assert_contains "v0.4.1 uses --verify-tag" "--verify-tag" "$(cat "$REL_GH_LOG")"
assert_contains "v0.4.1 sets --latest=true" "--latest=true" "$(cat "$REL_GH_LOG")"
assert_not_contains "v0.4.1 never touches companion tags" "skribble_maps/v0.4.1" "$(cat "$REL_GH_LOG")"
assert_eq "v0.4.1 output action is created" "created" "$(jq -r '.action' "$TMP_ROOT/rel-main.json")"

# Namespaced tags each create ONLY their own tag with --latest=false.
for ns_tag in leptoskit_skribble/v0.1.1 rust/v0.1.1 skribble_charts/v0.4.1 skribble_maps/v0.4.1 skribble_site/v1.1.0; do
	: >"$REL_GH_LOG"
	PATH="$REL_STUB_BIN:$PATH" STUB_REL_GH_LOG="$REL_GH_LOG" STUB_RELEASE_STATE="missing" \
		"$PUBLISH_RELEASE_SCRIPT" "$ns_tag" --plan "$GH_REL_PLAN" --repo openbudgetfun/skribble >/dev/null
	assert_contains "$ns_tag creates its own release with --latest=false" \
		"release create $ns_tag --repo openbudgetfun/skribble --verify-tag" "$(cat "$REL_GH_LOG")"
	assert_contains "$ns_tag sets --latest=false" "--latest=false" "$(cat "$REL_GH_LOG")"
done

# Existing published release is skipped idempotently.
: >"$REL_GH_LOG"
PATH="$REL_STUB_BIN:$PATH" STUB_REL_GH_LOG="$REL_GH_LOG" STUB_RELEASE_STATE="published" \
	"$PUBLISH_RELEASE_SCRIPT" v0.4.1 --plan "$GH_REL_PLAN" --output "$TMP_ROOT/rel-existing.json" --repo openbudgetfun/skribble >/dev/null
assert_eq "Existing published release skips gh release create" "0" "$(wc -l <"$REL_GH_LOG" | tr -d ' ')"
assert_eq "Existing published release reports already_exists" "already_exists" "$(jq -r '.action' "$TMP_ROOT/rel-existing.json")"

# Existing draft release is promoted cleanly.
: >"$REL_GH_LOG"
PATH="$REL_STUB_BIN:$PATH" STUB_REL_GH_LOG="$REL_GH_LOG" STUB_RELEASE_STATE="draft" \
	"$PUBLISH_RELEASE_SCRIPT" rust/v0.1.1 --plan "$GH_REL_PLAN" --output "$TMP_ROOT/rel-draft.json" --repo openbudgetfun/skribble >/dev/null
assert_contains "Existing draft release is promoted with gh release edit" \
	"release edit rust/v0.1.1 --repo openbudgetfun/skribble --draft=false --latest=false" "$(cat "$REL_GH_LOG")"
assert_eq "Promoted draft reports promoted_draft" "promoted_draft" "$(jq -r '.action' "$TMP_ROOT/rel-draft.json")"

echo "=== 5. deploy_website.sh: single-owner website deploy including rust/v* ==="

SITE_REPO="$TMP_ROOT/site-repo"
mkdir -p "$SITE_REPO"
git -C "$SITE_REPO" init -q
printf 'hello\n' >"$SITE_REPO/README.md"
git -C "$SITE_REPO" add README.md
tree1="$(git -C "$SITE_REPO" write-tree)"
commit1="$(GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid \
	git -C "$SITE_REPO" commit-tree "$tree1" -m "release 0.4.1")"
git -C "$SITE_REPO" update-ref HEAD "$commit1"
git -C "$SITE_REPO" tag v0.4.1 "$commit1"
git -C "$SITE_REPO" tag rust/v0.1.1 "$commit1"
git -C "$SITE_REPO" tag leptoskit_skribble/v0.1.1 "$commit1"
git -C "$SITE_REPO" tag skribble_charts/v0.4.1 "$commit1"
git -C "$SITE_REPO" tag skribble_maps/v0.4.1 "$commit1"
git -C "$SITE_REPO" tag skribble_site/v1.1.0 "$commit1"

pushd "$SITE_REPO" >/dev/null
assert_contains "v0.4.1 owns website deploy on 5-tag commit" \
	"Would dispatch Docs Pages on main for v0.4.1." \
	"$("$DEPLOY_WEBSITE_SCRIPT" v0.4.1 --dry-run)"
for other in leptoskit_skribble/v0.1.1 rust/v0.1.1 skribble_charts/v0.4.1 skribble_maps/v0.4.1 skribble_site/v1.1.0; do
	assert_contains "$other yields website deploy to v0.4.1" \
		"v0.4.1 owns the website deploy" \
		"$("$DEPLOY_WEBSITE_SCRIPT" "$other" --dry-run)"
done

printf 'rust only\n' >>"$SITE_REPO/README.md"
git -C "$SITE_REPO" add README.md
tree2="$(git -C "$SITE_REPO" write-tree)"
commit2="$(GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.invalid GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.invalid \
	git -C "$SITE_REPO" commit-tree "$tree2" -p "$commit1" -m "release rust 0.1.2")"
git -C "$SITE_REPO" update-ref HEAD "$commit2"
git -C "$SITE_REPO" tag rust/v0.1.2 "$commit2"
git -C "$SITE_REPO" tag skribble_site/v1.1.1 "$commit2"

assert_contains "rust/v0.1.2 owns website deploy on rust+site commit" \
	"Would dispatch Docs Pages on main for rust/v0.1.2." \
	"$("$DEPLOY_WEBSITE_SCRIPT" rust/v0.1.2 --dry-run)"
assert_contains "skribble_site/v1.1.1 yields website deploy to rust/v0.1.2" \
	"rust/v0.1.2 owns the website deploy" \
	"$("$DEPLOY_WEBSITE_SCRIPT" skribble_site/v1.1.1 --dry-run)"
popd >/dev/null

echo "=== 6. publish.yml: release tag validation pattern in both publish and website jobs ==="

PUBLISH_WORKFLOW="$ROOT_DIR/.github/workflows/publish.yml"
regex_count="$(grep -c "tag_regex='" "$PUBLISH_WORKFLOW")"
assert_eq "publish.yml validates tag_regex in both publish and website jobs" "2" "$regex_count"
unique_regexes="$(sed -n "s/.*tag_regex='\([^']*\)'.*/\1/p" "$PUBLISH_WORKFLOW" | sort -u)"
assert_eq "publish and website jobs share identical tag_regex" "1" "$(wc -l <<<"$unique_regexes" | tr -d ' ')"

tag_regex="$unique_regexes"
for valid_tag in v0.4.1 leptoskit_skribble/v0.1.1 rust/v0.1.1 js/v0.1.0 skribble_charts/v0.4.1 skribble_maps/v0.4.1 skribble_site/v1.1.0 v1.0.0-rc.1 rust/v0.2.0-beta.1+build.2; do
	if [[ "$valid_tag" =~ $tag_regex ]]; then
		pass "tag_regex accepts valid release tag '$valid_tag'"
	else
		fail "tag_regex should accept valid release tag '$valid_tag'"
	fi
done

for invalid_tag in main v0.4 v01.2.3 other/v0.4.1 "v0.4.1;id" ../v0.4.1 v0.4.1/extra ""; do
	if [[ ! "$invalid_tag" =~ $tag_regex ]]; then
		pass "tag_regex rejects invalid tag '$invalid_tag'"
	else
		fail "tag_regex should reject invalid tag '$invalid_tag'"
	fi
done

echo "=== 7. attribute_release_pr.sh: monochange's signature stays on the last line ==="

# monochange.dev reads its release PR signature only from the body's last
# line, so the attribution must go above it (see attribute_release_pr.sh).
# shellcheck disable=SC2016
ATTRIBUTION='Created on behalf of Ifiok Jr. (`@ifiokjr`) by the Release PR workflow, set up with Claude Opus 5.5 (medium thinking).'
# shellcheck disable=SC2016
RELEASE_LINE='- group `main` -> `v0.4.2`'
MARKER='<!-- monochange-release-pr:v1:170bcba37974de35547f3c947944e22972fc79de2f35787fac944ebf31e79ca9 -->'
EXPECTED_BODY="$(printf '## Prepared release\n\n%s\n\n%s\n\n%s' "$RELEASE_LINE" "$ATTRIBUTION" "$MARKER")"

fresh_body="$(printf '## Prepared release\n\n%s\n\n%s\n' "$RELEASE_LINE" "$MARKER")"
out="$("$ATTRIBUTE_SCRIPT" --transform <<<"$fresh_body")"
assert_eq "a fresh monochange body gets the attribution above its signature" "$EXPECTED_BODY" "$out"
assert_eq "the signature is the body's last line" "$MARKER" "$(tail -n 1 <<<"$out")"

# PR #300's shape: an older workflow appended the attribution after the marker,
# and every later run failed with "not a verified monochange release request".
broken_body="$(printf '## Prepared release\n\n%s\n\n%s\n\n%s' "$RELEASE_LINE" "$MARKER" "$ATTRIBUTION")"
out="$("$ATTRIBUTE_SCRIPT" --transform <<<"$broken_body")"
assert_eq "an attribution after the signature moves above it" "$EXPECTED_BODY" "$out"

out="$("$ATTRIBUTE_SCRIPT" --transform <<<"$EXPECTED_BODY")"
assert_eq "an attributed body is left unchanged" "$EXPECTED_BODY" "$out"

crlf_body="$(printf '## Prepared release\r\n\r\n%s\r\n\r\n%s\r\n\r\n%s\r\n\r\n%s\r\n' "$RELEASE_LINE" "$ATTRIBUTION" "$MARKER" "$ATTRIBUTION")"
out="$("$ATTRIBUTE_SCRIPT" --transform <<<"$crlf_body")"
assert_eq "CRLF bodies and repeated attributions collapse to one attribution" "$EXPECTED_BODY" "$out"

out="$("$ATTRIBUTE_SCRIPT" --transform <<<"$(printf '## Prepared release\n\n%s\n' "$RELEASE_LINE")")"
assert_eq "a body without a signature gets the attribution at the end" "$ATTRIBUTION" "$(tail -n 1 <<<"$out")"

ATTR_STUB_BIN="$TMP_ROOT/attr-stub-bin"
mkdir -p "$ATTR_STUB_BIN"
cat >"$ATTR_STUB_BIN/gh" <<'EOF'
#!/usr/bin/env bash
# Stub gh for attribute_release_pr.sh: one open release PR whose body is in
# $STUB_PR_BODY_FILE; a PATCH records the new body in $STUB_PATCH_FILE.
set -euo pipefail
args=("$@")
if [[ " ${args[*]} " == *" --method PATCH "* ]]; then
	for arg in "${args[@]}"; do
		if [[ "$arg" == body=* ]]; then
			printf '%s' "${arg#body=}" >"$STUB_PATCH_FILE"
		fi
	done
	exit 0
fi
case "${args[1]}" in
*"/pulls?"*) echo 300 ;;
*/pulls/300) cat "$STUB_PR_BODY_FILE" ;;
*) echo "unexpected gh call: ${args[*]}" >&2 && exit 1 ;;
esac
EOF
chmod +x "$ATTR_STUB_BIN/gh"

printf '%s' "$broken_body" >"$TMP_ROOT/pr-body.md"
out="$(PATH="$ATTR_STUB_BIN:$PATH" STUB_PR_BODY_FILE="$TMP_ROOT/pr-body.md" STUB_PATCH_FILE="$TMP_ROOT/pr-patch.md" \
	"$ATTRIBUTE_SCRIPT" --repo openbudgetfun/skribble)"
assert_contains "a broken release PR body is repaired on GitHub" "Release PR #300: attribution placed above" "$out"
assert_eq "the repaired body ends with the signature" "$EXPECTED_BODY" "$(cat "$TMP_ROOT/pr-patch.md")"

printf '%s' "$EXPECTED_BODY" >"$TMP_ROOT/pr-body.md"
rm -f "$TMP_ROOT/pr-patch.md"
out="$(PATH="$ATTR_STUB_BIN:$PATH" STUB_PR_BODY_FILE="$TMP_ROOT/pr-body.md" STUB_PATCH_FILE="$TMP_ROOT/pr-patch.md" \
	"$ATTRIBUTE_SCRIPT" --repo openbudgetfun/skribble)"
assert_contains "an attributed release PR is not patched again" "already carries the attribution" "$out"
if [[ ! -e "$TMP_ROOT/pr-patch.md" ]]; then
	pass "no PATCH is sent for an attributed release PR"
else
	fail "no PATCH is sent for an attributed release PR"
fi

RELEASE_WORKFLOW="$ROOT_DIR/.github/workflows/release.yml"
assert_eq "release.yml runs attribute_release_pr.sh before and after monochange run release" "2" \
	"$(grep -c 'scripts/release/attribute_release_pr.sh' "$RELEASE_WORKFLOW")"
# shellcheck disable=SC2016
assert_not_contains "release.yml no longer appends to the release PR body itself" '"${body}"$' "$(cat "$RELEASE_WORKFLOW")"

echo "=== 8. publish_fonts.sh: dry run includes SkribbleMono Nerd Font archives ==="

assert_contains "publish_fonts.sh invokes nerd_fonts.dart" \
	"packages/skribble_font_roughen/bin/nerd_fonts.dart" "$(cat "$SCRIPT_DIR/publish_fonts.sh")"
assert_contains "publish.yml attaches font zips via publish_fonts.sh" \
	"./scripts/release/publish_fonts.sh" "$(cat "$PUBLISH_WORKFLOW")"

FONTS_STUB_BIN="$TMP_ROOT/fonts-stub-bin"
mkdir -p "$FONTS_STUB_BIN"
FONTS_DART_LOG="$TMP_ROOT/fonts-dart.log"

cat >"$FONTS_STUB_BIN/zip" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
# Stub zip: create the archive path (first non-flag argument).
for arg in "$@"; do
	if [[ "$arg" != -* ]]; then
		touch "$arg"
		exit 0
	fi
done
exit 1
EOF
chmod +x "$FONTS_STUB_BIN/zip"

cat >"$FONTS_STUB_BIN/fontforge" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$FONTS_STUB_BIN/fontforge"

cat >"$FONTS_STUB_BIN/python3" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$FONTS_STUB_BIN/python3"

cat >"$FONTS_STUB_BIN/dart" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >>"$STUB_FONTS_DART_LOG"
out_dir=""
tag=""
while [[ $# -gt 0 ]]; do
	case "$1" in
	--output)
		out_dir="$2"
		shift 2
		;;
	--tag)
		tag="$2"
		shift 2
		;;
	*)
		shift
		;;
	esac
done
mkdir -p "$out_dir"
for level in Gentle Playful Expressive; do
	touch "$out_dir/SkribbleMono${level}NerdFont-${tag}.zip"
done
EOF
chmod +x "$FONTS_STUB_BIN/dart"

latest_main_tag="$(git -C "$ROOT_DIR" tag --list 'v[0-9]*' --sort=-v:refname | head -n1)"
if [[ -n "$latest_main_tag" ]]; then
	: >"$FONTS_DART_LOG"
	fonts_out="$(PATH="$FONTS_STUB_BIN:$PATH" STUB_FONTS_DART_LOG="$FONTS_DART_LOG" \
		"$SCRIPT_DIR/publish_fonts.sh" "$latest_main_tag" --dry-run)"
	assert_contains "publish_fonts.sh --dry-run invokes nerd_fonts.dart" \
		"packages/skribble_font_roughen/bin/nerd_fonts.dart" "$(cat "$FONTS_DART_LOG")"
	assert_contains "publish_fonts.sh --dry-run lists SkribbleMonoGentleNerdFont zip" \
		"SkribbleMonoGentleNerdFont-${latest_main_tag}.zip" "$fonts_out"
	assert_contains "publish_fonts.sh --dry-run lists SkribbleMonoPlayfulNerdFont zip" \
		"SkribbleMonoPlayfulNerdFont-${latest_main_tag}.zip" "$fonts_out"
	assert_contains "publish_fonts.sh --dry-run lists SkribbleMonoExpressiveNerdFont zip" \
		"SkribbleMonoExpressiveNerdFont-${latest_main_tag}.zip" "$fonts_out"
fi

echo "=== 9. sync_rust_versions.sh: rust group version sync and mismatch guard ==="

SYNC_SCRIPT="$SCRIPT_DIR/sync_rust_versions.sh"
SYNC_STUB_BIN="$TMP_ROOT/sync-stub-bin"
mkdir -p "$SYNC_STUB_BIN"
SYNC_CARGO_LOG="$TMP_ROOT/sync-cargo.log"

cat >"$SYNC_STUB_BIN/cargo" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >>"$STUB_CARGO_LOG"
EOF
chmod +x "$SYNC_STUB_BIN/cargo"

write_rust_workspace() {
	local dir="$1"
	local core_version="$2"
	local rough_version="$3"
	local leptos_version="$4"
	rm -rf "$dir"
	mkdir -p "$dir/rust/core" "$dir/rust/rough" "$dir/rust/leptoskit"
	git -C "$dir" init -q
	cat >"$dir/Cargo.toml" <<EOF
[workspace]
members = ["rust/*"]
resolver = "3"

[workspace.package]
version = "0.2.2"

[workspace.dependencies]
leptoskit = "0.5.1"
leptoskit_testing = "0.5.1"
leptoskit_web = "0.5.1"
skribble_core = { path = "rust/core", version = "0.2.2" }
skribble_rough = { path = "rust/rough", version = "0.2.2" }
leptoskit_skribble = { path = "rust/leptoskit", version = "0.6.0" }
EOF
	cat >"$dir/rust/core/Cargo.toml" <<EOF
[package]
name = "skribble_core"
version = "$core_version"

[dependencies]
skribble_rough = { workspace = true }
EOF
	cat >"$dir/rust/rough/Cargo.toml" <<EOF
[package]
name = "skribble_rough"
version = "$rough_version"
EOF
	cat >"$dir/rust/leptoskit/Cargo.toml" <<EOF
[package]
name = "leptoskit_skribble"
version = "$leptos_version"

[dependencies]
leptoskit = { workspace = true }
skribble_core = { workspace = true }
EOF
}

SYNC_OK_WS="$TMP_ROOT/sync-ok"
write_rust_workspace "$SYNC_OK_WS" 0.3.0 0.3.0 0.6.0
cp "$SYNC_OK_WS/rust/leptoskit/Cargo.toml" "$TMP_ROOT/sync-leptoskit-before.toml"
: >"$SYNC_CARGO_LOG"
out="$(cd "$SYNC_OK_WS" && PATH="$SYNC_STUB_BIN:$PATH" STUB_CARGO_LOG="$SYNC_CARGO_LOG" "$SYNC_SCRIPT" 2>&1)"
assert_eq "sync_rust_versions.sh succeeds when rust crates agree" "" "$out"
assert_eq "sync_rust_versions.sh sets [workspace.package].version to the rust group version" \
	'version = "0.3.0"' \
	"$(sed -n '/^\[workspace\.package\]$/,/^\[/p' "$SYNC_OK_WS/Cargo.toml" | grep '^version =')"
assert_eq "sync_rust_versions.sh pins skribble_core path dependency" \
	'skribble_core = { path = "rust/core", version = "0.3.0" }' \
	"$(grep '^skribble_core = ' "$SYNC_OK_WS/Cargo.toml")"
assert_eq "sync_rust_versions.sh pins skribble_rough path dependency" \
	'skribble_rough = { path = "rust/rough", version = "0.3.0" }' \
	"$(grep '^skribble_rough = ' "$SYNC_OK_WS/Cargo.toml")"
assert_eq "sync_rust_versions.sh leaves leptoskit_skribble path dependency unchanged" \
	'leptoskit_skribble = { path = "rust/leptoskit", version = "0.6.0" }' \
	"$(grep '^leptoskit_skribble = ' "$SYNC_OK_WS/Cargo.toml")"
assert_eq "sync_rust_versions.sh leaves crates.io leptoskit deps unchanged" \
	$'leptoskit = "0.5.1"\nleptoskit_testing = "0.5.1"\nleptoskit_web = "0.5.1"' \
	"$(grep '^leptoskit' "$SYNC_OK_WS/Cargo.toml" | grep -v '^leptoskit_skribble')"
if cmp -s "$TMP_ROOT/sync-leptoskit-before.toml" "$SYNC_OK_WS/rust/leptoskit/Cargo.toml"; then
	pass "sync_rust_versions.sh leaves rust/leptoskit/Cargo.toml unchanged"
else
	fail "sync_rust_versions.sh leaves rust/leptoskit/Cargo.toml unchanged"
fi
assert_eq "sync_rust_versions.sh runs cargo update --workspace" "update --workspace" "$(cat "$SYNC_CARGO_LOG")"

SYNC_MISMATCH_WS="$TMP_ROOT/sync-mismatch"
write_rust_workspace "$SYNC_MISMATCH_WS" 0.3.0 0.2.2 0.6.0
cp "$SYNC_MISMATCH_WS/Cargo.toml" "$TMP_ROOT/sync-mismatch-before.toml"
: >"$SYNC_CARGO_LOG"
set +e
out="$(cd "$SYNC_MISMATCH_WS" && PATH="$SYNC_STUB_BIN:$PATH" STUB_CARGO_LOG="$SYNC_CARGO_LOG" "$SYNC_SCRIPT" 2>&1)"
rc=$?
set -e
assert_eq "sync_rust_versions.sh fails when rust crate versions disagree" "1" "$rc"
assert_contains "sync_rust_versions.sh reports the rust crate versions that disagree" \
	"rust group version mismatch: rust/core/Cargo.toml has 0.3.0 but rust/rough/Cargo.toml has 0.2.2" "$out"
assert_eq "sync_rust_versions.sh does not rewrite Cargo.toml on mismatch" \
	"$(cat "$TMP_ROOT/sync-mismatch-before.toml")" "$(cat "$SYNC_MISMATCH_WS/Cargo.toml")"
assert_eq "sync_rust_versions.sh does not run cargo on mismatch" "" "$(cat "$SYNC_CARGO_LOG")"

echo
printf 'Results: %d passed, %d failed\n' "$PASSED" "$FAILED"
[[ "$FAILED" -eq 0 ]]
