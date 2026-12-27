import QtQuick
import qs.config

// M3 Expressive button: pill/circle at rest, morphs to a rounder-square when toggled, squishes on press.
Item {
	id: root

	property string icon
	property string label
	property bool toggleable: false
	property bool toggled: false
	// 0 tonal, 1 filled, 2 ghost, 3 error
	property int variant: 0
	property real iconSize: 22
	property real toggledRadius: 18  // scaled by the UI style
	property real idleRadius: 1000
	property bool vertical: false
	property bool busy: false
	// smaller control (36 px) for dense rows; icon-only compact buttons are square
	property bool compact: false
	// accessible name of icon-only buttons (not shown on hover)
	property string tooltip
	// two-step action: the first press arms it (error colours, "Tap to confirm"), a second press within
	// Theme.confirmWindow runs it. Use for anything that cannot be undone.
	property bool confirm: false
	property string confirmLabel: "Tap to confirm"
	property bool arming: false
	// connected button group: "start" | "middle" | "end" keep the big radius on the outer edge and
	// Theme.radiusInner on the edges that touch a neighbour (lay the group out with spacing 2)
	property string position: ""

	signal clicked
	signal rightClicked

	function trigger() {
		if (busy)
			return;
		if (confirm && !arming) {
			arming = true;
			disarm.restart();
			return;
		}
		arming = false;
		disarm.stop();
		clicked();
	}

	onEnabledChanged: if (!enabled) {
		arming = false;
	}
	opacity: enabled ? 1 : 0.38
	activeFocusOnTab: true
	Accessible.role: Accessible.Button
	Accessible.name: label !== "" ? label : tooltip
	Accessible.onPressAction: trigger()
	Keys.onReturnPressed: trigger()
	Keys.onEnterPressed: trigger()
	Keys.onSpacePressed: trigger()

	readonly property bool hovered: mouse.containsMouse
	readonly property bool pressed: mouse.pressed
	readonly property bool on: toggleable && toggled

	// terminal look: buttons are plain text; hovering or selecting one inverts it (accent block, dark text)
	readonly property bool tui: Theme.tuiUi
	readonly property bool lit: variant === 1 || on || hovered

	readonly property color bgColor: {
		if (arming)
			return Theme.error;
		if (tui)
			return lit ? (variant === 3 ? Theme.error : Theme.primary) : "transparent";
		if (variant === 1 || on)
			return Theme.primary;
		if (variant === 3)
			return Theme.errorContainer;
		if (variant === 2)
			return "transparent";
		return Theme.surfaceContainerHigh;
	}
	readonly property color fgColor: {
		if (arming)
			return Theme.errorFg;
		if (tui)
			return lit ? (variant === 3 ? Theme.errorFg : Theme.primaryFg) : variant === 3 ? Theme.error : Theme.surfaceVariantFg;
		if (variant === 1 || on)
			return Theme.primaryFg;
		if (variant === 3)
			return Theme.errorContainerFg;
		return Theme.surfaceVariantFg;
	}

	readonly property bool iconOnly: label === ""
	implicitWidth: compact && iconOnly ? Theme.targetCompact : (vertical ? Math.max(contentCol.implicitWidth, contentRow.implicitWidth) : contentRow.implicitWidth) + (compact ? 24 : 40)
	implicitHeight: compact ? Theme.targetCompact : 48

	Timer {
		id: disarm
		interval: Theme.confirmWindow
		onTriggered: root.arming = false
	}

	// hard offset shadow (only when the theme sets one): collapses while pressed
	Rectangle {
		visible: Theme.hardShadow > 0 && root.variant !== 2 && !root.tui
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
		color: root.bgColor
		radius: root.pressed ? Theme.radiusInner : (root.on ? Theme.r(root.toggledRadius) : Math.min(Theme.pillRadius(height), root.idleRadius))
		// per-corner radii: the same as `radius`, except on the edges that touch a neighbour inside a group.
		// (Never assign -1: a negative corner radius renders as a square corner.)
		topLeftRadius: root.position === "middle" || root.position === "end" ? Theme.radiusInner : radius
		bottomLeftRadius: topLeftRadius
		topRightRadius: root.position === "middle" || root.position === "start" ? Theme.radiusInner : radius
		bottomRightRadius: topRightRadius
		border.width: root.variant === 0 && !root.on ? Theme.controlBorder : 0
		border.color: root.tui && root.hovered ? Theme.primary : Theme.outlineVariant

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
			topLeftRadius: parent.topLeftRadius
			bottomLeftRadius: parent.bottomLeftRadius
			topRightRadius: parent.topRightRadius
			bottomRightRadius: parent.bottomRightRadius
			color: root.fgColor
			opacity: root.pressed ? 0.14 : root.hovered ? 0.08 : 0
			Behavior on opacity {
				NumberAnimation {
					duration: Theme.durMicro
				}
			}
		}
	}

	scale: pressed ? Theme.pressScale : 1
	Behavior on scale {
		SpringAnimation {
			spring: Theme.springPress
			damping: Theme.dampPress
			epsilon: 0.002
		}
	}

	Row {
		id: contentRow
		visible: !root.vertical
		anchors.centerIn: parent
		spacing: 8
		LoadingIndicator {
			visible: root.busy
			running: root.busy
			size: root.iconSize
			color: root.fgColor
			anchors.verticalCenter: parent.verticalCenter
		}
		Icon {
			visible: root.icon !== "" && !root.busy
			name: root.icon
			size: root.iconSize
			color: root.fgColor
			fill: root.on ? 1 : 0
			anchors.verticalCenter: parent.verticalCenter
			// pop when the glyph changes (play / pause), not on first load
			property bool ready: false
			Component.onCompleted: ready = true
			onNameChanged: if (ready)
				pop.restart()
			SequentialAnimation on scale {
				id: pop
				running: false
				NumberAnimation {
					to: 0.6
					duration: Theme.durMicro / 2
				}
				NumberAnimation {
					to: 1
					duration: Theme.durMedium
					easing.type: Easing.OutBack
					easing.overshoot: 2.5
				}
			}
		}
		Txt {
			visible: root.label !== ""
			text: root.arming ? root.confirmLabel : root.label
			color: root.fgColor
			font.weight: root.tui ? Font.Normal : Font.DemiBold
			font.family: root.tui ? Theme.monoFamily : Theme.font
			anchors.verticalCenter: parent.verticalCenter
		}
	}

	Column {
		id: contentCol
		visible: root.vertical
		anchors.centerIn: parent
		spacing: 4
		LoadingIndicator {
			visible: root.busy
			running: root.busy
			size: root.iconSize
			color: root.fgColor
			anchors.horizontalCenter: parent.horizontalCenter
		}
		Icon {
			visible: root.icon !== "" && !root.busy
			name: root.icon
			size: root.iconSize
			color: root.fgColor
			fill: root.on ? 1 : 0
			anchors.horizontalCenter: parent.horizontalCenter
		}
		Txt {
			visible: root.label !== ""
			text: root.arming ? root.confirmLabel : root.label
			color: root.fgColor
			role: "label"
			font.weight: root.tui ? Font.Normal : Font.Medium
			font.family: root.tui ? Theme.monoFamily : Theme.labelFont
			anchors.horizontalCenter: parent.horizontalCenter
		}
	}

	MouseArea {
		id: mouse
		anchors.fill: parent
		hoverEnabled: true
		acceptedButtons: Qt.LeftButton | Qt.RightButton
		cursorShape: Qt.PointingHandCursor
		onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.trigger()
	}

	// keyboard focus ring (the mouse never takes focus, so this only shows for Tab navigation)
	Rectangle {
		anchors.fill: parent
		anchors.margins: -3
		radius: bg.radius + 3
		color: "transparent"
		border.width: Theme.focusWidth
		border.color: Theme.focusColor
		visible: root.activeFocus
	}

	// icon-only buttons cannot show confirmLabel, so an armed one explains itself in a bubble
	Rectangle {
		visible: root.arming && root.iconOnly
		z: 100
		anchors.horizontalCenter: parent.horizontalCenter
		y: -height - 6
		width: tipText.implicitWidth + 20
		height: tipText.implicitHeight + 12
		radius: Theme.radiusInner
		color: Theme.surfaceFg
		Txt {
			id: tipText
			anchors.centerIn: parent
			role: "label"
			text: "Click again to confirm"
			color: Theme.notchSolid
		}
	}
}
