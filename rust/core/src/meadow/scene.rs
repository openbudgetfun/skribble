//! Where everything in a meadow grows.
//!
//! This is `skribble_jaspr`'s `MeadowScene`, step for step: every random step
//! is taken in the same order, so a seed grows the same meadow on both.
//! `design/meadow-parity.json` holds the two together.

use std::f64::consts::PI;

use super::GROUND;
use super::HEIGHT;
use super::MOST_TREES;
use super::Meadow;
use super::WIDTH;
use crate::Point;
use crate::hand::Hand;
use crate::hand::ORIGIN;
use crate::hand::Strokes;
use crate::hand::polar;

/// The middle of the sun, and of the moon.
pub(super) const LIGHT: Point = Point {
	x: 930.0,
	y: HEIGHT - GROUND * 0.98,
};

/// How much the rabbit is scaled, which is drawn 100 units tall.
pub(super) const RABBIT_SCALE: f64 = GROUND * 0.86 / 100.0;

/// How many petal colours the flowers take turns to wear.
pub(super) const PETAL_COLOURS: usize = 5;

const SUN_RADIUS: f64 = 46.0;
const RABBIT_X: f64 = 700.0;
const RAINBOW_X: f64 = 520.0;
const BAND: f64 = GROUND * 0.16;
/// Where the trees grow, the first ones first.
const TREE_PLACES: [f64; MOST_TREES as usize] = [1095.0, 300.0, 1420.0];
const PLANTS: usize = 6;

/// One meadow's geometry, without any colour.
#[derive(Debug, Clone)]
pub(super) struct Scene {
	pub(super) light: Option<Light>,
	/// Six flowers, planted over and over.
	pub(super) plants: Vec<Plant>,
	/// The far, middle, and near hill.
	pub(super) ridges: [Ridge; 3],
	pub(super) middle_flowers: Vec<Flower>,
	pub(super) near_flowers: Vec<Flower>,
	/// Tufts of grass on the near hill.
	pub(super) grass: Strokes,
	/// Tiny lawn daisies, too small for the pen to outline.
	pub(super) daisies: Vec<Point>,
	/// Where the fireflies hover by night.
	pub(super) fireflies: Vec<Point>,
	/// Where the butterfly is by day.
	pub(super) butterfly: Point,
	pub(super) trees: Vec<Tree>,
	pub(super) bow: Option<Rainbow>,
	pub(super) rabbit: Option<Rabbit>,
}

/// The sun and the moon, each about its own middle.
#[derive(Debug, Clone)]
pub(super) struct Light {
	/// The sun's glow, from the outside in.
	pub(super) sun_glow: [Strokes; 2],
	pub(super) rays: Strokes,
	pub(super) disc: Strokes,
	/// The moon's glow, from the outside in.
	pub(super) moon_glow: [Strokes; 2],
	pub(super) moon: Strokes,
}

/// A hill's crest, and the ground under it.
#[derive(Debug, Clone)]
pub(super) struct Ridge {
	pub(super) crest: Strokes,
	pub(super) ground: Strokes,
}

/// A flower 100 units tall, from its root to the middle of its head. A tulip
/// has no heart.
#[derive(Debug, Clone)]
pub(super) struct Plant {
	pub(super) stem: Strokes,
	pub(super) leaf: Strokes,
	pub(super) petals: Strokes,
	pub(super) heart: Option<Strokes>,
}

/// A flower standing on a hill.
#[derive(Debug, Clone, Copy)]
pub(super) struct Flower {
	/// Where its root is.
	pub(super) at: Point,
	/// How much its drawing is scaled.
	pub(super) scale: f64,
	/// Which of [`Scene::plants`] it is.
	pub(super) plant: usize,
	/// Which of the [`PETAL_COLOURS`] it wears.
	pub(super) petal: usize,
}

/// A blossom tree, from its root.
#[derive(Debug, Clone)]
pub(super) struct Tree {
	pub(super) at: Point,
	pub(super) trunk: Strokes,
	pub(super) crown: Strokes,
	pub(super) blossoms: Strokes,
}

