part of 'catalog.dart';

/// @docs-example glass
Widget _glass(ExampleSettings settings) => SizedBox(
  height: 140,
  child: Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final wash in WiredColorway.sunny.accents)
              Expanded(child: ColoredBox(color: wash)),
          ],
        ),
      ),
      WiredGlassGroup(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: WiredGlass(
                padding: kWiredButtonPadding,
                child: Text(settings.label),
              ),
            ),
            const SizedBox(width: 12),
            WiredGlass(
              variant: WiredGlassVariant.prominent,
              tint: settings.color,
              padding: kWiredButtonPadding,
              child: const Text('Go'),
            ),
          ],
        ),
      ),
    ],
  ),
);
