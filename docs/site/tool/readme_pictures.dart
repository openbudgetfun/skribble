import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:skribble/skribble.dart';
import 'package:skribble_charts/skribble_charts.dart';
import 'package:skribble_docs_site/src/sticker_card.dart';
import 'package:skribble_emoji/skribble_emoji.dart';
import 'package:skribble_icons/skribble_icons.dart';

/// The pictures at the top of the READMEs, by file name: real widgets, set
/// out over a meadow. `readme_pictures_test.dart` renders each one by day and
/// by night.
const Map<String, ReadmePicture> readmePictures = {
  'skribble': ReadmePicture(
    height: 620,
    ground: 170,
    guest: MeadowFriend.hedgehog,
    guestPosition: .3,
    sunPosition: .5,
    landmark: WiredMeadowLandmark.pond,
    landmarkPosition: .8,
    seed: 9,
    child: _Widgets(),
  ),
  // The same picture for a phone, where a README is a third as wide.
  'skribble-phone': ReadmePicture(
    width: 520,
    height: 950,
    ground: 130,
    guest: MeadowFriend.hedgehog,
    guestPosition: .22,
    sunPosition: .74,
    seed: 9,
    child: _Widgets(phone: true),
  ),
  'emoji': ReadmePicture(
    height: 460,
    sky: 0,
    guest: MeadowFriend.chick,
    seed: 5,
    child: _Emoji(),
  ),
  'icons': ReadmePicture(
    height: 480,
    sky: 5,
    guest: MeadowFriend.squirrel,
    landmark: WiredMeadowLandmark.pines,
    landmarkPosition: .34,
    seed: 12,
    child: _Icons(),
  ),
  'charts': ReadmePicture(
    height: 600,
    sky: 4,
    guest: MeadowFriend.bull,
    seed: 3,
    child: _Chart(),
  ),
  'lettering': ReadmePicture(
    height: 420,
    sky: 3,
    guest: MeadowFriend.sheep,
    landmark: WiredMeadowLandmark.fence,
    seed: 8,
    child: _Lettering(),
  ),
};

/// One picture: [child] on a meadow with an animal of its own.
class ReadmePicture extends StatelessWidget {
  /// Creates a picture.
  const ReadmePicture({
    required this.guest,
    required this.seed,
    required this.child,
    this.width = 1000,
    this.height = 400,
    this.ground = 120,
    this.guestPosition = .1,
    this.sunPosition = .8,
    this.landmark,
    this.landmarkPosition = .4,
    this.sky,
    this.visitors = false,
    super.key,
  });

  /// The picture's width, in logical pixels. The usual 1000 is about as wide
  /// as GitHub sets a README.
  final double width;

  /// The picture's height, in logical pixels.
  final double height;

  /// How tall the hills are.
  final double ground;

  /// Which wash colours the sky, or null for the meadow's own blue.
  final int? sky;

  /// Who stands in the meadow.
  final MeadowFriend guest;

  /// Where the [guest] stands.
  final double guestPosition;

  /// Where the sun or moon stands.
  final double sunPosition;

  /// What stands on the hills, if anything.
  final WiredMeadowLandmark? landmark;

  /// Where the [landmark] stands.
  final double landmarkPosition;

  /// Whether a butterfly comes by day, and fireflies by night. Only where
  /// nothing covers its place in the sky.
  final bool visitors;

  /// Which meadow to draw.
  final int seed;

  /// What the picture shows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final wash = sky;

    return SizedBox(
      width: width,
      height: height,
      child: DefaultTextStyle(
        style: TextStyle(
          fontFamily: theme.qualifiedFontFamily,
          fontFamilyFallback: theme.fontFamilyFallback,
          fontSize: 16,
          color: theme.textColor,
          decoration: TextDecoration.none,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: WiredMeadow(
                height: height,
                groundHeight: ground,
                sunPosition: sunPosition,
                flowerDensity: 1.3,
                clouds: false,
                visitors: visitors,
                skyWash: wash == null ? null : theme.accentAt(wash),
                guest: WiredMeadowFriend(guest),
                guestPosition: guestPosition,
                landmark: landmark,
                landmarkPosition: landmarkPosition,
                seed: seed,
              ),
            ),
            Positioned(left: 28, right: 28, top: 28, child: child),
          ],
        ),
      ),
    );
  }
}

const _title = TextStyle(fontSize: 22, fontWeight: FontWeight.bold);

class _Widgets extends StatelessWidget {
  const _Widgets({this.phone = false});

  /// Whether to leave out the calendar and stack the rest.
  final bool phone;

  static const _jobs = {
    'Sow sweet peas': true,
    'Feed the roses': false,
    'Fill the bird bath': true,
    'Tidy the shed': false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    final garden = WiredCard(
      height: null,
      color: theme.fillColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text('My garden', style: _title),
          for (final (i, MapEntry(key: job, value: done))
              in _jobs.entries.indexed)
            WiredCard(
              height: null,
              color: theme.accentAt(i),
              child: WiredCheckboxListTile(
                title: Text(job),
                value: done,
                showDivider: false,
                onChanged: (_) {},
              ),
            ),
        ],
      ),
    );

    if (phone) {
      return Column(spacing: 18, children: [garden, const StickerCard()]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 18,
      children: [
        Expanded(child: garden),
        SizedBox(
          width: 312,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const StickerCard(),
              Positioned(
                bottom: -76,
                right: 8,
                child: WiredDoodle(
                  kind: WiredDoodleKind.butterfly,
                  size: 48,
                  fillColor: theme.accentAt(0),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 388,
            child: WiredCard(
              color: theme.fillColor,
              // The calendar insets its own title, so this lines it up with
              // the other two.
              padding: const EdgeInsets.fromLTRB(4, 3, 4, 12),
              child: WiredCalendar(selected: '20270422', onSelected: (_) {}),
            ),
          ),
        ),
      ],
    );
  }
}

