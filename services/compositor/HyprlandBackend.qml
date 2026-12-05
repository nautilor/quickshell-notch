import QtQuick
import Quickshell
import Quickshell.Hyprland

// Hyprland side of services/Compositor.qml. Workspaces are global and identified by their number.
// Hyprland 0.57+ dispatches take Lua (`hl.dsp.*`), the old "workspace 2" strings are rejected.
Item {
	readonly property var focused: Hyprland.focusedWorkspace
	readonly property string focusedScreen: Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
	readonly property string focusedWorkspaceKey: focused ? String(focused.id) : ""
	readonly property string focusedWorkspaceLabel: focused ? String(focused.name || focused.id) : "–"

	function workspaces(screenName, filtered) {
		const activeId = focused ? focused.id : -1;
		const used = new Set(Hyprland.workspaces.values.map(w => w.id));
		let ids;
		if (filtered) {
			const set = new Set();
			if (activeId > 0)
				set.add(activeId);
			for (const m of Hyprland.monitors.values)
				if (m.activeWorkspace && m.activeWorkspace.id > 0)
					set.add(m.activeWorkspace.id);
			for (const t of Hyprland.toplevels.values)
				if (t.workspace && t.workspace.id > 0)
					set.add(t.workspace.id);
			ids = Array.from(set).sort((a, b) => a - b);
		} else {
			const n = Math.min(Math.max(5, ...used), 10);
			ids = Array.from({ length: n }, (_, i) => i + 1);
		}
		return ids.map(id => ({ key: String(id), label: String(id), active: id === activeId, occupied: used.has(id) }));
	}

	// target: workspace id (number) or relative string such as "e-1" / "e+1"
	function dispatchWorkspace(target) {
		const t = typeof target === "number" ? String(target) : JSON.stringify(target);
		Hyprland.dispatch("hl.dsp.focus({ workspace = " + t + " })");
	}
	function focusWorkspace(key) {
		dispatchWorkspace(Number(key));
	}
	function focusRelative(delta) {
		dispatchWorkspace(delta > 0 ? "e+1" : "e-1");
	}

	function logout() {
		// Lua config (Hyprland 0.55+) wants hl.dsp.exit(); the classic config wants the plain dispatcher
		Quickshell.execDetached(["sh", "-c", "case \"$(hyprctl dispatch 'hl.dsp.exit()' 2>&1)\" in ok*) ;; *) hyprctl dispatch exit ;; esac"]);
	}
}
