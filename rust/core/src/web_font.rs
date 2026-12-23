//! skribble's lettering on the web, ready for the first frame.
//!
//! A server-rendered page that loads its font the usual way paints twice:
//! first with invisible text or a system font, then again in skribble Noto,
//! and the text moves when the wider hand-drawn letters arrive. This module
//! holds what prevents both:
//!
//! - [`FONT_FALLBACK_CSS`] declares [`FONT_FALLBACK_FAMILY`], a local Arial
//!   (or Helvetica, Liberation Sans, or Roboto) scaled and spaced to take up
//!   the same room as skribble Noto. Listed right after [`FONT_FAMILY`], it
//!   keeps text in place while the font loads, or when it cannot.
//! - [`FONT_LOADER_SCRIPT`] carries the Latin core of skribble Noto (about
//!   14 KB) and adds it with `new FontFace(...)` as the `<head>` is parsed,
//!   so the browser letters the first frame by hand.
//!
//! [`head_html`] returns both, ready for a document's `<head>`:
//!
//! ```
//! use skribble_core::web_font;
//!
//! let head = web_font::head_html(None, None);
//! assert!(head.starts_with("<style>@font-face{font-family:\"SkribbleNoto Fallback\""));
//! assert!(head.contains("new FontFace(\"SkribbleNoto\""));
//! ```
//!
//! Every web platform of skribble, Jaspr and JavaScript included, generates
//! these constants from the same font with `tool/sync_web_font.dart`.

use std::fmt::Write as _;

pub use crate::web_font_data::*;

/// The `font-family` list that letters text in skribble Noto, keeping the
/// metric-matched fallback ready while it loads.
///
/// ```
/// assert_eq!(
/// 	skribble_core::web_font::FONT_STACK,
/// 	"\"SkribbleNoto\",\"Skribble Noto\",\"SkribbleNoto Fallback\",system-ui,sans-serif",
/// );
/// ```
pub const FONT_STACK: &str =
	"\"SkribbleNoto\",\"Skribble Noto\",\"SkribbleNoto Fallback\",system-ui,sans-serif";

/// An `@font-face` rule that serves every character outside the inline
/// Latin core from `url`: the full `SkribbleNoto-Regular.ttf` (or a WOFF2 of
/// it) on your own server. The browser downloads it only when a page shows
/// a character the core lacks, such as ü or ł.
///
/// ```
/// let css = skribble_core::web_font::font_face_css("/fonts/SkribbleNoto.woff2");
/// assert!(css.contains("src:url(\"/fonts/SkribbleNoto.woff2\") format(\"woff2\")"));
/// assert!(css.contains("unicode-range:U+0080-009F"));
/// ```
#[must_use]
pub fn font_face_css(url: &str) -> String {
	let path = url
		.split(['?', '#'])
		.next()
		.unwrap_or_default()
		.to_ascii_lowercase();
	let format = [
		(".woff2", " format(\"woff2\")"),
		(".woff", " format(\"woff\")"),
		(".ttf", " format(\"truetype\")"),
		(".otf", " format(\"opentype\")"),
	]
	.into_iter()
	.find_map(|(extension, format)| path.ends_with(extension).then_some(format))
	.unwrap_or_default();
	let escaped = url.replace('\\', "\\\\").replace('"', "\\\"");

	format!(
		"@font-face{{font-family:\"{FONT_FAMILY}\";src:url(\"{escaped}\"){format};\
		 font-display:swap;unicode-range:{FONT_REST_UNICODE_RANGE}}}"
	)
}

/// Everything a document's `<head>` needs to letter its first frame by
/// hand: the fallback in a `<style>`, the loader in a `<script>`, and, with
/// `font_url`, a [`font_face_css`] rule for characters outside the core.
///
/// Pass `nonce` when a Content Security Policy only allows inline scripts
/// and styles that carry one. Place the result before the `<body>`.
///
/// ```
/// let head = skribble_core::web_font::head_html(Some("fonts/Noto.ttf"), Some("abc"));
/// assert!(head.starts_with("<style nonce=\"abc\">"));
/// assert!(head.contains("<script nonce=\"abc\">"));
/// assert!(head.contains("format(\"truetype\")"));
/// ```
#[must_use]
pub fn head_html(font_url: Option<&str>, nonce: Option<&str>) -> String {
	let nonce = nonce.map_or_else(String::new, |nonce| {
		format!(" nonce=\"{}\"", escape_attribute(nonce))
	});
	let mut html = format!(
		"<style{nonce}>{FONT_FALLBACK_CSS}</style><script{nonce}>{FONT_LOADER_SCRIPT}</script>"
	);

	if let Some(url) = font_url {
		// `<` cannot appear in the rule unescaped, so it cannot close the style.
		let css = font_face_css(url).replace('<', "\\3c ");
		let _ = write!(html, "<style{nonce}>{css}</style>");
	}

	html
}

