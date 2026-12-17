import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

void main() {
  Finder guide() => find.byType(WiredGuide);
  Finder butterfly() => find.byType(WiredDoodle);

  Future<void> show(
    WidgetTester tester,
    double position, {
    bool motion = true,
    bool reduced = false,
    Duration duration = const Duration(milliseconds: 560),
    double size = 40,
    double height = 200,
    TextDirection direction = TextDirection.ltr,
    VoidCallback? onTap,
  }) => tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: MediaQuery(
        data: MediaQueryData(
          disableAnimations: reduced,
          textScaler: TextScaler.linear(2),
        ),
        child: WiredMotion(
          enabled: motion,
          child: Center(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: height,
                child: WiredGuide.butterfly(
                  position: position,
                  size: size,
                  duration: duration,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Offset location(WidgetTester tester) =>
      tester.getCenter(butterfly()) - tester.getTopLeft(guide());

  testWidgets('rests at the requested step on first paint', (tester) async {
    await show(tester, 0.25);
    expect(tester.getSize(guide()), const Size(40, 200));
    expect(
      tester.widget<WiredDoodle>(butterfly()).kind,
      WiredDoodleKind.butterfly,
    );
    expect(location(tester).dy, closeTo(60, 0.01));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a decorative guide leaves the underlying control tappable', (
    tester,
  ) async {
    var tapped = false;
    await show(tester, 0.5, onTap: () => tapped = true);
    await tester.tapAt(tester.getCenter(butterfly()));
    expect(tapped, isTrue);
    expect(tester.widget<WiredDoodle>(butterfly()).semanticLabel, isNull);
  });

  testWidgets('flies in either direction and settles on the same drawing', (
    tester,
  ) async {
    await show(tester, 0);
    final original = tester.element(butterfly());
    await show(tester, 1);
    await tester.pump(const Duration(milliseconds: 280));
    expect(location(tester).dy, closeTo(100, 1));
    expect(location(tester).dx, lessThan(20));
    await tester.pumpAndSettle();
    expect(location(tester).dy, closeTo(180, 0.01));
    await show(tester, 0);
    await tester.pumpAndSettle();
    expect(location(tester).dy, closeTo(20, 0.01));
    expect(tester.element(butterfly()), same(original));
  });

  testWidgets('a rapid change starts where the previous flight was painted', (
    tester,
  ) async {
    await show(tester, 0);
    await show(tester, 1);
    await tester.pump(const Duration(milliseconds: 235));
    final point = location(tester);
    expect(point.dy, inExclusiveRange(20, 180));
    await show(tester, 0);
    expect((location(tester) - point).distance, lessThan(0.01));
    await tester.pumpAndSettle();
    await show(tester, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets(
    'motion policy stops an active flight and respects platform settings',
    (tester) async {
      await show(tester, 0);
      await show(tester, 1);
      await tester.pump(const Duration(milliseconds: 75));
      await show(tester, 1, motion: false);
      expect(location(tester).dy, closeTo(180, 0.01));
      await show(tester, 0, reduced: true);
      expect(location(tester).dy, closeTo(20, 0.01));
    },
  );

  testWidgets('setting duration to zero lands an ongoing flight immediately', (
    tester,
  ) async {
    await show(tester, 0);
    await show(tester, 1);
    await tester.pump(const Duration(milliseconds: 230));
    expect(location(tester).dy, inExclusiveRange(20, 180));
    await show(tester, 1, duration: Duration.zero);
    expect(location(tester).dy, closeTo(180, .01));
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('RTL mirrors the bend and narrow bounds constrain the drawing', (
    tester,
  ) async {
    await show(tester, 0, size: 32, direction: TextDirection.rtl);
    await show(tester, 1, size: 32, direction: TextDirection.rtl);
    await tester.pump(const Duration(milliseconds: 280));
    expect(location(tester).dx, greaterThan(16));
    await tester.pumpAndSettle();
    await show(tester, 1, height: 18);
    expect(tester.getSize(butterfly()), const Size.square(18));
    await show(tester, 0, height: 0);
    expect(butterfly(), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
