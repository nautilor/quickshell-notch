import QtQuick
import qs.config
import qs.services
import qs.components

// Current workspace number in a chip.
Rectangle {
	id: chip
	property var cfg: ({})
	readonly property string workspace: Compositor.focusedWorkspaceLabel

	width: Math.max(32, wsText.implicitWidth + 18)
	height: 32
	radius: Theme.radiusSmall
	color: Theme.primaryContainer

	Txt {
		id: wsText
		anchors.centerIn: parent
		text: chip.workspace
		color: Theme.primaryContainerFg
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
