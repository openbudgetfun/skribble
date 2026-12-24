import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart'
    show MapLibreMethodChannel, MapLibrePlatform;
import 'package:skribble/skribble.dart';
import 'package:skribble_icons_material/skribble_icons_material.dart';
import 'package:skribble_maps/skribble_maps.dart';

import '../example/example.dart';

void main() {
  testWidgets(
    'the package example tells the story of the pin that is tapped',
    (tester) async {
      // An engine that answers every call and draws nothing.
      const engine = MethodChannel('plugins.flutter.io/maplibre_gl_0');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        engine,
        (_) async => null,
      );
      final createInstance = MapLibrePlatform.createInstance;
      MapLibrePlatform.createInstance = () {
        final platform = MapLibreMethodChannel();
        unawaited(platform.initPlatform(0));
        return platform;
      };
      addTearDown(() => MapLibrePlatform.createInstance = createInstance);

      registerSkribbleMaterialIcons();
      await tester.pumpWidget(const SkribbleApp(home: MapExample()));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(WiredMapPin), findsNWidgets(3));
      expect(find.text("Postman's Park"), findsOneWidget);

      await tester.tap(find.byType(WiredMapPin).at(1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text("St Paul's Cathedral"), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );
}
