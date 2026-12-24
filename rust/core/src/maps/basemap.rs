//! The quiet map under the ink: water, parks, buildings, streets, and names.
//!
//! What an app draws on a map should stand out from the streets under it, and
//! streets drawn with a rough pen are hard to follow. A basemap is therefore
//! flat and soft in the theme's own tints, and the wobble is left to features
//! and pins.
//!
//! skribble brings no map data and asks no network for any. Fill a [`Basemap`]
//! from your own source, such as an [`OpenStreetMap`](https://www.openstreetmap.org/copyright)
//! extract behind your server, and credit it on the map.

use skribble_rough::Point;
use skribble_rough::format_number;

use crate::InkDrawing;
use crate::InkScaling;
use crate::Theme;
use crate::Tone;
use crate::colorway::mix;
use crate::colorway::swatch;
use crate::maps::Camera;
use crate::maps::LatLng;
use crate::maps::feature::clockwise;
use crate::maps::feature::has_area;
use crate::maps::feature::visible;

/// What covers an area of a [`Basemap`].
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
#[non_exhaustive]
pub enum BasemapArea {
	/// Sea, lakes, and wide rivers.
	Water,
	/// Parks, woods, and other green places.
	Park,
	/// A building, shown from zoom 15.
	Building,
}

/// What runs along a line of a [`Basemap`].
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
#[non_exhaustive]
pub enum BasemapLine {
	/// A river or canal too narrow to be an area.
	River,
	/// A railway, shown from zoom 11.
	Rail,
	/// A footpath or track, shown from zoom 14.
	Path,
	/// A street, shown from zoom 12.
	MinorRoad,
	/// A road people know a place by.
	MajorRoad,
}

/// The name of a town, a neighbourhood, or another place.
#[derive(Debug, Clone, PartialEq)]
pub struct BasemapPlace {
	/// The name to write.
	pub name: String,
	/// The middle of the place.
	pub position: LatLng,
	/// How soon it gives way to another name: zero is the last to go.
	pub rank: u32,
}

/// The land under a map.
///
/// ```
/// use skribble_core::maps::Basemap;
/// use skribble_core::maps::BasemapArea;
/// use skribble_core::maps::BasemapLine;
/// use skribble_core::maps::LatLng;
///
/// let bank = [(51.50, -0.14), (51.50, -0.10), (51.49, -0.10), (51.49, -0.14)];
/// let bank = bank.map(|(lat, lng)| LatLng::new(lat, lng)).to_vec();
/// let street = vec![LatLng::new(51.51, -0.14), LatLng::new(51.505, -0.10)];
/// let land = Basemap::default()
/// 	.area(BasemapArea::Water, vec![bank])
/// 	.line(BasemapLine::MajorRoad, street);
/// assert!(!land.is_empty());
/// ```
#[derive(Debug, Clone, Default, PartialEq)]
pub struct Basemap {
	areas: Vec<(BasemapArea, Vec<Vec<LatLng>>)>,
	lines: Vec<(BasemapLine, Vec<LatLng>)>,
	places: Vec<BasemapPlace>,
}

impl Basemap {
	/// This land with one more area: the ring round it, then the ring round
	/// each hole. One that crosses the antimeridian is cut there into two, as
	/// `GeoJSON` asks.
	#[must_use]
	pub fn area(mut self, kind: BasemapArea, rings: Vec<Vec<LatLng>>) -> Self {
		self.areas.push((kind, rings));
		self
	}

	/// This land with one more line.
	#[must_use]
	pub fn line(mut self, kind: BasemapLine, points: Vec<LatLng>) -> Self {
		self.lines.push((kind, points));
		self
	}

	/// This land with one more name.
	#[must_use]
	pub fn place(mut self, place: BasemapPlace) -> Self {
		self.places.push(place);
		self
	}

	/// This land with all of `other` too, such as the next square of a map
	/// that comes in tiles.
	#[must_use]
	pub fn join(mut self, other: &Self) -> Self {
		self.areas.extend_from_slice(&other.areas);
		self.lines.extend_from_slice(&other.lines);
		self.places.extend_from_slice(&other.places);
		self
	}

