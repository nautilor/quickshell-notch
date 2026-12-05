import QtQuick
import Quickshell
import Niri

// niri side of services/Compositor.qml, through the qml-niri plugin.
// Workspaces belong to an output and are identified by their id; their position on the output is the number shown.
Item {
	id: root

	// plain copy of the workspace model, sorted by output then position
	property var list: []
	readonly property var focused: list.find(w => w.isFocused) ?? null
	readonly property string focusedScreen: focused ? focused.output : ""
	readonly property string focusedWorkspaceKey: focused ? String(focused.id) : ""
	readonly property string focusedWorkspaceLabel: focused ? String(focused.name || focused.index) : "–"

	function refresh() {
		const out = [];
		for (let i = 0; i < niri.workspaces.count; i++)
			out.push(niri.workspaces.get(i));
		list = out;
	}

	function workspaces(screenName, filtered) {
		const screen = list.some(w => w.output === screenName) ? screenName : focusedScreen;
		return list.filter(w => w.output === screen && (!filtered || w.isActive || w.activeWindowId > 0)).map(w => ({
					key: String(w.id),
					label: String(w.index),
					active: w.isActive,
					occupied: w.activeWindowId > 0
				}));
	}

	function check(result) {
		if (result && !result.ok)
			console.warn("niri: " + result.error);
	}
	function focusWorkspace(key) {
		check(niri.focusWorkspaceById(Number(key)));
	}
	function focusRelative(delta) {
		const action = {};
		action[delta > 0 ? "FocusWorkspaceDown" : "FocusWorkspaceUp"] = {};
		check(niri.sendRawAction(action));
	}

	function logout() {
		Quickshell.execDetached(["niri", "msg", "action", "quit", "--skip-confirmation"]);
	}

	Niri {
		id: niri
		Component.onCompleted: {
			if (!connect())
				console.warn("niri: could not connect to $NIRI_SOCKET");
		}
		onErrorOccurred: error => console.warn("niri: " + error)
	}

	// several model signals fire per event: rebuild once, after the model settled
	Connections {
		target: niri.workspaces
		function onDataChanged() {
			Qt.callLater(root.refresh);
		}
		function onModelReset() {
			Qt.callLater(root.refresh);
		}
		function onRowsInserted() {
			Qt.callLater(root.refresh);
		}
		function onRowsRemoved() {
			Qt.callLater(root.refresh);
		}
		function onRowsMoved() {
			Qt.callLater(root.refresh);
		}
		function onLayoutChanged() {
			Qt.callLater(root.refresh);
		}
	}
}
