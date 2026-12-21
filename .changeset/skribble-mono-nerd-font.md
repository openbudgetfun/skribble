---
skribble_font_roughen: minor
---

# Add SkribbleMono Nerd Font builder, release zips, and terminal guide

Add `bin/nerd_fonts.dart` to download and SHA-256-verify the pinned official Nerd Fonts patcher from `tool/asset_sources.txt`, patch all twelve `SkribbleMono` faces into standard `Nerd Font` and `--mono` `Nerd Font Mono` variants, verify representative icon codepoints and monospace metrics, and package three release zip archives. Wire archive generation into `publish_fonts.sh` / `publish:fonts` for main-group releases and publish a terminal installation and configuration guide at `docs/site/content/guides/nerd-fonts.md`.
