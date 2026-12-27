import QtQuick
import qs.config
import qs.services
import qs.components

// Transient message (caffeine / mic toggles etc.) with custom text.
Item {
	id: root

	implicitWidth: Hud.value >= 0 && !Theme.tuiUi ? 320 : row.implicitWidth + 24
	implicitHeight: 56

	Row {
		id: row
		anchors.centerIn: parent
		spacing: 12

		Rectangle {
			id: chip
			width: 36
			height: 36
			radius: Hud.warn ? Theme.r(12) : Theme.r(18)
			// pops in with an overshoot on every message, so a repeated volume press still reads as feedback
			Connections {
				target: Hud
				function onSerialChanged() {
					pop.restart();
				}
			}
			Component.onCompleted: pop.restart()
			SequentialAnimation {
				id: pop
				NumberAnimation {
					target: chip
					property: "scale"
					to: 0.7
					duration: Theme.durMicro / 2
				}
				NumberAnimation {
					target: chip
					property: "scale"
					to: 1
					duration: Theme.durLong
					easing.type: Easing.OutBack
					easing.overshoot: 3
				}
			}
			color: Theme.tuiUi ? "transparent" : Hud.warn ? Theme.errorContainer : Theme.primaryContainer
			border.width: Theme.tuiUi ? 1 : 0
			border.color: Hud.warn ? Theme.error : Theme.outline
			anchors.verticalCenter: parent.verticalCenter
			Behavior on radius {
				SpringAnimation {
					spring: Theme.springBouncy
					damping: Theme.dampBouncy
					epsilon: 0.25
				}
			}
			Icon {
				anchors.centerIn: parent
				name: Hud.icon
				size: 22
				fill: 1
				color: Theme.tuiUi ? (Hud.warn ? Theme.error : Theme.primary) : Hud.warn ? Theme.errorContainerFg : Theme.primaryContainerFg
			}
		}

		// OSD slider (volume / brightness)
		TuiTxt {
			visible: Hud.value >= 0 && Theme.tuiUi
			readonly property int cells: 16
			readonly property int filled: Math.round(Math.max(0, Math.min(1, Hud.value)) * cells)
			text: "[" + "#".repeat(filled) + "-".repeat(cells - filled) + "]"
			color: Hud.warn ? Theme.error : Theme.primary
			anchors.verticalCenter: parent.verticalCenter
		}
		Item {
			visible: Hud.value >= 0 && !Theme.tuiUi
			width: 150
			height: 36
			anchors.verticalCenter: parent.verticalCenter
			Rectangle {
				anchors.verticalCenter: parent.verticalCenter
				width: parent.width
				height: 12
				radius: Theme.radiusInner
				color: Theme.surfaceContainerHighest
				Rectangle {
					width: Math.max(parent.height, parent.width * Math.min(1, Hud.value))
					height: parent.height
					radius: Theme.radiusInner
					color: Hud.warn ? Theme.error : Theme.primary
					Behavior on width {
						NumberAnimation {
							duration: Theme.durMicro
							easing.type: Easing.OutCubic
						}
					}
				}
			}
		}

		Txt {
			text: Hud.text
			role: "title"
			font.family: Theme.tuiUi ? Theme.monoFamily : Theme.displayFont
			font.weight: Font.Medium
			elide: Text.ElideNone
			anchors.verticalCenter: parent.verticalCenter
		}
	}
}
