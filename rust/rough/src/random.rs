//! The seeded random stream every rough shape draws from.

const MULTIPLIER: u64 = 0xffff_da61;
const LOW_MASK: u64 = 0xffff_ffff;

/// A seedable pseudo-random number generator for deterministic rough drawing.
///
/// The stream is the Dart VM's `Random(seed)` (multiply-with-carry, base
/// 2^32), reproduced bit for bit, so a seed draws exactly the shape skribble's
/// Flutter widgets, Jaspr components, and npm packages draw for it. Call
/// [`Randomizer::reset`] to replay the same sequence.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Randomizer {
	seed: i64,
	initial: u64,
	state: u64,
}

impl Randomizer {
	/// Creates the stream for `seed`.
	pub fn new(seed: i64) -> Self {
		// Dart reads the seed as an unsigned 64-bit integer.
		let mut state = mix64(seed.cast_unsigned());
		if state == 0 {
			state = 0x5a17;
		}

		let mut randomizer = Self {
			seed,
			initial: state,
			state,
		};
		// Dart cranks the generator four times to spread the seed's bits.
		for _ in 0..4 {
			randomizer.advance();
		}
		randomizer.initial = randomizer.state;
		randomizer
	}

	/// The seed this stream was created from.
	pub fn seed(&self) -> i64 {
		self.seed
	}

	/// The next value in `[0, 1)`.
	pub fn next_double(&mut self) -> f64 {
		let high = self.advance() & 0x3ff_ffff;
		let low = self.advance() & 0x7ff_ffff;
		(high * 134_217_728 + low) as f64 / 9_007_199_254_740_992.0
	}

	/// The next whole number from zero up to, but not including, `max`, as
	/// Dart's `Random.nextInt` draws it. Zero for a `max` of zero.
	///
	/// ```
	/// let mut random = skribble_rough::Randomizer::new(42);
	/// assert!((0..100).all(|_| random.next_int(6) < 6));
	/// ```
	pub fn next_int(&mut self, max: u32) -> u32 {
		if max == 0 {
			return 0;
		}
		let max = u64::from(max);
		if max.is_power_of_two() {
			return (self.advance() & (max - 1)) as u32;
		}
		loop {
			let drawn = self.advance();
			let result = drawn % max;
			// A draw from the short last stretch of the range would favour the
			// low numbers, so Dart draws again.
			if drawn - result + max <= 1 << 32 {
				return result as u32;
			}
		}
	}

	/// Rewinds the stream to its first value.
	pub fn reset(&mut self) {
		self.state = self.initial;
	}

	/// `state = A * low + high`, which never overflows 64 bits. Returns the
	/// new low half.
	fn advance(&mut self) -> u64 {
		let low = self.state & LOW_MASK;
		let high = self.state >> 32;
		self.state = MULTIPLIER * low + high;
		self.state & LOW_MASK
	}
}

/// Thomas Wang's 64-bit integer mix, as the Dart VM uses it to seed `Random`.
fn mix64(seed: u64) -> u64 {
	let mut n = (!seed).wrapping_add(seed << 21);
	n ^= n >> 24;
	n = n.wrapping_mul(265);
	n ^= n >> 14;
	n = n.wrapping_mul(21);
	n ^= n >> 28;
	n.wrapping_add(n << 31)
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn reset_replays_the_same_values() {
		let mut random = Randomizer::new(42);
		let first: Vec<f64> = (0..5).map(|_| random.next_double()).collect();
		random.reset();
		let second: Vec<f64> = (0..5).map(|_| random.next_double()).collect();
		assert_eq!(first, second);
	}

	#[test]
	fn whole_numbers_are_the_ones_dart_draws() {
		// `Random(seed).nextInt(max)` on the Dart VM.
		let limits = [6, 5, 8, 3, 2, 1_000_003, 3_000_000_000, 1, 7, 5];
		for (seed, expected) in [
			(1, [0, 2, 7, 0, 1, 933_968, 1_270_779_848, 0, 5, 1]),
			(42, [1, 3, 4, 1, 1, 243_184, 283_265_935, 0, 3, 3]),
			(-3, [4, 1, 3, 1, 1, 806_256, 196_666_864, 0, 4, 3]),
		] {
			let mut random = Randomizer::new(seed);
			assert_eq!(limits.map(|max| random.next_int(max)), expected, "{seed}");
		}
		assert_eq!(Randomizer::new(1).next_int(0), 0);
	}

	#[test]
	fn values_stay_in_the_unit_interval() {
		let mut random = Randomizer::new(-3);
		for _ in 0..1_000 {
			let value = random.next_double();
			assert!((0.0..1.0).contains(&value), "{value} is outside [0, 1)");
		}
	}
}
