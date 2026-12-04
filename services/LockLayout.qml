pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config

// What is on the lock screen and where. Every element sits on a snapping grid (cols x rows); x / y are the
// grid point its centre is anchored to, so the layout holds on any screen size.
Singleton {
	id: root

	readonly property int cols: 24
	readonly property int rows: 14
	// elements snap to half a grid cell (and edges stick to grid lines)
	readonly property real step: 0.5

	readonly property var order: ["clock", "auth", "weather", "media", "events"]

	readonly property var types: ({
			"clock": {
				title: "Clock",
				icon: "schedule",
				styles: [
					{ id: "twotone", name: "Two-tone" },
					{ id: "plain", name: "Plain" },
					{ id: "stacked", name: "Stacked" },
					{ id: "small", name: "Small" },
					{ id: "analog", name: "Analog" }
				]
			},
			"auth": {
				title: "Password",
				icon: "password",
				styles: [
					{ id: "card", name: "Card" },
					{ id: "pill", name: "Pill" },
					{ id: "minimal", name: "Minimal" }
				]
			},
			"weather": {
				title: "Weather",
				icon: "partly_cloudy_day",
				styles: [
					{ id: "card", name: "Card" },
					{ id: "compact", name: "Compact" }
				]
			},
			"media": {
				title: "Music",
				icon: "music_note",
				styles: [
					{ id: "card", name: "Card" },
					{ id: "compact", name: "Compact" }
				]
			},
			"events": {
				title: "Events",
				icon: "event",
				styles: [
					{ id: "card", name: "Next event" },
					{ id: "list", name: "List" }
				]
			}
		})

	readonly property var defaults: ({
			"clock": { on: true, x: 12, y: 4, style: "twotone", scale: 1, date: true },
			"auth": { on: true, x: 12, y: 9, style: "card", scale: 1 },
			"weather": { on: false, x: 20, y: 2, style: "card", scale: 1 },
			"media": { on: false, x: 5, y: 11, style: "card", scale: 1 },
			"events": { on: false, x: 19, y: 11, style: "card", scale: 1 }
		})

	// Ready-made arrangements. Elements listed are shown, the rest hidden (the password element always stays).
	readonly property var presets: [
		{
			id: "classic", name: "Classic", icon: "schedule",
			layout: { clock: {}, auth: {} }
		},
		{
			id: "minimal", name: "Minimal", icon: "minimize",
			layout: {
				clock: { x: 12, y: 5, style: "plain" },
				auth: { x: 12, y: 9.5, style: "minimal" }
			}
		},
		{
			id: "dashboard", name: "Dashboard", icon: "dashboard",
			layout: {
				clock: { x: 6, y: 3.5, style: "twotone", scale: 0.8 },
				weather: { on: true, x: 19, y: 2.5, style: "card" },
				media: { on: true, x: 5.5, y: 11, style: "card" },
				events: { on: true, x: 19, y: 10.5, style: "list" },
				auth: { x: 12, y: 8, style: "card", scale: 0.9 }
			}
		},
		{
			id: "analog", name: "Analog", icon: "nest_clock_farsight_analog",
			layout: {
				clock: { x: 7, y: 7, style: "analog", scale: 1.2 },
				weather: { on: true, x: 17.5, y: 2.5, style: "compact" },
				auth: { x: 17.5, y: 7.5, style: "card" }
			}
		},
		{
			id: "split", name: "Split", icon: "splitscreen_left",
			layout: {
				clock: { x: 6, y: 7, style: "stacked" },
				auth: { x: 18, y: 6.5, style: "minimal" },
				media: { on: true, x: 18, y: 10.5, style: "compact" }
			}
		},
		{
			id: "glance", name: "Glance", icon: "view_day",
			layout: {
				clock: { x: 12, y: 3.5, style: "small" },
				auth: { x: 12, y: 8, style: "pill" },
				weather: { on: true, x: 7, y: 11.5, style: "compact" },
				media: { on: true, x: 17, y: 11.5, style: "compact" }
			}
		}
	]

	// rough size of an element in grid units, for the preset thumbnails
	function footprint(id, style) {
		if (id === "clock")
			return style === "stacked" ? [3, 5.5] : style === "small" ? [3.5, 1.5] : style === "analog" ? [3, 3.8] : style === "plain" ? [5, 2.6] : [5.8, 3.5];
		if (id === "auth")
			return style === "card" ? [5, 4.4] : style === "pill" ? [4.7, 1] : [4.2, 2.6];
		if (id === "weather")
			return style === "compact" ? [3.2, 0.8] : [3.8, 1.9];
		if (id === "media")
			return style === "compact" ? [4.5, 0.9] : [5, 2.7];
		return style === "list" ? [4.5, 2.6] : [4.5, 1];
	}

	// the complete layout a preset stands for
	function presetLayout(id) {
		const pr = presets.find(p => p.id === id);
		const l = {};
		for (const t of order)
			l[t] = Object.assign({}, defaults[t], { on: t === "auth" || (pr !== undefined && pr.layout[t] !== undefined) }, pr ? pr.layout[t] || {} : {});
		return l;
	}

	function applyPreset(id) {
		Settings.lockLayout = presetLayout(id);
	}

	// floating editor window
	property bool editorOpen: false
	property string editorScreen: ""

	function openEditor() {
		editorScreen = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "";
		NotchCtl.close();
		editorOpen = true;
	}
	function closeEditor() {
		editorOpen = false;
	}

	function resolve(layout, id) {
		return Object.assign({}, defaults[id], (layout || {})[id] || {});
	}

	function enabled(id) {
		return resolve(Settings.lockLayout, id).on === true;
	}

	function patch(id, p) {
		const l = Object.assign({}, Settings.lockLayout || {});
		l[id] = Object.assign({}, resolve(Settings.lockLayout, id), p);
		Settings.lockLayout = l;
	}

	function reset() {
		Settings.lockLayout = {};
	}
}
