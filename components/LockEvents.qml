import QtQuick
import qs.config
import qs.services
import qs.components

// Lock screen calendar events. style: card (next event) | list (next few)
// Anyone at the screen can read them: only enable it if that is fine.
Rectangle {
	id: root

	property string style: "card"
	readonly property bool isList: style === "list"
	readonly property var shown: Gcal.upcoming.slice(0, isList ? 3 : 1)

	function when(ev) {
		const now = new Date();
		const day = Gcal.sameDay(ev.s, now) || ev.s < now ? "Today" : Gcal.sameDay(ev.s, Gcal.addDays(now, 1)) ? "Tomorrow" : Qt.formatDate(ev.s, "ddd d MMM");
		return day + " · " + Gcal.timeLabel(ev);
	}

	readonly property bool tui: Theme.tuiUi

	width: 360
	height: tui ? 46 + Math.max(1, shown.length) * 40 : isList ? 28 + 22 + Math.max(1, shown.length) * 52 : 76
	radius: isList ? Theme.radiusLarge : Theme.radiusMedium
	color: tui ? "transparent" : Qt.alpha(isList ? Theme.surfaceContainer : Theme.tertiaryContainer, 0.88)

	Txt {
		visible: root.isList && !root.tui
		x: 18
		y: 14
		text: "Upcoming"
		role: "label"
		font.weight: Font.Medium
		color: Theme.outlineText
	}

	Txt {
		visible: root.shown.length === 0 && !root.tui
		anchors.centerIn: parent
		text: "No upcoming events"
		color: root.isList ? Theme.surfaceVariantFg : Theme.tertiaryContainerFg
	}

	Column {
		visible: !root.tui
		x: 14
		y: root.isList ? 38 : 0
		width: parent.width - 28
		height: root.isList ? implicitHeight : root.height
		spacing: 0
		Repeater {
			model: root.shown
			Item {
				id: rowItem
				required property var modelData
				width: parent.width
				height: root.isList ? 52 : root.height
				Rectangle {
					id: badge
					width: 36
					height: 36
					radius: Settings.squareCorners ? 0 : 12
					color: root.isList ? rowItem.modelData.color : Theme.tertiary
					anchors.verticalCenter: parent.verticalCenter
					Icon {
						anchors.centerIn: parent
						name: "event"
						fill: 1
						size: 20
						color: root.isList ? "#ffffff" : Theme.tertiaryFg
					}
				}
				Column {
					anchors.left: badge.right
					anchors.leftMargin: 12
					anchors.right: parent.right
					anchors.verticalCenter: parent.verticalCenter
					Txt {
						width: parent.width
						text: rowItem.modelData.title
						font.weight: Font.Bold
						color: root.isList ? Theme.surfaceFg : Theme.tertiaryContainerFg
					}
					Txt {
						width: parent.width
						text: root.when(rowItem.modelData)
						role: "label"
						color: root.isList ? Theme.surfaceVariantFg : Theme.tertiaryContainerFg
						opacity: root.isList ? 1 : 0.8
					}
				}
			}
		}
	}

	TuiBox {
		visible: root.tui
		anchors.fill: parent
		title: "calendar"
		Column {
			width: parent.width
			spacing: 6
			TuiTxt {
				visible: root.shown.length === 0
				text: "no upcoming events"
				color: Theme.surfaceVariantFg
			}
			Repeater {
				model: root.shown
				Column {
					required property var modelData
					width: parent.width
					TuiTxt {
						width: parent.width
						elide: Text.ElideRight
						text: "> " + modelData.title
						color: Theme.primary
					}
					TuiTxt {
						width: parent.width
						elide: Text.ElideRight
						text: "  " + root.when(modelData).toLowerCase()
						role: "label"
						color: Theme.surfaceVariantFg
					}
				}
			}
		}
	}
}
