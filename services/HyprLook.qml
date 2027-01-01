pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Optional Hyprland look (Settings.hyprLook): window rounding, borders and dim-inactive, applied live.
// Rounding follows Settings.squareCorners (0 when square, else Settings.windowRounding).
// Lua configs (Hyprland 0.55+) are set with `hyprctl eval hl.config{...}`, classic ones with `hyprctl keyword`.
// Touching `code` (shell.qml keepAlive) applies the values at startup and on every change.
Singleton {
	id: root

	readonly property bool active: Settings.hyprLook && Compositor.isHyprland
	readonly property int rounding: Settings.squareCorners ? 0 : Settings.windowRounding
	readonly property int borderSize: Settings.windowBorders ? Settings.windowBorderSize : 0
	readonly property int gapsIn: Settings.gapsIn
	readonly property int gapsOut: Settings.gapsOut
	readonly property bool dim: Settings.dimInactive
	readonly property real dimStrength: Settings.dimStrength

	readonly property string code: active ? "hl.config({general={gaps_in=" + gapsIn + ",gaps_out=" + gapsOut + ",border_size=" + borderSize + "},decoration={rounding=" + rounding + ",dim_inactive=" + dim + ",dim_strength=" + dimStrength.toFixed(2) + "}})" : ""

	onCodeChanged: if (code !== "")
		debounce.restart()

	Timer {
		id: debounce
		interval: 150
		onTriggered: {
			// lua first; when the running Hyprland does not know `eval`, fall back to the classic keywords
			Quickshell.execDetached(["sh", "-c", 'hyprctl eval "$1" 2>&1 | grep -q "^ok" || { hyprctl keyword general:border_size "$2"; hyprctl keyword decoration:rounding "$3"; hyprctl keyword decoration:dim_inactive "$4"; hyprctl keyword decoration:dim_strength "$5"; hyprctl keyword general:gaps_in "$6"; hyprctl keyword general:gaps_out "$7"; }', "sh", root.code, String(root.borderSize), String(root.rounding), root.dim ? "1" : "0", root.dimStrength.toFixed(2), String(root.gapsIn), String(root.gapsOut)]);
		}
	}
}
