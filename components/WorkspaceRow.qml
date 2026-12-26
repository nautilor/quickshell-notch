import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.components

// Workspaces of the running compositor; the active one is a wide pill.
Row {
	id: root

	spacing: Settings.tuiBar ? 2 : bare ? 0 : 4
	property real pillHeight: 28
	// shrink inactive pills so the row never exceeds this width
	property real maxWidth: 100000
	readonly property real inactiveW: Math.max(14, Math.min(pillHeight, (maxWidth - pillHeight * 1.6 - spacing * (count - 1)) / Math.max(1, count - 1)))
	// only show focused, visible-on-a-monitor and occupied workspaces
	property bool filtered: false
	// no background on empty and occupied workspaces (the active one is shown by a primary-coloured number)
	property bool bare: false
	// niri keeps workspaces per output, so the row follows the screen it is on
	readonly property string screenName: QsWindow.window?.screen?.name ?? ""
	readonly property var list: Compositor.workspaces(screenName, filtered)
	// the delegates are only rebuilt when the set of workspaces changes, so state changes still animate
	readonly property string keys: list.map(w => w.key).join(",")
	readonly property int count: list.length

	Repeater {
		model: root.keys === "" ? [] : root.keys.split(",")

		Rectangle {
			id: pill
			required property string modelData
			readonly property var ws: root.list.find(w => w.key === modelData) ?? null
			readonly property bool active: ws?.active ?? false
			readonly property bool occupied: ws?.occupied ?? false

			height: root.pillHeight
			width: Settings.tuiBar ? wsLabel.implicitWidth + 10 : active ? root.pillHeight * 1.6 : root.pillHeight
			// shape carries the state, colour only reinforces it: empty = circle, occupied = rounded square, active = wide pill
			radius: Settings.squareCorners ? 0 : Theme.st.pill ? (active ? root.pillHeight * 0.43 : occupied ? root.pillHeight * 0.3 : root.pillHeight / 2) : Theme.pillRadius(root.pillHeight)
			color: root.bare || Settings.tuiBar ? "transparent" : active ? Theme.primary : occupied ? Theme.secondaryContainer : Theme.surfaceContainerHigh

			Behavior on width {
				SpringAnimation {
					spring: Theme.springBouncy
					damping: Theme.dampBouncy
					epsilon: 0.5
				}
			}
			Behavior on radius {
				SpringAnimation {
					spring: Theme.springBouncy
					damping: Theme.dampBouncy
					epsilon: 0.25
				}
			}
			Behavior on color {
				ColorAnimation {
					duration: Theme.durShort
				}
			}

			Txt {
				id: wsLabel
				anchors.centerIn: parent
				elide: Text.ElideNone
				text: Settings.tuiBar && pill.active ? "[" + (pill.ws?.label ?? "") + "]" : pill.ws?.label ?? ""
				role: "body"
				font.weight: pill.active ? Font.Bold : Font.Medium
				color: pill.active ? (root.bare ? Theme.primary : Theme.primaryFg) : pill.occupied ? (root.bare ? Theme.surfaceFg : Theme.secondaryContainerFg) : root.bare ? Theme.outline : Theme.surfaceVariantFg
			}

			MouseArea {
				anchors.fill: parent
				cursorShape: Qt.PointingHandCursor
				onClicked: Compositor.focusWorkspace(pill.modelData)
			}
		}
	}
}
