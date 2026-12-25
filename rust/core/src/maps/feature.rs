//! Geographic features drawn with rough ink: areas, routes, and points.

use skribble_rough::DrawConfig;
use skribble_rough::DrawOptions;
use skribble_rough::FillOptions;
use skribble_rough::FillStyle;
use skribble_rough::Filler;
use skribble_rough::Generator;
use skribble_rough::Point;
use skribble_rough::RoughSvgPaths;

use crate::InkDrawing;
use crate::InkScaling;
use crate::Palette;
use crate::Theme;
use crate::Tone;
use crate::colorway::Rgba;
use crate::maps::Camera;
use crate::maps::LatLng;
use crate::maps::clip::HACHURE_ANGLE;
use crate::maps::clip::HACHURE_GAP;
use crate::maps::clip::cut_line;
use crate::maps::clip::cut_ring;
use crate::maps::clip::paper;
use crate::tokens;

/// One geographic feature painted over the map.
///
/// A feature is data, not a widget: the map projects its points with the
/// camera it is given, so the same feature draws correctly at every zoom and
/// on every platform. Features outside the viewport are left out.
///
/// ```
/// use skribble_core::maps::LatLng;
/// use skribble_core::maps::MapFeature;
///
/// let park = MapFeature::area(vec![
/// 	LatLng::new(51.505, -0.09),
/// 	LatLng::new(51.505, -0.08),
/// 	LatLng::new(51.5, -0.075),
/// ]);
/// let walk = MapFeature::route(vec![LatLng::new(51.5, -0.1), LatLng::new(51.51, -0.09)]);
/// let stop = MapFeature::point(LatLng::new(51.51, -0.1));
/// assert_eq!([park, walk, stop].len(), 3);
/// ```
#[derive(Debug, Clone, PartialEq)]
pub enum MapFeature {
	/// A closed area, drawn with a rough outline, a soft tint, and hachure
	/// over it.
	Area {
		/// The ring of geographic points that closes the area.
		ring: Vec<LatLng>,
		/// Rings left out of it, such as an island in a lake.
		holes: Vec<Vec<LatLng>>,
		/// The hachure colour, which the tint is mixed from. Defaults to the
		/// theme's marker.
		tone: Option<Tone>,
	},
	/// A route through ordered points, drawn as a round-capped ribbon with a
	/// slight wobble, held in by ink.
	Route {
		/// The geographic points the route passes through, in order.
		points: Vec<LatLng>,
		/// The ribbon's colour. Defaults to the theme's accent.
		tone: Option<Tone>,
	},
	/// A small hand-drawn dot at one coordinate, for places that need no pin.
	Point {
		/// Where the dot sits.
		position: LatLng,
		/// The dot's fill colour. Defaults to the theme's marker.
		tone: Option<Tone>,
	},
}

impl MapFeature {
	/// A closed area with a hachure fill in the theme's marker.
	#[must_use]
	pub fn area(ring: impl Into<Vec<LatLng>>) -> Self {
		Self::Area {
			ring: ring.into(),
			holes: Vec::new(),
			tone: None,
		}
	}

	/// A route in the theme's accent, held in by ink.
	#[must_use]
	pub fn route(points: impl Into<Vec<LatLng>>) -> Self {
		Self::Route {
			points: points.into(),
			tone: None,
		}
	}

	/// A small dot filled with the theme's marker.
	#[must_use]
	pub fn point(position: LatLng) -> Self {
		Self::Point {
			position,
			tone: None,
		}
	}

	/// The feature's colour, when it names one.
	#[must_use]
	pub fn tone(&self) -> Option<Tone> {
		match self {
			Self::Area { tone, .. } | Self::Route { tone, .. } | Self::Point { tone, .. } => *tone,
		}
	}

	/// The same feature in `tone`.
	#[must_use]
	pub fn with_tone(mut self, tone: Tone) -> Self {
		match &mut self {
			Self::Area { tone: named, .. }
			| Self::Route { tone: named, .. }
			| Self::Point { tone: named, .. } => *named = Some(tone),
		}
		self
	}

