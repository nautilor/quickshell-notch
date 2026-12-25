import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.config
import qs.components

// Tray icons: left click activates, middle click secondary action, right click shows the app menu.
BarCapsule {
	id: root
	readonly property var c: BarLayout.resolve("tray", cfg)
	readonly property real cell: Math.min(c.size, 26)
	readonly property bool shown: SystemTray.items.values.length > 0
	visible: shown
	padding: 4

	Row {
	spacing: 2
	anchors.verticalCenter: parent.verticalCenter

	Repeater {
		model: SystemTray.items

		Rectangle {
			id: cell
			required property var modelData

			width: root.cell
			height: root.cell
			radius: mouse.pressed ? Theme.r(6) : Theme.pillRadius(root.cell)
			color: mouse.containsMouse && Settings.barPills && !root.customBg ? Theme.surfaceContainerHighest : "transparent"

			Image {
				opacity: mouse.containsMouse && !(Settings.barPills && !root.customBg) ? Theme.hoverAlpha : 1
				anchors.centerIn: parent
				width: Math.round(root.cell * 0.7)
				height: width
				sourceSize: Qt.size(64, 64)
				source: cell.modelData.icon
				fillMode: Image.PreserveAspectFit
			}
			MouseArea {
				id: mouse
				anchors.fill: parent
				hoverEnabled: true
				acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
				cursorShape: Qt.PointingHandCursor
				onClicked: event => {
					if (event.button === Qt.MiddleButton)
						cell.modelData.secondaryActivate();
					else if (event.button === Qt.RightButton || cell.modelData.onlyMenu) {
						if (cell.modelData.hasMenu) {
							const p = cell.mapToItem(null, 0, cell.height);
							cell.modelData.display(QsWindow.window, p.x, p.y);
						}
					} else {
						cell.modelData.activate();
					}
				}
			}
		}
	}
}
}
