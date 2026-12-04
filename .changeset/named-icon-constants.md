---
skribble_icons_lucide: minor
skribble_icons_bxs: minor
skribble_icons_cib: minor
skribble_icons_simple: minor
skribble_emoji_gen: minor
---

# Name every icon as a constant so builds ship only the icons they use

Each Iconify set now has a class with one constant per icon: `LucideIcons`, `BxsIcons`, `CibIcons`, and `SimpleIcons`. Draw `WiredSvgIcon(data: LucideIcons.house)` and a release build keeps only the icons the app names, because the compiler drops every constant nothing references. Before, the only way in was a lookup by string, which kept the whole set: a web app that draws one Lucide icon by name builds to a 1.07 MB `main.dart.js`, and 2.33 MB when it looks the same icon up by string. Apps that copied the icons they use into their own constants with a script can name them here instead.

Members are the icon's name in lowerCamelCase (`a-arrow-down` is `aArrowDown`). A name that would start with a digit gets a leading `$` (`SimpleIcons.$1password`), a Dart reserved word gets a trailing `_`, and `_` keeps two numbers apart (`arrow-down-0-1` is `arrowDown0_1`). The `k…Icons` maps and the `lookup…ByIdentifier` functions are unchanged; the maps now point at the named constants. `skribble_emoji_gen` gains `iconMemberName` and `iconMemberNames`, which fail on a name clash rather than drop an icon.
