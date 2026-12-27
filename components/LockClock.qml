import QtQuick
import Quickshell
import qs.config
import qs.components

// Lock screen clock. style: twotone | plain | stacked | small | analog
Item {
	id: root

	property string style: "twotone"
	property bool showDate: true

	width: loader.item ? loader.item.width : 0
	height: loader.item ? loader.item.height : 0

	// Google Sans Flex, rounded axis maxed (bundled, so it also works on the greeter)
	FontLoader {
		id: clockFont
		source: Qt.resolvedUrl("../fonts/GoogleSansFlex.ttf")
	}
	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}

	readonly property string hh: Qt.formatTime(clock.date, Settings.use24h ? "HH" : "h")
	readonly property string mm: Qt.formatTime(clock.date, "mm")
	// terminal look: the monospace font, no rounded variable axes, an ISO-style date
	readonly property bool tui: Theme.tuiUi
	readonly property bool mono: Settings.monoFont || tui
	readonly property string dateText: tui ? "$ date  # " + Qt.formatDate(clock.date, "yyyy-MM-dd ddd").toLowerCase() : mono ? Qt.formatDate(clock.date, "yyyy-MM-dd  dddd").toLowerCase() : Qt.formatDate(clock.date, "dddd, d MMMM")
	readonly property string family: mono ? Theme.monoFamily : clockFont.status === FontLoader.Ready ? clockFont.name : Theme.font
	function axes(w, rond) {
		return mono ? ({}) : ({ "wght": w, "ROND": rond, "wdth": 100, "opsz": 72 });
	}

	Loader {
		id: loader
		sourceComponent: root.style === "plain" ? plain : root.style === "stacked" ? stacked : root.style === "small" ? small : root.style === "analog" ? analog : twotone
	}

	// first hour digit and last minute digit share one colour, the other two digits (and the colon) the second
	Component {
		id: twotone
		Column {
			spacing: 4
			Row {
				id: timeRow
				anchors.horizontalCenter: parent.horizontalCenter
				readonly property var glyphs: {
					const out = [];
					for (let i = 0; i < root.hh.length; i++)
						out.push({ t: root.hh[i], c: (root.hh.length === 1 || i === 0) ? Theme.tertiaryContainerFg : Theme.primaryContainerFg });
					out.push({ t: ":", c: Theme.primaryContainerFg });
					out.push({ t: root.mm[0], c: Theme.primaryContainerFg });
					out.push({ t: root.mm[1], c: Theme.tertiaryContainerFg });
					return out;
				}
				Repeater {
					model: timeRow.glyphs
					Txt {
						required property var modelData
						text: modelData.t
						color: modelData.c
						elide: Text.ElideNone
						font.family: root.family
						font.pixelSize: root.mono ? 150 : 180
						font.variableAxes: root.axes(800, 100)
					}
				}
			}
			Txt {
				visible: root.showDate
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.dateText
				font.family: root.mono ? Theme.monoFamily : Theme.font
				font.pixelSize: 24
				color: Theme.primaryContainerFg
			}
		}
	}

	Component {
		id: plain
		Column {
			spacing: 0
			Txt {
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.hh + ":" + root.mm
				elide: Text.ElideNone
				font.family: root.family
				font.pixelSize: 150
				color: Theme.surfaceFg
				font.variableAxes: root.axes(300, 0)
			}
			Txt {
				visible: root.showDate
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.dateText
				font.pixelSize: 22
				color: Theme.surfaceVariantFg
			}
		}
	}

	Component {
		id: stacked
		Column {
			spacing: -30
			Txt {
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.hh
				elide: Text.ElideNone
				font.family: root.family
				font.pixelSize: root.mono ? 170 : 210
				color: Theme.primaryContainerFg
				font.variableAxes: root.axes(800, 100)
			}
			Txt {
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.mm
				elide: Text.ElideNone
				font.family: root.family
				font.pixelSize: root.mono ? 170 : 210
				color: Theme.tertiaryContainerFg
				font.variableAxes: root.axes(800, 100)
			}
			Item {
				visible: root.showDate
				anchors.horizontalCenter: parent.horizontalCenter
				width: 1
				height: 40
				Txt {
					anchors.centerIn: parent
					text: root.dateText
					font.pixelSize: 22
					color: Theme.surfaceVariantFg
				}
			}
		}
	}

	Component {
		id: small
		Column {
			spacing: 2
			Txt {
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.hh + ":" + root.mm
				elide: Text.ElideNone
				font.family: root.family
				font.pixelSize: 72
				color: Theme.primaryContainerFg
				font.variableAxes: root.axes(700, 100)
			}
			Txt {
				visible: root.showDate
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.dateText
				font.pixelSize: 18
				color: Theme.surfaceVariantFg
			}
		}
	}

	Component {
		id: analog
		Column {
			spacing: 14
			Rectangle {
				id: face
				width: 240
				height: 240
				radius: Settings.squareCorners ? 0 : 120
				color: root.tui ? "transparent" : Qt.alpha(Theme.surfaceContainer, 0.88)
				border.width: root.tui ? 1 : 0
				border.color: Theme.outline
				anchors.horizontalCenter: parent.horizontalCenter
				readonly property real hourAngle: ((clock.date.getHours() % 12) + clock.date.getMinutes() / 60) * 30
				readonly property real minuteAngle: clock.date.getMinutes() * 6
				Repeater {
					model: 12
					Rectangle {
						required property int index
						width: index % 3 === 0 ? 5 : 3
						height: index % 3 === 0 ? 16 : 10
						radius: Settings.squareCorners ? 0 : width / 2
						color: index % 3 === 0 ? Theme.primary : Theme.outline
						x: face.width / 2 - width / 2
						y: 12
						transform: Rotation {
							origin.x: width / 2
							origin.y: face.height / 2 - 12
							angle: index * 30
						}
					}
				}
				Rectangle {
					width: 10
					height: 64
					radius: Settings.squareCorners ? 0 : 5
					color: Theme.tertiaryContainerFg
					x: face.width / 2 - 5
					y: face.height / 2 - 64
					transformOrigin: Item.Bottom
					rotation: face.hourAngle
				}
				Rectangle {
					width: 7
					height: 94
					radius: Settings.squareCorners ? 0 : 3.5
					color: Theme.primaryContainerFg
					x: face.width / 2 - 3.5
					y: face.height / 2 - 94
					transformOrigin: Item.Bottom
					rotation: face.minuteAngle
				}
				Rectangle {
					width: 16
					height: 16
					radius: Settings.squareCorners ? 0 : 8
					color: Theme.primary
					anchors.centerIn: parent
				}
			}
			Txt {
				visible: root.showDate
				anchors.horizontalCenter: parent.horizontalCenter
				text: root.dateText
				font.pixelSize: 20
				color: Theme.primaryContainerFg
			}
		}
	}
}
