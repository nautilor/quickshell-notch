import QtQuick
import qs.config
import qs.services
import qs.components

// Next calendar event; click opens the week view.
Rectangle {
	id: root

	readonly property var next: Gcal.upcoming.length > 0 ? Gcal.upcoming[0] : null

	function when(ev) {
		const now = new Date();
		const day = Gcal.sameDay(ev.s, now) || ev.s < now ? "Today" : Gcal.sameDay(ev.s, Gcal.addDays(now, 1)) ? "Tomorrow" : Qt.formatDate(ev.s, "ddd d MMM");
		return day + " · " + Gcal.timeLabel(ev);
	}

	readonly property bool tui: Theme.tuiUi
	readonly property color fg: tui ? Theme.surfaceFg : Theme.tertiaryContainerFg

	radius: Theme.radiusMedium
	color: tui ? "transparent" : Theme.tertiaryContainer
	border.width: Theme.cardBorder
	border.color: Theme.outline

	Rectangle {
		anchors.fill: parent
		radius: parent.radius
		color: root.fg
		opacity: area.pressed ? 0.12 : area.containsMouse ? 0.08 : 0
	}

	Rectangle {
		id: badge
		// scales down in short containers (dock) so it keeps a margin; 40px otherwise
		width: Math.min(40, root.height - 16)
		height: width
		radius: Theme.r(width * 0.35)
		color: root.tui ? "transparent" : Theme.tertiary
		border.width: Theme.cardBorder
		border.color: Theme.outline
		anchors.left: parent.left
		anchors.leftMargin: Math.min(12, (root.height - width) / 2)
		anchors.verticalCenter: parent.verticalCenter
		Icon {
			anchors.centerIn: parent
			name: "event"
			fill: 1
			size: badge.width * 0.55
			color: root.tui ? Theme.primary : Theme.tertiaryFg
		}
	}

	Column {
		anchors.left: badge.right
		anchors.leftMargin: Math.min(12, (root.height - badge.width) / 2 + 2)
		anchors.right: parent.right
		anchors.rightMargin: 12
		anchors.verticalCenter: parent.verticalCenter
		spacing: 1
		Txt {
			width: parent.width
			text: root.next ? root.next.title : "No upcoming events"
			role: "title"
			font.weight: Font.Bold
			color: root.tui ? Theme.primary : Theme.tertiaryContainerFg
		}
		Txt {
			width: parent.width
			text: root.next ? root.when(root.next) : "Enjoy the quiet"
			role: "label"
			color: root.fg
			opacity: 0.8
		}
	}

	MouseArea {
		id: area
		anchors.fill: parent
		hoverEnabled: true
		cursorShape: Qt.PointingHandCursor
		onClicked: NotchCtl.tab = "calendar"
	}
}
