//! Moving a map by hand: drags, pinches, and the zoom wheel.

use std::sync::Arc;
use std::sync::Mutex;
use std::sync::MutexGuard;
use std::sync::PoisonError;

use leptoskit::native::Element;
use leptoskit::native::EventOutcome;
use leptoskit::native::PointerKind;
use leptoskit::native::PointerPhase;
use leptoskit::prelude::*;
use leptoskit::reactive::Owner;
use leptoskit::remember::remember;
use skribble_core::maps::Camera;
use skribble_core::maps::CameraGesture;

use super::MapPin;

/// Receives the camera a map proposes when someone moves it.
pub type OnCamera = Arc<dyn Fn(Camera) + Send + Sync>;

/// A drag that outlives the rebuilds it causes.
#[derive(Clone)]
pub(crate) struct Hand(Arc<Mutex<CameraGesture>>);

impl Hand {
	pub(crate) fn new() -> Self {
		let new = || Self(Arc::default());
		// Outside any owner, as when a map is built once in a test, there is no
		// screen to remember into.
		if Owner::current().is_some() {
			remember(new).get_untracked()
		} else {
			new()
		}
	}

	fn gesture(&self) -> MutexGuard<'_, CameraGesture> {
		self.0.lock().unwrap_or_else(PoisonError::into_inner)
	}

	/// `pins`, which a drag that starts or ends on one does not press.
	pub(crate) fn guard(&self, pins: Vec<MapPin>) -> Vec<MapPin> {
		pins.into_iter()
			.map(|pin| {
				let Some(on_press) = pin.on_press.clone() else {
					return pin;
				};
				let hand = self.clone();
				pin.with_on_press(move || {
					// Not held while the app answers.
					let dragged = hand.gesture().take_dragged();
					if !dragged {
						on_press();
					}
				})
			})
			.collect()
	}

	/// `sheet`, the size of the map, moved by the pointers and the wheel on it.
	pub(crate) fn hold(
		&self,
		sheet: Element,
		camera: Camera,
		(width, height): (f32, f32),
		on_camera: &OnCamera,
	) -> Element {
		let hand = self.clone();
		let drag = Arc::clone(on_camera);
		let zoom = Arc::clone(on_camera);
		sheet
			.on_pointer(move |pointer| {
				let at = (pointer.local_x, pointer.local_y);
				let id = pointer.pointer_id;
				// A mouse let go outside the map comes back without its button.
				let let_go = pointer.kind == PointerKind::Mouse && pointer.pressure <= 0.0;
				match pointer.phase {
					PointerPhase::Down if pointer.button == 0 => {
						hand.gesture().press(id, at, camera);
					}
					PointerPhase::Move if !let_go => {
						// Not held while the app answers.
						let moved = hand.gesture().drag(id, at, width, height);
						if let Some(moved) = moved {
							drag(moved);
							return EventOutcome::Handled;
						}
					}
					_ => hand.gesture().release(id),
				}
				EventOutcome::Unhandled
			})
			// A plain wheel scrolls the page. With ctrl or command, and for a
			// pinch on a trackpad, it zooms the map.
			.on_wheel(move |wheel| {
				if !(wheel.ctrl || wheel.meta) {
					return EventOutcome::Unhandled;
				}
				let closer = f64::from((-wheel.delta_y / 100.0).clamp(-1.0, 1.0));
				zoom(Camera::new(camera.center, camera.zoom + closer));
				EventOutcome::Handled
			})
	}
}
