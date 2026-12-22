import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skribble/skribble.dart';

import '../helpers/skribble_test_support.dart';

void main() {
  testWidgets('menuClose draws its strokes at the size, colour, and label '
      'given', (tester) async {
    const purple = Color(0xff663399);
    final semantics = tester.ensureSemantics();
    final pixels = await paintWired(
      tester,
      const WiredAnimatedIcon.menuClose(
        progress: AlwaysStoppedAnimation<double>(0),
        color: purple,
        size: 36,
        semanticLabel: 'Close menu',
      ),
    );
    final box = tester.getRect(findWired<WiredAnimatedIcon>());
    expect(box.size, const Size.square(36));
    expect(pixels.count(purple, within: box), greaterThan(30));
    expect(find.bySemanticsLabel('Close menu'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a menu crosses into a close mark', (tester) async {
    Future<int> middle(double progress) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        WiredAnimatedIcon.menuClose(
          progress: AlwaysStoppedAnimation(progress),
          size: 96,
        ),
        theme: theme,
      );
      final box = tester.getRect(findWired<WiredAnimatedIcon>());
      // The start of the middle stroke, which a cross does without.
      return pixels.count(
        theme.textColor,
        within: Rect.fromLTRB(
          box.left + 14,
          box.center.dy - 8,
          box.left + 26,
          box.center.dy + 8,
        ),
      );
    }

    expect(await middle(0), greaterThan(0));
    expect(await middle(1), 0);
  });

  testWidgets('an arrow points the way the text runs from', (tester) async {
    Future<(double, double)> weight(TextDirection direction) async {
      final theme = WiredThemeData();
      final pixels = await paintWired(
        tester,
        WiredAnimatedIcon(
          icon: AnimatedIcons.menu_arrow,
          progress: const AlwaysStoppedAnimation(1),
          size: 96,
          textDirection: direction,
        ),
        theme: theme,
      );
      final box = tester.getRect(findWired<WiredAnimatedIcon>());
      final half = Size(box.width / 2, box.height);
      return (
        pixels.count(theme.textColor, within: box.topLeft & half) / 1,
        pixels.count(theme.textColor, within: box.topCenter & half) / 1,
      );
    }

    // The head has two more strokes than the tail.
    final (left, right) = await weight(TextDirection.ltr);
    expect(left, greaterThan(right));
    final (leftRtl, rightRtl) = await weight(TextDirection.rtl);
    expect(rightRtl, greaterThan(leftRtl));
  });

  group('WiredAnimatedIcon', () {
    testWidgets('renders without error', (tester) async {
      await pumpApp(
        tester,
        WiredAnimatedIcon(
          icon: AnimatedIcons.menu_arrow,
          progress: const AlwaysStoppedAnimation(0.0),
        ),
      );
      expect(find.byType(WiredAnimatedIcon), findsOneWidget);
    });

    testWidgets('renders at progress 1.0', (tester) async {
      await pumpApp(
        tester,
        WiredAnimatedIcon(
          icon: AnimatedIcons.menu_arrow,
          progress: const AlwaysStoppedAnimation(1.0),
        ),
      );
      expect(find.byType(WiredAnimatedIcon), findsOneWidget);
    });

    testWidgets('renders at mid progress', (tester) async {
      await pumpApp(
        tester,
        WiredAnimatedIcon(
          icon: AnimatedIcons.play_pause,
          progress: const AlwaysStoppedAnimation(0.5),
        ),
      );
      expect(find.byType(AnimatedIcon), findsOneWidget);
    });

    testWidgets('respects custom color', (tester) async {
      final pixels = await paintWired(
        tester,
        WiredAnimatedIcon(
          icon: AnimatedIcons.menu_close,
          progress: const AlwaysStoppedAnimation(0.0),
          color: const Color(0xffff0000),
          size: 48,
        ),
      );
      expect(pixels.count(const Color(0xffff0000)), greaterThan(30));
    });

    testWidgets('respects custom size', (tester) async {
      await pumpApp(
        tester,
        WiredAnimatedIcon(
          icon: AnimatedIcons.menu_arrow,
          progress: const AlwaysStoppedAnimation(0.0),
          size: 48,
        ),
      );
      expect(
        tester.getSize(findWired<WiredAnimatedIcon>()),
        const Size.square(48),
      );
    });

    testWidgets('animates with controller', (tester) async {
      late AnimationController controller;
      await pumpApp(
        tester,
        _AnimatedIconHost(onController: (c) => controller = c),
      );

      expect(find.byType(WiredAnimatedIcon), findsOneWidget);
      controller.forward();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(WiredAnimatedIcon), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('has semantic label when provided', (tester) async {
      await pumpApp(
        tester,
        WiredAnimatedIcon(
          icon: AnimatedIcons.menu_arrow,
          progress: const AlwaysStoppedAnimation(0.0),
          semanticLabel: 'Menu icon',
        ),
      );
      expect(find.bySemanticsLabel('Menu icon'), findsOneWidget);
    });
  });
}

class _AnimatedIconHost extends StatefulWidget {
  final ValueChanged<AnimationController> onController;

  const _AnimatedIconHost({required this.onController});

  @override
  State<_AnimatedIconHost> createState() => _AnimatedIconHostState();
}

class _AnimatedIconHostState extends State<_AnimatedIconHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    widget.onController(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WiredAnimatedIcon(
      icon: AnimatedIcons.menu_arrow,
      progress: _controller,
    );
  }
}