	/// The same area with `hole` left out of it. A route or a dot has no
	/// inside, so it stays as it is.
	#[must_use]
	pub fn with_hole(mut self, hole: impl Into<Vec<LatLng>>) -> Self {
		if let Self::Area { holes, .. } = &mut self {
			holes.push(hole.into());
		}
		self
	}

	/// Every coordinate the feature is drawn through.
	#[must_use]
	pub fn points(&self) -> Vec<LatLng> {
		match self {
			Self::Area { ring, holes, .. } => {
				ring.iter().chain(holes.iter().flatten()).copied().collect()
			}
			Self::Route { points, .. } => points.clone(),
			Self::Point { position, .. } => vec![*position],
		}
	}
}

/// How far the ink that holds a route in shows on each side of its colour.
const ROUTE_LINE: f32 = 1.0;

/// Draws every visible feature into one coordinate space the size of the map,
/// in list order.
pub fn features_drawing(
	camera: Camera,
	width: f32,
	height: f32,
	features: &[MapFeature],
	theme: Theme,
	seed: i64,
) -> InkDrawing {
	drawing_of(camera, (width, height), features, theme, seed, true)
}

/// [`features_drawing`] for a map with land under it. An area is hachure in
/// its outline without the tint, so the streets and names inside it still
/// read.
pub fn features_over_land_drawing(
	camera: Camera,
	width: f32,
	height: f32,
	features: &[MapFeature],
	theme: Theme,
	seed: i64,
) -> InkDrawing {
	drawing_of(camera, (width, height), features, theme, seed, false)
}

fn drawing_of(
	camera: Camera,
	(width, height): (f32, f32),
	features: &[MapFeature],
	theme: Theme,
	seed: i64,
	tinted: bool,
) -> InkDrawing {
	let mut drawing = InkDrawing::new(f64::from(width), f64::from(height), InkScaling::Fit);
	let paper = paper(&camera, width, height);
	for (index, feature) in features.iter().enumerate() {
		let feature_seed = seed.wrapping_add(index as i64);
		match feature {
			MapFeature::Area { ring, holes, tone } => {
				let points = project_all(&camera, ring, width, height);
				if points.len() < 3 || !visible(&points, width, height) || !has_area(&points) {
					continue;
				}
				let holes: Vec<_> = holes
					.iter()
					.map(|hole| project_near(&camera, hole, points[0].x, width, height))
					.map(|hole| cut_ring(hole, paper))
					.filter(|hole| hole.len() >= 3 && has_area(hole))
					.collect();
				let points = cut_ring(points, paper);
				if points.len() < 3 || !has_area(&points) {
					continue;
				}
				let wash = tone.unwrap_or(theme.marker());
				let draw = |style: FillStyle, points: &[Point]| {
					let mut generator = generator(feature_seed, theme, style);
					RoughSvgPaths::from_drawable(&generator.polygon(points))
				};
				let inside = around(&points, &holes);
				let paths = draw(FillStyle::Hachure, &inside);
				if tinted {
					let tint = draw(FillStyle::Solid, &inside).solid;
					drawing.push_fill(tint, ground(wash, theme));
				}
				drawing.push_stroke(paths.sketch, wash, sketch_weight(theme));
				let line = theme.stroke_width * tokens::PEN_CONTROL;
				if holes.is_empty() {
					drawing.push_stroke(paths.outline, theme.ink(), line);
				} else {
					// The cut that joins a hole to the edge is not a line.
					for ring in std::iter::once(&points).chain(&holes) {
						let outline = draw(FillStyle::None, ring).outline;
						drawing.push_stroke(outline, theme.ink(), line);
					}
				}
			}
			MapFeature::Route {
				points: route,
				tone,
			} => {
				let points = project_all(&camera, route, width, height);
				if points.len() < 2 || !visible(&points, width, height) {
					continue;
				}
				let mut line = String::new();
				for part in cut_line(&points, paper) {
					let steady = Theme {
						roughness: theme.roughness * steadiness(&part),
						..theme
					};
					let mut generator = generator(feature_seed, steady, FillStyle::None);
					let path = generator.linear_path(&part, false);
					line.push_str(&RoughSvgPaths::from_drawable(&path).outline);
				}
				// A ribbon of colour between two lines of ink.
				let width = (theme.stroke_width + 1.0).max(2.0);
				drawing.push_stroke(line.clone(), theme.ink(), width + ROUTE_LINE * 2.0);
				drawing.push_stroke(line, tone.unwrap_or(theme.accent()), width);
			}
			MapFeature::Point { position, tone } => {
				let (x, y) = camera.project(*position, width, height);
				let point = Point::new(f64::from(x), f64::from(y));
				if !visible(&[point], width, height) {
					continue;
				}
				let mut generator = generator(feature_seed, theme, FillStyle::Solid);
				let paths =
					RoughSvgPaths::from_drawable(&generator.ellipse(point.x, point.y, 10.0, 10.0));
				drawing.push_fill(paths.solid, tone.unwrap_or(theme.marker()));
				drawing.push_stroke(paths.outline, theme.ink(), theme.stroke_width);
			}
		}
	}
	drawing
}