/// The pen lines of a rainbow, from the outside in, about its middle.
#[derive(Debug, Clone)]
pub(super) struct Rainbow {
	pub(super) at: Point,
	/// The middle of each band, as the web strokes them.
	#[cfg_attr(not(test), expect(dead_code, reason = "read by the parity test"))]
	pub(super) bands: [Strokes; 3],
	pub(super) lines: [Strokes; 4],
}

impl Rainbow {
	/// The band of colour between two of the pen lines.
	pub(super) fn band(&self, index: usize) -> Strokes {
		self.lines[index].between(&self.lines[index + 1])
	}
}

/// The parts of the rabbit, from its feet.
#[derive(Debug, Clone)]
pub(super) struct Rabbit {
	pub(super) at: Point,
	pub(super) tail: Strokes,
	pub(super) ears: Strokes,
	pub(super) insides: Strokes,
	pub(super) body: Strokes,
	pub(super) head: Strokes,
	pub(super) nose: Strokes,
	/// The mouth, then the line down each front paw.
	pub(super) mouth: Strokes,
}

/// A place for a flower on a hill, and its height from 0, low, to 1, tall.
#[derive(Debug, Clone, Copy)]
struct Place {
	x: f64,
	tall: f64,
}

/// The rolling line of a hill.
#[derive(Debug, Clone, Copy)]
struct Crest {
	rise: f64,
	sway: f64,
	span: f64,
	phase: f64,
}

impl Crest {
	/// The height of the hill at `x`, down from the top of the sheet.
	fn at(self, x: f64) -> f64 {
		let u = x / (GROUND * self.span) * PI * 2.0 + self.phase;
		HEIGHT
			- GROUND
				* (self.rise + u.sin() * self.sway + (u * 2.3 + self.phase).sin() * self.sway * 0.3)
	}
}

/// Grows one meadow. The rabbit, the trees, and the rainbow draw from a hand
/// of their own, so all they move is the flowers that would stand in their
/// way.
struct Gardener<'a> {
	meadow: &'a Meadow,
	hand: Hand,
	extras: Hand,
}

impl Scene {
	pub(super) fn grow(meadow: &Meadow) -> Self {
		let mut gardener = Gardener {
			meadow,
			hand: Hand::new(meadow.seed),
			extras: Hand::new(meadow.seed.wrapping_add(7919)),
		};
		gardener.grow()
	}
}

