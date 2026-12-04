import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

/// A small tappable square standing in for a hand-drawn control.
class _Dot extends StatelessWidget {
  const _Dot({required this.onTap, this.size = 20});

  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox.square(dimension: size),
  );
}

void main() {
  group('WiredTapTarget', () {
    testWidgets('pads a small child to the 48 pixel minimum', (tester) async {
      await pumpWired(tester, WiredTapTarget(child: _Dot(onTap: () {})));

      expect(tester.getSize(find.byType(WiredTapTarget)), const Size(48, 48));
      expect(tester.getSize(find.byType(_Dot)), const Size(20, 20));
      expect(kWiredMinTapTarget, 48);
    });

    testWidgets('centres the child and keeps a larger child its size', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredTapTarget(child: _Dot(onTap: () {}, size: 60)),
      );
      expect(tester.getSize(find.byType(WiredTapTarget)), const Size(60, 60));

      await pumpWired(tester, WiredTapTarget(child: _Dot(onTap: () {})));
      expect(
        tester.getCenter(find.byType(_Dot)),
        tester.getCenter(find.byType(WiredTapTarget)),
      );
    });

    testWidgets('sends a tap in the padding to the child', (tester) async {
      var taps = 0;
      await pumpWired(tester, WiredTapTarget(child: _Dot(onTap: () => taps++)));

      final target = tester.getRect(find.byType(WiredTapTarget));
      await tester.tapAt(target.topLeft + const Offset(2, 2));
      await tester.tapAt(target.bottomRight - const Offset(2, 2));
      await tester.tap(find.byType(_Dot));

      expect(taps, 3);
    });

    testWidgets('ignores a tap outside its own area', (tester) async {
      var taps = 0;
      await pumpWired(
        tester,
        Row(
          children: [
            WiredTapTarget(child: _Dot(onTap: () => taps++)),
            const SizedBox(width: 40, height: 48),
          ],
        ),
      );

      final target = tester.getRect(find.byType(WiredTapTarget));
      await tester.tapAt(target.centerRight + const Offset(20, 0));

      expect(taps, 0);
    });

    testWidgets('shrink-wraps to the child and its taps', (tester) async {
      var taps = 0;
      await pumpWired(
        tester,
        Center(
          child: WiredTapTarget(
            size: WiredTapTargetSize.shrinkWrap,
            child: _Dot(onTap: () => taps++),
          ),
        ),
      );

      final target = tester.getRect(find.byType(WiredTapTarget));
      expect(target.size, const Size(20, 20));
      await tester.tapAt(target.topLeft - const Offset(4, 4));
      expect(taps, 0);
    });

    testWidgets('fits under small, zero, and tight constraints', (
      tester,
    ) async {
      await pumpWired(
        tester,
        WiredTapTarget(child: _Dot(onTap: () {})),
        surfaceSize: const Size(30, 30),
      );
      expect(tester.takeException(), isNull);

      await pumpWired(
        tester,
        WiredTapTarget(child: _Dot(onTap: () {})),
        surfaceSize: Size.zero,
      );
      expect(tester.takeException(), isNull);

      await pumpWired(
        tester,
        SizedBox(
          width: 100,
          height: 80,
          child: WiredTapTarget(child: _Dot(onTap: () {})),
        ),
      );
      expect(tester.getSize(find.byType(_Dot)), const Size(20, 20));
      expect(tester.getSize(find.byType(WiredTapTarget)), const Size(100, 80));
    });

    testWidgets('lays out without a child', (tester) async {
      await pumpWired(tester, const Center(child: WiredTapTarget()));

      expect(tester.getSize(find.byType(WiredTapTarget)), const Size(48, 48));
    });

    testWidgets('keeps the child semantics and direction-neutral centring', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpWiredRtl(
        tester,
        WiredTapTarget(
          child: Semantics(
            button: true,
            label: 'Mark done',
            child: _Dot(onTap: () {}),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Mark done'), findsOneWidget);
      expect(
        tester.getCenter(find.byType(_Dot)),
        tester.getCenter(find.byType(WiredTapTarget)),
      );
      handle.dispose();
    });
  });
}
