import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

ColumnLayout {
	spacing: 10

	RowLayout {
		Layout.fillWidth: true
		spacing: 10

		Txt {
			text: Notifs.count + (Notifs.count === 1 ? " notification" : " notifications")
			role: "title"
			font.weight: Font.Bold
			Layout.fillWidth: true
		}
		Btn {
			icon: Settings.dnd ? "notifications_off" : "notifications_active"
			label: "Silent"
			toggleable: true
			toggled: Settings.dnd
			implicitHeight: 40
			onClicked: Settings.dnd = !Settings.dnd
		}
		Btn {
			icon: "clear_all"
			label: "Clear all"
			implicitHeight: 40
			enabled: Notifs.count > 0
			onClicked: Notifs.dismissAll()
		}
	}

	ListView {
		id: list
		Layout.fillWidth: true
		Layout.fillHeight: true
		clip: true
		spacing: 8
		boundsBehavior: Flickable.StopAtBounds
		// newest first
		model: Notifs.list.values.slice().reverse()

		EmptyState {
			visible: list.count === 0
			icon: "notifications_paused"
			title: "All caught up"
			hint: "New notifications show up here"
		}

		add: Transition {
			NumberAnimation {
				property: "opacity"
				from: 0
				to: 1
				duration: Theme.durMedium
			}
		}
		displaced: Transition {
			NumberAnimation {
				property: "y"
				duration: Theme.durMedium
				easing.type: Easing.BezierSpline
				easing.bezierCurve: Theme.emphasized
			}
		}

		delegate: Item {
			id: item
			required property var modelData
			width: list.width
			height: visual.implicitHeight

			NotificationVisual {
				id: visual
				anchors.fill: parent
				notification: item.modelData
			}
			Btn {
				icon: "close"
				tooltip: "Dismiss"
				variant: 2
				iconSize: 18
				compact: true
				anchors.top: parent.top
				anchors.right: parent.right
				anchors.margins: 6
				onClicked: item.modelData.dismiss()
			}
		}
	}
}
