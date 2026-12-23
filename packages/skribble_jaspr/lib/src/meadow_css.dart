import 'package:skribble_jaspr/src/design_tokens.g.dart';

/// The rules `WiredMeadow` needs, included in `skribbleCss`.
///
/// Flutter's `WiredMeadow` mixes its scene from the theme's washes, and these
/// are the same mixes. The names that start with `--_` are private.
const String kSkribbleMeadowCss =
    '''
.skribble-meadow,
.skribble-hills {
  --_blue: var(--skribble-meadow-blue, var(--skribble-wash-2));
  --_green: var(--skribble-meadow-grass, var(--skribble-wash-4));
  --_violet: var(--skribble-meadow-violet, var(--skribble-wash-5));
  --_sun: var(--skribble-meadow-sun, var(--skribble-wash-3));
  --_pink: var(--skribble-wash-1);
  --_hills: var(--skribble-meadow-height, clamp(96px, 13vw, 168px));
  --_pen: var(--skribble-on-wash);
  --_sky: color-mix(in oklab, var(--_blue) 42%, var(--skribble-paper));
  --_glow: color-mix(in oklab, var(--skribble-paper) 30%, var(--_sky));
  --_glow-near: color-mix(in oklab, var(--skribble-paper) 58%, var(--_sky));
  --_cloud: var(--skribble-paper);
  --_far: color-mix(in oklab, var(--_green) 42%, var(--_sky));
  --_mid: color-mix(in oklab, color-mix(in oklab, var(--_green) 80%, var(--_sun)) 74%, var(--skribble-paper));
  --_near: color-mix(in oklab, var(--_green) 66%, var(--_sun));
  --_line: var(--skribble-ink);
  --_stem: var(--skribble-ink);
  --_leaf: color-mix(in oklab, var(--_green) 80%, var(--skribble-ink));
  --_tuft: color-mix(in oklab, var(--skribble-ink) 50%, var(--_near));
  --_petal: var(--skribble-paper);
  --_fur: var(--skribble-paper);
  --_bark: color-mix(in oklab, var(--skribble-ink) 72%, var(--_pink));
  --_crown: color-mix(in oklab, var(--_pink) 72%, var(--skribble-paper));
}

/* By night the hills go teal under a violet sky, as Flutter's do. */
@media (prefers-color-scheme: dark) {
  .skribble-meadow,
  .skribble-hills {
    --_sky: $_nightSky;
    --_glow: color-mix(in oklab, var(--_violet) 10%, var(--_sky));
    --_glow-near: color-mix(in oklab, var(--_violet) 24%, var(--_sky));
    --_cloud: color-mix(in oklab, var(--skribble-ink) 16%, var(--_sky));
    --_far: $_nightFar;
    --_mid: $_nightMid;
    --_near: $_nightNear;
    --_line: color-mix(in oklab, var(--_green) 80%, var(--_sky));
    --_stem: var(--_green);
    --_leaf: var(--_green);
    --_tuft: var(--_mid);
    --_petal: var(--_blue);
    --_fur: color-mix(in oklab, var(--skribble-ink) 84%, var(--_sky));
    --_bark: color-mix(in oklab, var(--_cloud) 60%, var(--_pen));
    --_crown: color-mix(in oklab, var(--_pink) 78%, var(--_sky));
  }

  .skribble-by-day { display: none; }
}

@media (prefers-color-scheme: light) {
  .skribble-by-night,
  .skribble-star { display: none; }
}

@supports (color: light-dark(#000, #fff)) {
  .skribble-meadow,
  .skribble-hills {
    --_night-sky: $_nightSky;
    --_night-far: $_nightFar;
    --_night-mid: $_nightMid;
    --_night-near: $_nightNear;
    --_sky: light-dark(color-mix(in oklab, var(--_blue) 42%, var(--skribble-paper)), var(--_night-sky));
    --_glow: light-dark(color-mix(in oklab, var(--skribble-paper) 30%, var(--_sky)), color-mix(in oklab, var(--_violet) 10%, var(--_sky)));
    --_glow-near: light-dark(color-mix(in oklab, var(--skribble-paper) 58%, var(--_sky)), color-mix(in oklab, var(--_violet) 24%, var(--_sky)));
    --_cloud: light-dark(var(--skribble-paper), color-mix(in oklab, var(--skribble-ink) 16%, var(--_sky)));
    --_far: light-dark(color-mix(in oklab, var(--_green) 42%, var(--_sky)), var(--_night-far));
    --_mid: light-dark(color-mix(in oklab, color-mix(in oklab, var(--_green) 80%, var(--_sun)) 74%, var(--skribble-paper)), var(--_night-mid));
    --_near: light-dark(color-mix(in oklab, var(--_green) 66%, var(--_sun)), var(--_night-near));
    --_line: light-dark(var(--skribble-ink), color-mix(in oklab, var(--_green) 80%, var(--_sky)));
    --_stem: light-dark(var(--skribble-ink), var(--_green));
    --_leaf: light-dark(color-mix(in oklab, var(--_green) 80%, var(--skribble-ink)), var(--_green));
    --_tuft: light-dark(color-mix(in oklab, var(--skribble-ink) 50%, var(--_near)), var(--_mid));
    --_petal: light-dark(var(--skribble-paper), var(--_blue));
    --_fur: light-dark(var(--skribble-paper), color-mix(in oklab, var(--skribble-ink) 84%, var(--_sky)));
    --_bark: light-dark(color-mix(in oklab, var(--skribble-ink) 72%, var(--_pink)), color-mix(in oklab, var(--_cloud) 60%, var(--_pen)));
    --_crown: light-dark(color-mix(in oklab, var(--_pink) 72%, var(--skribble-paper)), color-mix(in oklab, var(--_pink) 78%, var(--_sky)));
  }

  /* Colours can follow color-scheme on any subtree and display cannot, so
     what is out of season turns clear. */
  .skribble-by-day,
  .skribble-by-night,
  .skribble-star { display: revert; }

  .skribble-by-day > * {
    --_pen: light-dark(var(--skribble-on-wash), transparent);
    --_sunlight: light-dark(var(--_sun), transparent);
    --_halo: light-dark(var(--_glow), transparent);
    --_halo-near: light-dark(var(--_glow-near), transparent);
    --_rose: light-dark(var(--_pink), transparent);
    --_azure: light-dark(var(--_blue), transparent);
  }

  .skribble-by-night > *,
  .skribble-star {
    --_pen: light-dark(transparent, var(--skribble-on-wash));
    --_sunlight: light-dark(transparent, var(--_sun));
    --_halo: light-dark(transparent, var(--_glow));
    --_halo-near: light-dark(transparent, var(--_glow-near));
  }
}

/* The night's colours from the live washes, with the chroma night paper
   would swallow put back. */
@supports (color: light-dark(oklch(from red l c h), red)) {
  .skribble-meadow,
  .skribble-hills {
    --_night-sky: oklch(from color-mix(in oklab, var(--_violet) 20%, var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h);
    --_night-far: oklch(from color-mix(in oklab, var(--_green) 22%, var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h);
    --_night-mid: oklch(from color-mix(in oklab, var(--_green) 33%, var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h);
    --_night-near: oklch(from color-mix(in oklab, var(--_green) 45%, var(--skribble-paper)) l calc(c * var(--skribble-night-tint-lift)) h);
  }
}

.skribble-meadow {
  position: relative;
  isolation: isolate;
  color: var(--skribble-ink);
}

/* The hills start under the last line of the words. */
.skribble-meadow__sky {
  padding: 1.75rem 1.75rem var(--_hills);
}

/* Inside the drawn frame, whose line covers this edge. */
.skribble-meadow__scene {
  position: absolute;
  inset: 0;
  z-index: -1;
  clip-path: inset(3px round ${kSkribbleRadiusCard}px);
  background: var(--_sky);
}

.skribble-meadow__scene > .skribble-hills {
  position: absolute;
  bottom: 3px;
  left: 0;
}

.skribble-meadow > .skribble-ink > .skribble-ink-outline {
  stroke-width: calc(var(--skribble-stroke-width) * $kSkribblePenSurface);
  stroke: color-mix(in oklab, var(--skribble-ink) $kSkribbleOutlineSurface, var(--_sky));
}

.skribble-hills {
  display: block;
  width: 100%;
  max-width: none;
  height: var(--_hills);
  overflow: visible;
  pointer-events: none;
}

.skribble-hills path,
.skribble-cloud path,
.skribble-star path {
  fill: none;
  stroke: var(--_pen);
  stroke-width: calc(var(--skribble-stroke-width) * 0.75);
  stroke-linecap: round;
  stroke-linejoin: round;
  vector-effect: non-scaling-stroke;
}

.skribble-hills .skribble-hill { stroke: none; }
.skribble-hills .skribble-hill--far { fill: var(--_far); }
.skribble-hills .skribble-hill--mid { fill: var(--_mid); }
.skribble-hills .skribble-hill--near { fill: var(--_near); }
.skribble-hills .skribble-ridge { stroke: var(--_line); }
.skribble-hills .skribble-grass { stroke: var(--_tuft); }
.skribble-hills .skribble-glow { fill: var(--_halo, var(--_glow)); stroke: none; }
.skribble-hills .skribble-glow--near { fill: var(--_halo-near, var(--_glow-near)); }
.skribble-hills .skribble-rays { fill: var(--_sunlight, var(--_sun)); stroke: none; }
.skribble-hills .skribble-sun { fill: var(--_sunlight, var(--_sun)); }

/* These scale with the scene: they are dots and bands, not pen lines. */
.skribble-hills .skribble-bow,
.skribble-hills .skribble-daisy,
.skribble-hills .skribble-cheek,
.skribble-hills .skribble-eye,
.skribble-hills .skribble-firefly {
  vector-effect: none;
}

.skribble-hills .skribble-bow { stroke-width: 22.6; stroke-linecap: butt; }
.skribble-hills .skribble-bow--1 { stroke: var(--_rose, var(--_pink)); }
.skribble-hills .skribble-bow--2 { stroke: var(--_sunlight, var(--_sun)); }
.skribble-hills .skribble-bow--3 { stroke: var(--_azure, var(--_blue)); }

.skribble-hills .skribble-daisy { stroke: var(--_petal); stroke-width: 7; }
.skribble-hills .skribble-daisy-heart { stroke: var(--_sun); stroke-width: 3; }

.skribble-flower {
  --_wash: var(--_pink);
  --_heart: var(--_sun);
}

.skribble-flower--2 { --_wash: var(--_petal); }
.skribble-flower--3 { --_wash: var(--_sun); --_heart: var(--_pink); }
.skribble-flower--4 { --_wash: var(--_violet); }
.skribble-flower--5 { --_wash: var(--skribble-wash-6); }

.skribble-hills .skribble-flower path { stroke-width: calc(var(--skribble-stroke-width) * 0.6); }
.skribble-hills .skribble-flower .skribble-stem { stroke: var(--_stem); stroke-width: calc(var(--skribble-stroke-width) * 0.8); }
.skribble-hills .skribble-leaf { fill: var(--_leaf); }
.skribble-hills .skribble-petals { fill: var(--_wash, var(--_rose, var(--_pink))); }
.skribble-hills .skribble-heart { fill: var(--_heart); }

.skribble-hills .skribble-trunk { fill: var(--_bark); }
.skribble-hills .skribble-crown { fill: var(--_crown); }
.skribble-hills .skribble-blossom { fill: var(--_pink); stroke: none; }

.skribble-hills .skribble-fur { fill: var(--_fur); }
.skribble-hills .skribble-blush { fill: var(--_pink); stroke: none; }
.skribble-hills .skribble-nose { stroke: var(--_pen); stroke-width: calc(var(--skribble-stroke-width) * 0.5); }
.skribble-hills .skribble-cheek { stroke: color-mix(in oklab, var(--_pink) 60%, var(--_fur)); stroke-width: 9; }
.skribble-hills .skribble-eye { stroke-width: 6; }

.skribble-hills .skribble-firefly {
  --_light: var(--_sunlight, var(--_sun));
  stroke: var(--_light);
  stroke-width: 8;
}

.skribble-cloud,
.skribble-star {
  position: absolute;
  overflow: visible;
  pointer-events: none;
}

.skribble-cloud { width: clamp(56px, 9%, 112px); }
.skribble-cloud path { fill: var(--_cloud); stroke: var(--_cloud-line, var(--_pen)); }
.skribble-cloud--1 { top: 14%; right: 5%; }
.skribble-cloud--2 { top: 26%; right: 27%; scale: 0.72; }

.skribble-star { width: 18px; }
.skribble-star path { fill: var(--_sunlight, var(--_sun)); stroke: none; }
.skribble-star--1 { top: 12%; right: 20%; }
.skribble-star--2 { top: 34%; right: 11%; width: 13px; }
.skribble-star--3 { top: 9%; right: 32%; width: 13px; }
.skribble-star--4 { top: 47%; right: 30%; width: 12px; }
.skribble-star--5 { top: 20%; right: 3%; width: 14px; }

@supports (color: light-dark(#000, #fff)) {
  .skribble-cloud { --_cloud-line: light-dark(var(--skribble-on-wash), transparent); }
}

/* A narrow meadow's words fill its sky, so there is some below them too, with
   one cloud in it. */
@media (max-width: 40rem) {
  .skribble-meadow__sky { padding-bottom: calc(var(--_hills) + 2rem); }

  .skribble-cloud--1 {
    top: auto;
    right: auto;
    bottom: calc(var(--_hills) * 1.02);
    left: 5%;
    width: 52px;
  }

  .skribble-cloud--2,
  .skribble-star--1,
  .skribble-star--3,
  .skribble-star--4 { display: none; }

  .skribble-star--2 {
    top: auto;
    bottom: calc(var(--_hills) * 1.15);
  }
}

@media (prefers-reduced-motion: no-preference) {
  .skribble-flower {
    transition: rotate 1.1s cubic-bezier(0.3, 1.6, 0.5, 1);
    transition-delay: calc(var(--i, 0) * 24ms);
  }

  .skribble-firefly {
    animation: skribble-glow 3.2s ease-in-out infinite alternate;
    animation-delay: calc(var(--i, 0) * -0.7s);
  }

  .skribble-cloud { animation: skribble-drift 26s ease-in-out infinite alternate; }
  .skribble-cloud--2 { animation-duration: 34s; animation-direction: alternate-reverse; }
}

/* A breeze runs along the flowers under a mouse. */
@media (hover: hover) and (prefers-reduced-motion: no-preference) {
  .skribble-meadow:hover .skribble-flower { rotate: 5deg; }
  .skribble-meadow:hover :is(.skribble-flower--2, .skribble-flower--4) { rotate: 8deg; }
}

@keyframes skribble-glow {
  from { opacity: 0.35; }
}

@keyframes skribble-drift {
  from { transform: translateX(-18px); }
  to { transform: translateX(18px); }
}
''';

// Flutter's sunny night, for browsers that cannot mix it.
const _nightSky = '#360d73';
const _nightFar = '#083f59';
const _nightMid = '#005961';
const _nightNear = '#007668';
