import 'package:jaspr/jaspr.dart';
import 'package:skribble_jaspr/src/ink.dart';

/// A decorative cue beside a visible instruction or between related steps.
///
/// Put [WiredGuide.butterfly] beside the current item and move it when the
/// task changes. [WiredGuide.trail] draws towards the next item as the
/// connector enters the scrollport. Neither takes focus or handles input.
/// Keep the instruction and state in the surrounding HTML.
///
/// Both settle immediately with reduced motion. The trail also stays fully
/// drawn when the browser lacks scroll-driven animations.
class WiredGuide extends StatelessComponent {
  /// A butterfly that flaps briefly on arrival, then rests.
  const WiredGuide.butterfly({this.classes, super.key}) : _trail = false;

  /// A downward pen stroke. Set its height in CSS to span the gap.
  const WiredGuide.trail({this.classes, super.key}) : _trail = true;

  /// Optional classes on the decorative SVG, for placement or sizing.
  final String? classes;

  final bool _trail;

  @override
  Component build(BuildContext context) {
    return Component.element(
      tag: 'svg',
      classes: joinClasses([
        'skribble-guide',
        if (_trail) 'skribble-trail' else 'skribble-butterfly',
        classes,
      ]),
      attributes: {
        'aria-hidden': 'true',
        'focusable': 'false',
        'viewBox': _trail ? '0 0 32 100' : '6 10 88 78',
        if (_trail) 'preserveAspectRatio': 'none',
        'fill': 'none',
        'stroke': 'currentColor',
        'stroke-width': _trail ? '2' : '3.125',
        'stroke-linejoin': 'round',
        'stroke-linecap': 'round',
      },
      children: _trail
          ? _connector
          : const [
              Component.element(
                tag: 'g',
                classes: 'skribble-flight',
                children: _butterfly,
              ),
            ],
    );
  }
}

const _connector = [
  Component.element(
    tag: 'path',
    attributes: {
      'd': 'M16 2 C5 32 30 60 16 96',
      'pathLength': '1',
      'vector-effect': 'non-scaling-stroke',
    },
  ),
  Component.element(
    tag: 'path',
    attributes: {
      'd': 'M9 81 Q12 91 16 97 L26 83',
      'vector-effect': 'non-scaling-stroke',
    },
  ),
];

// The same contours as assets/flourishes/butterfly-8.svg, grouped so the
// wings hinge at the body while the antennae and body stay steady.
const _butterfly = [
  Component.element(
    tag: 'g',
    classes: 'skribble-wings',
    children: [
      Component.element(
        tag: 'path',
        attributes: {
          'fill': 'var(--skribble-wash-1)',
          'd':
              'M48.026 53.217C27.436 6.317 7.584 17.156 15.94 40.114 '
              'C19.247 53.649 36.643 56.948 48.026 53.217Z '
              'M51.752 53.239C71.447 5.066 92.789 17.037 82.75 41.494 '
              'C76.767 56.159 63.872 59.246 51.752 53.239Z',
        },
      ),
      Component.element(
        tag: 'path',
        attributes: {
          'fill': 'var(--skribble-wash-6)',
          'd':
              'M47.982 54.203C16.149 48.801 22.279 86.033 38.56 76.988 '
              'C45.29 73.423 47.637 62.006 47.982 54.203Z '
              'M51.71 54.231C85.855 48.753 76.581 87.589 59.751 76.691 '
              'C54.875 72.747 52.326 62.091 51.71 54.231Z',
        },
      ),
    ],
  ),
  Component.element(
    tag: 'path',
    attributes: {
      'd':
          'M50.406 41.17C47.267 49.246 48.374 66.839 50.126 70.711 '
          'M49.429 42.198C48.948 28.825 39.24 27.999 40.156 34.151 '
          'M51.298 42.179C55.611 27.6 64.907 28.365 60.919 34.772',
    },
  ),
];

/// Optional browser helper for a moving [WiredGuide.butterfly].
///
/// Include this script once. Call `moveSkribbleGuide(svg, target)` to attach
/// the same butterfly to a new positioned element. CSS sets its resting
/// position within each target. Pass `false` as a third argument to settle
/// immediately. The native controls and their focus always stay in place.
const skribbleGuideScript = '''
const moveSkribbleGuide = (() => {
  const flights = new WeakMap();
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const pivot = new DOMPoint(50, 53);

  return (svg, target, motion = true) => {
    if (svg.parentNode === target && motion && !reduced.matches) return;
    const body = svg.querySelector('.skribble-flight');
    const wings = svg.querySelector('.skribble-wings');
    // Sample the painted body, even halfway round a bend. Screen coordinates
    // account for rotated cards, responsive viewBoxes and scrolled lists.
    const previous = body.getClientRects().length && body.getScreenCTM();
    const from = previous && pivot.matrixTransform(previous);
    flights.get(svg)?.();
    svg.classList.add('skribble-guided');
    if (svg.parentNode !== target) target.append(svg);
    if (!from || !motion || reduced.matches || !svg.getClientRects().length) return;
    const matrix = svg.getScreenCTM();
    if (!matrix) return;
    const to = pivot.matrixTransform(matrix);
    const distance = Math.hypot(to.x - from.x, to.y - from.y);
    if (distance < 1) return;

    const local = matrix.inverse();
    const duration = Math.min(850, 390 + distance * 1.6);
    const lift = Math.min(42, distance * 0.28);
    const direction = Math.sign(to.y - from.y);
    const trail = document.createElementNS(svg.namespaceURI, 'path');
    trail.setAttribute('stroke-dasharray', '3 9');
    trail.setAttribute('stroke-width', '2.5');
    svg.prepend(trail);
    const start = performance.now();
    let frame;
    function land() {
      cancelAnimationFrame(frame);
      reduced.removeEventListener('change', land);
      flights.delete(svg);
      trail.remove();
      body.removeAttribute('transform');
      wings.removeAttribute('transform');
    }
    function fly(now) {
      const t = Math.max(0, (now - start) / duration);
      if (t >= 1 || !svg.isConnected) return land();
      const u = t * t * (3 - 2 * t);
      const arc = Math.sin(Math.PI * u);
      const x = from.x + (to.x - from.x) * u - lift * arc;
      const y = from.y + (to.y - from.y) * u - lift * 0.22 * Math.sin(2 * Math.PI * u);
      const p = new DOMPoint(x, y).matrixTransform(local);
      const bank = arc * (direction * 44 - 18 * Math.cos(Math.PI * u));
      body.setAttribute('transform', 'translate(' + (p.x - 50) + ' ' + (p.y - 53) + ') rotate(' + bank + ' 50 53)');
      const beat = Math.sin(4 * Math.PI * t);
      const spread = 1 - 0.6 * beat * beat;
      wings.setAttribute('transform', 'translate(50 0) scale(' + spread + ' 1) translate(-50 0)');
      trail.setAttribute('d', (trail.getAttribute('d') || 'M') + p.x + ' ' + p.y + ' ');
      trail.setAttribute('opacity', 0.65 * Math.min(1, (1 - t) * 4));
      frame = requestAnimationFrame(fly);
    }
    flights.set(svg, land);
    reduced.addEventListener('change', land);
    fly(start);
  };
})();
''';