	/// Whether there is nothing to draw.
	#[must_use]
	pub fn is_empty(&self) -> bool {
		self.areas.is_empty() && self.lines.is_empty() && self.places.is_empty()
	}
}

/// How far past the edge of the map its land is drawn, so no cut shows.
const BLEED: f64 = 24.0;
/// Points closer than this on the screen are one point.
const FINEST: f64 = 0.75;

/// Draws the land in one coordinate space the size of the map, bottom first:
/// parks, water, buildings, then the lines from the quietest up.
///
/// A line grows with the zoom, and small things wait for a zoom where they
/// can be told apart.
#[must_use]
pub fn basemap_drawing(
	camera: Camera,
	width: f32,
	height: f32,
	land: &Basemap,
	theme: Theme,
) -> InkDrawing {
	let mut drawing = InkDrawing::new(f64::from(width), f64::from(height), InkScaling::Fit);
	let zoom = camera.zoom;
	for kind in [BasemapArea::Park, BasemapArea::Water, BasemapArea::Building] {
		if kind == BasemapArea::Building && zoom < 15.0 {
			continue;
		}
		let tone = area_tone(kind, theme);
		for (_, rings) in land.areas.iter().filter(|(area, _)| *area == kind) {
			drawing.push_fill(area_data(&camera, width, height, rings), tone);
		}
	}

	let gather = |kind: BasemapLine| {
		let mut data = String::new();
		for (_, points) in land.lines.iter().filter(|(line, _)| *line == kind) {
			let points = flat(&camera, points, width, height);
			for world in worlds(&camera, &points, width) {
				push_line(&mut data, &shifted(&points, world), width, height);
			}
		}
		data
	};
	let grown = |at_14: f64, rate: f64, least: f64, most: f64| {
		(at_14 * 2f64.powf((zoom - 14.0) * rate)).clamp(least, most) as f32
	};
	let shade = |amount: f64| shade(theme, amount);
	drawing.push_stroke(
		gather(BasemapLine::River),
		area_tone(BasemapArea::Water, theme),
		grown(3.0, 0.5, 1.0, 12.0),
	);
	if zoom >= 11.0 {
		drawing.push_stroke(gather(BasemapLine::Rail), shade(0.36), 1.0);
	}
	if zoom >= 14.0 {
		drawing.push_stroke(
			gather(BasemapLine::Path),
			shade(0.22),
			grown(1.0, 0.3, 1.0, 3.0),
		);
	}
	if zoom >= 12.0 {
		drawing.push_stroke(
			gather(BasemapLine::MinorRoad),
			shade(0.15),
			grown(2.2, 0.6, 0.8, 18.0),
		);
	}
	// A main road is a pale ribbon between two soft edges.
	let major = gather(BasemapLine::MajorRoad);
	let wide = grown(4.5, 0.5, 1.2, 24.0);
	drawing.push_stroke(major.clone(), shade(0.34), wide + 1.5);
	drawing.push_stroke(major, theme.tint(theme.marker()), wide);
	drawing
}

/// Which land to draw for a camera, and where to lay it.
///
/// Drawing a city takes longer than one frame of a drag. This sheet reaches a
/// little past the map, so the same drawing serves every camera close by: keep
/// it for as long as [`camera`](Self::camera) and [`size`](Self::size) stay
/// the same, and only move it.
///
/// ```
/// use skribble_core::maps::BasemapSheet;
/// use skribble_core::maps::Camera;
/// use skribble_core::maps::LatLng;
///
/// let camera = Camera::new(LatLng::new(51.5, -0.12), 14.0);
/// let still = BasemapSheet::new(camera, 320.0, 200.0);
/// let moved = BasemapSheet::new(camera.dragged(1.0, 0.0), 320.0, 200.0);
/// assert_eq!(still.size, moved.size);
/// assert!(still.offset.0 <= 0.0 && still.offset.0 + still.size.0 >= 320.0);
/// ```
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct BasemapSheet {
	/// The camera to draw the land with.
	pub camera: Camera,
	/// The size to draw it at.
	pub size: (f32, f32),
	/// How many times larger to show it, between 0.8 and 1.2.
	pub scale: f32,
	/// Where its top-left corner goes, from the top-left corner of the map.
	pub offset: (f32, f32),
}

