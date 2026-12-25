//! `GeoJSON` ([RFC 7946](https://www.rfc-editor.org/rfc/rfc7946)) as map
//! features: what `PostGIS`, map tools, and most geographic APIs write.
//!
//! ```
//! use leptoskit_skribble::maps::MapFeature;
//! use leptoskit_skribble::maps::geojson;
//!
//! let answer = r#"{
//! 	"type": "Feature",
//! 	"geometry": { "type": "Point", "coordinates": [-0.1278, 51.5074] },
//! 	"properties": { "name": "Trafalgar Square" }
//! }"#;
//! let features = geojson::features(answer)?;
//! assert_eq!(features[0].text("name"), Some("Trafalgar Square"));
//!
//! let ink: Vec<MapFeature> = features.into_iter().map(MapFeature::from).collect();
//! assert_eq!(ink[0].points()[0].lat, 51.5074);
//! # Ok::<(), geojson::GeoJsonError>(())
//! ```

use std::fmt;
use std::sync::Arc;

use serde_json::Map;
use serde_json::Value;

use super::Basemap;
use super::BasemapArea;
use super::BasemapLine;
use super::BasemapPlace;
use super::LatLng;
use super::MapFeature;

/// One shape on the ground.
///
/// A `MultiPoint`, `MultiLineString`, `MultiPolygon`, or
/// `GeometryCollection` is read as one [`GeoFeature`] for each of its parts.
#[derive(Debug, Clone, PartialEq)]
pub enum Geometry {
	/// One place.
	Point(LatLng),
	/// A line through at least two places.
	Line(Vec<LatLng>),
	/// An area: the ring round it first, then the ring round each hole. A ring
	/// ends where it starts.
	Area(Vec<Vec<LatLng>>),
}

/// A shape and what the data says about it.
#[derive(Debug, Clone, PartialEq)]
pub struct GeoFeature {
	/// Where it is.
	pub geometry: Geometry,
	properties: Arc<Map<String, Value>>,
}

impl GeoFeature {
	/// The property `key`, when it is text.
	#[must_use]
	pub fn text(&self, key: &str) -> Option<&str> {
		self.properties.get(key)?.as_str()
	}

	/// The property `key`, when it is a number.
	#[must_use]
	pub fn number(&self, key: &str) -> Option<f64> {
		self.properties.get(key)?.as_f64()
	}
}

/// A dot, a route, or an area in the theme's colours.
impl From<GeoFeature> for MapFeature {
	fn from(feature: GeoFeature) -> Self {
		match feature.geometry {
			Geometry::Point(position) => Self::point(position),
			Geometry::Line(points) => Self::route(points),
			Geometry::Area(rings) => {
				let mut rings = rings.into_iter();
				let area = Self::area(rings.next().unwrap_or_default());
				rings.fold(area, Self::with_hole)
			}
		}
	}
}

/// Why some text is not `GeoJSON`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum GeoJsonError {
	/// It is not JSON. Holds what the JSON reader said.
	Json(String),
	/// It is JSON, and this part of it is not what `GeoJSON` says.
	Invalid(&'static str),
}

impl fmt::Display for GeoJsonError {
	fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
		match self {
			Self::Json(problem) => write!(f, "not JSON: {problem}"),
			Self::Invalid(part) => write!(f, "not GeoJSON: {part}"),
		}
	}
}

impl std::error::Error for GeoJsonError {}

/// Every shape in a `GeoJSON` text, in its order: a `FeatureCollection`, one
/// `Feature`, or a bare geometry, as `PostGIS`'s `ST_AsGeoJSON` writes.
///
/// A feature without a geometry is left out, as is an empty geometry or part.
/// Altitudes and unknown members are ignored.
///
/// # Errors
///
/// Returns [`GeoJsonError`] when `text` is not JSON or not `GeoJSON`, such as a
/// latitude past a pole, which usually means that latitude and longitude are
/// the wrong way round.
pub fn features(text: &str) -> Result<Vec<GeoFeature>, GeoJsonError> {
	let root: Value =
		serde_json::from_str(text).map_err(|error| GeoJsonError::Json(error.to_string()))?;
	let mut found = Vec::new();
	match kind(&root)? {
		"FeatureCollection" => {
			for item in list(&root, "features")? {
				if kind(item)? != "Feature" {
					return Err(GeoJsonError::Invalid(
						"a FeatureCollection holds only features",
					));
				}
				feature(item, &mut found)?;
			}
		}
		"Feature" => feature(&root, &mut found)?,
		_ => geometry(&root, &Arc::default(), &mut found)?,
	}
	Ok(found)
}

