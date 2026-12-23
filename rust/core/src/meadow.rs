//! A hand-drawn spring day: rolling hills with flowers under a sky, and the
//! same hills by night with a moon and fireflies.
//!
//! [`Meadow`] grows the scene from a seed, the one `skribble_jaspr`'s
//! `WiredMeadow` grows from it, in the washes of any [`Theme`]. It is made for
//! one focal place on a screen, such as its header, an empty state, or its
//! foot.
//!
//! ```
//! use skribble_core::InkScaling;
//! use skribble_core::Meadow;
//! use skribble_core::Theme;
//! use skribble_core::colorway::Appearance;
//!
//! let meadow = Meadow {
//! 	rabbit: true,
//! 	..Meadow::new(6, Theme::SKRIBBLE)
//! };
//! let hills = meadow.hills();
//! assert_eq!(hills.scaling, InkScaling::Cover);
//! // The sun by day is a moon by night.
//! assert_ne!(
//! 	hills.to_svg(Appearance::Light),
//! 	hills.to_svg(Appearance::Dark)
//! );
//! ```

use crate::InkDrawing;
use crate::InkScaling;
use crate::Point;
use crate::Theme;
use crate::Tone;
use crate::colorway::Appearance;
use crate::colorway::Rgba;
use crate::colorway::hue_gap;
use crate::colorway::mix;
use crate::colorway::nearest_hue;
use crate::colorway::night_tint;
use crate::colorway::saturation;
use crate::colorway::swatch;
use crate::hand::Hand;
use crate::hand::ORIGIN;
use crate::hand::Strokes;
use crate::hand::polar;
use crate::hand::smooth;

mod scene;

use scene::Flower;
use scene::Plant;
use scene::Rabbit;
use scene::Scene;
use scene::Tree;

/// The width of the sheet the hills are drawn on.
pub const WIDTH: f64 = 1600.0;

/// The height of the sheet, from the foot of the hills to the top of the sun.
pub const HEIGHT: f64 = 210.0;

/// How tall the hills are on their sheet.
pub const GROUND: f64 = 128.0;

/// The most blossom trees a meadow has room for.
pub const MOST_TREES: u8 = 3;

/// Pen lines in a scene of small, bright things are lighter than an outline.
const PEN: f32 = 0.75;
const PETAL_PEN: f32 = 0.6;
const STEM_PEN: f32 = 0.8;
const FACE_PEN: f32 = 0.5;

/// A spring day drawn by hand: what grows in it, and the colours it wears.
///
/// The same seed always grows the same flowers. The rabbit, the trees, and the
/// rainbow only move the flowers that would stand in their way.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Meadow {
	/// Which meadow grows here.
	pub seed: i64,
	/// Whether the sun comes up behind the hills, or the moon by night.
	pub sun: bool,
	/// Whether a rabbit sits among the flowers.
	pub rabbit: bool,
	/// Whether a rainbow stands behind the hills by day.
	pub rainbow: bool,
	/// How many blossom trees grow on the middle hill, up to [`MOST_TREES`]. A
	/// narrow meadow shows its middle, so they stand outside it.
	pub trees: u8,
	/// Where no flowers grow, from and to as fractions of the width, for
	/// something of your own to stand there.
	pub clearing: Option<(f64, f64)>,
	/// The washes to paint with.
	pub theme: Theme,
}

/// What drifts in the sky over a [`Meadow`], for an adapter to place.
#[derive(Debug, Clone, PartialEq)]
pub struct MeadowAir {
	/// The clouds, which stay in the sky by night. Each is 108 by 60 units.
	pub clouds: Vec<InkDrawing>,
	/// The stars, which only show by night. Each is 24 by 24 units.
	pub stars: Vec<InkDrawing>,
}

impl Meadow {
	/// The meadow of `seed` with a sun, in `theme`'s washes.
	pub const fn new(seed: i64, theme: Theme) -> Self {
		Self {
			seed,
			sun: true,
			rabbit: false,
			rainbow: false,
			trees: 0,
			clearing: None,
			theme,
		}
	}

	/// The colour of the sky behind the hills: blue by day, violet by night.
	pub fn sky(&self) -> Tone {
		self.colors(|colors| colors.sky)
	}

