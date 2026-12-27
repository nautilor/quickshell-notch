import QtQuick
import qs.config

// Switch sized and shaped by the UI style. Expressive / Material: thumb with a check/close icon that grows on press.
// Others: a plain round thumb.
Item {
	id: root

	property bool checked: false
	signal toggled(bool value)

	implicitWidth: Theme.tuiUi ? tuiLabel.implicitWidth : Theme.switchW
	implicitHeight: Theme.tuiUi ? 24 : Theme.switchH

	opacity: enabled ? 1 : 0.38
	activeFocusOnTab: true
	Accessible.role: Accessible.CheckBox
	Accessible.checked: checked
	Accessible.onToggleAction: toggled(!checked)
	Accessible.onPressAction: toggled(!checked)
	Keys.onReturnPressed: toggled(!checked)
	Keys.onSpacePressed: toggled(!checked)

	Rectangle {
		anchors.fill: parent
		anchors.margins: -3
		radius: Theme.pillRadius(height)
		color: "transparent"
		border.width: Theme.focusWidth
		border.color: Theme.focusColor
		visible: root.activeFocus
	}

	// terminal look: [x] / [ ]
	Txt {
		id: tuiLabel
		visible: Theme.tuiUi
		anchors.centerIn: parent
		text: root.checked ? "[x]" : "[ ]"
		color: root.checked ? Theme.primary : Theme.surfaceVariantFg
		font.weight: Font.Bold
		elide: Text.ElideNone
	}

	Rectangle {
		visible: !Theme.tuiUi
		anchors.fill: parent
		radius: Theme.pillRadius(height)
		color: root.checked ? Theme.primary : Theme.switchHollow ? "transparent" : Theme.surfaceContainerHighest
		border.width: root.checked ? 0 : (Theme.fancySwitch ? 2 : Theme.controlBorder)
		border.color: Theme.outline
		Behavior on color {
			ColorAnimation {
				duration: Theme.durShort
			}
		}
	}

	Rectangle {
		visible: Theme.knobShadow && !Theme.tuiUi
		x: thumb.x
		y: thumb.y + 1.5
		width: thumb.width
		height: thumb.height
		radius: thumb.radius
		color: Qt.rgba(0, 0, 0, 0.35)
	}

	Rectangle {
		id: thumb
		visible: !Theme.tuiUi
		readonly property real small: Theme.fancySwitch ? 18 : root.height - 2 * Theme.switchInset
		readonly property real big: Theme.fancySwitch ? root.height - 8 : small
		property real size: root.checked ? big : small
		width: mouse.pressed && Theme.fancySwitch ? size + 6 : size
		height: size
		radius: Theme.pillRadius(height)
		anchors.verticalCenter: parent.verticalCenter
		x: root.checked ? parent.width - width - (Theme.fancySwitch ? 4 : Theme.switchInset) : (Theme.fancySwitch ? 7 - (size - 18) / 2 : Theme.switchInset)
		color: Theme.switchWhiteKnob ? "#ffffff" : root.checked ? Theme.primaryFg : Theme.outline

		Behavior on x {
			SpringAnimation {
				spring: Theme.springBouncy
				damping: Theme.dampBouncy
				epsilon: 0.25
			}
		}
		Behavior on size {
			SpringAnimation {
				spring: Theme.springBouncy
				damping: Theme.dampBouncy
				epsilon: 0.25
			}
		}
		Behavior on width {
			NumberAnimation {
				duration: Theme.durShort
			}
		}
		Behavior on color {
			ColorAnimation {
				duration: Theme.durShort
			}
		}

		Icon {
			anchors.centerIn: parent
			name: root.checked ? "check" : "close"
			size: 14
			color: root.checked ? Theme.primary : Theme.surfaceContainerHighest
			visible: Theme.fancySwitch && (root.checked || thumb.size > 16)
		}
	}

	MouseArea {
		id: mouse
		anchors.fill: parent
		cursorShape: Qt.PointingHandCursor
		onClicked: root.toggled(!root.checked)
	}
}
