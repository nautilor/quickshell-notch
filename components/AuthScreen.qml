import QtQuick
import QtQuick.Effects
import Quickshell
import qs.config
import qs.services
import qs.components

// Shared look of the lock screen and the login screen: blurred wallpaper, big clock, and a card with
// avatar, name and a password field. The parent owns the state and the authentication.
Item {
	id: root

	property string wallpaper
	property string avatar
	property string name
	property string prompt: "Password"
	// what has been typed; the parent keeps it and updates it from `edited`
	property string buffer
	property bool busy: false
	property string error
	// bumped on every failed attempt: shakes the card
	property int failures: 0
	property bool showPower: true
	// extra rows inside the card, under the password field
	default property alias extra: scene.extra
	// extra controls in the bottom row, after the power buttons (greeter: session picker)
	property alias actions: actionSlot.data
	// element positions and styles (see LockLayout); empty = defaults
	property var layout: ({})

	signal edited(string text)
	signal submitted

	// terminal look: no wallpaper, a vim-style status line at the bottom
	readonly property bool tui: Theme.tuiUi
	readonly property bool hasWallpaper: wallpaper !== "" && !tui

	readonly property bool keyboardFocused: kb.activeFocus
	// shrink the bottom row on small screens
	readonly property real fit: Math.min(1, height / 820, width / 460)

	function focusInput() {
		kb.forceActiveFocus();
	}


	// Typing goes into a real (invisible) password input so the compositor's keyboard focus and the
	// input method work normally. Focus is taken back on click and whenever it is lost, e.g. after resume.
	TextInput {
		id: kb
		width: 1
		height: 1
		opacity: 0
		focus: true
		echoMode: TextInput.Password
		readOnly: root.busy
		Connections {
			target: root
			function onBufferChanged() {
				if (kb.text !== root.buffer)
					kb.text = root.buffer;
			}
		}
		onTextChanged: {
			if (text !== root.buffer)
				root.edited(text);
		}
		Keys.onPressed: event => {
			if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
				root.submitted();
				event.accepted = true;
			} else if (event.key === Qt.Key_Escape) {
				root.edited("");
				event.accepted = true;
			}
		}
		Component.onCompleted: forceActiveFocus()
	}
	Timer {
		interval: 400
		repeat: true
		running: true
		onTriggered: if (!kb.activeFocus)
			kb.forceActiveFocus()
	}
	MouseArea {
		anchors.fill: parent
		onPressed: kb.forceActiveFocus()
	}

	// ---- background ----
	Image {
		id: wall
		anchors.fill: parent
		visible: false
		source: root.hasWallpaper ? "file://" + root.wallpaper : ""
		fillMode: Image.PreserveAspectCrop
		asynchronous: true
		sourceSize.width: root.width
		sourceSize.height: root.height
	}
	MultiEffect {
		anchors.fill: parent
		visible: root.hasWallpaper && wall.status === Image.Ready
		source: wall
		blurEnabled: true
		blurMax: 64
		blur: 1.0
		brightness: 0
		saturation: -0.1
	}
	// tint and darken so text stays readable on any wallpaper
	Rectangle {
		anchors.fill: parent
		color: root.hasWallpaper ? Qt.alpha(Theme.notchSolid, 0.35) : Theme.notchSolid
	}

	// ---- clock, password and widgets, placed on the snapping grid ----
	LockScene {
		id: scene
		anchors.fill: parent
		layout: root.layout
		name: root.name
		avatar: root.avatar
		prompt: root.prompt
		buffer: root.buffer
		busy: root.busy
		error: root.error
		failures: root.failures
		waiting: !kb.activeFocus
		onSubmitted: root.submitted()
		onCleared: root.edited("")
	}

	// ---- bottom: battery and session actions ----
	Row {
		anchors.horizontalCenter: parent.horizontalCenter
		anchors.bottom: parent.bottom
		anchors.bottomMargin: root.tui ? 44 : 24
		visible: root.tui ? actionSlot.children.length > 0 : root.showPower || Battery.present
		scale: root.fit
		transformOrigin: Item.Bottom
		spacing: 10

		// same shape language as the Btn next to it: height, radius, fill, outline and hard shadow
		Item {
			visible: Battery.present && !root.tui
			height: 48
			width: batRow.implicitWidth + 40
			Rectangle {
				visible: Theme.hardShadow > 0
				x: Theme.hardShadow
				y: x
				width: parent.width
				height: parent.height
				color: Theme.scrim
				z: -1
			}
			Rectangle {
				anchors.fill: parent
				radius: Theme.pillRadius(height)
				color: Theme.surfaceContainerHigh
				border.width: Theme.controlBorder
				border.color: Theme.outlineVariant
			}
			Row {
				id: batRow
				anchors.centerIn: parent
				spacing: 8
				Icon {
					name: Battery.icon
					size: 20
					fill: 1
					color: Battery.color
					anchors.verticalCenter: parent.verticalCenter
				}
				Txt {
					text: Battery.percent + "%"
					color: Battery.color
					font.weight: Font.DemiBold
					anchors.verticalCenter: parent.verticalCenter
				}
			}
		}
		Btn {
			visible: root.showPower && !root.tui
			icon: "bedtime"
			label: "Sleep"
			iconSize: 20
			onClicked: PowerActions.suspend()
		}
		Btn {
			visible: root.showPower && !root.tui
			icon: "restart_alt"
			label: "Restart"
			iconSize: 20
			onClicked: PowerActions.reboot()
		}
		Btn {
			visible: root.showPower && !root.tui
			icon: "power_settings_new"
			label: "Power off"
			iconSize: 20
			variant: 3
			onClicked: PowerActions.poweroff()
		}
		Row {
			id: actionSlot
			visible: children.length > 0
		}
	}

	// ---- terminal look: status line ----
	Rectangle {
		id: statusLine
		visible: root.tui
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.bottom: parent.bottom
		height: 28
		color: Theme.surfaceContainer

		Rectangle {
			anchors.left: parent.left
			anchors.right: parent.right
			height: 1
			color: Theme.outlineVariant
		}
		Rectangle {
			id: modeTag
			anchors.left: parent.left
			anchors.top: parent.top
			anchors.bottom: parent.bottom
			width: modeTxt.implicitWidth + 24
			color: root.error !== "" ? Theme.error : Theme.primary
			TuiTxt {
				id: modeTxt
				anchors.centerIn: parent
				text: root.busy ? "CHECKING" : root.error !== "" ? "DENIED" : "LOCKED"
				font.weight: Font.Bold
				color: root.error !== "" ? Theme.errorFg : Theme.primaryFg
			}
		}
		TuiTxt {
			anchors.left: modeTag.right
			anchors.leftMargin: 12
			anchors.verticalCenter: parent.verticalCenter
			text: root.name
			role: "label"
			color: Theme.surfaceVariantFg
		}
		Row {
			anchors.right: parent.right
			anchors.rightMargin: 12
			anchors.verticalCenter: parent.verticalCenter
			spacing: 16
			TuiTxt {
				visible: Battery.present
				text: "bat " + Battery.percent + "%"
				role: "label"
				color: Battery.color
			}
			Repeater {
				model: root.showPower ? [
					{ t: "sleep", f: () => PowerActions.suspend(), c: false },
					{ t: "restart", f: () => PowerActions.reboot(), c: false },
					{ t: "poweroff", f: () => PowerActions.poweroff(), c: true }
				] : []
				TuiTxt {
					id: act
					required property var modelData
					text: "[" + modelData.t + "]"
					role: "label"
					color: am.containsMouse ? (modelData.c ? Theme.error : Theme.primary) : Theme.surfaceVariantFg
					MouseArea {
						id: am
						anchors.fill: parent
						anchors.margins: -4
						hoverEnabled: true
						cursorShape: Qt.PointingHandCursor
						onClicked: act.modelData.f()
					}
				}
			}
		}
	}
}
