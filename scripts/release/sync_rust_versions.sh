#!/usr/bin/env bash
# Syncs the Rust workspace version and internal path dependencies to the rust
# group version in the crate manifests, then refreshes Cargo.lock. monochange
# runs this after it rewrites versions.
#
# monochange bumps each Cargo package's [package].version, but
# leptoskit_skribble (rust/leptoskit) is an independent release line in the same
# Cargo workspace, so monochange no longer bumps the root
# [workspace.package].version. Read the rust group version from rust/core and
# rust/rough, require both to agree, and write it into [workspace.package]
# plus only the skribble_core/skribble_rough path dependencies. Leave
# leptoskit_skribble and the crates.io leptoskit* dependencies untouched.
#
# monochange also matches dependencies by package name across ecosystems, and
# the Dart engine is also called skribble_rough, so the release can write the
# Dart version into the Rust workspace's `skribble_rough` dependency. Resetting
# the internal path entries here keeps them on the rust group version.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

section_version() {
	awk -v header="$2" '
		$0 == header { in_section = 1; next }
		/^\[/ { in_section = 0 }
		in_section && /^version = "[^"]*"$/ {
			value = $0
			sub(/^version = "/, "", value)
			sub(/"$/, "", value)
			print value
			exit
		}
	' "$1"
}

core_version="$(section_version rust/core/Cargo.toml "[package]")"
rough_version="$(section_version rust/rough/Cargo.toml "[package]")"
if [ -z "$core_version" ] || [ -z "$rough_version" ]; then
	echo "error: could not read [package].version from rust/core/Cargo.toml ('${core_version}') and rust/rough/Cargo.toml ('${rough_version}')" >&2
	exit 1
fi
if [ "$core_version" != "$rough_version" ]; then
	echo "error: rust group version mismatch: rust/core/Cargo.toml has ${core_version} but rust/rough/Cargo.toml has ${rough_version}" >&2
	exit 1
fi
version="$core_version"

workspace_version="$(section_version Cargo.toml "[workspace.package]")"
if [ -z "$workspace_version" ]; then
	echo "error: no [workspace.package] version in Cargo.toml" >&2
	exit 1
fi

awk -v version="$version" '
	BEGIN { section = ""; replacement = "version = \"" version "\"" }
	/^\[/ { section = $0 }
	section == "[workspace.package]" && /^version = "[^"]*"$/ {
		print replacement
		next
	}
	section == "[workspace.dependencies]" && /^[A-Za-z0-9_-]+ = \{ path = "rust\/(core|rough)"/ {
		sub(/version = "[^"]*"/, replacement)
	}
	{ print }
' Cargo.toml >Cargo.toml.next
mv Cargo.toml.next Cargo.toml

cargo update --workspace