	/// The hills and everything that grows on them, with the light behind
	/// them, on a sheet [`WIDTH`] by [`HEIGHT`] units.
	///
	/// The sky is left clear: paint [`Self::sky`] behind it. Parts that only
	/// show by day or by night have a tone that is clear in the other
	/// appearance.
	pub fn hills(&self) -> InkDrawing {
		let scene = Scene::grow(self);
		let mut sheet = Sheet {
			drawing: InkDrawing::new(WIDTH, HEIGHT, InkScaling::Cover),
			pen: self.theme.stroke_width,
		};
		let paint = Paints::new(self);

		if self.sun {
			sheet.light(&scene, &paint);
		}
		if let Some(bow) = &scene.bow {
			let place = |point: Point| Point::new(point.x + bow.at.x, point.y + bow.at.y);
			for (index, tone) in paint.rainbow.iter().enumerate() {
				let band = bow.band(index).placed(place);
				sheet.fill(&band, *tone);
			}
			for line in &bow.lines {
				sheet.stroke(&line.placed(place), paint.day_ink, PEN);
			}
		}
		sheet.hill(&scene.ridges[0], paint.hills[0], paint.ridge);
		sheet.hill(&scene.ridges[1], paint.hills[1], paint.ridge);
		for tree in &scene.trees {
			sheet.tree(tree, &paint);
		}
		for flower in &scene.middle_flowers {
			sheet.flower(flower, &scene.plants[flower.plant], &paint);
		}
		sheet.hill(&scene.ridges[2], paint.hills[2], paint.ridge);
		sheet.stroke(&scene.grass, paint.tuft, PEN);
		for daisy in &scene.daisies {
			sheet.fill(&dot(*daisy, 3.5), paint.daisy);
			sheet.fill(&dot(*daisy, 1.5), paint.sun);
		}
		if let Some(rabbit) = &scene.rabbit {
			sheet.rabbit(rabbit, &paint);
		}
		for flower in &scene.near_flowers {
			sheet.flower(flower, &scene.plants[flower.plant], &paint);
		}
		for firefly in &scene.fireflies {
			sheet.fill(&dot(*firefly, 4.0), Tone::by_night(paint.sun.dark));
		}
		sheet.butterfly(scene.butterfly, &paint);

		sheet.drawing
	}

	/// The clouds and stars that drift over the hills.
	pub fn air(&self) -> MeadowAir {
		let mut hand = Hand::new(self.seed.wrapping_add(104_729));
		let cloud = self.colors(|colors| colors.cloud);
		// A cloud by night is a shade of the sky, and needs no line.
		let line = Tone::by_day(self.colors(|colors| colors.ink).light);
		let star = Tone::by_night(self.colors(|colors| colors.sun).dark);
		let width = self.theme.stroke_width * PEN;
		let middle = |shape: Strokes, x: f64, y: f64| {
			shape.placed(|point| Point::new(point.x + x, point.y + y))
		};

		MeadowAir {
			clouds: (0..2)
				.map(|_| {
					let shape = hand.smooth(&CLOUD.map(Point::from), true, 0.6);
					let data = middle(shape, 54.0, 34.0).data();
					let mut drawing = InkDrawing::new(108.0, 60.0, InkScaling::Fit);
					drawing.push_fill(data.clone(), cloud);
					drawing.push_stroke(data, line, width);
					drawing
				})
				.collect(),
			stars: (0..5)
				.map(|_| {
					let points: Vec<Point> = (0..8)
						.map(|i| {
							let reach = if i % 2 == 0 { 10.0 } else { 2.6 };
							let angle = f64::from(i) * std::f64::consts::FRAC_PI_4
								- std::f64::consts::FRAC_PI_2;
							polar(angle, reach, ORIGIN)
						})
						.collect();
					let shape = hand.smooth(&points, true, 0.5);
					let mut drawing = InkDrawing::new(24.0, 24.0, InkScaling::Fit);
					drawing.push_fill(middle(shape, 12.0, 12.0).data(), star);
					drawing
				})
				.collect(),
		}
	}

	fn colors(&self, pick: impl Fn(&Colors) -> Rgba) -> Tone {
		Tone {
			light: pick(&Colors::of(&self.theme, Appearance::Light)),
			dark: pick(&Colors::of(&self.theme, Appearance::Dark)),
		}
	}
}

const CLOUD: [(f64, f64); 20] = [
	(-33.0, 22.0),
	(-43.0, 19.0),
	(-50.0, 11.0),
	(-50.0, 0.0),
	(-43.0, -10.0),
	(-34.0, -13.0),
	(-28.0, -24.0),
	(-17.0, -31.0),
	(-4.0, -30.0),
	(5.0, -21.0),
	(15.0, -23.0),
	(24.0, -21.0),
	(31.0, -15.0),
	(34.0, -6.0),
	(42.0, -4.0),
	(49.0, 2.0),
	(50.0, 12.0),
	(45.0, 19.0),
	(36.0, 22.0),
	(0.0, 21.0),
];