/// The colour of the ground under the hachure of an area in `wash`: its tint on
/// Notebook's own paper, so a green park stays green on land of another colour.
fn ground(wash: Tone, theme: Theme) -> Tone {
	let tint = |palette: Palette, wash: Rgba| {
		let paper = if palette.is_night() {
			Palette::DARK.paper
		} else {
			Palette::LIGHT.paper
		};
		Palette { paper, ..palette }.tint(wash)
	};
	Tone {
		light: tint(theme.light, wash.light),
		dark: tint(theme.dark, wash.dark),
	}
}

/// A generator with the map's restrained wobble.
fn generator(seed: i64, theme: Theme, fill: FillStyle) -> Generator {
	let options = DrawOptions {
		seed,
		roughness: theme.roughness.min(1.25),
		max_randomness_offset: 1.0,
		line_wobble: 0.35,
		..DrawOptions::default()
	};
	let pattern = FillOptions {
		hachure_gap: HACHURE_GAP,
		hachure_angle: HACHURE_ANGLE,
		fill_weight: 0.8,
		..FillOptions::default()
	};
	Generator::new(
		DrawConfig::new(options),
		Filler::new(fill, pattern, DrawConfig::new(options)),
	)
}

/// How much of the wobble a path through `points` keeps. Each leg wobbles by
/// itself, so a bend made of many short ones would come out hairy.
fn steadiness(points: &[Point]) -> f64 {
	const FULL_WOBBLE: f64 = 60.0;
	let length: f64 = points
		.windows(2)
		.map(|leg| (leg[1].x - leg[0].x).hypot(leg[1].y - leg[0].y))
		.sum();
	let legs = points.len().saturating_sub(1).max(1);
	(length / legs as f64 / FULL_WOBBLE).min(1.0)
}

/// Hachure lines are lighter than outlines.
fn sketch_weight(theme: Theme) -> f32 {
	(theme.stroke_width * 0.55).max(0.8)
}

/// One ring that goes round `ring` and, along a cut there and back, round
/// each of `holes`, so an engine that fills a single polygon leaves them out.
fn around(ring: &[Point], holes: &[Vec<Point>]) -> Vec<Point> {
	let mut joined = ring.to_vec();
	for hole in holes {
		let nearest = joined
			.iter()
			.enumerate()
			.flat_map(|(from, edge)| {
				hole.iter()
					.enumerate()
					.map(move |(to, point)| (edge.distance_to(*point), from, to))
			})
			.min_by(|one, other| one.0.total_cmp(&other.0));
		let Some((_, from, to)) = nearest else {
			continue;
		};
		let turn = hole.iter().cycle().skip(to).take(hole.len());
		// Turning the other way round the hole keeps it out of a fill that
		// counts turns.
		let mut cut: Vec<Point> = turn.copied().collect();
		if clockwise(&cut) == clockwise(ring) {
			cut[1..].reverse();
		}
		cut.push(cut[0]);
		cut.push(joined[from]);
		let rest = joined.split_off(from + 1);
		joined.extend(cut);
		joined.extend(rest);
	}
	joined
}

