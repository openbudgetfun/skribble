//! Moving a map by hand: one finger drags the paper, and two also zoom it.

use crate::maps::Camera;

/// The most pixels a press may drift and still be a press rather than a drag.
const SLOP: f32 = 6.0;

/// What the fingers, or the mouse, on a map are doing to its camera.
///
/// Feed it each contact's position, measured from the map's top-left corner,
/// and show the cameras it returns. It keeps whatever was under the fingers
/// under them.
///
/// ```
/// use skribble_core::maps::Camera;
/// use skribble_core::maps::CameraGesture;
/// use skribble_core::maps::LatLng;
///
/// let camera = Camera::new(LatLng::new(51.5, -0.12), 14.0);
/// let mut gesture = CameraGesture::default();
/// gesture.press(1, (100.0, 100.0), camera);
/// let moved = gesture.drag(1, (160.0, 100.0), 320.0, 200.0).unwrap();
/// assert!(moved.center.lng < camera.center.lng);
/// assert!(gesture.dragged());
/// ```
#[derive(Debug, Clone, Default, PartialEq)]
pub struct CameraGesture {
	/// The contacts on the map, oldest first: which, and where it is now.
	contacts: Vec<(u64, (f32, f32))>,
	/// The camera, the middle of the contacts, and how far apart they were
	/// when the last one came or went.
	start: Option<(Camera, (f32, f32), f32)>,
	/// The camera shown last.
	shown: Option<Camera>,
	dragged: bool,
}

impl CameraGesture {
	/// Contact `id` touched the map, which shows `camera`. A third contact
	/// changes nothing.
	pub fn press(&mut self, id: u64, at: (f32, f32), camera: Camera) {
		self.contacts.retain(|(contact, _)| *contact != id);
		if self.contacts.is_empty() {
			self.dragged = false;
			self.shown = Some(camera);
		}
		if self.contacts.len() < 2 {
			self.contacts.push((id, at));
			self.begin();
		}
	}

	/// Contact `id` moved over a `width` by `height` map. Returns the camera to
	/// show, or `None` when the map stays where it is.
	pub fn drag(&mut self, id: u64, at: (f32, f32), width: f32, height: f32) -> Option<Camera> {
		let contact = self
			.contacts
			.iter_mut()
			.find(|(contact, _)| *contact == id)?;
		contact.1 = at;
		let (camera, from, spread) = self.start?;
		let (to, apart) = self.hold()?;
		let far = |distance: f32| distance.abs() > SLOP;
		self.dragged |= far(to.0 - from.0) || far(to.1 - from.1) || far(apart - spread);
		if !self.dragged {
			return None;
		}
		let mut moved = camera;
		if spread > 0.0 && apart > 0.0 {
			let zoom = camera.zoom + f64::from(apart / spread).log2();
			moved = moved.zoomed_at(zoom, from, width, height);
		}
		moved = moved.dragged(to.0 - from.0, to.1 - from.1);
		self.shown = Some(moved);
		Some(moved)
	}

	/// The map shows `camera` for another reason, such as the wheel or a
	/// button. Contacts that are down carry on from there.
	pub fn show(&mut self, camera: Camera) {
		if !self.contacts.is_empty() {
			self.shown = Some(camera);
			self.begin();
		}
	}

	/// Contact `id` lifted, or was taken away. The other one carries on from
	/// here. With nothing on the map, as when a mouse only passes over it, the
	/// last drag is forgotten.
	pub fn release(&mut self, id: u64) {
		if self.contacts.is_empty() {
			self.dragged = false;
		}
		self.contacts.retain(|(contact, _)| *contact != id);
		self.begin();
	}

	/// Whether the contact that is down, or the last one that was, has moved
	/// the map. A pin under it was dragged past rather than pressed.
	#[must_use]
	pub fn dragged(&self) -> bool {
		self.dragged
	}

	/// [`Self::dragged`], answered once: a drag swallows the press it ends in,
	/// and not a later one from the keyboard.
	pub fn take_dragged(&mut self) -> bool {
		std::mem::take(&mut self.dragged)
	}

	/// The last contact lifted where it presses nothing, or was taken away, so
	/// the drag has no press to swallow. While another contact is down, the
	/// drag goes on.
	pub fn forget_drag(&mut self) {
		if self.contacts.is_empty() {
			self.dragged = false;
		}
	}

	fn begin(&mut self) {
		self.start = self
			.shown
			.zip(self.hold())
			.map(|(camera, (middle, spread))| (camera, middle, spread));
	}

	/// The middle of the contacts, and how far apart they are.
	fn hold(&self) -> Option<((f32, f32), f32)> {
		match self.contacts[..] {
			[(_, only)] => Some((only, 0.0)),
			[(_, one), (_, other)] => Some((
				((one.0 + other.0) / 2.0, (one.1 + other.1) / 2.0),
				(one.0 - other.0).hypot(one.1 - other.1),
			)),
			_ => None,
		}
	}
}

#[cfg(test)]
mod tests {
	use super::*;
	use crate::maps::LatLng;