/// A dot of a pen `radius` units wide.
fn dot(at: Point, radius: f64) -> Strokes {
	// The handles that make four cubic curves a circle.
	let handle = radius * 0.5523;
	let p = |x: f64, y: f64| Point::new(at.x + x, at.y + y);
	Strokes::line(
		p(radius, 0.0),
		vec![
			[p(radius, handle), p(handle, radius), p(0.0, radius)],
			[p(-handle, radius), p(-radius, handle), p(-radius, 0.0)],
			[p(-radius, -handle), p(-handle, -radius), p(0.0, -radius)],
			[p(handle, -radius), p(radius, -handle), p(radius, 0.0)],
		],
		true,
	)
}

/// The colours of one appearance, the ones Flutter's `WiredMeadow` mixes.
struct Colors {
	sky: Rgba,
	sun: Rgba,
	/// The rings of light around the sun or moon, from the outside in.
	glow: [Rgba; 2],
	cloud: Rgba,
	/// The far, middle, and near hill.
	hills: [Rgba; 3],
	ridge: Rgba,
	stem: Rgba,
	leaf: Rgba,
	/// The outline of the flowers and other small, bright things.
	ink: Rgba,
	flowers: Vec<Rgba>,
	blossom: Rgba,
	/// What a rabbit's coat is.
	fur: Rgba,
	/// The bands of the rainbow, from the outside in.
	rainbow: [Rgba; 3],
	bark: Rgba,
	tuft: Rgba,
	crown: Rgba,
	daisy: Rgba,
}

impl Colors {
	fn of(theme: &Theme, appearance: Appearance) -> Self {
		let palette = theme.palette(appearance);
		let washes = palette.washes;
		let like = |color: Rgba| theme.accent_like(color).get(appearance);
		let (paper, ink) = (palette.paper, palette.ink);
		let night = paper.luminance() < 0.2;

		let grass = nearest_hue(washes, 150.0);
		// A little ink turns a pale green grey, so a pastel theme's leaves are
		// painted over twice first.
		let foliage = if saturation(grass) < 0.4 {
			let twice = |channel: u8| {
				let share = f64::from(channel) / 255.0;
				(share * share * 255.0).round() as u8
			};
			Rgba::new(
				twice(grass.red),
				twice(grass.green),
				twice(grass.blue),
				grass.alpha,
			)
		} else {
			grass
		};
		// Blue before aqua by day, and midnight blue before grape by night.
		let blue = nearest_hue(washes, 210.0);
		let violet = nearest_hue(washes, 238.0);
		let sun = like(swatch::SUNSHINE);
		let blossom = like(swatch::BUBBLEGUM);
		// Grass in an orange light is olive, so only a yellow sun warms it.
		let light = if hue_gap(sun, 50.0) < 20.0 {
			sun
		} else {
			grass
		};
		let sky = if night {
			night_tint(violet, paper, 0.2)
		} else {
			mix(blue, paper, 0.42)
		};
		let mut flowers: Vec<Rgba> = washes
			.iter()
			.copied()
			.filter(|wash| *wash != grass && (night || *wash != blue))
			.collect();
		if !night {
			flowers.push(paper);
		}
		if flowers.is_empty() {
			flowers.push(sun);
		}
		let pen = if night { palette.on(sun) } else { ink };
		let cloud = if night { mix(ink, sky, 0.16) } else { paper };
		let hills = if night {
			[0.22, 0.33, 0.45].map(|amount| night_tint(grass, paper, amount))
		} else {
			// Hazier with distance, so the nearest grass is the greenest.
			let haze = mix(nearest_hue(washes, 200.0), paper, 0.42);
			[
				mix(grass, haze, 0.42),
				mix(mix(grass, light, 0.8), paper, 0.74),
				mix(grass, light, 0.66),
			]
		};

		Self {
			sky,
			sun,
			glow: if night {
				[mix(violet, sky, 0.1), mix(violet, sky, 0.24)]
			} else {
				[mix(paper, sky, 0.3), mix(paper, sky, 0.58)]
			},
			cloud,
			hills,
			ridge: if night { mix(grass, sky, 0.8) } else { ink },
			stem: if night { grass } else { ink },
			leaf: if night { grass } else { mix(foliage, ink, 0.8) },
			ink: pen,
			flowers,
			blossom,
			fur: if night { mix(ink, sky, 0.84) } else { paper },
			rainbow: [blossom, sun, like(swatch::SKY)],
			bark: if night {
				mix(cloud, pen, 0.6)
			} else {
				mix(pen, blossom, 0.72)
			},
			tuft: if night {
				hills[1]
			} else {
				mix(pen, hills[2], 0.5)
			},
			crown: if night {
				mix(blossom, sky, 0.78)
			} else {
				mix(blossom, paper, 0.72)
			},
			daisy: if night { blue } else { paper },
		}
	}
}