fn escape_attribute(value: &str) -> String {
	value
		.replace('&', "&amp;")
		.replace('"', "&quot;")
		.replace('<', "&lt;")
		.replace('>', "&gt;")
}

#[cfg(test)]
mod tests {
	use super::*;

	/// Decodes standard base64, enough to read the embedded font back.
	fn decode_base64(text: &str) -> Vec<u8> {
		let value = |byte: u8| -> u32 {
			match byte {
				b'A'..=b'Z' => u32::from(byte - b'A'),
				b'a'..=b'z' => u32::from(byte - b'a') + 26,
				b'0'..=b'9' => u32::from(byte - b'0') + 52,
				b'+' => 62,
				b'/' => 63,
				_ => panic!("not base64: {byte}"),
			}
		};
		let bytes: Vec<u8> = text.bytes().filter(|byte| *byte != b'=').collect();
		let mut out = Vec::new();

		for chunk in bytes.chunks(4) {
			let mut word = 0u32;

			for (index, byte) in chunk.iter().enumerate() {
				word |= value(*byte) << (18 - 6 * index);
			}

			let word = word.to_be_bytes();
			out.extend_from_slice(&word[1..chunk.len()]);
		}

		out
	}

	#[test]
	fn the_loader_embeds_a_woff2_of_the_latin_core() {
		let start = FONT_LOADER_SCRIPT.find("atob(\"").expect("embedded font") + 6;
		let end = start
			+ FONT_LOADER_SCRIPT[start..]
				.find('"')
				.expect("closing quote");
		let font = decode_base64(&FONT_LOADER_SCRIPT[start..end]);

		assert_eq!(&font[..4], b"wOF2");
		assert!(
			(4_000..24_000).contains(&font.len()),
			"{} bytes",
			font.len()
		);
		assert!(FONT_LOADER_SCRIPT.contains(FONT_CORE_UNICODE_RANGE));
	}

	#[test]
	fn the_loader_is_safe_to_inline() {
		assert!(!FONT_LOADER_SCRIPT.contains("</"));
		assert!(!FONT_LOADER_SCRIPT.contains("<!--"));
		assert!(FONT_LOADER_SCRIPT.contains("catch(e){}"));
	}

	#[test]
	fn the_fallback_downloads_nothing_and_matches_the_metrics() {
		assert!(FONT_FALLBACK_CSS.starts_with("@font-face{font-family:\"SkribbleNoto Fallback\";"));
		assert!(!FONT_FALLBACK_CSS.contains("url("));
		assert!(FONT_FALLBACK_CSS.contains("local(\"Arial\")"));
		assert!(FONT_FALLBACK_CSS.contains("size-adjust:"));
		assert!(FONT_FALLBACK_CSS.contains("ascent-override:"));
		assert!(FONT_STACK.starts_with(&format!("\"{FONT_FAMILY}\"")));
		assert!(FONT_STACK.contains(&format!("\"{FONT_FALLBACK_FAMILY}\"")));
	}

	#[test]
	fn font_face_css_names_the_format_and_escapes_the_url() {
		assert!(font_face_css("a.WOFF?v=1").contains("format(\"woff\")"));
		assert!(font_face_css("a.otf").contains("format(\"opentype\")"));
		assert!(!font_face_css("/font").contains("format("));
		assert!(font_face_css("a\"b.ttf").contains("url(\"a\\\"b.ttf\")"));
	}

	#[test]
	fn head_html_cannot_be_closed_by_its_inputs() {
		let head = head_html(Some("</style><script>x</script>.ttf"), Some("\"><script>"));

		assert_eq!(head.matches("<script").count(), 1);
		assert_eq!(head.matches("</style>").count(), 2);
		assert!(head.contains("nonce=\"&quot;&gt;&lt;script&gt;\""));
	}

	#[test]
	fn the_rest_covers_everything_the_core_leaves_out() {
		assert!(FONT_CORE_UNICODE_RANGE.starts_with("U+0000-007F"));
		assert!(FONT_REST_UNICODE_RANGE.starts_with("U+0080-009F"));
		assert!(FONT_REST_UNICODE_RANGE.ends_with("U+2193-10FFFF"));
	}
}
