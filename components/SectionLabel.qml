import QtQuick
import QtQuick.Layouts
import qs.config

Txt {
	Layout.topMargin: 8
	role: "title"
	color: Theme.primary
	// terminal look: a heading marker, like a markdown "#"
	leftPadding: Theme.tuiUi ? marker.implicitWidth + 8 : 0
	Txt {
		id: marker
		visible: Theme.tuiUi
		text: "#"
		role: parent.role
		color: Theme.outline
		font.family: Theme.monoFamily
	}
}
