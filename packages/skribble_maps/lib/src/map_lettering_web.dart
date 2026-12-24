import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:skribble_maps/src/map_lettering.dart';
import 'package:web/web.dart' as web;

/// Whether MapLibre can letter a map in skribble Noto here.
const bool canLetterMaps = true;

const _asset =
    'packages/skribble_font_noto/assets/fonts/SkribbleNoto-Regular.ttf';

bool _added = false;

/// Adds skribble Noto to the fonts of the page, under the names of
/// [MapLettering.page].
///
/// Flutter loads its fonts for its own canvas only. MapLibre draws on another
/// one, waits for these faces, and lets the browser slant and thicken them.
/// The file is fetched when a map first needs it, from the cache if Flutter
/// has it already.
void loadMapLettering() {
  if (_added) return;
  _added = true;
  final source = 'url("${ui_web.assetManager.getAssetUrl(_asset)}")'.toJS;
  for (final name in [
    MapLettering.page.regular,
    MapLettering.page.bold,
    MapLettering.page.italic,
  ]) {
    web.document.fonts.add(web.FontFace(name, source));
  }
}