/// The colours of both appearances, as the tones the sheet is painted with.
struct Paints {
	sun: Tone,
	sun_glow: [Tone; 2],
	moon_glow: [Tone; 2],
	hills: [Tone; 3],
	ridge: Tone,
	stem: Tone,
	leaf: Tone,
	ink: Tone,
	day_ink: Tone,
	flowers: Vec<Tone>,
	blossom: Tone,
	fur: Tone,
	cheek: Tone,
	rainbow: [Tone; 3],
	bark: Tone,
	tuft: Tone,
	crown: Tone,
	daisy: Tone,
}

impl Paints {
	fn new(meadow: &Meadow) -> Self {
		let light = Colors::of(&meadow.theme, Appearance::Light);
		let dark = Colors::of(&meadow.theme, Appearance::Dark);
		let tone = |pick: fn(&Colors) -> Rgba| Tone {
			light: pick(&light),
			dark: pick(&dark),
		};
		let petals = |colors: &Colors, index: usize| colors.flowers[index % colors.flowers.len()];
		let ink = tone(|colors| colors.ink);

		Self {
			sun: tone(|colors| colors.sun),
			sun_glow: light.glow.map(Tone::by_day),
			moon_glow: dark.glow.map(Tone::by_night),
			hills: [0, 1, 2].map(|index| Tone {
				light: light.hills[index],
				dark: dark.hills[index],
			}),
			ridge: tone(|colors| colors.ridge),
			stem: tone(|colors| colors.stem),
			leaf: tone(|colors| colors.leaf),
			ink,
			day_ink: Tone::by_day(ink.light),
			flowers: (0..scene::PETAL_COLOURS)
				.map(|index| Tone {
					light: petals(&light, index),
					dark: petals(&dark, index),
				})
				.collect(),
			blossom: tone(|colors| colors.blossom),
			fur: tone(|colors| colors.fur),
			cheek: tone(|colors| mix(colors.blossom, colors.fur, 0.6)),
			rainbow: light.rainbow.map(Tone::by_day),
			bark: tone(|colors| colors.bark),
			tuft: tone(|colors| colors.tuft),
			crown: tone(|colors| colors.crown),
			daisy: tone(|colors| colors.daisy),
		}
	}

	/// The middle of a flower with `petals`: sunny, unless the petals are.
	fn heart(&self, petals: Tone) -> Tone {
		let unless = |petals: Rgba, sun: Rgba, blossom: Rgba| {
			if petals == sun { blossom } else { sun }
		};
		Tone {
			light: unless(petals.light, self.sun.light, self.blossom.light),
			dark: unless(petals.dark, self.sun.dark, self.blossom.dark),
		}
	}
}

/// The sheet the hills are painted on, from the back to the front.
struct Sheet {
	drawing: InkDrawing,
	pen: f32,
}

impl Sheet {
	fn fill(&mut self, shape: &Strokes, tone: Tone) {
		self.drawing.push_fill(shape.data(), tone);
	}

	fn stroke(&mut self, shape: &Strokes, tone: Tone, weight: f32) {
		self.drawing
			.push_stroke(shape.data(), tone, self.pen * weight);
	}

	/// A filled shape with a pen line round it.
	fn outlined(&mut self, shape: &Strokes, fill: Tone, line: Tone, weight: f32) {
		let data = shape.data();
		self.drawing.push_fill(data.clone(), fill);
		self.drawing.push_stroke(data, line, self.pen * weight);
	}

