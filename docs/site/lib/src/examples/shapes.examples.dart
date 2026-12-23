part of 'catalog.dart';

/// @docs-example cupertino-filled-button
Widget _cupertinoFilled(ExampleSettings settings) =>
    WiredCupertinoButton.filled(
      onPressed: settings.enabled ? () {} : null,
      borderRadius: BorderRadius.circular(settings.radius),
      child: Text(settings.label),
    );

/// @docs-example rounded-canvas
Widget _roundedCanvas(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 260,
      height: 140,
      child: WiredCanvas(
        painter: WiredRoundedRectangleBase(
          borderRadius: BorderRadius.circular(settings.radius),
          borderColor: theme.borderColor,
          fillColor: theme.accentAt(5),
          strokeWidth: theme.strokeWidth,
        ),
        fillerType: settings.fill,
      ),
    );
  },
);

/// @docs-example circle-canvas
Widget _circleCanvas(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 160,
      height: 160,
      child: WiredCanvas(
        painter: WiredCircleBase(
          borderColor: theme.borderColor,
          fillColor: settings.color,
          strokeWidth: theme.strokeWidth,
        ),
        fillerType: settings.fill,
      ),
    );
  },
);

/// @docs-example painter-usage-1
Widget _painterUsage1(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 240,
      height: 140,
      child: WiredCanvas(
        painter: WiredRectangleBase(
          fillColor: theme.accentAt(0),
          borderColor: theme.borderColor,
          leftIndent: 10,
          rightIndent: 10,
        ),
        fillerType: RoughFilter.hachureFiller,
      ),
    );
  },
);

/// @docs-example painter-usage-2
Widget _painterUsage2(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 80,
      height: 80,
      child: WiredCanvas(
        painter: WiredCircleBase(
          diameterRatio: 0.9,
          fillColor: theme.accentAt(2),
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.solidFiller,
      ),
    );
  },
);

/// @docs-example painter-usage-3
Widget _painterUsage3(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 200,
      height: theme.inkExtent,
      child: WiredCanvas(
        painter: WiredLineBase(
          x1: 0,
          y1: theme.inkExtent / 2,
          x2: 200,
          y2: theme.inkExtent / 2,
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.noFiller,
      ),
    );
  },
);

/// @docs-example painter-usage-4
Widget _painterUsage4(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 240,
      height: 140,
      child: WiredCanvas(
        painter: WiredRoundedRectangleBase(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          fillColor: theme.accentAt(4),
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.solidFiller,
      ),
    );
  },
);

/// @docs-example painter-usage-5
Widget _painterUsage5(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 48,
      height: 30,
      child: WiredCanvas(
        painter: WiredInvertedTriangleBase(
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.solidFiller,
      ),
    );
  },
);

/// @docs-example painter-usage-6
Widget _painterUsage6(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 200,
      height: 100,
      child: WiredCanvas(
        painter: WiredRectangleBase(
          fillColor: theme.accentAt(3),
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.hachureFiller,
      ),
    );
  },
);

/// @docs-example painter-usage-7
Widget _painterUsage7(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 240,
      height: 140,
      child: WiredCanvas(
        painter: WiredCircleBase(
          fillColor: theme.accentAt(1),
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.zigZagFiller,
        drawConfig: DrawConfig.build(roughness: 2, seed: 42),
        fillerConfig: FillerConfig.build(
          hachureGap: 8,
          hachureAngle: 60,
        ),
        size: const Size(100, 100),
      ),
    );
  },
);

/// @docs-example decoration-usage-1
Widget _decorationUsage1(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      padding: kWiredInkPadding,
      decoration: BoxDecoration(
        border: Border.all(color: theme.borderColor, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text('Standard'),
    );
  },
);

/// @docs-example decoration-usage-2
Widget _decorationUsage2(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      padding: kWiredInkPadding,
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.roundedRectangle,
        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text('Sketchy'),
    );
  },
);

/// @docs-example decoration-usage-3
Widget _decorationUsage3(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      width: 100,
      height: 100,
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.circle,
        borderStyle: RoughDrawingStyle(width: 2, color: theme.accentAt(3)),
      ),
    );
  },
);

