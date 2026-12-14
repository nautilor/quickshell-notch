import QtQuick
import qs.config
import qs.services
import qs.components

// Lock screen weather. style: card | compact
Rectangle {
	id: root

	property string style: "card"
	readonly property bool compact: style === "compact"

	width: compact ? row.implicitWidth + 40 : 300
	height: compact ? 64 : 150
	radius: compact ? Theme.pillRadius(height) : Theme.radiusLarge
	color: Qt.alpha(Theme.surfaceContainer, 0.88)

	readonly property string tempText: Weather.ready ? Weather.temp + "°" : "--"

	// compact: icon, temperature and condition on one line
	Row {
		id: row
		visible: root.compact
		anchors.centerIn: parent
		spacing: 12
		Icon {
			name: Weather.ready ? Weather.icon : "cloud_off"
			size: 32
			fill: 1
			color: Theme.primary
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			text: root.tempText
			role: "headline"
			font.weight: Font.Bold
			elide: Text.ElideNone
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			text: Weather.ready ? Weather.condition : (Weather.error !== "" ? Weather.error : "Loading…")
			color: Theme.surfaceVariantFg
			elide: Text.ElideNone
			anchors.verticalCenter: parent.verticalCenter
		}
	}

	// card
	Item {
		visible: !root.compact
		anchors.fill: parent
		anchors.margins: 18
		Icon {
			id: bigIcon
			name: Weather.ready ? Weather.icon : "cloud_off"
			size: 64
			fill: 1
			color: Theme.primary
			anchors.left: parent.left
			anchors.top: parent.top
		}
		Column {
			anchors.right: parent.right
			anchors.top: parent.top
			Txt {
				anchors.right: parent.right
				text: root.tempText
				font.pixelSize: 52
				font.weight: Font.Bold
				elide: Text.ElideNone
			}
			Txt {
				anchors.right: parent.right
				text: Weather.ready ? Weather.condition : (Weather.error !== "" ? Weather.error : "Loading…")
				color: Theme.surfaceVariantFg
				elide: Text.ElideNone
			}
		}
		Txt {
			anchors.left: parent.left
			anchors.bottom: parent.bottom
			width: parent.width
			text: Weather.ready ? (Weather.city !== "" ? Weather.city + " · " : "") + "H " + Weather.max + "° L " + Weather.min + "° · feels " + Weather.feels + "°" : ""
			role: "label"
			color: Theme.outlineText
		}
	}
}