impl Gardener<'_> {
	fn grow(&mut self) -> Scene {
		let light = self.meadow.sun.then(|| self.rise());
		let plants: Vec<Plant> = (0..PLANTS).map(|kind| self.plant(kind)).collect();

		let (far_ridge, far) = self.hill(0.96, 0.13, 4.6);
		let (middle_ridge, middle) = self.hill(0.7, 0.12, 5.8);
		let clumps = self.clumps();
		// Small flowers on the middle hill show in the gaps between the clumps.
		let mut gaps = Vec::new();
		for (index, pair) in clumps.windows(2).enumerate() {
			// The first gap is the one before the second clump.
			let steps: &[f64] = if (index + 1) % 2 == 0 {
				&[0.5]
			} else {
				&[0.36, 0.66]
			};
			let (Some(from), Some(to)) = (pair[0].last(), pair[1].first()) else {
				continue;
			};
			for step in steps {
				let x = from.x * (1.0 - step) + to.x * step;
				if self.open(x) && !self.shaded(x) {
					gaps.push(Place {
						x,
						tall: self.hand.between(0.0, 1.0),
					});
				}
			}
		}
		let middle_flowers = self.flowers(middle, &gaps, (0.24, 0.36));
		let (near_ridge, near) = self.hill(0.4, 0.1, 7.4);
		let grass = self.tufts(near);
		let daisies = self.sow_daisies(near);
		let near_flowers = self.flowers(near, &clumps.concat(), (0.4, 0.74));
		let (fireflies, butterfly) = self.visit(far, &middle_flowers, &near_flowers);

		let bow = self.meadow.rainbow.then(|| self.bow());
		let trees = self
			.tree_places()
			.iter()
			.map(|x| self.tree(*x, middle.at(*x)))
			.collect();
		let rabbit = self.meadow.rabbit.then(|| self.sit(near.at(RABBIT_X)));

		Scene {
			light,
			plants,
			ridges: [far_ridge, middle_ridge, near_ridge],
			middle_flowers,
			near_flowers,
			grass,
			daisies,
			fireflies,
			butterfly,
			trees,
			bow,
			rabbit,
		}
	}

	fn rise(&mut self) -> Light {
		let radius = SUN_RADIUS;
		let sun_glow = self.glow(0.0, radius * 1.56);
		let mut rays = Strokes::default();
		for i in 0..14 {
			// A petal of light: round where it leaves the sun, fine at its tip.
			let angle = f64::from(i) * PI / 7.0;
			let reach = if i % 2 == 0 { 1.76 } else { 1.56 };
			let points = [
				polar(angle, radius * 1.26, ORIGIN),
				polar(angle - 0.055, radius * 1.4, ORIGIN),
				polar(angle, radius * reach, ORIGIN),
				polar(angle + 0.055, radius * 1.4, ORIGIN),
			];
			rays.extend(self.hand.smooth(&points, true, 0.4));
		}
		let disc = self.hand.circle(ORIGIN, radius);
		let moon_glow = self.glow(-radius * 0.3, radius * 1.24);
		// A crescent: a round outer edge and a shallower inner one.
		let inner = Point::new(radius * 0.36, -radius * 0.14);
		let points: Vec<Point> = (0..=8)
			.map(|i| {
				polar(
					PI * (0.28 + f64::from(i) * 1.24 / 8.0),
					radius * 0.86,
					ORIGIN,
				)
			})
			.chain((1..6).map(|i| {
				polar(
					PI * (1.42 - f64::from(i) * 0.86 / 6.0),
					radius * 0.74,
					inner,
				)
			}))
			.collect();
		let moon = self.hand.smooth(&points, true, 0.5);

		Light {
			sun_glow,
			rays,
			disc,
			moon_glow,
			moon,
		}
	}

	/// Two soft rings of light, the outer one `reach` and a half across.
	fn glow(&mut self, x: f64, reach: f64) -> [Strokes; 2] {
		let at = Point::new(x, 0.0);
		[
			self.hand.circle(at, reach * 1.5),
			self.hand.circle(at, reach),
		]
	}

	fn hill(&mut self, rise: f64, sway: f64, span: f64) -> (Ridge, Crest) {
		let line = Crest {
			rise,
			sway,
			span,
			phase: self.hand.between(0.0, PI * 2.0),
		};
		let mut points = Vec::new();
		let mut x = -40.0;
		while x <= WIDTH + 80.0 {
			points.push(Point::new(x, line.at(x)));
			x += 72.0;
		}
		let crest = self.hand.smooth(&points, false, 1.0);
		let ground = crest.down_to(HEIGHT + 4.0);
		(Ridge { crest, ground }, line)
	}

	fn tufts(&mut self, crest: Crest) -> Strokes {
		let mut blades = Strokes::default();
		let mut x = self.hand.between(20.0, 60.0);
		while x < WIDTH {
			let blade = self.hand.between(9.0, 14.0);
			let y = crest.at(x) + self.hand.between(14.0, 36.0);
			for lean in [-0.7_f64, 0.0, 0.7] {
				let points = [
					Point::new(x + lean * blade * 0.4, y),
					Point::new(x + lean * blade * 0.6, y - blade * 0.6),
					Point::new(x + lean * blade * 1.3, y - blade * (1.2 - lean.abs() * 0.3)),
				];
				blades.extend(self.hand.smooth(&points, false, 0.3));
			}
			x += self.hand.between(64.0, 140.0);
		}
		blades
	}

	fn plant(&mut self, kind: usize) -> Plant {
		let bend = self.hand.between(-9.0, 9.0);
		let head = Point::new(bend, -100.0);
		let radius = self.hand.between(29.0, 35.0);
		let side = if kind.is_multiple_of(2) { 1.0 } else { -1.0 };
		let leaf = Point::new(bend * 0.3, -32.0);
		let stem = [ORIGIN, Point::new(bend * 0.3, -50.0), head];
		let stem = self.hand.smooth(&stem, false, 1.0);
		let blade = [
			leaf,
			Point::new(leaf.x + side * 15.0, leaf.y - 17.0),
			Point::new(leaf.x + side * 34.0, leaf.y - 21.0),
			Point::new(leaf.x + side * 20.0, leaf.y - 3.0),
		];
		let leaf = self.hand.smooth(&blade, true, 1.0);
		if kind == 1 || kind == 4 {
			return Plant {
				stem,
				leaf,
				petals: tulip(head, radius),
				heart: None,
			};
		}
		let petals = self.petals(if kind == 2 { 5 } else { 6 }, radius, head);
		let heart = self.hand.circle(head, radius * 0.34);
		Plant {
			stem,
			leaf,
			petals,
			heart: Some(heart),
		}
	}

	/// `count` round petals about `head`, plump at the tip and pinched where
	/// they meet, no two quite the same size.
	fn petals(&mut self, count: usize, radius: f64, head: Point) -> Strokes {
		let turn = self.hand.between(0.0, PI);
		let half = PI / count as f64;
		let at = |angle: f64, reach: f64| polar(angle, radius * reach, head);
		let pinches: Vec<Point> = (0..count)
			.map(|i| {
				let angle = turn + (i as f64 * 2.0 - 1.0) * half + self.hand.between(-0.05, 0.05);
				at(angle, self.hand.between(0.44, 0.5))
			})
			.collect();
		let curves = (0..count)
			.map(|i| {
				let angle = turn + i as f64 * 2.0 * half + self.hand.between(-0.04, 0.04);
				let reach = self.hand.between(1.38, 1.54);
				[
					at(angle - half * 0.96, reach),
					at(angle + half * 0.96, reach),
					pinches[(i + 1) % count],
				]
			})
			.collect();
		Strokes::line(pinches[0], curves, true)
	}

	/// Where the near flowers grow: in clumps with open grass between them,
	/// the way seeds fall. The flowers of a clump take turns to stand up.
	fn clumps(&mut self) -> Vec<Vec<Place>> {
		let gap = GROUND * 0.84;
		let mut clumps = Vec::new();
		let mut x = GROUND * self.hand.between(0.3, 0.5);
		while x < WIDTH - GROUND * 0.3 {
			let count = 2 + self.hand.pick(3);
			let first = self.hand.pick(2);
			let mut clump = Vec::new();
			for i in 0..count {
				// A flower at the very end would be cut in half by the frame.
				if x >= WIDTH - GROUND * 0.3 {
					break;
				}
				let tall = if (i + first) % 2 == 1 {
					self.hand.between(0.6, 1.0)
				} else {
					self.hand.between(0.0, 0.4)
				};
				if self.open(x) {
					clump.push(Place { x, tall });
				}
				x += gap * self.hand.between(0.6, 0.78);
			}
			if !clump.is_empty() {
				clumps.push(clump);
			}
			x += gap * self.hand.between(0.8, 1.8);
		}
		clumps
	}

	/// Whether a flower at `x` stands outside the clearing, and leaves the sun
	/// its face and the rabbit its seat.
	fn open(&self, x: f64) -> bool {
		if self.meadow.sun && (x - LIGHT.x).abs() < GROUND * 0.56 {
			return false;
		}
		if self.meadow.rabbit && (x - RABBIT_X).abs() < GROUND * 0.62 {
			return false;
		}
		self.meadow
			.clearing
			.is_none_or(|(from, to)| x < from * WIDTH || x > to * WIDTH)
	}

	fn tree_places(&self) -> &'static [f64] {
		&TREE_PLACES[..usize::from(self.meadow.trees.min(MOST_TREES))]
	}

	/// Whether a tree on the middle hill stands over `x`.
	fn shaded(&self, x: f64) -> bool {
		self.tree_places()
			.iter()
			.any(|tree| (x - tree).abs() < GROUND * 0.5)
	}

	fn sow_daisies(&mut self, crest: Crest) -> Vec<Point> {
		let mut daisies = Vec::new();
		let mut x = self.hand.between(12.0, 60.0);
		while x < WIDTH {
			let y = crest.at(x) + GROUND * self.hand.between(0.14, 0.34);
			// Clear of the foot of the sheet, which would slice one in half.
			daisies.push(Point::new(x, y.min(HEIGHT - 10.0)));
			x += GROUND * self.hand.between(0.34, 0.95);
		}
		daisies
	}

	fn flowers(&mut self, crest: Crest, places: &[Place], height: (f64, f64)) -> Vec<Flower> {
		let petal = self.hand.pick(PETAL_COLOURS);
		let plant = self.hand.pick(PLANTS);
		places
			.iter()
			.enumerate()
			.map(|(index, Place { x, tall })| Flower {
				at: Point::new(*x, crest.at(*x) + GROUND * self.hand.between(0.05, 0.16)),
				scale: GROUND * (height.0 + (height.1 - height.0) * tall) / 100.0,
				plant: (plant + index) % PLANTS,
				petal: (petal + index) % PETAL_COLOURS,
			})
			.collect()
	}

	/// Fireflies by night, and a butterfly by day.
	fn visit(&mut self, crest: Crest, middle: &[Flower], near: &[Flower]) -> (Vec<Point>, Point) {
		let fireflies = (0..14)
			.map(|i| {
				let x = WIDTH * (f64::from(i) + self.hand.between(0.1, 0.9)) / 14.0;
				Point::new(x, HEIGHT - GROUND * self.hand.between(0.45, 1.0))
			})
			.collect();
		// In the clearest air near the middle, well over any flower and short
		// of the sun's rays.
		let blooms: Vec<Point> = self
			.meadow
			.rabbit
			.then(|| Point::new(RABBIT_X, HEIGHT - GROUND * 1.36))
			.into_iter()
			.chain(
				middle
					.iter()
					.chain(near)
					.map(|flower| Point::new(flower.at.x, flower.at.y - 100.0 * flower.scale)),
			)
			.collect();
		let room = |x: f64| {
			blooms
				.iter()
				.map(|bloom| (bloom.x - x).abs())
				.fold(f64::INFINITY, f64::min)
		};
		let last = if self.meadow.sun {
			LIGHT.x - GROUND * 1.2
		} else {
			860.0
		};
		// Not in front of the rainbow, which would hide it.
		let (first, mut x) = if self.meadow.rainbow {
			(RAINBOW_X + GROUND * 1.2, last)
		} else {
			(560.0, 700.0)
		};
		let mut place = first;
		while place <= last {
			if room(place) > room(x) {
				x = place;
			}
			place += 10.0;
		}
		let y = blooms
			.iter()
			.filter(|bloom| (bloom.x - x).abs() < 72.0)
			.map(|bloom| bloom.y - 56.0)
			.fold(crest.at(x) - 30.0, f64::min);
		(fireflies, Point::new(x, y))
	}

	fn bow(&mut self) -> Rainbow {
		let outer = GROUND * 1.04;
		let mut arc = |radius: f64| {
			let points: Vec<Point> = (0..=12)
				.map(|step| polar(PI + PI * f64::from(step) / 12.0, radius, ORIGIN))
				.collect();
			self.extras.smooth(&points, false, 0.5)
		};
		Rainbow {
			at: Point::new(RAINBOW_X, HEIGHT - GROUND * 0.74),
			bands: [0.5, 1.5, 2.5].map(|step| arc(outer - BAND * step)),
			lines: [0.0, 1.0, 2.0, 3.0].map(|step| arc(outer - BAND * step)),
		}
	}

	fn tree(&mut self, x: f64, crest: f64) -> Tree {
		let tall = GROUND * self.extras.between(0.98, 1.12);
		let p = |(x, y): (f64, f64)| Point::new(x * tall, -y * tall);
		let trunk = self.extras.smooth(&TRUNK.map(p), true, 0.3);
		let crown = self.extras.smooth(&CROWN.map(p), true, 1.0);
		let mut blossoms = Strokes::default();
		for at in BLOSSOMS {
			let radius = tall * if at.1 > 0.2 { 0.05 } else { 0.03 };
			blossoms.extend(self.extras.circle(p(at), radius));
		}
		Tree {
			at: Point::new(x, crest + GROUND * 0.06),
			trunk,
			crown,
			blossoms,
		}
	}

	fn sit(&mut self, crest: f64) -> Rabbit {
		let tail = self.extras.circle(Point::new(27.0, -12.0), 8.0);
		let mut parts = |lines: &[&[(f64, f64)]], closed: bool| {
			let mut drawn = Strokes::default();
			for line in lines {
				let points: Vec<Point> = line.iter().copied().map(Point::from).collect();
				drawn.extend(self.extras.smooth(&points, closed, 0.4));
			}
			drawn
		};
		Rabbit {
			at: Point::new(RABBIT_X, crest + GROUND * 0.2),
			tail,
			ears: parts(&EARS, true),
			insides: parts(&INSIDES, true),
			body: parts(&[&BODY], true),
			head: parts(&[&HEAD], true),
			nose: parts(&[&NOSE], true),
			mouth: parts(&MOUTH, false),
		}
	}
}

