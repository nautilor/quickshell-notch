pragma Singleton

import QtQuick
import Quickshell
import qs.config

// UI styles: each one is a bundle of shape, motion, font and (optionally) colour tokens that Theme exposes.
// `json` is a colour scheme in the Colorschemes format; null keeps the accent-hue tonal palette.
// A selected colour scheme or wallpaper colours still win over the style's own palette.
Singleton {
	id: root

	readonly property var styles: [
		{
			id: "expressive",
			name: "Expressive",
			blurb: "Material 3 Expressive · bouncy, very round",
			json: null,
			shape: 1.0, pill: true, ctl: 12, border: 0, press: 0.96, accentable: true,
			sw: [56, 34], swIcons: true, swInset: 4, swWhiteKnob: false,
			slider: "wave", track: 5, knob: 0,
			text: [12, 14, 16, 22], titleWeight: Font.DemiBold,
			spring: 3.4, damp: 0.30, springSoft: 4.5, dampSoft: 0.42, dur: 1.0,
			fonts: []
		}
	]

	readonly property var current: styles[0]
	readonly property var palette: current.json ? Colorschemes.build(current.id, current.json).palette : null
	readonly property string font: pickFont(current.fonts)
	// optional editorial face for titles and a mono face for labels (empty: use `font`)
	readonly property string displayFont: current.display ? pickFont(current.display, "") : ""
	readonly property string monoFont: current.mono ? pickFont(current.mono, "") : ""

	function pickFont(list, fallback) {
		const have = Qt.fontFamilies();
		for (const f of list) {
			if (have.indexOf(f) >= 0)
				return f;
		}
		return fallback ?? "JetBrainsMono Nerd Font Propo";
	}
}
