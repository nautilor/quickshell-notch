import QtQuick
import qs.config
import qs.components

// Login screen session picker: a button showing the chosen session, with a list that opens above it.
Item {
	id: root

	// [{name}]
	property var sessions: []
	property int current: 0
	property bool open: false

	signal selected(int index)
	signal dismissed

	implicitWidth: button.implicitWidth
	implicitHeight: button.implicitHeight

	function close() {
		open = false;
		dismissed();
	}

	// click anywhere else to close
	MouseArea {
		visible: root.open
		x: -10000
		y: -10000
		width: 20000
		height: 20000
		onClicked: root.close()
	}

	Btn {
		id: button
		icon: "monitor"
		label: root.sessions[root.current]?.name ?? ""
		iconSize: 20
		toggleable: true
		toggled: root.open
		tooltip: root.open ? "" : "Session"
		onClicked: {
			if (root.open)
				root.close();
			else
				root.open = true;
		}
	}

	Rectangle {
		visible: root.open
		anchors.horizontalCenter: button.horizontalCenter
		anchors.bottom: button.top
		anchors.bottomMargin: 8
		width: Math.max(280, button.width)
		height: list.implicitHeight + 16
		radius: Theme.radiusMedium
		color: Theme.tuiUi ? Theme.notchSolid : Theme.surfaceContainer
		border.width: 1
		border.color: Theme.tuiUi ? Theme.outline : Theme.outlineVariant

		// clicks on the padding must not close the list
		MouseArea {
			anchors.fill: parent
		}

		Column {
			id: list
			anchors.centerIn: parent
			width: parent.width - 16
			spacing: 4

			Repeater {
				model: root.sessions
				Btn {
					required property var modelData
					required property int index
					width: list.width
					implicitHeight: 40
					label: modelData.name
					variant: 2
					toggleable: true
					toggled: root.current === index
					onClicked: {
						root.selected(index);
						root.close();
					}
				}
			}
		}
	}
}
