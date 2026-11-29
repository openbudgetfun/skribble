---
"@skribble.dev/rough": patch
"@skribble.dev/react": patch
"@skribble.dev/react-native": patch
"@skribble.dev/vue": patch
"@skribble.dev/svelte": patch
---

# Declare public npm access in the package manifests

The five `@skribble.dev/*` package manifests now set `publishConfig.access` to `"public"`, so scoped publishing defaults to public access explicitly instead of depending on a publish flag. With the access recorded in each manifest, the automated trusted-publishing workflow ships the `js` group cleanly as `0.1.1`.