/// The land in a `GeoJSON` text, by the `kind` of each feature:
///
/// | `kind`                                              | Shape | Draws            |
/// | --------------------------------------------------- | ----- | ---------------- |
/// | `water`, `park`, `building`                         | area  | [`BasemapArea`]  |
/// | `river`, `rail`, `path`, `minor_road`, `major_road` | line  | [`BasemapLine`]  |
/// | `place`, with a `name` and optionally a `rank`      | point | [`BasemapPlace`] |
///
/// Any other feature is left out, so a source can add kinds that an older app
/// doesn't know. The lowest `rank` is the last name to give way to others, and
/// a place without one is the first. A name longer than 80 characters has no
/// room on a map and is left out.
///
/// ```
/// use leptoskit_skribble::maps::geojson;
///
/// let land = geojson::basemap(
/// 	r#"{"type": "Feature", "properties": {"kind": "minor_road"}, "geometry":
/// 		{"type": "LineString", "coordinates": [[-0.12, 51.5], [-0.11, 51.51]]}}"#,
/// )?;
/// assert!(!land.is_empty());
/// # Ok::<(), geojson::GeoJsonError>(())
/// ```
///
/// # Errors
///
/// Returns the error of [`features`].
pub fn basemap(text: &str) -> Result<Basemap, GeoJsonError> {
	/// Every point of a `MultiPoint` has its own copy.
	const LONGEST_NAME: usize = 80;
	let mut land = Basemap::default();
	for mut feature in features(text)? {
		let shape = std::mem::replace(&mut feature.geometry, Geometry::Line(Vec::new()));
		let kind = feature.text("kind").unwrap_or_default();
		let name = feature
			.text("name")
			.filter(|name| name.chars().nth(LONGEST_NAME).is_none());
		let rank = feature.number("rank");
		let rank = rank.map_or(u32::MAX, |rank| rank.max(0.0) as u32);
		land = match (shape, kind, name) {
			(Geometry::Area(rings), "water", _) => land.area(BasemapArea::Water, rings),
			(Geometry::Area(rings), "park", _) => land.area(BasemapArea::Park, rings),
			(Geometry::Area(rings), "building", _) => land.area(BasemapArea::Building, rings),
			(Geometry::Line(points), "river", _) => land.line(BasemapLine::River, points),
			(Geometry::Line(points), "rail", _) => land.line(BasemapLine::Rail, points),
			(Geometry::Line(points), "path", _) => land.line(BasemapLine::Path, points),
			(Geometry::Line(points), "minor_road", _) => land.line(BasemapLine::MinorRoad, points),
			(Geometry::Line(points), "major_road", _) => land.line(BasemapLine::MajorRoad, points),
			(Geometry::Point(position), "place", Some(name)) => land.place(BasemapPlace {
				name: name.to_owned(),
				position,
				rank,
			}),
			_ => land,
		};
	}
	Ok(land)
}

fn feature(value: &Value, found: &mut Vec<GeoFeature>) -> Result<(), GeoJsonError> {
	let properties = match value.get("properties") {
		Some(Value::Object(properties)) => Arc::new(properties.clone()),
		None | Some(Value::Null) => Arc::default(),
		Some(_) => {
			return Err(GeoJsonError::Invalid(
				"a feature's properties are an object",
			));
		}
	};
	match value.get("geometry") {
		None | Some(Value::Null) => Ok(()),
		Some(shape) => geometry(shape, &properties, found),
	}
}

fn geometry(
	value: &Value,
	properties: &Arc<Map<String, Value>>,
	found: &mut Vec<GeoFeature>,
) -> Result<(), GeoJsonError> {
	let kind = kind(value)?;
	if kind == "GeometryCollection" {
		for part in list(value, "geometries")? {
			geometry(part, properties, found)?;
		}
		return Ok(());
	}
	let coordinates = list(value, "coordinates")?;
	let mut add = |geometry| {
		found.push(GeoFeature {
			geometry,
			properties: Arc::clone(properties),
		});
	};
	match kind {
		"Point" | "LineString" | "Polygon" if coordinates.is_empty() => {}
		"Point" => add(Geometry::Point(position(coordinates)?)),
		"LineString" => add(Geometry::Line(path(coordinates)?)),
		"Polygon" => add(Geometry::Area(rings(coordinates)?)),
		"MultiPoint" => {
			for part in parts(coordinates)? {
				add(Geometry::Point(position(part)?));
			}
		}
		"MultiLineString" => {
			for part in parts(coordinates)? {
				add(Geometry::Line(path(part)?));
			}
		}
		"MultiPolygon" => {
			for part in parts(coordinates)? {
				add(Geometry::Area(rings(part)?));
			}
		}
		_ => return Err(GeoJsonError::Invalid("an unknown type")),
	}
	Ok(())
}