impl BasemapSheet {
	/// The sheet for a `width` by `height` map that shows `camera`.
	#[must_use]
	pub fn new(camera: Camera, width: f32, height: f32) -> Self {
		/// How far the map moves before it needs another sheet, in pixels.
		const REACH: f64 = 96.0;
		/// The most a sheet is shrunk, at a quarter of a zoom level.
		const SHRUNK: f32 = 1.19;
		let zoom = (camera.zoom * 2.0).round() / 2.0;
		let snapped = Camera::new(camera.center, zoom);
		let (x, y) = snapped.project_f64(snapped.center);
		let nearest = |value: f64| (value / REACH).round() * REACH;
		let center = snapped.dragged((x - nearest(x)) as f32, (y - nearest(y)) as f32);
		let size = (width, height);
		let size = (
			(size.0 * SHRUNK).ceil() + REACH as f32,
			(size.1 * SHRUNK).ceil() + REACH as f32,
		);
		// Measured from the snapped place rather than from this camera, so the
		// same place always gives the same bits.
		let center = Camera::new(rounded(center.center), zoom);
		let scale = 2f64.powf(camera.zoom - zoom) as f32;
		let (middle_x, middle_y) = camera.project(center.center, width, height);
		Self {
			camera: center,
			size,
			scale,
			offset: (
				middle_x - size.0 * scale / 2.0,
				middle_y - size.1 * scale / 2.0,
			),
		}
	}
}

/// To a hundred-millionth of a degree, about a millimetre.
fn rounded(point: LatLng) -> LatLng {
	let round = |degrees: f64| (degrees * 1e8).round() / 1e8;
	LatLng::new(round(point.lat), round(point.lng))
}

/// A name written on the map.
#[derive(Debug, Clone, PartialEq)]
pub struct BasemapLabel<'a> {
	/// The name.
	pub name: &'a str,
	/// The middle of it, in pixels from the map's top-left corner.
	pub center: (f32, f32),
	/// Room for it, in pixels.
	pub size: (f32, f32),
	/// Whether it is one of the names a map is known by, and written larger.
	pub large: bool,
}

/// The names that fit on the map without touching each other, its edges, or
/// `taken`, the boxes of what stands on it: left, top, right, and bottom. The
/// lowest ranks choose first.
#[must_use]
pub fn basemap_labels<'a>(
	camera: Camera,
	width: f32,
	height: f32,
	land: &'a Basemap,
	taken: &[[f32; 4]],
) -> Vec<BasemapLabel<'a>> {
	const MOST: usize = 14;
	const APART: f32 = 6.0;
	let mut places: Vec<_> = land.places.iter().collect();
	places.sort_by_key(|place| place.rank);
	let mut taken = taken.to_vec();
	let mut labels = Vec::new();
	for place in places {
		if labels.len() == MOST {
			break;
		}
		let large = place.rank < 4;
		// Room for the widest letters of a name in skribble Noto.
		let letters = place.name.chars().count() as f32;
		let size = if large {
			(letters * 9.2 + 8.0, 20.0)
		} else {
			(letters * 7.6 + 8.0, 17.0)
		};
		let center = camera.project(place.position, width, height);
		let [left, top, right, bottom] = [
			center.0 - size.0 / 2.0,
			center.1 - size.1 / 2.0,
			center.0 + size.0 / 2.0,
			center.1 + size.1 / 2.0,
		];
		let inside =
			left >= APART && top >= APART && right <= width - APART && bottom <= height - APART;
		let clear = taken.iter().all(|[l, t, r, b]| {
			right + APART <= *l || left - APART >= *r || bottom + APART <= *t || top - APART >= *b
		});
		if letters > 0.0 && inside && clear {
			taken.push([left, top, right, bottom]);
			labels.push(BasemapLabel {
				name: &place.name,
				center,
				size,
				large,
			});
		}
	}
	labels
}

