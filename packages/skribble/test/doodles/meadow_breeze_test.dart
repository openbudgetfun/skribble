import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/src/doodles/meadow_breeze.dart';

void main() {
  group('MeadowBreeze', () {
    late MeadowBreeze air;

    /// Lets [time] pass, a frame at a time.
    Future<void> wait(WidgetTester tester, Duration time) async {
      const frame = Duration(milliseconds: 16);
      for (var gone = Duration.zero; gone < time; gone += frame) {
        await tester.pump(frame);
      }
    }

    Future<void> open(WidgetTester tester) async {
      air = MeadowBreeze(const TestVSync());
      addTearDown(air.dispose);
      await tester.pumpWidget(const SizedBox());
    }

    testWidgets('is still until something moves the air', (tester) async {
      await open(tester);
      expect(air.still, isTrue);
      expect(air.leanAt(.5), 0);
      expect(air.turn, 0);

      // A pointer that comes to rest pushes nothing.
      air.brush(.5, 0, reach: .1);
      expect(air.still, isTrue);
    });

    testWidgets('leans the way it is pushed, most where it is pushed', (
      tester,
    ) async {
      await open(tester);
      air.brush(.5, .4, reach: .1);
      await wait(tester, const Duration(milliseconds: 100));
      expect(air.leanAt(.5), greaterThan(.05));
      expect(air.leanAt(.42), inExclusiveRange(0, air.leanAt(.5)));
      expect(air.leanAt(.9), moreOrLessEquals(0, epsilon: .001));

      air
        ..calm()
        ..brush(.5, -.4, reach: .1);
      await wait(tester, const Duration(milliseconds: 100));
      expect(air.leanAt(.5), lessThan(-.05));
      air.calm();
    });

    testWidgets('swings past upright and comes to rest', (tester) async {
      await open(tester);
      air.brush(.5, .4, reach: .1);
      final leans = <double>[];
      for (var i = 0; i < 400 && !air.still; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        leans.add(air.leanAt(.5));
      }
      expect(leans.any((lean) => lean < -.02), isTrue);
      expect(air.still, isTrue);
      expect(air.leanAt(.5), 0);
    });

    testWidgets('a gust travels outwards and fades', (tester) async {
      await open(tester);
      air.gust(.5, reach: .1);
      var (near, far) = (0.0, 0.0);
      int? nearAt;
      int? farAt;
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (air.leanAt(.55) > .02) nearAt ??= i;
        if (air.leanAt(.95) > .02) farAt ??= i;
        near = near < air.leanAt(.55) ? air.leanAt(.55) : near;
        far = far < air.leanAt(.95) ? air.leanAt(.95) : far;
        // The same on both sides, one leaning away from the other.
        expect(
          air.leanAt(.2),
          moreOrLessEquals(-air.leanAt(.8), epsilon: 1e-6),
        );
      }
      expect(nearAt, isNotNull);
      expect(farAt, greaterThan(nearAt!));
      expect(near, greaterThan(far));
      air.calm();
    });

    testWidgets('never bends a flower flat, however hard it is pushed', (
      tester,
    ) async {
      await open(tester);
      for (var i = 0; i < 40; i++) {
        air
          ..brush(.5, 5, reach: .1)
          ..gust(.4, reach: .1);
        await tester.pump(const Duration(milliseconds: 16));
        expect(air.leanAt(.5).abs(), lessThanOrEqualTo(.5));
      }
      air.calm();
    });

    testWidgets('a long frame does not jump ahead', (tester) async {
      await open(tester);
      air.brush(.5, .4, reach: .1);
      await tester.pump();
      await tester.pump(const Duration(seconds: 30));
      expect(air.still, isFalse);
      expect(air.leanAt(.5), greaterThan(.02));
      air.calm();
    });

    testWidgets('sails turn one way and slow to a stop', (tester) async {
      await open(tester);
      air.gust(.2, reach: .1);
      await wait(tester, const Duration(milliseconds: 100));
      final early = air.turn;
      expect(early, greaterThan(0));
      await wait(tester, const Duration(milliseconds: 100));
      expect(air.turn, greaterThan(early));
      while (!air.still) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(air.turn, greaterThan(early));
    });

    testWidgets('petals fly up from a tap, flutter down, and are gone', (
      tester,
    ) async {
      await open(tester);
      expect(air.petals, isEmpty);
      air.scatter(.3, .5);
      expect(air.petals, hasLength(9));
      expect(air.petals.every((petal) => petal.x == .3), isTrue);
      expect(air.petals.every((petal) => petal.up == .5), isTrue);
      expect(air.petals.map((petal) => petal.wash).toSet(), hasLength(9));

      await wait(tester, const Duration(milliseconds: 200));
      expect(air.petals.every((petal) => petal.up > .5), isTrue);
      // To both sides, and turning as they go.
      expect(air.petals.any((petal) => petal.aside < -.2), isTrue);
      expect(air.petals.any((petal) => petal.aside > .2), isTrue);
      expect(air.petals.map((petal) => petal.angle).toSet(), hasLength(9));
      expect(air.petals.every((petal) => petal.size == 1), isTrue);

      final high = [for (final petal in air.petals) petal.up];
      await wait(tester, const Duration(milliseconds: 700));
      for (final (i, petal) in air.petals.indexed) {
        expect(petal.up, lessThan(high[i] + 1));
      }
      while (!air.still) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(air.petals, isEmpty);
    });

    testWidgets('fast taps never fill the air with petals', (tester) async {
      await open(tester);
      for (var i = 0; i < 40; i++) {
        air.scatter(.5, .5);
      }
      expect(air.petals.length, inInclusiveRange(40, 72));
      air.calm();
      expect(air.petals, isEmpty);
    });

    testWidgets('a gust makes things jump: the nearer, the sooner and higher', (
      tester,
    ) async {
      await open(tester);
      expect(air.hopAt(.5), 0);
      air.gust(.5, reach: .1);
      var (near, far) = (0.0, 0.0);
      int? nearAt;
      int? farAt;
      for (var i = 0; i < 120 && !air.still; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final here = air.hopAt(.5);
        final there = air.hopAt(.9);
        expect(here, inInclusiveRange(0, .2));
        if (here > 0) nearAt ??= i;
        if (there > 0) farAt ??= i;
        near = near < here ? here : near;
        far = far < there ? there : far;
      }
      expect(near, greaterThan(.1));
      expect(far, inExclusiveRange(0, near));
      expect(farAt, greaterThan(nearAt!));
      expect(air.hopAt(.5), 0);
      air.calm();
    });

    testWidgets('a second tap waits until everything has landed', (
      tester,
    ) async {
      await open(tester);
      air.gust(.5, reach: .1);
      await wait(tester, const Duration(milliseconds: 200));
      final before = air.hopAt(.5);
      expect(before, greaterThan(.05));
      // Not thrown back to the ground, nor twice as high.
      air.gust(.5, reach: .1);
      expect(air.hopAt(.5), before);
      air.calm();
      expect(air.hopAt(.5), 0);
    });

    testWidgets('calm stills it at once and says so', (tester) async {
      await open(tester);
      var heard = 0;
      air.addListener(() => heard++);
      air.calm();
      expect(heard, 0);
      air.gust(.5, reach: .1);
      await wait(tester, const Duration(milliseconds: 100));
      heard = 0;
      air.calm();
      expect(heard, 1);
      expect(air.still, isTrue);
      expect(air.leanAt(.55), 0);
      expect(SchedulerBinding.instance.transientCallbackCount, 0);
    });
  });
}