/// Whether a ring turns clockwise on a screen, where y grows downwards.
pub(super) fn clockwise(ring: &[Point]) -> bool {
	let Some(last) = ring.last() else {
		return false;
	};
	let mut previous = last;
	let mut twice_area = 0.0;
	for point in ring {
		twice_area += previous.x * point.y - point.x * previous.y;
		previous = point;
	}
	twice_area > 0.0
}

/// [`project_all`], on the same side of the antimeridian as `beside`.
pub(super) fn project_near(
	camera: &Camera,
	points: &[LatLng],
	beside: f64,
	width: f32,
	height: f32,
) -> Vec<Point> {
	let mut projected = project_all(camera, points, width, height);
	let world = camera.world_size();
	if let Some(first) = projected.first()
		&& world > 0.0
	{
		let turns = ((beside - first.x) / world).round() * world;
		for point in &mut projected {
			point.x += turns;
		}
	}
	projected
}

/// Projects a run of coordinates, unwrapping each one against the previous so
/// a line across the antimeridian stays short.
pub(super) fn project_all(
	camera: &Camera,
	points: &[LatLng],
	width: f32,
	height: f32,
) -> Vec<Point> {
	let world = camera.world_size();
	let mut projected: Vec<Point> = Vec::with_capacity(points.len());
	for point in points {
		let (mut x, y) = camera.place(*point, width, height);
		if let Some(previous) = projected.last()
			&& world > 0.0
		{
			while x - previous.x > world / 2.0 {
				x -= world;
			}
			while previous.x - x > world / 2.0 {
				x += world;
			}
		}
		projected.push(Point::new(x, y));
	}
	projected
}

/// Whether any part of `points` falls inside the viewport, allowing for the
/// few pixels of ink that spill past a path's centrelines.
pub(super) fn visible(points: &[Point], width: f32, height: f32) -> bool {
	const MARGIN: f64 = 8.0;
	let Some(first) = points.first() else {
		return false;
	};
	let (mut left, mut top, mut right, mut bottom) = (first.x, first.y, first.x, first.y);
	for point in points.iter().skip(1) {
		left = left.min(point.x);
		top = top.min(point.y);
		right = right.max(point.x);
		bottom = bottom.max(point.y);
	}
	right >= -MARGIN
		&& left <= f64::from(width) + MARGIN
		&& bottom >= -MARGIN
		&& top <= f64::from(height) + MARGIN
}

