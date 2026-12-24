export 'map_lettering_native.dart'
    if (dart.library.js_interop) 'map_lettering_web.dart';

/// The names of the faces a basemap letters its names with.
enum MapLettering {
  /// The Noto Sans of a glyph server.
  served(
    regular: 'Noto Sans Regular',
    bold: 'Noto Sans Bold',
    italic: 'Noto Sans Italic',
  ),

  /// skribble Noto, as `loadMapLettering` adds it to a web page. MapLibre
  /// reads the weight and the slant from the end of a name.
  page(
    regular: 'skribble map',
    bold: 'skribble map bold',
    italic: 'skribble map italic',
  );

  const MapLettering({
    required this.regular,
    required this.bold,
    required this.italic,
  });

  /// The face of streets and places.
  final String regular;

  /// The face of towns and districts.
  final String bold;

  /// The face of rivers and lakes.
  final String italic;
}