/// The parts of a shape that has several, without its empty ones.
fn parts(coordinates: &[Value]) -> Result<Vec<&[Value]>, GeoJsonError> {
	let parts: Result<Vec<_>, _> = coordinates.iter().map(array).collect();
	Ok(parts?.into_iter().filter(|part| !part.is_empty()).collect())
}

fn kind(value: &Value) -> Result<&str, GeoJsonError> {
	value
		.get("type")
		.and_then(Value::as_str)
		.ok_or(GeoJsonError::Invalid("an object without a type"))
}

fn list<'a>(value: &'a Value, key: &str) -> Result<&'a [Value], GeoJsonError> {
	value
		.get(key)
		.ok_or(GeoJsonError::Invalid("a shape without its list"))
		.and_then(array)
}

fn array(value: &Value) -> Result<&[Value], GeoJsonError> {
	value
		.as_array()
		.map(Vec::as_slice)
		.ok_or(GeoJsonError::Invalid("coordinates are lists"))
}

/// Longitude first, unlike [`LatLng`].
fn position(value: &[Value]) -> Result<LatLng, GeoJsonError> {
	let number = |index: usize| value.get(index).and_then(Value::as_f64);
	let (Some(lng), Some(lat)) = (number(0), number(1)) else {
		return Err(GeoJsonError::Invalid(
			"a position is a longitude and a latitude",
		));
	};
	if !(-90.0..=90.0).contains(&lat) || !lng.is_finite() {
		return Err(GeoJsonError::Invalid("a latitude is past a pole"));
	}
	Ok(LatLng::new(lat, lng))
}

fn line(value: &[Value]) -> Result<Vec<LatLng>, GeoJsonError> {
	value
		.iter()
		.map(|point| array(point).and_then(position))
		.collect()
}

fn path(value: &[Value]) -> Result<Vec<LatLng>, GeoJsonError> {
	let points = line(value)?;
	if points.len() < 2 {
		return Err(GeoJsonError::Invalid("a line has at least two positions"));
	}
	Ok(points)
}

fn rings(value: &[Value]) -> Result<Vec<Vec<LatLng>>, GeoJsonError> {
	value
		.iter()
		.map(|ring| {
			let points = line(array(ring)?)?;
			if points.len() < 4 || points.first() != points.last() {
				return Err(GeoJsonError::Invalid(
					"a ring has at least four positions and ends where it starts",
				));
			}
			Ok(points)
		})
		.collect()
}

#[cfg(test)]
mod tests {
	use super::*;

	fn shapes(text: &str) -> Vec<Geometry> {
		features(text)
			.unwrap()
			.into_iter()
			.map(|feature| feature.geometry)
			.collect()
	}

	#[test]
	fn what_postgis_writes_is_read_longitude_first() {
		// `ST_AsGeoJSON(ST_MakePoint(-0.12, 51.5))`, and with an altitude.
		for text in [
			r#"{"type":"Point","coordinates":[-0.12,51.5]}"#,
			r#"{"type":"Point","coordinates":[-0.12,51.5,30]}"#,
		] {
			assert_eq!(
				shapes(text),
				[Geometry::Point(LatLng::new(51.5, -0.12))],
				"{text}"
			);
		}
	}

