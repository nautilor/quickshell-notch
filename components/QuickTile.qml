import QtQuick
import qs.config
import qs.components

// Control Center tile: icon in a round chip, title and a state line, all inside a pill that squares up when on.
Item {
	id: root

	property string icon
	property string title
	property string subtitle
	property bool toggled: false

	// shows a chevron on the right that opens the details
	property bool arrow: false

	signal clicked
	signal arrowClicked

	implicitHeight: 72

	opacity: enabled ? 1 : 0.38
	activeFocusOnTab: true
	Accessible.role: Accessible.Button
	Accessible.name: title + (subtitle !== "" ? ", " + subtitle : "")
	Accessible.onPressAction: clicked()
	Keys.onReturnPressed: clicked()
	Keys.onSpacePressed: clicked()

	Rectangle {
		anchors.fill: parent
		anchors.margins: -3
		radius: bg.radius + 3
		color: "transparent"
		border.width: Theme.focusWidth
		border.color: Theme.focusColor
		visible: root.activeFocus
	}

	// hard offset shadow (only when the theme sets one): collapses while pressed
	Rectangle {
		visible: Theme.hardShadow > 0 && true
		x: root.pressed ? 0 : Theme.hardShadow
		y: x
		width: parent.width
		height: parent.height
		color: Theme.scrim
		z: -1
	}

	Rectangle {
		id: bg
		anchors.fill: parent
		color: root.toggled ? Theme.primaryContainer : Theme.tuiUi ? "transparent" : Theme.surfaceContainerHigh
		border.width: Theme.tuiUi ? 1 : 0
		border.color: Theme.outline
		radius: mouse.pressed ? Theme.radiusSmall : root.toggled ? Theme.radiusMedium + 4 : Theme.pillRadius(height)
		Behavior on color {
			ColorAnimation {
				duration: Theme.durShort
			}
		}
		Behavior on radius {
			SpringAnimation {
				spring: Theme.springBouncy
				damping: Theme.dampBouncy
				epsilon: 0.25
			}
		}
		Rectangle {
			anchors.fill: parent
			radius: parent.radius
			color: Theme.surfaceFg
			opacity: mouse.pressed ? 0.12 : mouse.containsMouse ? 0.06 : 0
		}
	}

	Rectangle {
		id: chip
		width: Math.min(root.height - 16, 52)
		height: width
		radius: root.toggled ? Theme.radiusSmall : Theme.pillRadius(width)
		anchors.left: parent.left
		anchors.leftMargin: 8
		anchors.verticalCenter: parent.verticalCenter
		color: root.toggled ? Theme.primary : Theme.surfaceContainerHighest
		Behavior on color {
			ColorAnimation {
				duration: Theme.durShort
			}
		}
		Behavior on radius {
			NumberAnimation {
				duration: Theme.durShort
			}
		}
		Icon {
			anchors.centerIn: parent
			name: root.icon
			size: 22
			fill: root.toggled ? 1 : 0
			color: root.toggled ? Theme.primaryFg : Theme.surfaceVariantFg
		}
	}

	Column {
		anchors.left: chip.right
		anchors.leftMargin: 10
		anchors.right: parent.right
		anchors.rightMargin: root.arrow ? 38 : 14
		anchors.verticalCenter: parent.verticalCenter
		Txt {
			width: parent.width
			text: root.title
			font.weight: Font.DemiBold
			color: root.toggled ? Theme.primaryContainerFg : Theme.surfaceFg
		}
		Txt {
			width: parent.width
			visible: root.subtitle !== ""
			text: root.subtitle
			role: "label"
			color: root.toggled ? Theme.primaryContainerFg : Theme.surfaceVariantFg
			opacity: 0.8
		}
	}

	scale: mouse.pressed ? 0.97 : 1
	Behavior on scale {
		SpringAnimation {
			spring: Theme.springPress
			damping: Theme.dampPress
			epsilon: 0.002
		}
	}

	MouseArea {
		id: mouse
		anchors.fill: parent
		hoverEnabled: true
		cursorShape: Qt.PointingHandCursor
		onClicked: root.clicked()
	}

	MouseArea {
		visible: root.arrow
		width: 36
		anchors.top: parent.top
		anchors.bottom: parent.bottom
		anchors.right: parent.right
		cursorShape: Qt.PointingHandCursor
		onClicked: root.arrowClicked()
		Icon {
			anchors.centerIn: parent
			name: "chevron_right"
			size: 22
			color: root.toggled ? Theme.primaryContainerFg : Theme.surfaceVariantFg
		}
	}
}
