import QtQuick
import qs.config
import qs.components

// Lock screen password element: avatar, name, password field and unlock button.
// style: card | pill | minimal. The parent owns the typing and the authentication.
Item {
	id: root

	property string style: "card"
	property string name
	property string avatar
	property string prompt: "Password"
	property string buffer
	property bool busy: false
	property string error
	property int failures: 0
	// the keyboard has no focus yet
	property bool waiting: false
	// extra rows under the field (greeter: user and session pickers)
	default property alias extra: extraSlot.data

	signal submitted
	signal cleared

	readonly property bool hasAvatar: avatar !== ""
	readonly property bool isCard: style === "card"
	readonly property bool isPill: style === "pill"
	readonly property bool isMinimal: style === "minimal"
	readonly property real pad: isCard ? 24 : 0
	// terminal look: one boxed login prompt, whatever the style
	readonly property bool tui: Theme.tuiUi

	width: tui ? 440 : isCard ? 400 : isPill ? 380 : 340
	height: tui ? tuiBox.height : col.implicitHeight + pad * 2

	property real shake: 0
	transform: Translate {
		x: root.shake
	}
	onFailuresChanged: shakeAnim.restart()
	SequentialAnimation {
		id: shakeAnim
		NumberAnimation { target: root; property: "shake"; to: -18; duration: 55 }
		NumberAnimation { target: root; property: "shake"; to: 16; duration: 80 }
		NumberAnimation { target: root; property: "shake"; to: -10; duration: 70 }
		NumberAnimation { target: root; property: "shake"; to: 6; duration: 60 }
		NumberAnimation { target: root; property: "shake"; to: 0; duration: 50 }
	}

	Rectangle {
		anchors.fill: parent
		visible: root.isCard && !root.tui
		radius: Theme.radiusLarge + 8
		color: Qt.alpha(Theme.surfaceContainer, 0.88)
	}

	Column {
		id: col
		visible: !root.tui
		x: root.pad
		y: root.pad
		width: root.width - root.pad * 2
		spacing: 16

		// avatar: round, squares up while typing
		Item {
			visible: !root.isPill
			anchors.horizontalCenter: parent.horizontalCenter
			width: root.isMinimal ? 72 : 96
			height: width
			Rectangle {
				id: avatarBox
				anchors.fill: parent
				radius: Theme.st.shape === 0 || Settings.squareCorners ? 0 : root.busy ? width * 0.2 : root.buffer.length > 0 ? width * 0.33 : width / 2
				color: Theme.primaryContainer
				clip: true
				Behavior on radius {
					SpringAnimation {
						spring: Theme.springBouncy
						damping: Theme.dampBouncy
						epsilon: 0.25
					}
				}
				Txt {
					anchors.centerIn: parent
					visible: !root.hasAvatar || avatarImg.status !== Image.Ready
					text: root.name.charAt(0).toUpperCase()
					font.pixelSize: parent.width * 0.46
					font.weight: Font.Medium
					color: Theme.primaryContainerFg
				}
				RoundedImage {
					id: avatarImg
					anchors.fill: parent
					visible: root.hasAvatar
					source: root.hasAvatar ? "file://" + root.avatar : ""
					radius: avatarBox.radius
				}
			}
		}

		Txt {
			visible: !root.isPill
			anchors.horizontalCenter: parent.horizontalCenter
			text: root.name
			role: "headline"
			font.weight: Font.Medium
		}

		// password field + unlock button
		Row {
			spacing: 10
			anchors.horizontalCenter: parent.horizontalCenter

			Rectangle {
				id: field
				width: root.isMinimal ? 250 : 292
				height: 56
				radius: root.isMinimal ? 0 : Theme.pillRadius(height)
				color: root.isMinimal ? "transparent" : Theme.surfaceContainerHigh
				border.width: root.isMinimal ? 0 : Theme.tuiUi ? 1 : 2
				border.color: root.error !== "" ? Theme.error : root.buffer.length > 0 ? Theme.primary : Theme.tuiUi ? Theme.outline : "transparent"
				Behavior on border.color {
					ColorAnimation { duration: Theme.durShort }
				}
				// minimal: underline instead of a box
				Rectangle {
					visible: root.isMinimal
					anchors.bottom: parent.bottom
					width: parent.width
					height: 3
					radius: Settings.squareCorners ? 0 : 1.5
					color: root.error !== "" ? Theme.error : root.buffer.length > 0 ? Theme.primary : Theme.outline
				}
				Txt {
					anchors.centerIn: parent
					visible: root.buffer.length === 0
					text: root.busy ? "Checking…" : root.prompt
					color: Theme.surfaceVariantFg
				}
				// terminal look: asterisks instead of dots
				Txt {
					visible: Theme.tuiUi && root.buffer.length > 0
					anchors.centerIn: parent
					text: "*".repeat(Math.min(root.buffer.length, 24))
					color: Theme.primary
					font.pixelSize: 24
					elide: Text.ElideNone
				}
				Row {
					visible: !Theme.tuiUi
					anchors.centerIn: parent
					spacing: 6
					Repeater {
						model: Math.min(root.buffer.length, 18)
						Rectangle {
							width: 12
							height: 12
							radius: Theme.radiusInner
							color: Theme.primary
							scale: 0
							Component.onCompleted: scale = 1
							Behavior on scale {
								SpringAnimation {
									spring: Theme.springBouncy
									damping: Theme.dampBouncy
									epsilon: 0.01
								}
							}
						}
					}
				}
			}

			Btn {
				width: 56
				height: 56
				implicitWidth: 56
				implicitHeight: 56
				variant: root.isMinimal ? 2 : 1
				icon: root.busy ? "sync" : "arrow_forward"
				iconSize: 24
				busy: root.busy
				onClicked: root.submitted()
			}
		}

		Txt {
			anchors.horizontalCenter: parent.horizontalCenter
			visible: root.error === "" && root.waiting
			text: "Waiting for keyboard focus. Click anywhere or move the mouse."
			color: Theme.surfaceVariantFg
			role: "label"
			width: parent.width
			horizontalAlignment: Text.AlignHCenter
			wrapMode: Text.WordWrap
		}

		Txt {
			anchors.horizontalCenter: parent.horizontalCenter
			visible: root.error !== ""
			text: root.error
			color: Theme.error
			role: "body"
			width: parent.width
			horizontalAlignment: Text.AlignHCenter
			wrapMode: Text.WordWrap
			elide: Text.ElideNone
		}

		Column {
			id: extraSlot
			parent: root.tui ? tuiCol : col
			anchors.horizontalCenter: parent.horizontalCenter
			spacing: 10
		}
	}

	// ---- terminal look ----
	TuiBox {
		id: tuiBox
		visible: root.tui
		width: root.width
		height: tuiCol.implicitHeight + pad * 2 + titleH / 2
		title: "login"
		accent: root.error !== "" ? Theme.error : Theme.outline

		Column {
			id: tuiCol
			width: parent.width
			spacing: 6

			Row {
				spacing: 0
				TuiTxt {
					text: "user".padEnd(10)
					color: Theme.surfaceVariantFg
				}
				TuiTxt {
					text: root.name
					color: Theme.surfaceFg
				}
			}
			Row {
				spacing: 0
				TuiTxt {
					text: "password".padEnd(10)
					color: Theme.surfaceVariantFg
				}
				TuiTxt {
					visible: !root.busy
					text: "*".repeat(Math.min(root.buffer.length, 24))
					color: Theme.primary
				}
				// block cursor
				Rectangle {
					visible: !root.busy
					width: 10
					height: 18
					color: Theme.primary
					anchors.verticalCenter: parent.verticalCenter
					opacity: 1
					SequentialAnimation on opacity {
						running: root.visible && !root.busy && !Settings.reduceMotion
						loops: Animation.Infinite
						PropertyAction { value: 1 }
						PauseAnimation { duration: 530 }
						PropertyAction { value: 0 }
						PauseAnimation { duration: 530 }
					}
				}
				TuiTxt {
					id: spin
					visible: root.busy
					property int n: 0
					text: "checking " + "|/-\\".charAt(n % 4)
					color: Theme.primary
					Timer {
						interval: 120
						repeat: true
						running: root.busy
						onTriggered: spin.n++
					}
				}
			}

			Item {
				width: 1
				height: 4
			}
			Rectangle {
				width: parent.width
				height: 1
				color: Theme.outlineVariant
			}

			TuiTxt {
				visible: root.error !== ""
				width: parent.width
				text: "! " + root.error + (root.failures > 1 ? "  (" + root.failures + " failed)" : "")
				color: Theme.error
				wrapMode: Text.WordWrap
			}
			TuiTxt {
				visible: root.error === "" && root.waiting
				width: parent.width
				text: "-- waiting for keyboard focus, click or move the mouse"
				color: Theme.surfaceVariantFg
				role: "label"
				wrapMode: Text.WordWrap
			}

			Row {
				spacing: 18
				Repeater {
					model: [
						{ k: "enter", t: "unlock", go: true },
						{ k: "esc", t: "clear", go: false }
					]
					TuiTxt {
						required property var modelData
						text: "[" + modelData.k + "] " + modelData.t
						role: "label"
						color: ma.containsMouse ? Theme.primary : Theme.surfaceVariantFg
						MouseArea {
							id: ma
							anchors.fill: parent
							hoverEnabled: true
							cursorShape: Qt.PointingHandCursor
							onClicked: parent.modelData.go ? root.submitted() : root.cleared()
						}
					}
				}
			}
		}
	}
}
