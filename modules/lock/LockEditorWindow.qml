import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components

// Lock screen editor in a large centered window on a dimmed overlay. Click outside or press Escape to close.
PanelWindow {
	id: win

	required property var modelData
	screen: modelData

	readonly property bool shown: LockLayout.editorOpen && (LockLayout.editorScreen === "" || LockLayout.editorScreen === modelData.name)

	visible: shown || card.opacity > 0.01
	anchors.top: true
	anchors.bottom: true
	anchors.left: true
	anchors.right: true
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore

	WlrLayershell.namespace: "notch-lock-editor"
	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

	Shortcut {
		sequence: "Escape"
		enabled: win.shown
		onActivated: LockLayout.closeEditor()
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
			onClicked: LockLayout.closeEditor()
		}
	}

	Rectangle {
		id: card
		anchors.centerIn: parent
		width: Math.min(parent.width - 48, 1400)
		height: Math.min(parent.height - 48, content.implicitHeight + 40)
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

		Flickable {
			anchors.fill: parent
			anchors.margins: 20
			contentHeight: content.implicitHeight
			clip: true
			boundsBehavior: Flickable.StopAtBounds

			ColumnLayout {
				id: content
				width: parent.width
				spacing: 12

				RowLayout {
					Layout.fillWidth: true
					Txt {
						text: "Lock screen"
						role: "headline"
						font.weight: Font.Bold
						Layout.fillWidth: true
					}
					Btn {
						icon: "close"
						tooltip: "Close"
						variant: 2
						implicitWidth: 42
						implicitHeight: 42
						onClicked: LockLayout.closeEditor()
					}
				}

				Loader {
					Layout.fillWidth: true
					active: win.shown
					sourceComponent: LockEditor {
						wide: true
					}
				}
			}
		}
	}
}