/// Whether a ring encloses more than a hairline, so a degenerate ring draws
/// nothing rather than a smudge.
pub(super) fn has_area(points: &[Point]) -> bool {
	let Some(first) = points.first() else {
		return false;
	};
	let (mut left, mut top, mut right, mut bottom) = (first.x, first.y, first.x, first.y);
	for point in points.iter().skip(1) {
		left = left.min(point.x);
		top = top.min(point.y);
		right = right.max(point.x);
		bottom = bottom.max(point.y);
	}
	right - left >= 0.5 || bottom - top >= 0.5
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::InkPaint;
	use crate::maps::MapStyle;

	const SIZE: (f32, f32) = (320.0, 200.0);

	fn camera() -> Camera {
		Camera::new(LatLng::new(51.5074, -0.1278), 12.0)
	}

	fn park() -> MapFeature {
		MapFeature::area(vec![
			LatLng::new(51.500, -0.140),
			LatLng::new(51.500, -0.110),
			LatLng::new(51.515, -0.120),
		])
	}

	#[test]
	fn an_area_over_land_has_no_tint_to_hide_the_streets() {
		let theme = Theme::SKRIBBLE;
		let draw = |draw: fn(Camera, f32, f32, &[MapFeature], Theme, i64) -> InkDrawing| {
			draw(camera(), SIZE.0, SIZE.1, &[park()], theme, 1).paths
		};
		let tinted = draw(features_drawing);
		let clear = draw(features_over_land_drawing);
		assert!(matches!(tinted[0].paint, InkPaint::Fill(_)));
		assert_eq!(clear, tinted[1..]);
	}

	#[test]
	fn a_park_keeps_its_colour_on_land_of_another() {
		let theme = Theme::SKRIBBLE;
		let mint = theme.accent_at(3);
		let land = MapStyle::tinted(theme.tint_at(2), theme).inked(theme);
		assert_eq!(ground(mint, land), theme.tint(mint));
		// Night paper wears the night tint by day too.
		let night = MapStyle::DARK.inked(theme);
		assert_eq!(ground(mint, night), Tone::fixed(theme.tint(mint).dark));
	}

	#[test]
	fn an_area_draws_a_tint_and_hachure_under_an_outline() {
		let drawing = features_drawing(camera(), SIZE.0, SIZE.1, &[park()], Theme::SKRIBBLE, 3);
		assert!(!drawing.is_empty());
		let tones: Vec<_> = drawing.paths.iter().map(|path| path.paint.tone()).collect();
		let theme = Theme::SKRIBBLE;
		assert_eq!(
			tones,
			vec![theme.tint(theme.marker()), theme.marker(), theme.ink()]
		);
		assert!(matches!(drawing.paths[0].paint, InkPaint::Fill(_)));
		assert!(matches!(drawing.paths[1].paint, InkPaint::Stroke { .. }));
	}

	#[test]
	fn a_hole_is_left_out_and_outlined() {
		let square = |reach: f64| {
			vec![
				LatLng::new(-reach, -reach),
				LatLng::new(-reach, reach),
				LatLng::new(reach, reach),
				LatLng::new(reach, -reach),
			]
		};
		let camera = Camera::new(LatLng::default(), 6.0);
		let project = |ring: &[LatLng]| project_all(&camera, ring, SIZE.0, SIZE.1);
		let (lake, island) = (project(&square(1.5)), project(&square(0.5)));
		let middle = Point::new(160.0, 100.0);
		let water = Point::new(160.0 + (lake[1].x - 160.0) * 0.7, 103.0);
		for island in [island.clone(), island.into_iter().rev().collect()] {
			let joined = around(&lake, &[island]);
			assert!(!skribble_rough::is_in_polygon(middle, &joined));
			assert!(skribble_rough::is_in_polygon(water, &joined));
		}

		let lake = MapFeature::area(square(1.5)).with_hole(square(0.5));
		assert_eq!(lake.points().len(), 8);
		let drawing = features_drawing(camera, SIZE.0, SIZE.1, &[lake], Theme::SKRIBBLE, 3);
		let lines = drawing
			.paths
			.iter()
			.filter(|path| path.paint.tone() == Theme::SKRIBBLE.ink());
		assert_eq!(
			lines.count(),
			2,
			"the shore and the island each have a line"
		);
	}

	#[test]
	fn a_route_draws_a_ribbon_of_the_accent_held_in_by_ink() {
		let route = MapFeature::route(vec![
			LatLng::new(51.500, -0.140),
			LatLng::new(51.515, -0.120),
		]);
		let drawing = features_drawing(camera(), SIZE.0, SIZE.1, &[route], Theme::SKRIBBLE, 4);
		let theme = Theme::SKRIBBLE;
		let stroke = |tone, width| InkPaint::Stroke { tone, width };
		let [ink, ribbon] = &drawing.paths[..] else {
			panic!("found {} paths", drawing.paths.len());
		};
		assert_eq!(ink.paint, stroke(theme.ink(), theme.stroke_width + 3.0));
		assert_eq!(
			ribbon.paint,
			stroke(theme.accent(), theme.stroke_width + 1.0)
		);
		assert_eq!(ink.data, ribbon.data);
	}

	#[test]
	fn a_bend_of_many_short_legs_is_drawn_with_a_steady_hand() {
		let legs = |count: usize| {
			(0..=count)
				.map(|step| Point::new(240.0 * step as f64 / count as f64, 0.0))
				.collect::<Vec<_>>()
		};
		assert!((steadiness(&legs(3)) - 1.0).abs() < f64::EPSILON);
		assert!((steadiness(&legs(40)) - 0.1).abs() < 1e-9);
		assert!(steadiness(&[]) < f64::EPSILON);
	}

	#[test]
	fn a_point_draws_a_solid_dot_with_an_outline() {
		let dot = MapFeature::point(LatLng::new(51.5074, -0.1278));
		let drawing = features_drawing(camera(), SIZE.0, SIZE.1, &[dot], Theme::SKRIBBLE, 5);
		assert_eq!(drawing.paths.len(), 2);
		assert!(matches!(drawing.paths[0].paint, InkPaint::Fill(_)));
		assert!(matches!(drawing.paths[1].paint, InkPaint::Stroke { .. }));
	}

	#[test]
	fn a_feature_outside_the_viewport_is_culled() {
		let far = MapFeature::area(vec![
			LatLng::new(-33.9, 151.2),
			LatLng::new(-33.9, 151.3),
			LatLng::new(-33.8, 151.25),
		]);
		let drawing = features_drawing(camera(), SIZE.0, SIZE.1, &[far], Theme::SKRIBBLE, 6);
		assert!(drawing.is_empty());
	}

	#[test]
	fn culling_judges_the_whole_route_not_just_its_first_point() {
		// Starts off-screen and ends off the other edge, crossing the viewport.
		let across = MapFeature::route(vec![
			LatLng::new(51.5074, -0.400),
			LatLng::new(51.5074, 0.200),
		]);
		let drawing = features_drawing(camera(), SIZE.0, SIZE.1, &[across], Theme::SKRIBBLE, 7);
		assert!(!drawing.is_empty());
	}

	#[test]
	fn a_country_at_street_level_costs_no_more_than_the_map() {
		let camera = Camera::new(LatLng::new(51.5074, -0.1278), 20.0);
		let round = |reach: f64| {
			[(-1.0, -1.0), (-1.0, 1.0), (1.0, 1.0), (1.0, -1.0)]
				.map(|(lat, lng)| LatLng::new(51.5074 + lat * reach, -0.1278 + lng * reach))
				.to_vec()
		};
		let country = [
			MapFeature::area(round(5.0)).with_hole(round(0.0001)),
			MapFeature::route(vec![LatLng::new(41.5, -10.0), LatLng::new(61.5, 9.7444)]),
		];
		let drawing = features_drawing(camera, SIZE.0, SIZE.1, &country, Theme::SKRIBBLE, 1);
		let ink: usize = drawing.paths.iter().map(|path| path.data.len()).sum();
		assert!((10_000..400_000).contains(&ink), "{ink} bytes of ink");
	}

	#[test]
	fn degenerate_features_draw_nothing() {
		let empty_area = MapFeature::area(Vec::new());
		let flat_route = MapFeature::route(vec![LatLng::new(51.5, -0.12)]);
		let same = LatLng::new(51.5074, -0.1278);
		let collapsed = MapFeature::area(vec![same, same, same]);
		let drawing = features_drawing(
			camera(),
			SIZE.0,
			SIZE.1,
			&[empty_area, flat_route, collapsed],
			Theme::SKRIBBLE,
			8,
		);
		assert!(drawing.is_empty());
	}

	#[test]
	fn a_named_tone_replaces_the_theme_default() {
		let tone = Tone::fixed(Palette::LIGHT.marker);
		let drawing = features_drawing(
			camera(),
			SIZE.0,
			SIZE.1,
			&[park().with_tone(tone)],
			Theme::SKRIBBLE,
			9,
		);
		assert_eq!(drawing.paths[0].paint.tone(), Theme::SKRIBBLE.tint(tone));
		assert_eq!(drawing.paths[1].paint.tone(), tone);
	}

	#[test]
	fn the_same_seed_draws_the_same_features() {
		let first = features_drawing(camera(), SIZE.0, SIZE.1, &[park()], Theme::SKRIBBLE, 10);
		let second = features_drawing(camera(), SIZE.0, SIZE.1, &[park()], Theme::SKRIBBLE, 10);
		let other = features_drawing(camera(), SIZE.0, SIZE.1, &[park()], Theme::SKRIBBLE, 11);
		assert_eq!(first, second);
		assert_ne!(first, other);
	}
}