	const SIZE: (f32, f32) = (320.0, 200.0);

	fn camera() -> Camera {
		Camera::new(LatLng::new(51.5, -0.12), 14.0)
	}

	fn close(one: (f32, f32), other: (f32, f32)) -> bool {
		(one.0 - other.0).abs() < 0.1 && (one.1 - other.1).abs() < 0.1
	}

	#[test]
	fn a_drag_carries_the_place_under_the_finger() {
		let mut gesture = CameraGesture::default();
		gesture.press(1, (50.0, 60.0), camera());
		let held = camera().unproject(50.0, 60.0, SIZE.0, SIZE.1);
		let moved = gesture.drag(1, (90.0, 150.0), SIZE.0, SIZE.1).unwrap();
		assert!(close(moved.project(held, SIZE.0, SIZE.1), (90.0, 150.0)));
		assert_eq!(moved.zoom, camera().zoom);
	}

	#[test]
	fn a_drag_swallows_one_press_and_a_passing_mouse_none() {
		let drag = || {
			let mut gesture = CameraGesture::default();
			gesture.press(1, (50.0, 60.0), camera());
			gesture.drag(1, (90.0, 60.0), SIZE.0, SIZE.1);
			gesture.release(1);
			gesture
		};
		let mut gesture = drag();
		assert!(gesture.take_dragged());
		assert!(!gesture.take_dragged());
		let mut gesture = drag();
		gesture.release(1);
		assert!(!gesture.take_dragged());
		let mut gesture = drag();
		gesture.forget_drag();
		assert!(!gesture.take_dragged());
	}

	#[test]
	fn a_drag_goes_on_while_a_finger_is_down() {
		let mut gesture = CameraGesture::default();
		gesture.press(1, (50.0, 60.0), camera());
		gesture.press(2, (90.0, 60.0), camera());
		gesture.drag(1, (20.0, 60.0), SIZE.0, SIZE.1);
		gesture.release(1);
		gesture.forget_drag();
		assert!(gesture.dragged());
	}

	#[test]
	fn a_drag_carries_on_from_a_camera_shown_meanwhile() {
		let mut gesture = CameraGesture::default();
		gesture.press(1, (50.0, 60.0), camera());
		let moved = gesture.drag(1, (90.0, 60.0), SIZE.0, SIZE.1).unwrap();
		let closer = Camera::new(moved.center, 15.0);
		gesture.show(closer);
		let held = closer.unproject(90.0, 60.0, SIZE.0, SIZE.1);
		let after = gesture.drag(1, (100.0, 70.0), SIZE.0, SIZE.1).unwrap();
		assert_eq!(after.zoom, 15.0);
		assert!(close(after.project(held, SIZE.0, SIZE.1), (100.0, 70.0)));

		// With nothing on the map there is no drag to carry on.
		gesture.release(1);
		gesture.show(camera());
		assert_eq!(gesture.drag(1, (90.0, 90.0), SIZE.0, SIZE.1), None);
	}

	#[test]
	fn a_press_that_shakes_is_not_a_drag() {
		let mut gesture = CameraGesture::default();
		gesture.press(1, (50.0, 60.0), camera());
		assert_eq!(gesture.drag(1, (53.0, 58.0), SIZE.0, SIZE.1), None);
		gesture.release(1);
		assert!(!gesture.dragged());
		assert_eq!(gesture.drag(1, (90.0, 90.0), SIZE.0, SIZE.1), None);
		gesture.press(1, (50.0, 60.0), camera());
		gesture.drag(1, (90.0, 60.0), SIZE.0, SIZE.1);
		gesture.release(1);
		assert!(gesture.dragged(), "until the next press");
	}

	#[test]
	fn two_fingers_keep_both_places_under_them() {
		let mut gesture = CameraGesture::default();
		gesture.press(1, (100.0, 100.0), camera());
		gesture.press(2, (140.0, 100.0), camera());
		// A third finger is ignored.
		gesture.press(3, (10.0, 10.0), camera());
		assert_eq!(gesture.drag(3, (90.0, 90.0), SIZE.0, SIZE.1), None);
		let held =
			[(100.0, 100.0), (140.0, 100.0)].map(|(x, y)| camera().unproject(x, y, SIZE.0, SIZE.1));
		gesture.drag(1, (80.0, 120.0), SIZE.0, SIZE.1);
		let moved = gesture.drag(2, (160.0, 120.0), SIZE.0, SIZE.1).unwrap();
		assert!((moved.zoom - 15.0).abs() < 1e-6);
		assert!(close(moved.project(held[0], SIZE.0, SIZE.1), (80.0, 120.0)));
		assert!(close(
			moved.project(held[1], SIZE.0, SIZE.1),
			(160.0, 120.0)
		));

		// Lifting one finger doesn't make the map jump.
		gesture.release(2);
		let after = gesture.drag(1, (81.0, 120.0), SIZE.0, SIZE.1).unwrap();
		assert_eq!(after.zoom, moved.zoom);
		assert!(close(after.project(held[0], SIZE.0, SIZE.1), (81.0, 120.0)));
	}
}
