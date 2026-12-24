import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_icons_material/skribble_icons_material.dart';
import 'package:skribble_maps/skribble_maps.dart';

/// A walk across London on a hand-drawn map: tap a pin to read about the stop.
void main() {
  // Pin category glyphs come from the rough Material icon catalog.
  registerSkribbleMaterialIcons();
  runApp(
    SkribbleApp(
      title: 'A walk in the City',
      // The map takes its streets, parks, and water from the theme too.
      wiredTheme: WiredThemeData.colorway(WiredColorway.sunny),
      darkWiredTheme: WiredThemeData.colorway(
        WiredColorway.sunny,
        brightness: Brightness.dark,
      ),
      home: const MapExample(),
    ),
  );
}

/// A map with three stops, the route between them, and a note about each.
class MapExample extends StatefulWidget {
  /// Creates the example screen.
  const MapExample({super.key});

  @override
  State<MapExample> createState() => _MapExampleState();
}

class _MapExampleState extends State<MapExample> {
  static const List<(String, String, WiredMapPinIcon, LatLng)> _stops = [
    (
      "Postman's Park",
      'Start under the trees with a coffee.',
      WiredMapPinIcon.coffee,
      LatLng(51.5168, -.0976),
    ),
    (
      "St Paul's Cathedral",
      'Look up. The dome is 111 metres tall.',
      WiredMapPinIcon.favorite,
      LatLng(51.5138, -.0984),
    ),
    (
      'Tate Modern',
      'Cross the river for some modern art.',
      WiredMapPinIcon.gallery,
      LatLng(51.5076, -.0994),
    ),
  ];

  var _picked = 0;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final (name, note, _, _) = _stops[_picked];

    return WiredScaffold(
      appBar: const WiredAppBar(title: Text('A walk in the City')),
      body: WiredMap(
        initialCenter: const LatLng(51.5112, -.0984),
        initialZoom: 14.2,
        semanticLabel: 'Map of the City of London',
        children: [
          WiredMapFeatureLayer(
            features: [
              WiredMapPolyline(
                points: [for (final (_, _, _, point) in _stops) point],
                color: theme.accentColor,
                strokeWidth: 4,
                semanticLabel: 'Walking route',
              ),
            ],
          ),
          WiredMapMarkerLayer(
            markers: [
              for (final (i, (name, _, icon, point)) in _stops.indexed)
                WiredMapMarker(
                  point: point,
                  semanticLabel: name,
                  onTap: () => setState(() => _picked = i),
                  child: WiredMapPin(
                    icon: icon,
                    // The same colour as the stop's note below.
                    fillColor: theme.accentAt(i),
                  ),
                ),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 56),
              child: SizedBox(
                width: 480,
                child: WiredCard(
                  height: null,
                  color: theme.accentAt(_picked),
                  child: WiredListTile(
                    leading: Text(
                      '${_picked + 1}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    title: Text(name),
                    subtitle: Text(note),
                    showDivider: false,
                  ),
                ),
              ),
            ),
          ),
          // The OpenFreeMap tiles ask for this credit.
          const Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: WiredMapAttribution(
                text: '© OpenStreetMap contributors · OpenFreeMap',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
