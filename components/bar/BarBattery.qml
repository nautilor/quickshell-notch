import QtQuick
import qs.config
import qs.services
import qs.components

BarCapsule {
	id: root
	readonly property var c: BarLayout.resolve("battery", cfg)

	readonly property bool shown: Battery.present
	visible: shown
	padding: 10
	Row {
		spacing: 3
		anchors.verticalCenter: parent.verticalCenter
		Icon {
			dropBesideLabel: false
			name: Battery.icon
			size: 18
			fill: 1
			color: root.fgOr(Battery.color)
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			visible: root.c.showPercent
			text: Battery.percent + "%"
			role: "body"
			font.weight: root.bold ? Font.Bold : Font.DemiBold
			color: root.fgOr(Battery.color)
			elide: Text.ElideNone
			anchors.verticalCenter: parent.verticalCenter
		}
	}
}
