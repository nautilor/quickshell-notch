import QtQuick
import qs.config

// Small icon (+ optional label) button used by the full bar.
Rectangle {
	id: root

	property string icon
	property string label
	property color fg: Theme.surfaceVariantFg
	property bool active: false
	signal clicked

	// an icon starting with "/" or "file:" is an image file (png, svg, ...) instead of a Material symbol name
	readonly property bool isImage: icon.startsWith("/") || icon.startsWith("file:")

	implicitHeight: 32
	implicitWidth: Math.max(32, row.implicitWidth + (label !== "" ? 24 : 14))
	radius: mouse.pressed ? Theme.radiusInner : active ? Theme.r(12) : Theme.pillRadius(height)
	color: active ? Theme.primaryContainer : mouse.containsMouse ? Theme.surfaceContainerHighest : Settings.barPills ? Theme.surfaceContainerHigh : "transparent"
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

	Row {
		id: row
		anchors.centerIn: parent
		spacing: 6
		Image {
			visible: root.isImage
			width: 18
			height: 18
			fillMode: Image.PreserveAspectFit
			asynchronous: true
			sourceSize: Qt.size(36, 36)
			source: root.isImage ? (root.icon.startsWith("/") ? "file://" + root.icon : root.icon) : ""
			anchors.verticalCenter: parent.verticalCenter
		}
		Icon {
			visible: root.icon !== "" && !root.isImage
			name: root.icon
			size: 18
			fill: root.active ? 1 : 0
			color: root.active ? Theme.primaryContainerFg : root.fg
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			visible: root.label !== ""
			text: root.label
			role: "body"
			font.weight: Font.DemiBold
			elide: Text.ElideNone
			color: root.active ? Theme.primaryContainerFg : root.fg
			anchors.verticalCenter: parent.verticalCenter
		}
	}

	MouseArea {
		id: mouse
		anchors.fill: parent
		hoverEnabled: true
		cursorShape: Qt.PointingHandCursor
		onClicked: root.clicked()
	}
}