fn tulip(head: Point, radius: f64) -> Strokes {
	let p = |(x, y): (f64, f64)| Point::new(head.x + x * radius, head.y + y * radius);
	Strokes::line(
		p((-0.78, -0.8)),
		TULIP.iter().map(|curve| curve.map(p)).collect(),
		true,
	)
}

const TULIP: [[(f64, f64); 3]; 6] = [
	[(-1.02, 0.1), (-0.7, 0.86), (0.0, 0.9)],
	[(0.7, 0.86), (1.02, 0.1), (0.78, -0.8)],
	[(0.62, -0.62), (0.5, -0.4), (0.4, -0.24)],
	[(0.28, -0.6), (0.12, -0.86), (0.0, -1.08)],
	[(-0.12, -0.86), (-0.28, -0.6), (-0.4, -0.24)],
	[(-0.5, -0.4), (-0.62, -0.62), (-0.78, -0.8)],
];

const TRUNK: [(f64, f64); 6] = [
	(-0.09, 0.0),
	(-0.045, 0.2),
	(-0.05, 0.5),
	(0.05, 0.5),
	(0.04, 0.2),
	(0.09, 0.0),
];

const CROWN: [(f64, f64); 14] = [
	(-0.36, 0.42),
	(-0.45, 0.56),
	(-0.38, 0.7),
	(-0.28, 0.74),
	(-0.24, 0.9),
	(-0.06, 1.0),
	(0.1, 0.93),
	(0.27, 0.92),
	(0.36, 0.77),
	(0.46, 0.68),
	(0.43, 0.5),
	(0.28, 0.42),
	(0.1, 0.4),
	(-0.1, 0.36),
];