	/// The sun by day, and the crescent moon a little higher by night.
	fn light(&mut self, scene: &Scene, paint: &Paints) {
		let Some(light) = &scene.light else {
			return;
		};
		let sun = |point: Point| Point::new(point.x + scene::LIGHT.x, point.y + scene::LIGHT.y);
		let moon = |point: Point| sun(Point::new(point.x, point.y - 30.0));
		for (ring, tone) in light.sun_glow.iter().zip(paint.sun_glow) {
			self.fill(&ring.placed(sun), tone);
		}
		for (ring, tone) in light.moon_glow.iter().zip(paint.moon_glow) {
			self.fill(&ring.placed(moon), tone);
		}
		let shine = Tone::by_day(paint.sun.light);
		self.fill(&light.rays.placed(sun), shine);
		self.outlined(&light.disc.placed(sun), shine, paint.day_ink, PEN);
		self.outlined(
			&light.moon.placed(moon),
			Tone::by_night(paint.sun.dark),
			Tone::by_night(paint.ink.dark),
			PEN,
		);
	}

	fn hill(&mut self, ridge: &scene::Ridge, grass: Tone, line: Tone) {
		self.fill(&ridge.ground, grass);
		self.stroke(&ridge.crest, line, PEN);
	}

	fn tree(&mut self, tree: &Tree, paint: &Paints) {
		let place = |point: Point| Point::new(point.x + tree.at.x, point.y + tree.at.y);
		self.outlined(&tree.trunk.placed(place), paint.bark, paint.ink, PEN);
		self.outlined(&tree.crown.placed(place), paint.crown, paint.ink, PEN);
		self.fill(&tree.blossoms.placed(place), paint.blossom);
	}

	fn flower(&mut self, flower: &Flower, plant: &Plant, paint: &Paints) {
		let place = |point: Point| {
			Point::new(
				flower.at.x + point.x * flower.scale,
				flower.at.y + point.y * flower.scale,
			)
		};
		let petals = paint.flowers[flower.petal];
		self.stroke(&plant.stem.placed(place), paint.stem, STEM_PEN);
		self.outlined(&plant.leaf.placed(place), paint.leaf, paint.ink, PETAL_PEN);
		self.outlined(&plant.petals.placed(place), petals, paint.ink, PETAL_PEN);
		if let Some(heart) = &plant.heart {
			let middle = paint.heart(petals);
			self.outlined(&heart.placed(place), middle, paint.ink, PETAL_PEN);
		}
	}

	fn rabbit(&mut self, rabbit: &Rabbit, paint: &Paints) {
		let place = |point: Point| {
			Point::new(
				rabbit.at.x + point.x * scene::RABBIT_SCALE,
				rabbit.at.y + point.y * scene::RABBIT_SCALE,
			)
		};
		self.outlined(&rabbit.tail.placed(place), paint.fur, paint.ink, PEN);
		self.outlined(&rabbit.ears.placed(place), paint.fur, paint.ink, PEN);
		self.fill(&rabbit.insides.placed(place), paint.blossom);
		self.outlined(&rabbit.body.placed(place), paint.fur, paint.ink, PEN);
		self.outlined(&rabbit.head.placed(place), paint.fur, paint.ink, PEN);
		for side in [-1.0, 1.0] {
			let cheek = dot(Point::new(15.5 * side, -54.0), 4.5);
			self.fill(&cheek.placed(place), paint.cheek);
			let eye = dot(Point::new(9.0 * side, -62.0), 3.0);
			self.fill(&eye.placed(place), paint.ink);
		}
		self.outlined(
			&rabbit.nose.placed(place),
			paint.blossom,
			paint.ink,
			FACE_PEN,
		);
		self.stroke(&rabbit.mouth.placed(place), paint.ink, PEN);
	}

	/// The butterfly by day. It is asleep by night.
	fn butterfly(&mut self, at: Point, paint: &Paints) {
		let (sin, cos) = 18_f64.to_radians().sin_cos();
		let place = |point: Point| {
			Point::new(
				at.x + point.x * cos - point.y * sin,
				at.y + point.x * sin + point.y * cos,
			)
		};
		let p = |(x, y): (f64, f64)| Point::new(x, y);
		let wings = Strokes::line(
			p((0.0, -1.0)),
			WINGS.iter().map(|curve| curve.map(p)).collect(),
			true,
		);
		let body = smooth(&[(0.0, 5.0), (0.0, 0.0), (0.0, -6.0)].map(p), false);
		let mut feelers = body;
		for side in [-1.0, 1.0] {
			feelers.extend(smooth(
				&[(0.0, -6.0), (2.6 * side, -11.6), (7.0 * side, -15.0)].map(p),
				false,
			));
		}
		self.outlined(
			&wings.placed(place),
			Tone::by_day(paint.blossom.light),
			paint.day_ink,
			PEN,
		);
		self.stroke(&feelers.placed(place), paint.day_ink, PEN);
	}
}

