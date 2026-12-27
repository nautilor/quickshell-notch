import QtQuick
import qs.config
import qs.components

// Terminal-style panel: a 1px box with its title set into the top border, like a dialog drawn with box characters.
// Children go inside the padding; the parent sets the size.
Item {
	id: root

	property string title
	property color accent: Theme.outline
	property real pad: 14
	default property alias content: body.data

	readonly property real titleH: 16

	Rectangle {
		anchors.fill: parent
		anchors.topMargin: root.titleH / 2
		color: Qt.alpha(Theme.notchSolid, 0.92)
		border.width: 1
		border.color: root.accent
	}
	Rectangle {
		visible: root.title !== ""
		x: 10
		width: ttl.implicitWidth + 12
		height: root.titleH
		color: Theme.notchSolid
		Txt {
			id: ttl
			anchors.centerIn: parent
			text: root.title
			role: "label"
			font.family: Theme.monoFamily
			color: root.accent === Theme.outline ? Theme.primary : root.accent
			elide: Text.ElideNone
		}
	}
	Item {
		id: body
		anchors.fill: parent
		anchors.margins: root.pad
		anchors.topMargin: root.pad + root.titleH / 2
	}
}