/// The colour of an area, from the theme's own washes.
fn area_tone(kind: BasemapArea, theme: Theme) -> Tone {
	match kind {
		BasemapArea::Water => theme.tint(theme.accent_like(swatch::SKY)),
		BasemapArea::Park => theme.tint(theme.accent_like(swatch::MINT)),
		BasemapArea::Building => shade(theme, 0.09),
	}
}

/// Paper with some ink in it.
fn shade(theme: Theme, amount: f64) -> Tone {
	let (ink, paper) = (theme.ink(), theme.paper());
	Tone {
		light: mix(ink.light, paper.light, amount),
		dark: mix(ink.dark, paper.dark, amount),
	}
}

/// Projects land the way the data lays it out, without looking for the short
/// way round the world: a sea may span all of it.
fn flat(camera: &Camera, points: &[LatLng], width: f32, height: f32) -> Vec<Point> {
	let degree = camera.world_size() / 360.0;
	let center = camera.center.wrapped().lng;
	points
		.iter()
		.map(|point| {
			let (_, y) = camera.project(*point, width, height);
			let x = f64::from(width) / 2.0 + (point.lng - center) * degree;
			Point::new(x, f64::from(y))
		})
		.collect()
}

/// How far to shift `points` for each time that they come by on a map that
/// goes on round the world.
fn worlds(camera: &Camera, points: &[Point], width: f32) -> impl Iterator<Item = f64> + use<> {
	let world = camera.world_size();
	let (left, right) = points.iter().fold(
		(f64::INFINITY, f64::NEG_INFINITY),
		|(left, right), point| (left.min(point.x), right.max(point.x)),
	);
	let first = ((-BLEED - right) / world).ceil();
	let last = ((f64::from(width) + BLEED - left) / world).floor();
	let count = if first.is_finite() && last.is_finite() {
		(last - first + 1.0).max(0.0) as usize
	} else {
		0
	};
	(0..count).map(move |turn| (first + turn as f64) * world)
}

fn shifted(points: &[Point], by: f64) -> Vec<Point> {
	points
		.iter()
		.map(|point| Point::new(point.x + by, point.y))
		.collect()
}

/// The path data of an area, cut to the map, with its holes turning the other
/// way round.
fn area_data(camera: &Camera, width: f32, height: f32, rings: &[Vec<LatLng>]) -> String {
	let mut data = String::new();
	let Some((outer, holes)) = rings.split_first() else {
		return data;
	};
	let outer = flat(camera, outer, width, height);
	if outer.len() < 3 {
		return data;
	}
	let mut holes_there = None;
	for world in worlds(camera, &outer, width) {
		let holes = holes_there.get_or_insert_with(|| {
			holes
				.iter()
				.map(|hole| flat(camera, hole, width, height))
				.collect::<Vec<_>>()
		});
		for (index, ring) in std::iter::once(&outer).chain(&*holes).enumerate() {
			let outside = index == 0;
			let mut ring = thinned(cut(shifted(ring, world), width, height));
			if ring.len() < 3 || !has_area(&ring) {
				if outside {
					break;
				}
				continue;
			}
			if clockwise(&ring) != outside {
				ring.reverse();
			}
			for (index, point) in ring.iter().enumerate() {
				push_point(&mut data, if index == 0 { 'M' } else { 'L' }, *point);
			}
			data.push('Z');
		}
	}
	data
}

/// Adds the parts of a line that cross the map.
fn push_line(data: &mut String, points: &[Point], width: f32, height: f32) {
	if !visible(points, width, height) {
		return;
	}
	let points = thinned(points.to_vec());
	let mut drawn = false;
	for leg in points.windows(2) {
		if visible(leg, width, height) {
			if !drawn {
				push_point(data, 'M', leg[0]);
			}
			push_point(data, 'L', leg[1]);
			drawn = true;
		} else {
			drawn = false;
		}
	}
}

