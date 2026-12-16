// Measures rough engine generation, outline simplification, and SVG export
// costs.
//
// Run with:
//   dart run packages/skribble_rough/benchmark/rough_engine_benchmark.dart
import 'dart:io';

import 'package:skribble_rough/skribble_rough.dart';

final class _CountingSink implements InkOutlineSink {
  int moves = 0;
  int lines = 0;
  int quads = 0;
  int closes = 0;

  @override
  void moveTo(double x, double y) => moves++;

  @override
  void lineTo(double x, double y) => lines++;

  @override
  void quadraticTo(double cx, double cy, double x, double y) => quads++;

  @override
  void close() => closes++;
}

void main() {
  final cfg = DrawConfig.build(seed: 1);
  final fillerHachure = HachureFiller(
    FillerConfig.build(drawConfig: cfg.copyWith(), hachureGap: 7),
  );
  final shadowFiller = HachureFiller(FillerConfig.build(hachureGap: 3));
  final genCard = Generator(cfg, NoFiller());
  final genCardHachure = Generator(cfg, fillerHachure);
  final genShadow = Generator(cfg, shadowFiller);

  // Warm up JIT.
  for (var i = 0; i < 30; i++) {
    cfg.randomizer.reset();
    final d = genCard.roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
    final ink = DrawableInk(d, outlineWidth: 2, sketchWidth: 2);
    final sink = _CountingSink();
    for (final set in ink.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink, tolerance: 0.2);
      }
    }
  }

  // 1. Card 300x130 outline: raw vs RDP tolerance 0.2.
  const cardIters = 200;
  var rawQuads = 0;
  var rdpQuads = 0;

  var sw = Stopwatch()..start();
  for (var i = 0; i < cardIters; i++) {
    cfg.randomizer.reset();
    final d = genCard.roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
    final ink = DrawableInk(d, outlineWidth: 2, sketchWidth: 2);
    final sink = _CountingSink();
    for (final set in ink.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink);
      }
    }
    rawQuads = sink.quads;
  }
  sw.stop();
  final rawUs = sw.elapsedMicroseconds / cardIters;

  sw = Stopwatch()..start();
  for (var i = 0; i < cardIters; i++) {
    cfg.randomizer.reset();
    final d = genCard.roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
    final ink = DrawableInk(d, outlineWidth: 2, sketchWidth: 2);
    final sink = _CountingSink();
    for (final set in ink.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink, tolerance: 0.2);
      }
    }
    rdpQuads = sink.quads;
  }
  sw.stop();
  final rdpUs = sw.elapsedMicroseconds / cardIters;

  // 2. Hatched card 300x130 (hachureGap: 7): inkSketch true vs false.
  const hatchIters = 50;
  var hatchInkQuads = 0;
  var hatchFastQuads = 0;

  sw = Stopwatch()..start();
  for (var i = 0; i < hatchIters; i++) {
    cfg.randomizer.reset();
    fillerHachure.config.drawConfig.randomizer.reset();
    final d = genCardHachure.roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
    final ink = DrawableInk(d, outlineWidth: 2, sketchWidth: 2);
    final sink = _CountingSink();
    for (final set in ink.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink);
      }
    }
    hatchInkQuads = sink.quads;
  }
  sw.stop();
  final hatchInkUs = sw.elapsedMicroseconds / hatchIters;

  sw = Stopwatch()..start();
  for (var i = 0; i < hatchIters; i++) {
    cfg.randomizer.reset();
    fillerHachure.config.drawConfig.randomizer.reset();
    final d = genCardHachure.roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
    final ink = DrawableInk(
      d,
      outlineWidth: 2,
      sketchWidth: 2,
      inkSketch: false,
    );
    final sink = _CountingSink();
    for (final set in ink.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink, tolerance: 0.2);
      }
    }
    hatchFastQuads = sink.quads;
  }
  sw.stop();
  final hatchFastUs = sw.elapsedMicroseconds / hatchIters;

  // 3. Elevated button shadow (140x48, hachureGap: 3, hairline 0.1px).
  sw = Stopwatch()..start();
  for (var i = 0; i < hatchIters; i++) {
    cfg.randomizer.reset();
    shadowFiller.config.drawConfig.randomizer.reset();
    final d = genShadow.roundedRectangle(2, 2, 136, 44, 10, 10, 10, 10);
    final ink = DrawableInk(d, outlineWidth: 0.5, sketchWidth: 0.1);
    final sink = _CountingSink();
    for (final set in ink.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink);
      }
    }
  }
  sw.stop();
  final shadowInkUs = sw.elapsedMicroseconds / hatchIters;

  sw = Stopwatch()..start();
  for (var i = 0; i < hatchIters; i++) {
    cfg.randomizer.reset();
    shadowFiller.config.drawConfig.randomizer.reset();
    final d = genShadow.roundedRectangle(2, 2, 136, 44, 10, 10, 10, 10);
    final ink = DrawableInk(
      d,
      outlineWidth: 0.5,
      sketchWidth: 0.1,
      inkSketch: false,
    );
    final sink = _CountingSink();
    for (final set in ink.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink, tolerance: 0.2);
      }
    }
  }
  sw.stop();
  final shadowFastUs = sw.elapsedMicroseconds / hatchIters;

  // 4. SvgInkOutline vs CompactSvgInkOutline on 300x130 card outline.
  cfg.randomizer.reset();
  final cardDrawable = genCard.roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
  final cardInk = DrawableInk(cardDrawable, outlineWidth: 2, sketchWidth: 2);

  var svgBytes = 0;
  sw = Stopwatch()..start();
  for (var i = 0; i < 100; i++) {
    final sink = SvgInkOutline();
    for (final set in cardInk.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink);
      }
    }
    svgBytes = sink.toString().length;
  }
  sw.stop();
  final svgUs = sw.elapsedMicroseconds / 100;

  var compactBytes = 0;
  sw = Stopwatch()..start();
  for (var i = 0; i < 100; i++) {
    final sink = CompactSvgInkOutline();
    for (final set in cardInk.sets) {
      for (final stroke in set.strokes ?? const <InkStroke>[]) {
        stroke.writeOutline(sink, tolerance: 0.25);
      }
    }
    compactBytes = sink.toString().length;
  }
  sw.stop();
  final compactUs = sw.elapsedMicroseconds / 100;

  stdout
    ..writeln(
      'Card 300x130 outline        : '
      'raw=${rawUs.toStringAsFixed(0)} us ($rawQuads quads) -> '
      'rdp(0.2)=${rdpUs.toStringAsFixed(0)} us ($rdpQuads quads, '
      '${(rawQuads / rdpQuads).toStringAsFixed(1)}x fewer quads)',
    )
    ..writeln(
      'Card 300x130 hatched(gap=7) : '
      'inkSketch=true ${hatchInkUs.toStringAsFixed(0)} us ($hatchInkQuads quads) -> '
      'inkSketch=false+rdp ${hatchFastUs.toStringAsFixed(0)} us ($hatchFastQuads quads, '
      '${(hatchInkUs / hatchFastUs).toStringAsFixed(1)}x faster)',
    )
    ..writeln(
      'Elevated shadow (140x48 g=3): '
      'inkSketch=true ${shadowInkUs.toStringAsFixed(0)} us -> '
      'inkSketch=false+rdp ${shadowFastUs.toStringAsFixed(0)} us '
      '(${(shadowInkUs / shadowFastUs).toStringAsFixed(1)}x faster)',
    )
    ..writeln(
      'Card 300x130 SVG outline    : '
      'SvgInkOutline=${svgUs.toStringAsFixed(0)} us ($svgBytes B) -> '
      'CompactSvgInkOutline=${compactUs.toStringAsFixed(0)} us ($compactBytes B, '
      '${(svgBytes / compactBytes).toStringAsFixed(1)}x smaller)',
    );
}