/// Loose blossoms on a tree's crown, and a few on the grass.
const BLOSSOMS: [(f64, f64); 8] = [
	(-0.24, 0.58),
	(-0.1, 0.82),
	(0.06, 0.62),
	(0.24, 0.76),
	(0.28, 0.54),
	(-0.2, 0.06),
	(0.2, -0.02),
	(0.3, 0.1),
];

const EARS: [&[(f64, f64)]; 2] = [
	&[
		(-13.0, -72.0),
		(-21.0, -91.0),
		(-22.0, -109.0),
		(-14.0, -117.0),
		(-6.0, -108.0),
		(-3.0, -90.0),
		(-3.0, -73.0),
	],
	&[
		(3.0, -73.0),
		(5.0, -91.0),
		(11.0, -107.0),
		(20.0, -113.0),
		(25.0, -104.0),
		(22.0, -88.0),
		(13.0, -72.0),
	],
];

const INSIDES: [&[(f64, f64)]; 2] = [
	&[
		(-11.0, -78.0),
		(-16.0, -92.0),
		(-16.0, -106.0),
		(-12.0, -108.0),
		(-8.0, -94.0),
		(-7.0, -79.0),
	],
	&[
		(8.0, -79.0),
		(11.0, -93.0),
		(16.0, -104.0),
		(20.0, -103.0),
		(18.0, -91.0),
		(12.0, -78.0),
	],
];