class _Emoji extends StatelessWidget {
  const _Emoji();

  static const _rows = [
    '😀 😍 😎 🥳 🐶 🦊 🐼 🐝 🦋 🌷 🌻 🌈',
    '🍓 🍋 🥑 🍕 🧁 🍦 🚲 ⛵ 🚀 🎈 🎨 🎸',
    '👋 👍🏽 🙌🏿 💛 💬 📚 💡 🔑 🎁 🏆 ✅ 🎉',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return WiredCard(
      height: null,
      color: theme.fillColor,
      padding: const EdgeInsets.all(20),
      child: Column(
        spacing: 16,
        children: [
          for (final row in _rows)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final emoji in row.split(' ')) WiredEmoji(emoji, size: 58),
              ],
            ),
        ],
      ),
    );
  }
}

class _Icons extends StatelessWidget {
  const _Icons();

  /// Outlines from Lucide, silhouettes from Boxicons, and brand marks.
  static final _rows = <(WiredSvgIconData? Function(String), String)>[
    (
      lookupLucideIconByIdentifier,
      'house sun cloud flower bird cat heart camera music gift bell rocket',
    ),
    (
      lookupBxsIconByIdentifier,
      'home map cake key bookmark star cart envelope lock coffee plane trophy',
    ),
    (
      lookupSimpleIconByIdentifier,
      'flutter dart github figma firebase android '
          'apple spotify discord youtube reddit twitch',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Column(
      spacing: 14,
      children: [
        for (final (row, (lookup, names)) in _rows.indexed)
          Row(
            spacing: 14,
            children: [
              for (final (i, name) in names.split(' ').indexed)
                Expanded(
                  child: WiredCard(
                    height: 72,
                    color: theme.accentAt(i + row * 2),
                    child: Center(
                      child: WiredSvgIcon(
                        data: lookup(name)!,
                        size: 40,
                        fillStyle: WiredIconFillStyle.solid,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _Chart extends StatefulWidget {
  const _Chart();

  @override
  State<_Chart> createState() => _ChartState();
}

class _ChartState extends State<_Chart> {
  final _controller = WiredChartController(
    instrument: WiredChartInstrument(id: 'Lemonade'),
  );

  @override
  void initState() {
    super.initState();
    _controller.replaceCandles(_candles(60));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Drawn larger than an app shows it, so its numbers read in a README.
    return FittedBox(
      child: SizedBox(
        width: 700,
        height: 300,
        child: WiredCard(
          color: WiredTheme.of(context).fillColor,
          padding: const EdgeInsets.all(14),
          child: WiredFinancialChart(
            controller: _controller,
            overlays: const [WiredSma(period: 9)],
            panes: const [WiredVolumePane()],
          ),
        ),
      ),
    );
  }

  /// Made-up prices that wander upwards.
  static List<WiredChartCandle> _candles(int count) {
    int cents(int i) =>
        (14200 + i * 4 + 150 * math.sin(i / 7) + 70 * math.sin(i / 1.9))
            .round();
    WiredChartDecimal price(int cents) =>
        WiredChartDecimal(BigInt.from(cents), 2);

    return [
      for (var i = 0; i < count; i++)
        WiredChartCandle(
          time: DateTime.utc(2027, 4, 22, 9).add(Duration(minutes: 5 * i)),
          open: price(cents(i)),
          high: price(math.max(cents(i), cents(i + 1)) + 12 + i * 7 % 19),
          low: price(math.min(cents(i), cents(i + 1)) - 10 - i * 5 % 17),
          close: price(cents(i + 1)),
          volume: WiredChartDecimal.fromInt(
            400 + (cents(i + 1) - cents(i)).abs() * 9 + i * 37 % 160,
          ),
        ),
    ];
  }
}

class _Lettering extends StatelessWidget {
  const _Lettering();

  static const List<(String, WiredFont)> _levels = [
    ('Soft', WiredFont.noto),
    ('Sketch', WiredFont.notoSketch),
    ('Lively', WiredFont.notoLively),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = WiredTheme.of(context);
    return Row(
      spacing: 18,
      children: [
        for (final (i, (name, font)) in _levels.indexed)
          Expanded(
            child: WiredCard(
              height: null,
              color: theme.fillColor,
              padding: const EdgeInsets.all(20),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  fontFamily: theme.copyWith(font: font).qualifiedFontFamily,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WiredHighlight(
                      color: theme.accentAt(i),
                      child: Text(name, style: _title),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'Hello, spring!',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Привет, весна!\nΓεια σου, άνοιξη!',
                      style: TextStyle(fontSize: 17),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
