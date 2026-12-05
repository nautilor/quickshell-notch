pragma Singleton

import QtQuick
import Quickshell

// The running compositor, detected from the environment, behind one interface.
// Each backend lives in its own file and only the matching one is loaded, so the niri plugin
// (qml-niri, `import Niri`) is not needed on Hyprland.
Singleton {
	id: root

	readonly property string name: detect()
	readonly property bool isNiri: name === "niri"
	readonly property bool isHyprland: name === "hyprland"

	// name of the output the user is working on ("" = unknown)
	readonly property string focusedScreen: loader.item ? loader.item.focusedScreen : ""
	// changes whenever another workspace gets focus
	readonly property string focusedWorkspaceKey: loader.item ? loader.item.focusedWorkspaceKey : ""
	readonly property string focusedWorkspaceLabel: loader.item ? loader.item.focusedWorkspaceLabel : "–"

	function detect() {
		const niri = !!Quickshell.env("NIRI_SOCKET");
		const hypr = !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE");
		// a compositor nested in the other inherits both variables: the desktop name decides
		if (niri && hypr)
			return String(Quickshell.env("XDG_CURRENT_DESKTOP") || "").toLowerCase().includes("niri") ? "niri" : "hyprland";
		return niri ? "niri" : hypr ? "hyprland" : "";
	}

	// [{key, label, active, occupied}] for the workspace row on `screenName`.
	// filtered: only focused, visible-on-a-monitor and occupied workspaces
	function workspaces(screenName, filtered) {
		return loader.item ? loader.item.workspaces(screenName, filtered) : [];
	}
	// key: as returned by workspaces()
	function focusWorkspace(key) {
		if (loader.item)
			loader.item.focusWorkspace(key);
	}
	// delta: +1 next, -1 previous
	function focusRelative(delta) {
		if (loader.item)
			loader.item.focusRelative(delta);
	}
	function logout() {
		if (loader.item)
			loader.item.logout();
	}

	Loader {
		id: loader
		source: root.isNiri ? Qt.resolvedUrl("compositor/NiriBackend.qml") : root.isHyprland ? Qt.resolvedUrl("compositor/HyprlandBackend.qml") : ""
		onStatusChanged: if (status === Loader.Error && root.isNiri)
			console.warn("niri detected but the backend failed to load: is qml-niri (https://github.com/imiric/qml-niri) installed?")
	}
}
