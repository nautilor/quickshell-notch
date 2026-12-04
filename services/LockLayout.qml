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
