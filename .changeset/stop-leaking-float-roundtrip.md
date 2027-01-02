---
leptoskit_skribble: patch
---

# Stop enabling serde_json/float_roundtrip in published WASM builds

Removed `float_roundtrip` from the workspace-wide `serde_json` dependency in `Cargo.toml` and scoped it strictly to `skribble_rough`'s `[dev-dependencies]` where Dart parity fixtures need exact float roundtripping. Published `leptoskit_skribble` builds with the `geojson` feature enabled no longer pull `serde_json`'s extra float-parsing tables into WebAssembly bundles.
