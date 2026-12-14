pragma Singleton

import QtQuick
import Quickshell
import qs.config

// UI styles: each one is a bundle of shape, motion, font and (optionally) colour tokens that Theme exposes.
// `json` is a colour scheme in the Colorschemes format; null keeps the accent-hue tonal palette.
// A selected colour scheme or wallpaper colours still win over the style's own palette.
Singleton {
	id: root

	// bundled Inter (OFL) for Ryoku, so it looks right without installing it system-wide
	FontLoader {
		id: inter
		source: Qt.resolvedUrl("../fonts/Inter.ttf")
	}
	readonly property bool bundledReady: inter.status === FontLoader.Ready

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
		},
		{
			// values from the macOS 27 UI kit (dark): window #1e1e1e, blue #0091ff, labels white 85/55/25 %
			id: "macos",
			name: "macOS",
			blurb: "Graphite, system blue, capsule controls",
			json: {
				background: "#1e1e1e", foreground: "#f5f5f5", primary: "#0091ff", secondary: "#3cd3fe", tertiary: "#6d7cff", error: "#ff4245",
				notch: "#000000", surfaceContainerLow: "#1e1e1e", surfaceContainer: "#282828", surfaceContainerHigh: "#303030", surfaceContainerHighest: "#3a3a3a",
				primaryFg: "#ffffff", primaryContainer: "#0a3d75", primaryContainerFg: "#d6e9ff", secondaryContainer: "#303030", secondaryContainerFg: "#f5f5f5",
				surfaceVariantFg: "#9b9b9b", outline: "#5a5a5a", outlineVariant: "#3a3a3a",
				success: "#32d74b"
			},
			shape: 0.85, pill: true, ctl: 6, border: 0, press: 0.985, accentable: false,
			focusW: 3, focusA: 0.5, knobShadow: true, pressDamp: 0.95,
			sw: [54, 26], swIcons: false, swInset: 2, swWhiteKnob: true,
			slider: "knob", track: 6, knob: 20,
			text: [11, 13, 15, 20], titleWeight: Font.DemiBold,
			spring: 10, damp: 0.85, springSoft: 10, dampSoft: 0.9, dur: 0.8,
			fonts: ["SF Pro", "SF Pro Text", "SF Pro Display", "Inter", "Helvetica Neue"]
		},
		{
			// values from the Adwaita kit: buttons and entries 6, cards and windows 12, slider track 4, accent #3584e4
			id: "gnome",
			name: "GNOME",
			blurb: "Adwaita dark, flat, no bounce",
			json: {
				background: "#242424", foreground: "#ffffff", primary: "#3584e4", secondary: "#78aeed", tertiary: "#8ff0a4", error: "#ff7b63",
				notch: "#1e1e1e", surfaceContainerLow: "#2a2a2a", surfaceContainer: "#303030", surfaceContainerHigh: "#383838", surfaceContainerHighest: "#444444",
				primaryFg: "#ffffff", primaryContainer: "#1c3f6b", primaryContainerFg: "#d3e5fb", secondaryContainer: "#383838", secondaryContainerFg: "#ffffff",
				surfaceVariantFg: "#c0bfbc", outline: "#77767b", outlineVariant: "#3d3d3d",
				success: "#8ff0a4"
			},
			shape: 0.55, pill: false, ctl: 6, border: 0, press: 0.98, accentable: false,
			radii: [6, 12, 12, 12], focusW: 2, focusA: 0.5, knobShadow: true, pressDamp: 1.0,
			sw: [46, 26], swIcons: false, swInset: 3, swWhiteKnob: true,
			slider: "knob", track: 4, knob: 20,
			text: [11, 14, 16, 22], titleWeight: Font.Bold,
			spring: 9, damp: 0.95, springSoft: 9, dampSoft: 1.0, dur: 0.8,
			fonts: ["Adwaita Sans", "Cantarell", "Inter"]
		},
		{
			// values from the Windows 11 kit: controls 4, flyouts and cards 8, 1 px strokes, rail 4, accent #60cdff
			id: "windows11",
			name: "Windows 11",
			blurb: "Fluent, thin outlines, tight corners",
			json: {
				background: "#202020", foreground: "#ffffff", primary: "#60cdff", secondary: "#4cc2ff", tertiary: "#c6a1f2", error: "#ff99a4",
				notch: "#1b1b1b", surfaceContainerLow: "#242424", surfaceContainer: "#2b2b2b", surfaceContainerHigh: "#333333", surfaceContainerHighest: "#3d3d3d",
				primaryFg: "#000000", primaryContainer: "#0b3d55", primaryContainerFg: "#c9efff", secondaryContainer: "#333333", secondaryContainerFg: "#ffffff",
				surfaceVariantFg: "#c8c8c8", outline: "#8a8a8a", outlineVariant: "#454545",
				success: "#6ccb5f"
			},
			shape: 0.5, pill: false, ctl: 4, border: 1, press: 0.99, accentable: false,
			radii: [4, 8, 8, 8], swHollow: true, focusW: 2, focusC: "#ffffff", pressDamp: 1.0,
			sw: [40, 20], swIcons: false, swInset: 4, swWhiteKnob: false,
			slider: "knob", track: 4, knob: 18,
			text: [12, 14, 16, 20], titleWeight: Font.DemiBold,
			spring: 11, damp: 1.0, springSoft: 11, dampSoft: 1.0, dur: 0.6,
			fonts: ["Segoe UI Variable", "Segoe UI", "Selawik", "Inter"]
		},
		{
			// from ryoku-hub Theme.qml: "Greek-noir yakuza". Near-black warm paper, one vermillion accent, gold seams,
			// SHARP corners, hairline borders, hard offset shadows; Inter UI (as in docs.ryoku.dev), JetBrains Mono labels.
			id: "ryoku",
			name: "Ryoku",
			blurb: "Noir paper, vermillion, sharp corners, hard shadows",
			json: {
				background: "#16110b", foreground: "#f3ede1", primary: "#e2342a", secondary: "#6e8fb3", tertiary: "#d9a441", error: "#e05a5a",
				notch: "#0f0c07", surfaceContainerLow: "#140f09", surfaceContainer: "#1b150e", surfaceContainerHigh: "#221a12", surfaceContainerHighest: "#2a2118",
				primaryFg: "#fbeee2", primaryContainer: "#4a1612", primaryContainerFg: "#fbd9d2", secondaryContainer: "#221a12", secondaryContainerFg: "#e6dccb",
				tertiaryFg: "#16110b", success: "#7fbf6a",
				surfaceFg: "#f3ede1", surfaceVariantFg: "#c7bfae", outline: "#8f8770", outlineVariant: "#3a3126"
			},
			shape: 0, pill: false, ctl: 0, border: 1, press: 0.99, accentable: true,
			sw: [44, 22], swIcons: false, swInset: 3, swWhiteKnob: false,
			slider: "knob", track: 3, knob: 16,
			text: [11, 14, 17, 26], titleWeight: Font.Medium,
			spring: 9, damp: 1.0, springSoft: 9, dampSoft: 1.0, dur: 0.8,
			shadow: 5,
			fonts: ["Inter"],
			mono: ["JetBrainsMono Nerd Font Propo"]
		}
	]

	readonly property var current: styles.find(s => s.id === Settings.uiStyle) ?? styles[0]
	readonly property var palette: current.json ? Colorschemes.build(current.id, current.json).palette : null
	readonly property string font: pickFont(current.fonts)
	// optional editorial face for titles and a mono face for labels (empty: use `font`)
	readonly property string displayFont: current.display ? pickFont(current.display, "") : ""
	readonly property string monoFont: current.mono ? pickFont(current.mono, "") : ""

	function pickFont(list, fallback) {
		const ready = bundledReady; // re-pick once the bundled fonts are registered
		const have = Qt.fontFamilies();
		for (const f of list) {
			if (have.indexOf(f) >= 0)
				return f;
		}
		return fallback ?? "JetBrainsMono Nerd Font Propo";
	}

	// small swatch row for the style picker: [surface, primary, secondary, tertiary]
	function preview(s) {
		if (!s.json)
			return [Theme.tone(0.18, 0.15), Qt.hsla(Settings.hue, 0.55, 0.76, 1), Qt.hsla((Settings.hue + 0.02) % 1, 0.35, 0.88, 1), Qt.hsla((Settings.hue + 0.16) % 1, 0.5, 0.79, 1)];
		return [s.json.surfaceContainerHigh, s.json.primary, s.json.secondary, s.json.tertiary];
	}
}
