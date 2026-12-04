---
skribble: major
skribble_font_recursive: major
---

# Apps declare the Recursive faces they use

`skribble_font_recursive` no longer registers its 129 faces. Before, every app that depended on `skribble` bundled all of them, about 57 MiB, even with the default Skribble Noto Sketch lettering, because `skribble` depends on the package. The faces now live in `lib/fonts/`, and an app lists the ones it uses in its own pubspec, so it bundles only those.

An app that selects `WiredFont.casual`, `WiredFont.linear`, or `WiredFont.mono` adds the faces for its typeface and level. The new `pubspec_fonts` command prints the entries. By default it prints the four weights skribble's widgets use, upright, about 1.4 MiB:

```bash
dart run skribble_font_recursive:pubspec_fonts --font casual --level playful
```

```yaml
flutter:
  fonts:
    - family: SkribblePlayful
      fonts:
        - asset: packages/skribble_font_recursive/fonts/SkribblePlayful-Regular.ttf
          weight: 400
        # ...Medium 500, SemiBold 600, Bold 700
```

The families register under their plain names, so `WiredThemeData.fontPackage` and `WiredFont.package` are now null for them, and `qualifiedFontFamily` is the plain family name, such as `SkribblePlayful`. A `TextStyle` of your own drops `package: 'skribble_font_recursive'`:

```dart
// Before
TextStyle(fontFamily: 'SkribbleMonoPlayful', package: 'skribble_font_recursive')
// After
TextStyle(fontFamily: 'SkribbleMonoPlayful')
```

A `DefaultTextStyle` of your own that sets `package: theme.fontPackage` makes Flutter prefix a child's plain family with that package, so set it with `fontFamily: theme.qualifiedFontFamily` and no `package`, as `WiredTheme` does.

`WiredFont.package` is now `String?`. `WiredFont.assetPackage` and `WiredFont.assetPackageFor(family)` still name `skribble_font_recursive` as the package that ships the files. `skribble_font_recursive` exports `skribbleRecursiveFaces`, `selectRecursiveFaces`, and `recursivePubspecFonts` for building the entries from Dart.
