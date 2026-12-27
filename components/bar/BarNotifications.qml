import QtQuick
import qs.config
import qs.services
import qs.components

// Unread notification count; click opens the notifications tab.
Rectangle {
	id: root
	property var cfg: ({})
	readonly property var c: BarLayout.resolve("notifications", cfg)

	// unread state is shown with a filled badge only while item backgrounds are on
	readonly property bool badge: Notifs.count > 0 && Settings.barPills && !c.bg
	readonly property bool bgOff: !Settings.barPills || !!c.bg
	readonly property color fgUnread: { const col = BarLayout.role(c.fg, badge ? Theme.tertiaryContainerFg : Theme.tertiary); return bgOff && mouse.containsMouse ? Qt.alpha(col, Theme.hoverAlpha) : col; }

	readonly property bool shown: Notifs.count > 0 || c.alwaysShow
	visible: shown
	readonly property bool tight: !Settings.barPills && !c.bg
	implicitWidth: BarLayout.padOf(c) >= 0 ? countRow.implicitWidth + BarLayout.padOf(c) * 2 : Settings.barFlush ? countRow.implicitWidth : tight ? Math.max(22, countRow.implicitWidth + (Notifs.count > 0 ? 6 : 4)) : Notifs.count > 0 ? Math.max(32, countRow.implicitWidth + 20) : 32
	implicitHeight: 32
	width: implicitWidth
	height: implicitHeight
	radius: mouse.pressed ? Theme.radiusInner : Notifs.count > 0 ? Theme.r(12) : Theme.pillRadius(height)
	color: badge ? Theme.tertiaryContainer : mouse.containsMouse && !bgOff ? Theme.surfaceContainerHighest : BarLayout.role(c.bg, Settings.barPills ? Theme.surfaceContainerHigh : "transparent")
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
		id: countRow
		anchors.centerIn: parent
		spacing: 4
		Txt {
			visible: !!root.c.bracket
			text: "["
			font.weight: root.c.bold ? Font.Bold : Font.DemiBold
			elide: Text.ElideNone
			color: root.fgUnread
			anchors.verticalCenter: parent.verticalCenter
		}
		Icon {
			name: Notifs.count > 0 ? "notifications_active" : "notifications"
			size: 18
			fill: Notifs.count > 0 ? 1 : 0
			color: Notifs.count > 0 ? root.fgUnread : root.bgOff && mouse.containsMouse ? Qt.alpha(BarLayout.role(c.fg, Theme.surfaceVariantFg), Theme.hoverAlpha) : BarLayout.role(c.fg, Theme.surfaceVariantFg)
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			visible: Notifs.count > 0
			text: Notifs.count
			role: "body"
			font.weight: Font.Bold
			color: root.fgUnread
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			visible: !!root.c.bracket
			text: "]"
			font.weight: root.c.bold ? Font.Bold : Font.DemiBold
			elide: Text.ElideNone
			color: root.fgUnread
			anchors.verticalCenter: parent.verticalCenter
		}
	}
	MouseArea {
		id: mouse
		anchors.fill: parent
		hoverEnabled: true
		cursorShape: Qt.PointingHandCursor
		onClicked: NotchCtl.toggle("notifications")
	}
}