	#[test]
	fn every_part_of_a_multi_geometry_keeps_the_properties() {
		let found = features(
			r#"{"type":"FeatureCollection","features":[
				{"type":"Feature","id":7,"properties":{"kind":"path","rank":2},"geometry":
					{"type":"MultiLineString","coordinates":[[[0,0],[1,1]],[[2,2],[3,3]]]}},
				{"type":"Feature","properties":null,"geometry":null},
				{"type":"Feature","properties":{},"geometry":{"type":"GeometryCollection","geometries":[
					{"type":"MultiPoint","coordinates":[[4,5]]},
					{"type":"Polygon","coordinates":[]},
					{"type":"MultiPolygon","coordinates":[[[[0,0],[4,0],[4,4],[0,0]],[[2,1],[3,1],[3,2],[2,1]]]]}]}}
			]}"#,
		)
		.unwrap();
		assert_eq!(found.len(), 4);
		for part in &found[..2] {
			assert_eq!(part.text("kind"), Some("path"));
			assert_eq!(part.number("rank"), Some(2.0));
			assert!(matches!(&part.geometry, Geometry::Line(points) if points.len() == 2));
		}
		assert_eq!(found[2].geometry, Geometry::Point(LatLng::new(5.0, 4.0)));
		assert_eq!(found[2].text("kind"), None);

		let MapFeature::Area { ring, holes, .. } = MapFeature::from(found[3].clone()) else {
			panic!("an area");
		};
		assert_eq!((ring.len(), holes.len()), (4, 1));
	}

	#[test]
	fn an_empty_shape_or_part_is_left_out() {
		for kind in [
			"Point",
			"MultiPoint",
			"LineString",
			"MultiLineString",
			"Polygon",
			"MultiPolygon",
		] {
			let text = format!(r#"{{"type":"{kind}","coordinates":[]}}"#);
			assert_eq!(shapes(&text), [], "{text}");
		}
		// `ST_AsGeoJSON('MULTIPOLYGON(EMPTY,((0 0,1 0,1 1,0 0)))')`
		let found =
			shapes(r#"{"type":"MultiPolygon","coordinates":[[],[[[0,0],[1,0],[1,1],[0,0]]]]}"#);
		assert!(matches!(&found[..], [Geometry::Area(rings)] if rings.len() == 1));
		let found = shapes(r#"{"type":"MultiLineString","coordinates":[[],[[0,0],[1,1]]]}"#);
		assert_eq!(found.len(), 1);
	}

	#[test]
	fn land_is_read_by_kind_and_leaves_out_what_it_does_not_know() {
		let feature = |properties: &str, geometry: &str| {
			format!(r#"{{"type":"Feature","properties":{{{properties}}},"geometry":{geometry}}}"#)
		};
		let line = r#"{"type":"LineString","coordinates":[[0,0],[1,1]]}"#;
		let area = r#"{"type":"Polygon","coordinates":[[[0,0],[1,0],[1,1],[0,0]]]}"#;
		let point = r#"{"type":"Point","coordinates":[2,3]}"#;
		let points = || vec![LatLng::new(0.0, 0.0), LatLng::new(1.0, 1.0)];
		let ring = || {
			vec![vec![
				LatLng::new(0.0, 0.0),
				LatLng::new(0.0, 1.0),
				LatLng::new(1.0, 1.0),
				LatLng::new(0.0, 0.0),
			]]
		};
		let mut features = Vec::new();
		let mut expected = Basemap::default();
		for (kind, drawn) in [
			("river", Some(BasemapLine::River)),
			("rail", Some(BasemapLine::Rail)),
			("path", Some(BasemapLine::Path)),
			("minor_road", Some(BasemapLine::MinorRoad)),
			("major_road", Some(BasemapLine::MajorRoad)),
			("monorail", None),
			// An area's kind on a line.
			("water", None),
		] {
			features.push(feature(&format!(r#""kind":"{kind}""#), line));
			if let Some(drawn) = drawn {
				expected = expected.line(drawn, points());
			}
		}
		for (kind, drawn) in [
			("water", BasemapArea::Water),
			("park", BasemapArea::Park),
			("building", BasemapArea::Building),
		] {
			features.push(feature(&format!(r#""kind":"{kind}""#), area));
			expected = expected.area(drawn, ring());
		}
		features.push(feature(r#""kind":"place","name":"London","rank":1"#, point));
		// One without a rank gives way to every other name.
		features.push(feature(r#""kind":"place","name":"Soho""#, point));
		// No map has room for this one.
		let long = format!(r#""kind":"place","name":"{}""#, "L".repeat(81));
		features.push(feature(&long, point));
		// A place without a name has nothing to write.
		features.push(feature(r#""kind":"place""#, point));
		features.push(feature("", point));
		let land = basemap(&format!(
			r#"{{"type":"FeatureCollection","features":[{}]}}"#,
			features.join(",")
		));
		let place = |name: &str, rank| BasemapPlace {
			name: name.to_owned(),
			position: LatLng::new(3.0, 2.0),
			rank,
		};
		let expected = expected.place(place("London", 1));
		assert_eq!(land, Ok(expected.place(place("Soho", u32::MAX))));
	}

	#[test]
	fn what_is_not_geojson_is_refused() {
		assert!(matches!(features("{"), Err(GeoJsonError::Json(_))));
		for text in [
			"[]",
			"{}",
			r#"{"type":"Circle","coordinates":[1,2]}"#,
			r#"{"type":"Circle","coordinates":[]}"#,
			r#"{"type":"Point","coordinates":[1]}"#,
			r#"{"type":"Point","coordinates":["1","2"]}"#,
			r#"{"type":"Point","coordinates":{"x":1}}"#,
			r#"{"type":"Point"}"#,
			// Latitude first.
			r#"{"type":"Point","coordinates":[51.5,139.7]}"#,
			r#"{"type":"LineString","coordinates":[[1,2]]}"#,
			r#"{"type":"Polygon","coordinates":[[[0,0],[1,0],[1,1],[0,1]]]}"#,
			r#"{"type":"Feature","properties":[],"geometry":null}"#,
			r#"{"type":"FeatureCollection","features":[{"type":"Point","coordinates":[1,2]}]}"#,
		] {
			let error = features(text).unwrap_err();
			assert!(matches!(error, GeoJsonError::Invalid(_)), "{text}");
			assert!(error.to_string().starts_with("not GeoJSON: "));
		}
	}
}
