import QtQuick
import qs.config
import qs.services
import qs.components

// Lock screen music controls (any MPRIS player). style: card | compact
Item {
	id: root

	property string style: "card"
	readonly property var player: Media.player

	readonly property bool tui: Theme.tuiUi

	width: tui ? 360 : style === "compact" ? 360 : 400
	height: tui ? 112 : style === "compact" ? 72 : 210

	MediaCard {
		visible: root.style !== "compact" && !root.tui
		anchors.fill: parent
		color: Qt.alpha(Theme.surfaceContainer, 0.88)
	}

	Rectangle {
		visible: root.style === "compact" && !root.tui
		anchors.fill: parent
		radius: Theme.pillRadius(height)
		color: Qt.alpha(Theme.surfaceContainer, 0.88)

		Rectangle {
			id: art
			width: 52
			height: 52
			radius: Media.playing ? Theme.r(26) : Theme.r(14)
			anchors.left: parent.left
			anchors.leftMargin: 10
			anchors.verticalCenter: parent.verticalCenter
			color: Theme.secondaryContainer
			clip: true
			Behavior on radius {
				NumberAnimation { duration: Theme.durShort }
			}
			Icon {
				anchors.centerIn: parent
				name: root.player ? "music_note" : "music_off"
				size: 24
				fill: 1
				color: Theme.secondaryContainerFg
			}
			RoundedImage {
				anchors.fill: parent
				radius: art.radius
				source: root.player ? root.player.trackArtUrl : ""
				visible: status === Image.Ready
			}
		}
		Column {
			anchors.left: art.right
			anchors.leftMargin: 12
			anchors.right: ctl.left
			anchors.rightMargin: 8
			anchors.verticalCenter: parent.verticalCenter
			Txt {
				width: parent.width
				text: root.player ? (root.player.trackTitle || "Unknown") : "Nothing playing"
				font.weight: Font.Medium
			}
			Txt {
				width: parent.width
				visible: text !== ""
				text: root.player ? root.player.trackArtist : ""
				role: "label"
				color: Theme.surfaceVariantFg
			}
		}
		Row {
			id: ctl
			anchors.right: parent.right
			anchors.rightMargin: 10
			anchors.verticalCenter: parent.verticalCenter
			spacing: 2
			Btn {
				icon: "skip_previous"
				variant: 2
				iconSize: 24
				implicitWidth: 40
				implicitHeight: 40
				enabled: root.player && root.player.canGoPrevious
				onClicked: root.player.previous()
			}
			Btn {
				icon: Media.playing ? "pause" : "play_arrow"
				variant: 1
				iconSize: 26
				implicitWidth: 48
				implicitHeight: 48
				enabled: root.player !== null
				onClicked: root.player.togglePlaying()
			}
			Btn {
				icon: "skip_next"
				variant: 2
				iconSize: 24
				implicitWidth: 40
				implicitHeight: 40
				enabled: root.player && root.player.canGoNext
				onClicked: root.player.next()
			}
		}
	}

	TuiBox {
		visible: root.tui
		anchors.fill: parent
		title: "now playing"
		Column {
			width: parent.width
			spacing: 4
			TuiTxt {
				width: parent.width
				elide: Text.ElideRight
				text: root.player ? (root.player.trackTitle || "unknown") : "nothing playing"
				color: Theme.primary
			}
			TuiTxt {
				width: parent.width
				elide: Text.ElideRight
				visible: text !== ""
				text: root.player ? root.player.trackArtist : ""
				role: "label"
				color: Theme.surfaceVariantFg
			}
			Row {
				spacing: 16
				Repeater {
					model: [
						{ t: "<<", go: () => root.player.previous(), ok: () => root.player && root.player.canGoPrevious },
						{ t: Media.playing ? "||" : ">", go: () => root.player.togglePlaying(), ok: () => root.player !== null },
						{ t: ">>", go: () => root.player.next(), ok: () => root.player && root.player.canGoNext }
					]
					TuiTxt {
						required property var modelData
						text: "[" + modelData.t + "]"
						opacity: modelData.ok() ? 1 : 0.38
						color: cm.containsMouse && modelData.ok() ? Theme.primary : Theme.surfaceVariantFg
						MouseArea {
							id: cm
							anchors.fill: parent
							hoverEnabled: true
							enabled: parent.modelData.ok()
							cursorShape: Qt.PointingHandCursor
							onClicked: parent.modelData.go()
						}
					}
				}
			}
		}
	}
}
