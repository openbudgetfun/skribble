/// Someone or something on the lawn along the edge of a coloured band, so the
/// way down the page passes a new sight each time.
///
/// Each is drawn like the meadow's flowers: flat washes in a thin dark ink.
/// They stand where a phone, which shows only the middle of an edge, can see
/// them too, all but the [fence].
enum BandVisitor {
  /// A white picket fence that follows the hill.
  fence(1120, 74),

  /// Two toadstools, one tall and one small.
  toadstools(724, 34),

  /// A duck with three ducklings behind her.
  ducks(792, 84),

  /// A snail on its way.
  snail(868, 34);

  const BandVisitor(this.x, this._half);

  /// Where along the edge it stands, in the edge's own units.
  final double x;

  /// How far it reaches to either side of [x].
  final double _half;

  /// The stretch of lawn that it needs to itself.
  (double, double) get room => (x - _half, x + _half);

  /// Its markup, with its feet on the lawn. [ground] is how far down the edge
  /// of the lawn is at each place along it.
  String on(double Function(double x) ground) {
    String stand(double at, String drawing, {double scale = 1, int deep = 5}) =>
        '<g transform="translate(${_n(at)} ${_n(ground(at) - deep)}) '
        'scale(${_n(scale)})">$drawing</g>';
    final drawing = switch (this) {
      fence => _fence(ground),
      toadstools =>
        stand(x - 9, _toadstool('coral'), scale: 1.3) +
            stand(x + 15, _toadstool('tangerine'), scale: .8, deep: 3),
      ducks =>
        stand(x + 52, _duck('petal'), scale: 1.5) +
            [
              for (final (i, step) in const [16.0, 14.0, 17.0].indexed)
                stand(x + 4 - i * 25 - step + 14, _duck('sun'), scale: .8),
            ].join(),
      snail => stand(x, _snail, scale: 1.2),
    };
    return '<g class="band-visitor">$drawing</g>';
  }

  String _fence(double Function(double x) ground) {
    const pickets = 8;
    const apart = 17.0;
    final from = x - apart * (pickets - 1) / 2;
    final fence = StringBuffer();
    // The rails first, so the pickets are nailed on in front of them.
    for (final up in const [11, 21]) {
      final ends = [
        for (final end in const [-8.0, 0.0, 8.0]) x + end * 8.3,
      ];
      final [a, b, c] = [for (final end in ends) ground(end) - up];
      fence.write(
        '<path fill="var(--petal)" d="M${_n(ends[0])} ${_n(a)}'
        'Q${_n(ends[1])} ${_n(b * 2 - (a + c) / 2)} ${_n(ends[2])} ${_n(c)}'
        'l.6 3.6Q${_n(ends[1])} ${_n(b * 2 - (a + c) / 2 + 3.6)} '
        '${_n(ends[0] - .5)} ${_n(a + 3.8)}Z"/>',
      );
    }
    for (var i = 0; i < pickets; i++) {
      final at = from + i * apart;
      // No two sawn quite alike.
      final tall = 28.0 + const [0.0, 1.6, -.8, 1.0, -1.4, .6, 1.8, -.4][i];
      final lean = const [.4, -.5, .2, .7, -.3, -.6, .5, 0.0][i];
      fence.write(
        '<path fill="var(--petal)" d="M${_n(at - 4)} ${_n(ground(at) - 3)}'
        'l${_n(lean)} ${_n(6 - tall)} 4-6.4 4 6.2 ${_n(-lean)} '
        '${_n(tall - 5.6)}Z"/>',
      );
    }
    return fence.toString();
  }

  static String _toadstool(String cap) => [
    _shape(
      'M-4.6-13C-4-7-5.6-3-6 .6-2 2.4 3 2.4 6.2.4 5-4 4-8 4.8-13Z',
      fill: 'petal',
    ),
    _shape(
      'M-13.4-13.4C-14-26 13-27.4 13.6-13.8 8-10.4-7.6-10.2-13.4-13.4Z',
      fill: cap,
    ),
    for (final (x, y, r) in const [(-5.4, -17.8, 2.1), (3, -20.5, 1.9)])
      '<circle cx="$x" cy="$y" r="$r" fill="var(--petal)" stroke="none"/>',
    '<circle cx="6.5" cy="-15.6" r="1.6" fill="var(--petal)" stroke="none"/>',
  ].join();

  static String _duck(String wash) => [
    _shape('M-1.6-1.4V3.4h3M3.4-1.6V3.4h3'),
    _shape('M11.4-18.4 17.8-16.4 11.4-14.2Z', fill: 'tangerine'),
    _shape(
      [
        'M-13.4-12.4C-10-9.4-6-10.2-2.4-10.2 1-10.2 2-12.2 1.6-15',
        '1-19.4 4-22.2 7.6-21.8 11.2-21.4 12.8-18.2 11.8-15',
        '11-12.6 10-11 10.6-8.8 11.8-4 8-.8 2-.8',
        '-6-.8-12.6-4-13.4-12.4Z',
      ].join(' '),
      fill: wash,
    ),
    _shape('M-6-7.4C-4.4-3.4 2-3.2 4.4-7'),
    _eye(8, -17.6),
  ].join();

  static final String _snail = [
    _shape('M14-13.4 12.4-19M17.2-13 19.4-18.2'),
    _shape(
      [
        'M-17 1.2C-12-4.4-2-3.4 7.4-3.8 10-7.4 10-12.6 14-14',
        '17.6-15 20-12 19-8.6 17.8-4 16 1 10.6 1.4 2 2-8 2-17 1.2Z',
      ].join(' '),
      fill: 'sun',
    ),
    _shape(
      [
        'M-12.6-11.4C-12.8-18-7.6-22.6-1.4-22.4 5-22.2 9-17.4 8.6-11.4',
        '8.2-5.4 3.4-2-2-2.2-8-2.4-12.4-6-12.6-11.4Z',
      ].join(' '),
      fill: 'pink',
    ),
    _shape(
      [
        'M4.4-11.4C4.2-15.6 1.2-18.4-2.2-18.2-6-18-8.6-15-8.4-11.6',
        '-8.2-8.4-5.4-6.2-2.6-6.6 0-7 1.2-9.4.8-11.6.4-13.6-1.6-14.6-3.2-13.8',
      ].join(' '),
    ),
    _eye(16, -10.2),
  ].join();

  static String _shape(String path, {String? fill}) => fill == null
      ? '<path d="$path"/>'
      : '<path fill="var(--$fill)" d="$path"/>';

  static String _eye(double x, double y) =>
      '<circle cx="$x" cy="$y" r="1" fill="currentColor" stroke="none"/>';

  static String _n(double value) {
    final text = value.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
}