const BODY: [(f64, f64); 10] = [
	(-19.0, -1.0),
	(-27.0, -14.0),
	(-24.0, -31.0),
	(-13.0, -44.0),
	(0.0, -48.0),
	(13.0, -44.0),
	(24.0, -31.0),
	(27.0, -14.0),
	(19.0, -1.0),
	(0.0, 1.0),
];

const HEAD: [(f64, f64); 8] = [
	(-24.0, -59.0),
	(-19.0, -73.0),
	(0.0, -80.0),
	(19.0, -73.0),
	(24.0, -59.0),
	(16.0, -45.0),
	(0.0, -41.0),
	(-16.0, -45.0),
];

const NOSE: [(f64, f64); 3] = [(-3.2, -57.0), (3.2, -57.0), (0.0, -53.0)];

/// The mouth, then the line down each front paw.
const MOUTH: [&[(f64, f64)]; 4] = [
	&[(-5.0, -51.0), (-2.4, -49.0), (0.0, -52.5)],
	&[(0.0, -52.5), (2.4, -49.0), (5.0, -51.0)],
	&[(-8.0, -20.0), (-9.5, -10.0), (-7.0, -1.0)],
	&[(8.0, -20.0), (9.5, -10.0), (7.0, -1.0)],
];

#[cfg(test)]
mod tests {
	use std::path::Path;