/// @docs-example decoration-usage-4
Widget _decorationUsage4(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      width: 160,
      height: 80,
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.ellipse,
        borderStyle: RoughDrawingStyle(width: 2, color: theme.accentAt(5)),
      ),
    );
  },
);

/// @docs-example decoration-usage-5
Widget _decorationUsage5(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      width: 200,
      height: 100,
      padding: const EdgeInsets.all(16),
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),
      ),
      child: const Text('Hello, Skribble!'),
    );
  },
);

/// @docs-example decoration-usage-6
Widget _decorationUsage6(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.roundedRectangle,
        borderStyle: RoughDrawingStyle(width: 1.5, color: theme.borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Card Title', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Card body text goes here.'),
        ],
      ),
    );
  },
);

/// @docs-example decoration-usage-7
Widget _decorationUsage7(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: RoughBoxDecoration(
        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),
        fillStyle: RoughDrawingStyle(width: 1, color: theme.accentAt(5)),
        filler: HachureFiller(FillerConfig.build(hachureGap: 20)),
        drawConfig: DrawConfig.build(roughness: 1.5, seed: 7),
      ),
      child: Row(
        children: [
          WiredIcon(
            icon: const IconData(0xe33d, fontFamily: 'MaterialIcons'),
            color: theme.borderColor,
          ),
          const SizedBox(width: 12),
          const Expanded(child: Text('This is an important note.')),
        ],
      ),
    );
  },
);

/// @docs-example decoration-usage-8
Widget _decorationUsage8(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      padding: kWiredInkPadding,
      decoration: RoughBoxDecoration(
        drawConfig: theme.drawConfig,
        shape: RoughBoxShape.roundedRectangle,
        borderStyle: RoughDrawingStyle(width: 1, color: theme.borderColor),
        fillStyle: RoughDrawingStyle(width: 0.5, color: theme.accentAt(3)),
        filler: SolidFiller(FillerConfig.defaultConfig),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'flutter',
        style: TextStyle(color: theme.onColor(theme.accentAt(3)), fontSize: 14),
      ),
    );
  },
);

/// @docs-example decoration-usage-9
Widget _decorationUsage9(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      width: 200,
      height: 100,
      decoration: RoughBoxDecoration(
        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),
        fillStyle: RoughDrawingStyle(width: 1, color: theme.accentAt(0)),
        drawConfig: DrawConfig.build(roughness: 1.5),
        filler: HachureFiller(),
      ),
      child: const Center(child: Text('Sketchy box')),
    );
  },
);

/// @docs-example theme-drawing-1
Widget _themeDrawing1(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return SizedBox(
      width: 240,
      height: 140,
      child: WiredCanvas(
        painter: WiredRectangleBase(
          fillColor: theme.accentAt(4),
          borderColor: theme.borderColor,
        ),
        fillerType: RoughFilter.hachureFiller,
        drawConfig: DrawConfig.build(roughness: 4, bowing: 3, seed: 42),
      ),
    );
  },
);

/// @docs-example theme-drawing-2
Widget _themeDrawing2(ExampleSettings settings) => Builder(
  builder: (context) {
    final theme = WiredTheme.of(context);
    return Container(
      padding: kWiredInkPadding,
      decoration: RoughBoxDecoration(
        borderStyle: RoughDrawingStyle(width: 2, color: theme.borderColor),
        drawConfig: DrawConfig.build(roughness: 0.3), // very smooth
      ),
      child: const Text('Barely rough'),
    );
  },
);

/// @docs-example pen-presets
Widget _penPresets(ExampleSettings settings) => Builder(
  builder: (context) => WiredTheme(
    data: WiredTheme.of(context).copyWith(pen: settings.pen),
    child: SizedBox(
      width: 300,
      child: WiredCard(
        height: null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(settings.label, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              const WiredDivider(),
              const SizedBox(height: 12),
              WiredButton(onPressed: () {}, child: const Text('Ink it')),
            ],
          ),
        ),
      ),
    ),
  ),
);
