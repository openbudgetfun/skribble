//! Round numbers for a chart's axis.

use crate::charts::geometry::PriceScale;

/// The least height between two ruled lines, in logical pixels, so a label
/// beside each of them keeps clear of its neighbours.
const ROOM: f64 = 34.0;

/// The most decimals an axis writes.
const MAX_DECIMALS: usize = 8;

/// A value on a chart's axis, and where it stands.
///
/// Charts rule their lines at round values. They draw no text, so a renderer
/// writes each [`Self::label`] beside the plot, centred on [`Self::y`].
#[derive(Debug, Clone, PartialEq)]
pub struct AxisTick {
	/// The value itself.
	pub value: f64,
	/// The value as the axis writes it, with as many decimals as it needs.
	pub label: String,
	/// The distance from the top of the drawing, in logical pixels.
	pub y: f64,
}

/// The smallest step of 1, 2, 2.5, or 5 times a power of ten that cuts `range`
/// into at most `count` parts.
fn round_step(range: f64, count: f64) -> f64 {
	let rough = range / count.max(1.0);
	let power = 10_f64.powf((rough.log10() + 1e-9).floor());
	[1.0, 2.0, 2.5, 5.0]
		.into_iter()
		.map(|step| step * power)
		.find(|step| *step >= rough * (1.0 - 1e-9))
		.unwrap_or(power * 10.0)
}

/// How many decimals it takes to write every multiple of `step`.
fn decimals(step: f64) -> usize {
	(0..MAX_DECIMALS)
		.find(|places| {
			let scaled = step * 10_f64.powi(*places as i32);
			(scaled - scaled.round()).abs() < 1e-6 * scaled.max(1.0) && scaled >= 0.5
		})
		.unwrap_or(MAX_DECIMALS)
}

fn write(value: f64, places: usize) -> String {
	let text = format!("{value:.places$}");
	// A value that rounds to nothing has no sign.
	match text.strip_prefix('-') {
		Some(digits) if digits.chars().all(|digit| matches!(digit, '0' | '.')) => digits.to_owned(),
		_ => text,
	}
}

fn step_of(scale: &PriceScale) -> Option<f64> {
	let range = scale.max - scale.min;
	let size = scale.min.abs().max(scale.max.abs());
	if !range.is_finite() || range <= size * 1e-9 {
		return None;
	}
	let count = ((scale.bottom - scale.top) / ROOM).floor().max(1.0);
	Some(round_step(range, count)).filter(|step| step.is_finite() && *step > 0.0)
}

/// Every round value `scale` has room for, from the lowest up.
pub(crate) fn axis_ticks(scale: &PriceScale) -> Vec<AxisTick> {
	let Some(step) = step_of(scale) else {
		return Vec::new();
	};
	let places = decimals(step);
	let first = (scale.min / step - 1e-9).ceil() as i64;
	let last = (scale.max / step + 1e-9).floor() as i64;
	(first..=last)
		.map(|index| {
			let value = index as f64 * step;
			AxisTick {
				value,
				label: write(value, places),
				y: scale.y(value),
			}
		})
		.collect()
}

/// `value` on `scale`, written at most one decimal finer than the scale's round
/// values.
pub(crate) fn axis_value(scale: &PriceScale, value: f64) -> AxisTick {
	let places = step_of(scale).map_or(2, |step| decimals(step / 100.0).min(decimals(step) + 1));
	AxisTick {
		value,
		label: write(value, places),
		y: scale.y(value),
	}
}

#[cfg(test)]
mod tests {
	use super::*;

	fn labels(min: f64, max: f64, height: f64) -> Vec<String> {
		axis_ticks(&PriceScale::new(min, max, 0.0, height))
			.into_iter()
			.map(|tick| tick.label)
			.collect()
	}

	#[test]
	fn an_axis_counts_in_round_steps() {
		assert_eq!(
			labels(88.0, 113.0, 200.0),
			["90", "95", "100", "105", "110"]
		);
		assert_eq!(
			labels(0.0, 1.0, 140.0),
			["0.00", "0.25", "0.50", "0.75", "1.00"]
		);
		assert_eq!(labels(-3.4, 6.4, 200.0), ["-2", "0", "2", "4", "6"]);
		assert_eq!(
			labels(0.0012, 0.0019, 140.0),
			["0.0012", "0.0014", "0.0016", "0.0018"]
		);
	}

	#[test]
	fn an_axis_leaves_room_for_its_labels() {
		for height in [40.0, 90.0, 150.0, 400.0, 1200.0] {
			let ticks = axis_ticks(&PriceScale::new(3.1, 97.3, 0.0, height));
			assert!(!ticks.is_empty() || height < 60.0, "{height}");
			for pair in ticks.windows(2) {
				assert!(pair[0].y - pair[1].y >= ROOM - 1e-6, "{height}");
			}
		}
	}

	#[test]
	fn a_flat_or_broken_range_has_no_round_values() {
		for (min, max) in [
			(5.0, 5.0),
			(0.0, 0.0),
			(f64::NAN, 1.0),
			(0.0, f64::INFINITY),
			(1e15, 1e15 + 0.1),
		] {
			assert!(labels(min, max, 200.0).is_empty(), "{min} to {max}");
		}
	}

	#[test]
	fn a_value_is_written_finer_than_the_axis() {
		let scale = PriceScale::new(88.0, 113.0, 0.0, 200.0);
		assert_eq!(axis_value(&scale, 104.26).label, "104.3");
		assert_eq!(axis_value(&scale, 104.26).y, scale.y(104.26));
		let tens = PriceScale::new(80.0, 110.0, 0.0, 110.0);
		assert_eq!(axis_value(&tens, 90.94).label, "90.9");
		let thousands = PriceScale::new(10_000.0, 60_000.0, 0.0, 200.0);
		assert_eq!(axis_value(&thousands, 42_137.6).label, "42138");
	}

	#[test]
	fn nothing_has_no_sign() {
		assert_eq!(write(-0.001, 2), "0.00");
		assert_eq!(write(-0.01, 2), "-0.01");
	}
}