	use serde_json::Value;
	use serde_json::json;

	use super::*;
	use crate::Theme;

	/// What `packages/skribble_jaspr/test/meadow_parity_test.dart` recorded.
	/// It is read from the repository, so it never ships in the crate.
	fn recorded() -> Vec<Value> {
		let path = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../design/meadow-parity.json");
		let text = std::fs::read_to_string(&path)
			.unwrap_or_else(|error| panic!("read {}: {error}", path.display()));
		let record: Value = serde_json::from_str(&text).expect("valid JSON");
		record["scenes"].as_array().expect("scenes").clone()
	}

	/// Dart writes a tiny negative number as `-0`.
	fn plain(data: &str) -> String {
		data.split_inclusive(|character: char| {
			!(character.is_ascii_digit() || "-.".contains(character))
		})
		.map(|part| match part.strip_prefix("-0") {
			Some(rest) if !rest.starts_with(|next: char| next.is_ascii_digit() || next == '.') => {
				format!("0{rest}")
			}
			_ => part.to_owned(),
		})
		.collect()
	}

	fn pair(at: Point) -> String {
		Strokes::line(at, Vec::new(), false).data()[1..].to_owned()
	}

	fn data(parts: &[&Strokes]) -> Vec<Value> {
		parts.iter().map(|part| json!(part.data())).collect()
	}

	fn placed(at: Point, parts: &[&Strokes]) -> Value {
		let mut values = vec![json!(pair(at))];
		values.extend(data(parts));
		Value::Array(values)
	}

	fn flowers(flowers: &[Flower]) -> Value {
		flowers
			.iter()
			.map(|flower| {
				json!([
					pair(flower.at),
					format!("{:.4}", flower.scale),
					flower.plant,
					flower.petal,
				])
			})
			.collect()
	}

