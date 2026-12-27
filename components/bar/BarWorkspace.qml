import QtQuick
import qs.config
import qs.services
import qs.components

// Current workspace number in a chip.
Rectangle {
	id: chip
	property var cfg: ({})
	readonly property string workspace: Compositor.focusedWorkspaceLabel

	readonly property bool tight: !Settings.barPills && !c.bg
	width: BarLayout.padOf(c) >= 0 ? wsText.implicitWidth + BarLayout.padOf(c) * 2 : Settings.barFlush ? wsText.implicitWidth : tight ? Math.max(20, wsText.implicitWidth + 8) : Math.max(32, wsText.implicitWidth + 18)
	height: 32
	radius: Theme.radiusSmall
	readonly property var c: BarLayout.resolve("workspace", cfg)
	color: BarLayout.role(c.bg, Settings.barPills ? Theme.primaryContainer : "transparent")

	Txt {
		id: wsText
		anchors.centerIn: parent
		text: chip.c.bracket ? "[" + chip.workspace + "]" : chip.workspace
		color: BarLayout.role(chip.c.fg, Settings.barPills ? Theme.primaryContainerFg : Theme.surfaceFg)
		role: "body"
		font.weight: Font.Bold
	}
	Connections {
		target: Compositor
		function onFocusedWorkspaceKeyChanged() {
			bump.restart();
		}
	}
	SequentialAnimation {
		id: bump
		NumberAnimation {
			target: chip
			property: "scale"
			to: 0.7
			duration: Theme.durMicro
		}
		NumberAnimation {
			target: chip
			property: "scale"
			to: 1
			duration: Theme.durLong
			easing.type: Easing.OutBack
			easing.overshoot: 3
		}
	}
	MouseArea {
		anchors.fill: parent
		onWheel: w => Compositor.focusRelative(w.angleDelta.y > 0 ? -1 : 1)
	}
}
