import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_maps/skribble_maps.dart';
import 'package:skribble_storybook/components/component_showcase.dart';
import 'package:skribble_storybook/components/page_scene.dart';
import 'package:skribble_storybook/components/page_title.dart';
import 'package:skribble_storybook/testing/map_keys.dart';
import 'package:skribble_storybook/widgets/storybook_back_button.dart';

enum _MapInk { paper, night }

enum _MapCity { london, dubai, tokyo }

/// Interactive showcase for the hand-drawn map package.
class MapsPage extends HookWidget {
  /// Creates the interactive map, optionally replacing its native basemap.
  const MapsPage({super.key, this.mapViewBuilder});

  /// Native map boundary used by deterministic widget tests.
  final WiredMapViewBuilder? mapViewBuilder;

  @override
  Widget build(BuildContext context) {
    final page = WiredTheme.of(context);
    final pageInk =
        page.textColor.computeLuminance() > page.fillColor.computeLuminance()
        ? _MapInk.night
        : _MapInk.paper;
    final ink = useState(pageInk);
    final city = useState(_MapCity.london);
    final selectedPlace = useState(_undecided);
    final mapReady = useState(false);
    final mapController = useMemoized(
      () => WiredMapController(
        initialCenter: _places[_MapCity.london]!.center,
        initialZoom: _places[_MapCity.london]!.zoom,
        minimumZoom: 2,
        maximumZoom: 18,
      ),
    );

    // The map starts with the day or night of the page around it, and can be
    // given the other. Its streets, pins, and buttons all follow this theme.
    final overlay = useMemoized(
      () => switch (ink.value) {
        final own when own == pageInk => page,
        _MapInk.paper => WiredThemeData.cuddly(),
        _MapInk.night => WiredThemeData.cuddly(brightness: Brightness.dark),
      },
      [page, ink.value],
    );

    final places = _places[city.value]!;

    useEffect(() => mapController.dispose, [mapController]);

    useEffect(() {
      unawaited(
        mapController.animateTo(places.center, zoom: places.zoom),
      );
      selectedPlace.value = _undecided;

      return null;
    }, [mapController, places]);

    Widget choices<T extends Enum>(
      Map<T, String> options,
      ValueNotifier<T> chosen,
    ) => Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final MapEntry(key: option, value: name) in options.entries)
          WiredChoiceChip(
            key: MapDemoKeys.choice(option.name),
            selected: chosen.value == option,
            onSelected: (_) {
              if (chosen.value == option) return;
              mapReady.value = false;
              chosen.value = option;
            },
            label: Text(name),
          ),
      ],
    );

    final controls = ShowcasePanel(
      index: 3,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          choices(const {
            _MapCity.london: 'London',
            _MapCity.dubai: 'Dubai',
            _MapCity.tokyo: 'Tokyo',
          }, city),
          choices(const {
            _MapInk.paper: 'Paper',
            _MapInk.night: 'Night',
          }, ink),
          _MapStatus(text: selectedPlace.value, ready: mapReady.value),
        ],
      ),
    );

    final stops = ShowcasePanel(
      index: 0,
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final place in places.markers)
            _Stop(
              place: place,
              chosen: selectedPlace.value == place.label,
              last: place == places.markers.last,
              onTap: () => selectedPlace.value = place.label,
            ),
        ],
      ),
    );

    final map = DemoPage(
      child: WiredTheme(
        data: overlay,
        child: WiredMap(
          key: MapDemoKeys.map,
          mapViewBuilder: mapViewBuilder,
          controller: mapController,
          minimumZoom: 2,
          maximumZoom: 18,
          gestureRecognizers: {
            Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
          },
          onMapIdle: () => mapReady.value = true,
          onCameraChanged: (_) => mapReady.value = false,
          children: [
            WiredMapFeatureLayer(
              semanticLabel: places.routeLabel,
              features: [
                WiredMapPolygon(
                  points: places.area,
                  fillColor: overlay.accentLike(WiredPalette.mint),
                  inkColor: overlay.borderColor,
                ),
                WiredMapPolyline(
                  points: places.route,
                  color: overlay.accentColor,
                  strokeWidth: 4,
                  seed: 91,
                ),
              ],
            ),
            WiredMapLocationLayer(
              point: LatLng(
                (places.route.first.latitude + places.route[1].latitude) / 2,
                (places.route.first.longitude + places.route[1].longitude) / 2,
              ),
              heading: 35,
              semanticLabel: 'Simulated current location',
            ),
            WiredMapMarkerLayer(
              markers: [
                for (final place in places.markers)
                  WiredMapMarker(
                    point: place.point,
                    // The next stop stands taller than the others.
                    width: selectedPlace.value == place.label ? 65 : 52,
                    height: selectedPlace.value == place.label ? 80 : 64,
                    semanticLabel: place.label,
                    onTap: () => selectedPlace.value = place.label,
                    onLongPress: () => selectedPlace.value = place.label,
                    child: WiredMapPin(
                      key: MapDemoKeys.pin(place.label),
                      icon: place.icon,
                      iconSize: selectedPlace.value == place.label ? 35 : 28,
                      seed: place.icon.index + 37,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    return WiredScaffold(
      appBar: WiredAppBar(
        contentWidth: kShowcaseBarWidth,
        leading: const StorybookBackButton(),
        title: const PageTitle('A little wander'),
      ),
      body: LayoutBuilder(
        builder: (context, page) {
          final wide = page.maxWidth >= kShowcaseTwoColumnWidth;
          final edge = wide ? 24.0 : 16.0;
          final side = math.max(edge, (page.maxWidth - 1240) / 2);
          // With room for it the controls stand beside the map, so the map is
          // on screen as soon as the page is.
          final beside = page.maxWidth >= 640;
          final gap = wide ? 24.0 : 16.0;
          return CustomScrollView(
            key: MapDemoKeys.scroll,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, edge, side, gap),
                sliver: SliverList.list(
                  children: [
                    const ShowcaseMeadow(
                      scene: PageScene.maps,
                      tagline: 'Good places. Little detours.',
                    ),
                    if (!beside) ...[SizedBox(height: gap), controls],
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 0, side, 16),
                sliver: SliverFillRemaining(
                  hasScrollBody: false,
                  child: SizedBox(
                    height: 320,
                    child: beside
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: gap,
                            children: [
                              SizedBox(
                                width: wide ? 340 : 260,
                                // As tall as its choices, and it scrolls on
                                // a window too low for them.
                                child: SingleChildScrollView(
                                  child: Column(
                                    spacing: gap,
                                    children: [controls, stops],
                                  ),
                                ),
                              ),
                              Expanded(child: map),
                            ],
                          )
                        : map,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

const _undecided = 'Tap a pin to choose the next stop';

class _MapPlaces {
  const _MapPlaces({
    required this.center,
    required this.zoom,
    required this.routeLabel,
    required this.route,
    required this.area,
    required this.markers,
  });

  final LatLng center;
  final double zoom;
  final String routeLabel;
  final List<LatLng> route;
  final List<LatLng> area;
  final List<_MapPlace> markers;
}

class _MapPlace {
  const _MapPlace({
    required this.point,
    required this.label,
    required this.note,
    required this.icon,
  });

  final LatLng point;
  final String label;

  /// Why to go.
  final String note;
  final WiredMapPinIcon icon;
}

const _places = <_MapCity, _MapPlaces>{
  _MapCity.london: _MapPlaces(
    center: LatLng(51.5242, -0.0778),
    zoom: 14.2,
    routeLabel: 'A walking route through Shoreditch',
    route: [
      LatLng(51.5228, -0.0810),
      LatLng(51.5235, -0.0790),
      LatLng(51.5242, -0.0778),
      LatLng(51.5251, -0.0758),
      LatLng(51.5260, -0.0740),
    ],
    area: [
      LatLng(51.5256, -0.0798),
      LatLng(51.5258, -0.0769),
      LatLng(51.5245, -0.0765),
      LatLng(51.5242, -0.0792),
    ],
    markers: [
      _MapPlace(
        point: LatLng(51.5228, -0.0810),
        label: 'Coffee stop',
        note: 'Flat whites and cinnamon buns.',
        icon: WiredMapPinIcon.coffee,
      ),
      _MapPlace(
        point: LatLng(51.5242, -0.0778),
        label: 'Brick Lane market',
        note: 'Records, bagels, and old maps.',
        icon: WiredMapPinIcon.market,
      ),
      _MapPlace(
        point: LatLng(51.5260, -0.0740),
        label: 'Gallery stop',
        note: 'Two rooms and a courtyard.',
        icon: WiredMapPinIcon.gallery,
      ),
    ],
  ),
  _MapCity.dubai: _MapPlaces(
    center: LatLng(25.1972, 55.2744),
    zoom: 14.4,
    routeLabel: 'A walking route through Downtown Dubai',
    route: [
      LatLng(25.1949, 55.2782),
      LatLng(25.1961, 55.2764),
      LatLng(25.1972, 55.2744),
      LatLng(25.1984, 55.2729),
      LatLng(25.1995, 55.2715),
    ],
    area: [
      LatLng(25.1989, 55.2730),
      LatLng(25.1982, 55.2760),
      LatLng(25.1963, 55.2757),
      LatLng(25.1967, 55.2728),
    ],
    markers: [
      _MapPlace(
        point: LatLng(25.1949, 55.2782),
        label: 'Coffee by the boulevard',
        note: 'Iced, with a view of the fountain.',
        icon: WiredMapPinIcon.coffee,
      ),
      _MapPlace(
        point: LatLng(25.1972, 55.2744),
        label: 'Dubai Mall',
        note: 'In for one thing, out with four.',
        icon: WiredMapPinIcon.market,
      ),
      _MapPlace(
        point: LatLng(25.1995, 55.2715),
        label: 'Burj Park',
        note: 'Shade, grass, and a good bench.',
        icon: WiredMapPinIcon.favorite,
      ),
    ],
  ),
  _MapCity.tokyo: _MapPlaces(
    center: LatLng(35.6595, 139.7005),
    zoom: 15,
    routeLabel: 'A walking route through Shibuya',
    route: [
      LatLng(35.6575, 139.6990),
      LatLng(35.6584, 139.6998),
      LatLng(35.6595, 139.7005),
      LatLng(35.6603, 139.7016),
      LatLng(35.6612, 139.7025),
    ],
    area: [
      LatLng(35.6606, 139.6992),
      LatLng(35.6608, 139.7017),
      LatLng(35.6592, 139.7019),
      LatLng(35.6590, 139.6994),
    ],
    markers: [
      _MapPlace(
        point: LatLng(35.6575, 139.6990),
        label: 'Coffee stop',
        note: 'A tiny bar behind the station.',
        icon: WiredMapPinIcon.coffee,
      ),
      _MapPlace(
        point: LatLng(35.6595, 139.7005),
        label: 'Shibuya crossing',
        note: 'Meet by the dog.',
        icon: WiredMapPinIcon.person,
      ),
      _MapPlace(
        point: LatLng(35.6612, 139.7025),
        label: 'Gallery stop',
        note: 'Prints on the third floor.',
        icon: WiredMapPinIcon.gallery,
      ),
    ],
  ),
};

/// One place on the walk: its pin, its name, and why to go.
class _Stop extends StatelessWidget {
  const _Stop({
    required this.place,
    required this.chosen,
    required this.last,
    required this.onTap,
  });

  final _MapPlace place;
  final bool chosen;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final marker = theme.accentLike(WiredPalette.sunshine);
    final name = Text(
      place.label,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: chosen ? theme.onColor(marker) : null,
      ),
    );
    return WiredListTile(
      key: MapDemoKeys.stop(place.label),
      onTap: onTap,
      showDivider: !last,
      leading: ExcludeSemantics(
        child: WiredMapPin(
          icon: place.icon,
          seed: place.icon.index + 37,
          width: 39,
          height: 48,
          iconSize: 21,
        ),
      ),
      title: chosen ? WiredHighlight(color: marker, child: name) : name,
      subtitle: Text(place.note),
    );
  }
}

/// Where to go next, and whether the map has caught up.
class _MapStatus extends HookWidget {
  const _MapStatus({required this.text, required this.ready});

  final String text;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final marker = theme.accentLike(WiredPalette.sunshine);
    final chosen = text != _undecided;
    final note = Text(
      text,
      key: MapDemoKeys.status,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: chosen ? theme.onColor(marker) : null,
      ),
    );
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          liveRegion: true,
          child: chosen ? WiredHighlight(color: marker, child: note) : note,
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            ready ? 'Map ready' : 'Loading map…',
            style: TextStyle(fontSize: 15, color: theme.secondaryTextColor),
          ),
        ),
      ],
    );
  }
}
