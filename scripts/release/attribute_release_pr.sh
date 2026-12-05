#!/usr/bin/env bash
# Add the attribution line to the open release pull request while keeping
# monochange's signature on the body's last line.
#
# monochange.dev signs every release pull request it opens with a marker,
# `<!-- monochange-release-pr:v1:<hex> -->`, and only reads that marker from
# the last line of the body. When the marker is not on the last line, the next
# `monochange run release` fails with `422 ... pull request is not a verified
# monochange release request`, and the release pull request stops refreshing.
#
# So the attribution goes just above the marker, never after it. A body that
# already has text after the marker (as older runs of this workflow left it) is
# repaired: the marker moves back to the last line. The rewrite is idempotent,
# so release.yml runs it both before `monochange run release` (to repair) and
# after it (to attribute the refreshed body).
#
# Usage:
#   ./scripts/release/attribute_release_pr.sh [OPTIONS]
#
# Options:
#   --transform           Read a body on stdin, print the rewritten body, and
#                         exit without calling GitHub
#   --repo <owner/repo>   GitHub repository (default: $GITHUB_REPOSITORY or
#                         openbudgetfun/skribble)
#   --base <branch>       Base branch of the release pull request (default: main)
#   --prefix <prefix>     Head branch prefix of the release pull request
#                         (default: chore/release, as in monochange.toml)
#   -h, --help            Show this help

set -euo pipefail

# shellcheck disable=SC2016
ATTRIBUTION='Created on behalf of Ifiok Jr. (`@ifiokjr`) by the Release PR workflow, set up with Claude Opus 5.5 (medium thinking).'
MARKER_PATTERN='^<!-- monochange-release-pr:v[0-9]+:[0-9a-fA-F]+ -->$'

usage() {
	sed -n '2,/^$/{s/^# \{0,1\}//;p}' "$0"
}

# Rewrite a release pull request body from stdin: drop any attribution lines,
# then print the prose, the attribution, and the last signature marker, in that
# order. A body without a marker gets the attribution at the end.
transform_body() {
	awk -v attribution="$ATTRIBUTION" -v pattern="$MARKER_PATTERN" '
		{ sub(/\r$/, "") }
		$0 == attribution { next }
		$0 ~ pattern { marker = $0; next }
		{ lines[++count] = $0 }
		END {
			while (count > 0 && lines[count] ~ /^[[:space:]]*$/) count--
			for (i = 1; i <= count; i++) print lines[i]
			if (count > 0) print ""
			print attribution
			if (marker != "") {
				print ""
				print marker
			}
		}
	'
}

REPO="${GITHUB_REPOSITORY:-openbudgetfun/skribble}"
BASE="main"
PREFIX="chore/release"
MODE="github"

while [[ $# -gt 0 ]]; do
	case "$1" in
	--transform)
		MODE="transform"
		shift
		;;
	--repo)
		REPO="$2"
		shift 2
		;;
	--base)
		BASE="$2"
		shift 2
		;;
	--prefix)
		PREFIX="$2"
		shift 2
		;;
	-h | --help)
		usage
		exit 0
		;;
	*)
		echo "Error: unknown option '$1'" >&2
		usage >&2
		exit 2
		;;
	esac
done

if [[ "$MODE" == "transform" ]]; then
	transform_body
	exit 0
fi

pr_number="$(
	gh api "repos/$REPO/pulls?state=open&base=$BASE&per_page=100" \
		--jq "[.[] | select(.head.ref | startswith(\"$PREFIX\"))][0].number // empty"
)"
if [[ -z "$pr_number" ]]; then
	echo "No open release PR to attribute."
	exit 0
fi

body="$(gh api "repos/$REPO/pulls/$pr_number" --jq '.body // ""')"
updated="$(transform_body <<<"$body")"
if [[ "$updated" == "$body" ]]; then
	echo "Release PR #$pr_number already carries the attribution above its signature."
	exit 0
fi

gh api \
	--method PATCH \
	"repos/$REPO/pulls/$pr_number" \
	--raw-field body="$updated" \
	>/dev/null
echo "Release PR #$pr_number: attribution placed above monochange's signature."
