/// Whether MapLibre can letter a map in skribble Noto here.
///
/// Only its web engine draws with the fonts of the app. On Android and iOS it
/// needs a glyph server.
const bool canLetterMaps = false;

/// Does nothing: MapLibre draws with served glyphs on this platform.
void loadMapLettering() {}
