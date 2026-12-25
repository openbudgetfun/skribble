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
use leptoskit::target::TargetPlatform;
use skribble_core::maps::Camera;
use skribble_core::maps::CameraGesture;

use super::MapPin;
use super::pin::pressable_at;

/// Receives the camera a map proposes when someone moves it.
pub type OnCamera = Arc<dyn Fn(Camera) + Send + Sync>;

/// A drag that outlives the rebuilds it causes.
#[derive(Clone)]
pub(crate) struct Hand(Arc<Mutex<Held>>);

#[derive(Default)]
struct Held {
	gesture: CameraGesture,
	/// Whether the last contact came down on a pin that can be pressed.
	from_pin: bool,
	/// Whether the wheel proposed a camera that the app has yet to answer.
	turned: bool,
}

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

	fn held(&self) -> MutexGuard<'_, Held> {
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
					let dragged = hand.held().gesture.take_dragged();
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
		size: (f32, f32),
		pins: Vec<MapPin>,
		on_camera: &OnCamera,
	) -> Element {
		{
			let mut held = self.held();
			if std::mem::take(&mut held.turned) {
				// A button may be down meanwhile. The app may have kept its
				// camera, so the drag goes on from the one the map shows.
				held.gesture.show(camera);
			}
		}
		let hand = self.clone();
		let wheel_hand = self.clone();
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
						let mut held = hand.held();
						held.gesture.press(id, at, camera);
						held.from_pin = pressable_at(&pins, at, camera, size);
					}
					PointerPhase::Move if !let_go => {
						// Not held while the app answers.
						let moved = hand.held().gesture.drag(id, at, size.0, size.1);
						if let Some(moved) = moved {
							drag(moved);
							return EventOutcome::Handled;
						}
					}
					phase => {
						let mut held = hand.held();
						held.gesture.release(id);
						// A pin is pressed by what comes down and lifts on it,
						// except that browsers press nothing after a finger has
						// moved. Any other drag must not cost the keyboard, or
						// a screen reader, its next press.
						let presses = phase == PointerPhase::Up
							&& held.from_pin && pressable_at(&pins, at, camera, size)
							&& !(pointer.kind == PointerKind::Touch && in_a_browser());
						if !presses {
							held.gesture.forget_drag();
						}
					}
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
				let zoomed = Camera::new(camera.center, camera.zoom + closer);
				// Not held while the app answers.
				wheel_hand.held().turned = true;
				zoom(zoomed);
				EventOutcome::Handled
			})
	}
}

fn in_a_browser() -> bool {
	matches!(
		TargetPlatform::current(),
		TargetPlatform::Web | TargetPlatform::Extension
	)
}
