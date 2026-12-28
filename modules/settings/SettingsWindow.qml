import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components

// Centered settings window, on a dimmed overlay. Click outside or press Escape to close.
PanelWindow {
	id: win

	required property var modelData
	screen: modelData

	readonly property bool shown: SettingsCtl.open && (SettingsCtl.screen === "" || SettingsCtl.screen === modelData.name)

	visible: shown || card.opacity > 0.01
	anchors.top: true
	anchors.bottom: true
	anchors.left: true
	anchors.right: true
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore

	WlrLayershell.namespace: "notch-settings"
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

	Shortcut {
		sequence: "Escape"
		enabled: win.shown
		onActivated: SettingsCtl.close()
	}

	Rectangle {
		anchors.fill: parent
		color: Theme.scrim
		opacity: win.shown ? 0.45 : 0
		Behavior on opacity {
			NumberAnimation {
				duration: Theme.durMedium
			}
		}
		MouseArea {
			anchors.fill: parent
			onClicked: SettingsCtl.close()
		}
	}

	Rectangle {
		id: card
		anchors.centerIn: parent
		width: Math.min(parent.width - 48, 1100)
		height: Math.min(parent.height - 48, 760)
		radius: Theme.radiusXLarge
		color: Theme.notchSolid
		border.width: 1
		border.color: Theme.outlineVariant
		opacity: win.shown ? 1 : 0
		scale: win.shown ? 1 : 0.94
		Behavior on opacity {
			NumberAnimation {
				duration: Theme.durMedium
			}
		}
		Behavior on scale {
			NumberAnimation {
				duration: Theme.durMedium
				easing.type: Easing.BezierSpline
				easing.bezierCurve: Theme.emphasizedDecel
			}
		}

		// swallow clicks so they do not reach the backdrop
		MouseArea {
			anchors.fill: parent
		}

		Loader {
			anchors.fill: parent
			anchors.margins: 20
			active: win.shown
			source: Qt.resolvedUrl("../notch/tabs/SettingsTab.qml")
			onLoaded: item.inWindow = true
		}

		Btn {
			anchors.top: parent.top
			anchors.right: parent.right
			anchors.margins: 14
			icon: "close"
			tooltip: "Close"
			variant: 2
			implicitWidth: 40
			implicitHeight: 40
			onClicked: SettingsCtl.close()
		}
	}
}
