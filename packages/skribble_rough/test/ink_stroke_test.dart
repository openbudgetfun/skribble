import 'package:skribble_rough/skribble_rough.dart';
import 'package:test/test.dart';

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
  group('Filler equality', () {
    test('fillers of the same runtime type and config compare equal', () {
      final configA = FillerConfig.build(
        drawConfig: DrawConfig.build(seed: 7),
        hachureGap: 6,
      );
      final configB = FillerConfig.build(
        drawConfig: DrawConfig.build(seed: 7),
        hachureGap: 6,
      );
      final configDifferent = FillerConfig.build(
        drawConfig: DrawConfig.build(seed: 7),
        hachureGap: 9,
      );

      expect(HachureFiller(configA), HachureFiller(configB));
      expect(HachureFiller(configA).hashCode, HachureFiller(configB).hashCode);
      expect(HachureFiller(configA), isNot(HachureFiller(configDifferent)));
      expect(HachureFiller(configA), isNot(SolidFiller(configA)));
      expect(SolidFiller(), SolidFiller());
      expect(NoFiller(), NoFiller());
    });
  });

  group('InkStroke RDP simplification', () {
    test('tolerance 0.2 reduces curve count by over 6x on a 300x130 card', () {
      final drawable = Generator(
        DrawConfig.build(seed: 1),
        NoFiller(),
      ).roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
      final ink = DrawableInk(drawable, outlineWidth: 2, sketchWidth: 2);

      final raw = _CountingSink();
      final simplified = _CountingSink();
      for (final set in ink.sets) {
        for (final stroke in set.strokes ?? const <InkStroke>[]) {
          stroke
            ..writeOutline(raw)
            ..writeOutline(simplified, tolerance: 0.2);
        }
      }

      expect(simplified.moves, raw.moves);
      expect(simplified.closes, raw.closes);
      expect(simplified.quads, lessThan(300));
      expect(raw.quads / simplified.quads, greaterThan(6));
    });

    test('zero and non-finite tolerance match the unsimplified outline', () {
      final stroke = InkStroke(
        [Op.move(PointD(0, 0)), Op.lineTo(PointD(120, 0))],
        width: 2,
        pen: RoughPen.ink,
      );
      final baseline = SvgInkOutline();
      stroke.writeOutline(baseline);

      for (final tol in [0.0, -1.0, double.nan, double.infinity]) {
        final sink = SvgInkOutline();
        stroke.writeOutline(sink, tolerance: tol);
        expect(sink.toString(), baseline.toString(), reason: 'tolerance=$tol');
      }
    });
  });

  group('CompactSvgInkOutline', () {
    test('shrinks card outline SVG by over 8x compared to SvgInkOutline', () {
      final drawable = Generator(
        DrawConfig.build(seed: 1),
        NoFiller(),
      ).roundedRectangle(4, 4, 292, 122, 16, 16, 16, 16);
      final ink = DrawableInk(drawable, outlineWidth: 2, sketchWidth: 2);

      final full = SvgInkOutline();
      final compact = CompactSvgInkOutline();
      for (final set in ink.sets) {
        for (final stroke in set.strokes ?? const <InkStroke>[]) {
          stroke
            ..writeOutline(full)
            ..writeOutline(compact);
        }
      }

      final fullStr = full.toString();
      final compactStr = compact.toString();
      expect(compactStr, startsWith('M'));
      expect(compactStr, endsWith('Z'));
      expect(fullStr.length / compactStr.length, greaterThan(8));
    });

    test('normalizes negative zero and trims trailing decimal zeros', () {
      final sink = CompactSvgInkOutline(tolerance: 0);
      sink
        ..moveTo(-0.0001, 10.0)
        ..lineTo(-5.5, 12.25)
        ..close();
      expect(sink.toString(), 'M0 10L-5.5 12.25Z');
    });
  });

  group('InkStroke.fromPoints', () {
    test('produces identical outlines to InkStroke(ops) for open and closed polylines', () {
      const xs = [4.0, 44.0, 44.0, 4.0];
      const ys = [4.0, 4.0, 28.0, 28.0];
      for (final closed in [false, true]) {
        final ops = <Op>[
          Op.move(PointD(xs.first, ys.first)),
          for (var i = 1; i < xs.length; i++) Op.lineTo(PointD(xs[i], ys[i])),
          if (closed) Op.lineTo(PointD(xs.first, ys.first)),
        ];
        for (final pen in [RoughPen.ink, RoughPen.brush, RoughPen.uniform]) {
          final fromOps = InkStroke(ops, width: 2.2, pen: pen, seed: 17);
          final fromPts = InkStroke.fromPoints(
            xs,
            ys,
            width: 2.2,
            pen: pen,
            closed: closed,
            seed: 17,
          );
          final sinkOps = SvgInkOutline();
          final sinkPts = SvgInkOutline();
          fromOps.writeOutline(sinkOps, tolerance: 0.1);
          fromPts.writeOutline(sinkPts, tolerance: 0.1);
          expect(
            sinkPts.toString(),
            sinkOps.toString(),
            reason: 'closed=$closed pen=$pen',
          );
        }
      }
    });
  });
}
