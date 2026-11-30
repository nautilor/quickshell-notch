import QtQuick
import qs.config

// Centered empty / unavailable state: icon, a title and an optional hint. Fills its parent by default.
Column {
	id: root

	property string icon: "info"
	property string title
	property string hint

	anchors.centerIn: parent
	spacing: 6
	width: Math.min(parent ? parent.width - 32 : 280, 320)

	Icon {
		anchors.horizontalCenter: parent.horizontalCenter
		name: root.icon
		size: 44
		color: Theme.outline
	}
	Txt {
		width: parent.width
		horizontalAlignment: Text.AlignHCenter
		text: root.title
		role: "title"
		color: Theme.surfaceVariantFg
	}
	Txt {
		width: parent.width
		visible: root.hint !== ""
		horizontalAlignment: Text.AlignHCenter
		text: root.hint
		role: "label"
		color: Theme.outlineText
		wrapMode: Text.WordWrap
		elide: Text.ElideNone
	}
}