/// A butterfly's wings, about its body.
const WINGS: [[(f64, f64); 3]; 8] = [
	[(-7.0, -15.0), (-25.0, -17.0), (-24.0, -6.0)],
	[(-23.0, 2.0), (-10.0, 4.0), (0.0, 1.0)],
	[(-9.0, 4.0), (-17.0, 9.0), (-12.0, 15.0)],
	[(-7.0, 20.0), (-1.0, 10.0), (0.0, 3.0)],
	[(1.0, 10.0), (7.0, 20.0), (12.0, 15.0)],
	[(17.0, 9.0), (9.0, 4.0), (0.0, 1.0)],
	[(10.0, 4.0), (23.0, 2.0), (24.0, -6.0)],
	[(25.0, -17.0), (7.0, -15.0), (0.0, -1.0)],
];

#[cfg(test)]
mod tests {
	use super::*;
	use crate::colorway::Colorway;

	fn meadow() -> Meadow {
		Meadow::new(6, Theme::SKRIBBLE)
	}

	#[test]
	fn the_same_seed_grows_the_same_meadow() {
		assert_eq!(meadow().hills(), meadow().hills());
		assert_eq!(meadow().air(), meadow().air());
		assert_ne!(
			meadow().hills(),
			Meadow {
				seed: 7,
				..meadow()
			}
			.hills()
		);
	}

	#[test]
	fn the_sky_is_blue_by_day_and_violet_by_night_in_every_colourway() {
		for colorway in Colorway::ALL {
			let sky = Meadow::new(6, Theme::colorway(colorway)).sky();
			assert!(sky.light.luminance() > 0.5, "{colorway:?} by day");
			assert!(sky.dark.luminance() < 0.1, "{colorway:?} by night");
			assert!(sky.light.blue >= sky.light.red, "{colorway:?} by day");
			assert!(sky.dark.blue > sky.dark.green, "{colorway:?} by night");
		}
	}

	#[test]
	fn fireflies_and_stars_only_come_out_by_night() {
		let hills = meadow().hills();
		let night_only = |drawing: &InkDrawing| {
			drawing
				.paths
				.iter()
				.filter(|path| {
					let tone = path.paint.tone();
					tone.light == Rgba::CLEAR && tone.dark != Rgba::CLEAR
				})
				.count()
		};
		assert!(night_only(&hills) > 0);
		for star in meadow().air().stars {
			assert_eq!(night_only(&star), star.paths.len());
		}
	}

	#[test]
	fn landmarks_grow_when_asked_for() {
		let plain = meadow().hills().paths.len();
		for more in [
			Meadow {
				rabbit: true,
				..meadow()
			},
			Meadow {
				rainbow: true,
				..meadow()
			},
			Meadow {
				trees: 2,
				..meadow()
			},
		] {
			assert!(more.hills().paths.len() > plain, "{more:?}");
		}
	}

	#[test]
	fn a_meadow_without_a_sun_has_no_moon_either() {
		let without = Meadow {
			sun: false,
			..meadow()
		};
		let light = |drawing: &InkDrawing, appearance| {
			let paths = drawing.painted(appearance);
			paths.first().and_then(|path| path.fill)
		};
		for appearance in Appearance::ALL {
			// The light comes first, behind the far hill.
			assert_ne!(
				light(&without.hills(), appearance),
				light(&meadow().hills(), appearance)
			);
		}
	}

	#[test]
	fn a_meadow_has_room_for_three_trees() {
		let trees = |trees: u8| Meadow { trees, ..meadow() }.hills();
		assert_eq!(trees(MOST_TREES), trees(200));
	}

	#[test]
	fn a_custom_pen_draws_the_whole_meadow() {
		let widest = |theme: Theme| {
			Meadow::new(6, theme)
				.hills()
				.paths
				.iter()
				.filter_map(|path| match path.paint {
					crate::InkPaint::Stroke { width, .. } => Some(width),
					crate::InkPaint::Fill(_) => None,
				})
				.fold(0.0, f32::max)
		};
		let bold = Theme {
			stroke_width: Theme::SKRIBBLE.stroke_width * 2.0,
			..Theme::SKRIBBLE
		};
		assert_eq!(widest(bold), widest(Theme::SKRIBBLE) * 2.0);
	}
}