fn push_point(data: &mut String, command: char, point: Point) {
	data.push(command);
	data.push_str(&format_number(point.x, 1));
	data.push(' ');
	data.push_str(&format_number(point.y, 1));
}

/// Leaves out points too close to the last one to see.
fn thinned(points: Vec<Point>) -> Vec<Point> {
	let last = points.len().saturating_sub(1);
	let mut kept: Vec<Point> = Vec::with_capacity(points.len());
	for (index, point) in points.into_iter().enumerate() {
		let near = kept
			.last()
			.is_some_and(|kept| kept.distance_to(point) < FINEST);
		if !near || index == last {
			kept.push(point);
		}
	}
	kept
}

/// How far a point is inside an edge, or outside it when negative.
type Inside = fn(Point, f64) -> f64;

/// The part of a ring inside the map and its bleed, one edge at a time
/// (Sutherland and Hodgman). Along the edge the cut runs where no one sees it.
fn cut(mut ring: Vec<Point>, width: f32, height: f32) -> Vec<Point> {
	let (right, bottom) = (f64::from(width) + BLEED, f64::from(height) + BLEED);
	let edges: [(Inside, f64); 4] = [
		(|point, edge| point.x - edge, -BLEED),
		(|point, edge| edge - point.x, right),
		(|point, edge| point.y - edge, -BLEED),
		(|point, edge| edge - point.y, bottom),
	];
	for (inside, edge) in edges {
		let Some(mut previous) = ring.last().copied() else {
			break;
		};
		let mut kept = Vec::with_capacity(ring.len() + 4);
		for point in ring {
			let (from, to) = (inside(previous, edge), inside(point, edge));
			if (from < 0.0) != (to < 0.0) {
				let along = from / (from - to);
				kept.push(Point::new(
					previous.x + (point.x - previous.x) * along,
					previous.y + (point.y - previous.y) * along,
				));
			}
			if to >= 0.0 {
				kept.push(point);
			}
			previous = point;
		}
		ring = kept;
	}
	ring
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::InkPaint;

	const SIZE: (f32, f32) = (320.0, 200.0);

	fn camera(zoom: f64) -> Camera {
		Camera::new(LatLng::new(51.5, -0.12), zoom)
	}

	/// A square `reach` degrees round the camera.
	fn square(reach: f64) -> Vec<LatLng> {
		[
			(-1.0, -1.0),
			(-1.0, 1.0),
			(1.0, 1.0),
			(1.0, -1.0),
			(-1.0, -1.0),
		]
		.map(|(lat, lng)| LatLng::new(51.5 + lat * reach, -0.12 + lng * reach))
		.to_vec()
	}

	fn draw(land: &Basemap, zoom: f64) -> InkDrawing {
		basemap_drawing(camera(zoom), SIZE.0, SIZE.1, land, Theme::SKRIBBLE)
	}

	/// The rings of path data that only moves, draws lines, and closes.
	fn points(data: &str) -> Vec<Vec<Point>> {
		data.split(['M', 'Z'])
			.filter(|ring| !ring.is_empty())
			.map(|ring| {
				ring.split('L')
					.map(|point| {
						let (x, y) = point.split_once(' ').unwrap();
						Point::new(x.parse().unwrap(), y.parse().unwrap())
					})
					.collect()
			})
			.collect()
	}

	#[test]
	fn a_country_wide_lake_is_cut_to_the_map() {
		let lake = Basemap::default().area(BasemapArea::Water, vec![square(20.0)]);
		let drawing = draw(&lake, 16.0);
		let rings = points(&drawing.paths[0].data);
		assert_eq!(rings.len(), 1);
		assert!(rings[0].len() <= 8);
		for point in &rings[0] {
			assert!((-BLEED..=320.0 + BLEED).contains(&point.x), "{point:?}");
			assert!((-BLEED..=200.0 + BLEED).contains(&point.y), "{point:?}");
		}
	}

	/// The corners of a box on the ground, as a closed ring.
	fn block(west: f64, south: f64, east: f64, north: f64) -> Vec<LatLng> {
		[
			(south, west),
			(south, east),
			(north, east),
			(north, west),
			(south, west),
		]
		.map(|(lat, lng)| LatLng::new(lat, lng))
		.to_vec()
	}

	/// The least and most `x` of each shape in some path data.
	fn spans(data: &str) -> Vec<(i32, i32)> {
		data.split_terminator('Z')
			.map(|shape| {
				let across = shape.split(['M', 'L']).filter(|point| !point.is_empty());
				let across = across.map(|point| {
					let (x, _) = point.split_once(' ').expect("x and y");
					x.parse::<f64>().expect("a number").round() as i32
				});
				let across = across.collect::<Vec<_>>();
				(
					*across.iter().min().expect("a point"),
					*across.iter().max().expect("a point"),
				)
			})
			.collect()
	}

	#[test]
	fn a_sea_round_the_world_keeps_its_continents_and_goes_on_past_the_edge() {
		// A tile of the whole world reaches a little past both of its sides.
		let sea = vec![
			block(-186.0, -85.0, 186.0, 85.0),
			block(-120.0, -50.0, -40.0, 60.0),
		];
		let camera = Camera::new(LatLng::new(0.0, 0.0), 0.0);
		let narrow = spans(&area_data(&camera, 460.0, 300.0, &sea));
		assert!(narrow.contains(&(-24, 484)), "the sea in {narrow:?}");
		assert!(narrow.contains(&(59, 173)), "the land in {narrow:?}");

		// The world is 512 pixels wide here, so this map shows the land twice.
		let wide = spans(&area_data(&camera, 900.0, 300.0, &sea));
		for land in [(279, 393), (279 + 512, 393 + 512)] {
			assert!(wide.contains(&land), "{land:?} in {wide:?}");
		}
	}

	#[test]
	fn two_squares_join_into_one_land() {
		let west = Basemap::default().area(BasemapArea::Park, vec![block(0.0, 0.0, 1.0, 1.0)]);
		let road = vec![LatLng::new(0.0, 1.0), LatLng::new(0.0, 2.0)];
		let east = Basemap::default().line(BasemapLine::MajorRoad, road.clone());
		assert_eq!(
			west.clone().join(&east),
			west.line(BasemapLine::MajorRoad, road)
		);
	}

	#[test]
	fn land_on_the_far_side_of_the_antimeridian_is_still_beside_it() {
		let camera = Camera::new(LatLng::new(-17.0, 179.9), 6.0);
		let fiji = [
			block(178.0, -18.0, 180.0, -17.0),
			block(-180.0, -17.0, -179.0, -16.0),
		];
		let [west, east] = fiji.map(|island| spans(&area_data(&camera, 320.0, 200.0, &[island])));
		assert_eq!((west.len(), east.len()), (1, 1));
		assert_eq!(west[0].1, east[0].0);

		let road = vec![LatLng::new(-17.0, -180.0), LatLng::new(-17.0, -179.0)];
		let land = Basemap::default().line(BasemapLine::MajorRoad, road);
		assert!(!basemap_drawing(camera, 320.0, 200.0, &land, Theme::SKRIBBLE).is_empty());
	}

	#[test]
	fn an_island_turns_the_other_way_whichever_way_it_came() {
		let island = square(0.001);
		let around_it: Vec<_> = island.iter().rev().copied().collect();
		for hole in [island, around_it] {
			let lake = Basemap::default().area(BasemapArea::Water, vec![square(0.004), hole]);
			let rings = points(&draw(&lake, 14.0).paths[0].data);
			assert_eq!(rings.len(), 2);
			assert_ne!(clockwise(&rings[0]), clockwise(&rings[1]));
		}
	}

	#[test]
	fn a_sheet_serves_every_camera_close_by_and_always_covers_the_map() {
		let (width, height) = SIZE;
		let mut sheets = Vec::new();
		for step in 0..200 {
			let start = Camera::new(LatLng::new(51.5, -0.12), 14.0 + f64::from(step) * 0.01);
			let camera = start.dragged(step as f32, -(step as f32) / 2.0);
			let sheet = BasemapSheet::new(camera, width, height);
			let (left, top) = sheet.offset;
			assert!(left <= 0.0 && top <= 0.0, "{step}: {sheet:?}");
			assert!(
				left + sheet.size.0 * sheet.scale >= width,
				"{step}: {sheet:?}"
			);
			assert!(
				top + sheet.size.1 * sheet.scale >= height,
				"{step}: {sheet:?}"
			);

			// A place on the sheet lies over the same place on the map.
			let place = LatLng::new(51.501, -0.121);
			let (x, y) = camera.project(place, width, height);
			let (on_x, on_y) = sheet.camera.project(place, sheet.size.0, sheet.size.1);
			assert!((left + on_x * sheet.scale - x).abs() < 0.1, "{step}");
			assert!((top + on_y * sheet.scale - y).abs() < 0.1, "{step}");

			if sheets.last() != Some(&sheet.camera) {
				sheets.push(sheet.camera);
			}
		}
		assert!(sheets.len() < 16, "{} sheets", sheets.len());
	}

	#[test]
	fn a_place_out_of_sight_draws_nothing() {
		let away = |points: Vec<LatLng>| {
			points
				.into_iter()
				.map(|point| LatLng::new(point.lat - 5.0, point.lng))
				.collect::<Vec<_>>()
		};
		let land = Basemap::default()
			.area(BasemapArea::Park, vec![away(square(0.01))])
			.line(BasemapLine::MajorRoad, away(square(0.01)));
		assert!(draw(&land, 14.0).is_empty());
	}

	#[test]
	fn small_things_wait_for_a_closer_look() {
		let land = Basemap::default()
			.area(BasemapArea::Building, vec![square(0.0004)])
			.line(BasemapLine::Path, square(0.001))
			.line(BasemapLine::MinorRoad, square(0.001))
			.line(BasemapLine::MajorRoad, square(0.001));
		// A main road is two strokes.
		for (zoom, paths) in [(10.0, 2), (12.0, 3), (14.0, 4), (16.0, 5)] {
			assert_eq!(draw(&land, zoom).paths.len(), paths, "zoom {zoom}");
		}
		let width = |zoom: f64| match draw(&land, zoom).paths.last().unwrap().paint {
			InkPaint::Stroke { width, .. } => width,
			InkPaint::Fill(_) => panic!("a road is a line"),
		};
		assert!(width(16.0) > width(14.0) && width(14.0) > width(10.0));
	}

	#[test]
	fn a_long_road_only_draws_where_it_crosses_the_map() {
		let road = (-50..=50)
			.map(|step| LatLng::new(51.5, -0.12 + f64::from(step) * 0.01))
			.collect();
		let land = Basemap::default().line(BasemapLine::MajorRoad, road);
		let lines = points(&draw(&land, 14.0).paths[0].data);
		assert_eq!(lines.len(), 1);
		assert!(lines[0].len() < 6, "{lines:?}");
	}

	#[test]
	fn names_never_touch_each_other_the_edge_or_a_pin() {
		let place = |name: &str, lat: f64, lng: f64, rank| BasemapPlace {
			name: name.to_owned(),
			position: LatLng::new(lat, lng),
			rank,
		};
		let land = Basemap::default()
			.place(place("Lambeth", 51.5001, -0.12, 9))
			.place(place("London", 51.5, -0.12, 0))
			.place(place("Vauxhall", 51.5, -0.1268, 9))
			.place(place("Pimlico", 51.5015, -0.12, 9))
			.place(place("", 51.4985, -0.12, 0));
		let labels = |taken: &[[f32; 4]]| {
			basemap_labels(camera(14.0), SIZE.0, SIZE.1, &land, taken)
				.iter()
				.map(|label| label.name.to_owned())
				.collect::<Vec<_>>()
		};
		assert_eq!(labels(&[]), ["London", "Pimlico"]);
		let pin = [140.0, 80.0, 180.0, 120.0];
		assert_eq!(labels(&[pin]), ["Pimlico"]);
	}
}