	fn points(points: &[Point]) -> Value {
		points.iter().map(|point| json!(pair(*point))).collect()
	}

	fn joined(parts: &[Strokes]) -> Strokes {
		let mut all = Strokes::default();
		for part in parts {
			all.extend(part.clone());
		}
		all
	}

	fn grown(record: &Value) -> Value {
		let clearing = record["clearing"].as_array().map(|clearing| {
			let at = |index: usize| clearing[index].as_f64().expect("a share");
			(at(0), at(1))
		});
		let flag = |name: &str| record[name].as_bool().expect("a flag");
		let scene = Scene::grow(&Meadow {
			seed: record["seed"].as_i64().expect("a seed"),
			sun: flag("sun"),
			rabbit: flag("rabbit"),
			rainbow: flag("rainbow"),
			trees: record["trees"].as_u64().expect("a count") as u8,
			clearing,
			theme: Theme::SKRIBBLE,
		});
		json!({
			"seed": record["seed"],
			"sun": record["sun"],
			"rabbit": record["rabbit"],
			"rainbow": record["rainbow"],
			"trees": record["trees"],
			"clearing": record["clearing"],
			"light": scene.light.as_ref().map(|light| data(&[
				&light.sun_glow[0],
				&light.sun_glow[1],
				&light.rays,
				&light.disc,
				&light.moon_glow[0],
				&light.moon_glow[1],
				&light.moon,
			])),
			"plants": scene.plants.iter().map(|plant| {
				let mut parts = vec![&plant.stem, &plant.leaf, &plant.petals];
				parts.extend(&plant.heart);
				data(&parts)
			}).collect::<Vec<_>>(),
			"ridges": scene.ridges.iter().map(|ridge| ridge.crest.data()).collect::<Vec<_>>(),
			"middleFlowers": flowers(&scene.middle_flowers),
			"nearFlowers": flowers(&scene.near_flowers),
			"grass": scene.grass.data(),
			"daisies": points(&scene.daisies),
			"fireflies": points(&scene.fireflies),
			"butterfly": pair(scene.butterfly),
			"blossomTrees": scene.trees.iter().map(|tree| {
				placed(tree.at, &[&tree.trunk, &tree.crown, &tree.blossoms])
			}).collect::<Vec<_>>(),
			"bow": scene.bow.as_ref().map(|bow| {
				let lines = joined(&bow.lines);
				placed(bow.at, &[&bow.bands[0], &bow.bands[1], &bow.bands[2], &lines])
			}),
			"guest": scene.rabbit.as_ref().map(|rabbit| placed(rabbit.at, &[
				&rabbit.tail,
				&rabbit.ears,
				&rabbit.insides,
				&rabbit.body,
				&rabbit.head,
				&rabbit.nose,
				&rabbit.mouth,
			])),
		})
	}

	fn compare(path: &str, grown: &Value, recorded: &Value) {
		match (grown, recorded) {
			(Value::Object(grown), Value::Object(recorded)) => {
				assert_eq!(grown.len(), recorded.len(), "{path}");
				for (key, value) in recorded {
					compare(&format!("{path}.{key}"), &grown[key], value);
				}
			}
			(Value::Array(grown), Value::Array(recorded)) => {
				assert_eq!(grown.len(), recorded.len(), "{path}");
				for (index, value) in recorded.iter().enumerate() {
					compare(&format!("{path}[{index}]"), &grown[index], value);
				}
			}
			(Value::String(grown), Value::String(recorded)) => {
				assert_eq!(*grown, plain(recorded), "{path}");
			}
			_ => assert_eq!(grown, recorded, "{path}"),
		}
	}

	#[test]
	fn a_seed_grows_the_meadow_it_grows_on_the_web() {
		let scenes = recorded();
		assert_eq!(scenes.len(), 3);
		for record in &scenes {
			compare(&format!("seed {}", record["seed"]), &grown(record), record);
		}
	}
}
