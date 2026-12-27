import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.components

// Now playing card (MPRIS).
Rectangle {
	id: root

	readonly property var player: Media.player

	radius: Theme.radiusLarge
	color: Theme.card
	border.width: Theme.cardBorder
	border.color: Theme.outline
	clip: true

	function fmt(sec) {
		const s = Math.max(0, Math.floor(sec));
		return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
	}

	Timer {
		interval: 500
		running: root.visible && Media.playing
		repeat: true
		onTriggered: root.player.positionChanged()
	}

	// empty state
	Column {
		visible: !root.player
		anchors.centerIn: parent
		spacing: 6
		Icon {
			name: "music_off"
			size: 40
			color: Theme.outline
			anchors.horizontalCenter: parent.horizontalCenter
		}
		Txt {
			text: "Nothing playing"
			color: Theme.surfaceVariantFg
			anchors.horizontalCenter: parent.horizontalCenter
		}
	}

	ColumnLayout {
		visible: root.player !== null
		anchors.fill: parent
		anchors.margins: 14
		spacing: 8

		RowLayout {
			spacing: 12
			Layout.fillWidth: true
			Layout.minimumWidth: 0
			Layout.preferredWidth: 0

			Item {
				id: art
				Layout.preferredWidth: 84
				Layout.preferredHeight: 84

				// expressive: art squares up while paused, rounds off while playing
				property real corner: Theme.r(Media.playing ? 30 : 18)
				Behavior on corner {
					SpringAnimation {
						spring: Theme.springSoft
						damping: Theme.dampSoft
						epsilon: 0.25
					}
				}

				Rectangle {
					anchors.fill: parent
					radius: art.corner
					color: Theme.secondaryContainer
					Icon {
						anchors.centerIn: parent
						name: "music_note"
						size: 34
						fill: 1
						color: Theme.secondaryContainerFg
					}
				}
				RoundedImage {
					anchors.fill: parent
					radius: art.corner
					source: root.player ? root.player.trackArtUrl : ""
					visible: status === Image.Ready
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				Layout.minimumWidth: 0
				Layout.preferredWidth: 0
				spacing: 2
				Txt {
					Layout.fillWidth: true
					Layout.minimumWidth: 0
					Layout.preferredWidth: 0
					text: root.player ? (root.player.trackTitle || "Unknown") : ""
					role: "title"
					font.weight: Font.Bold
				}
				Txt {
					Layout.fillWidth: true
					Layout.minimumWidth: 0
					Layout.preferredWidth: 0
					text: root.player ? root.player.trackArtist : ""
					color: Theme.surfaceVariantFg
				}
				Txt {
					Layout.fillWidth: true
					Layout.minimumWidth: 0
					Layout.preferredWidth: 0
					text: root.player ? root.player.identity : ""
					role: "label"
					color: Theme.outlineText
				}
			}
		}

		// progress
		Item {
			Layout.fillWidth: true
			Layout.minimumWidth: 0
			Layout.preferredWidth: 0
			Layout.preferredHeight: 24
			visible: root.player && root.player.lengthSupported

			WavySlider {
				id: seek
				anchors.fill: parent
				wavy: Media.playing
				interactive: root.player && root.player.canSeek
				value: root.player && root.player.length > 0 ? root.player.position / root.player.length : 0
				onMoved: v => root.player.position = root.player.length * v
			}
		}

		RowLayout {
			Layout.fillWidth: true
			Layout.minimumWidth: 0
			Layout.preferredWidth: 0
			spacing: 4
			Txt {
				text: root.player ? root.fmt(root.player.position) : ""
				role: "label"
				color: Theme.outlineText
			}
			Item {
				Layout.fillWidth: true
			}
			RowLayout {
				spacing: 2
				Btn {
					icon: "skip_previous"
					tooltip: "Previous track"
					position: "start"
					variant: 0
					iconSize: 26
					Layout.fillWidth: true
					Layout.preferredWidth: 44
					Layout.minimumWidth: 30
					Layout.maximumWidth: 44
					implicitHeight: 40
					enabled: root.player && root.player.canGoPrevious
					onClicked: root.player.previous()
				}
				Btn {
					icon: Media.playing ? "pause" : "play_arrow"
					variant: 1
					toggleable: true
					toggled: Media.playing
					toggledRadius: 14
					iconSize: 28
					Layout.fillWidth: true
					Layout.preferredWidth: 80
					Layout.minimumWidth: 52
					Layout.maximumWidth: 80
					implicitHeight: 52
					onClicked: root.player.togglePlaying()
				}
				Btn {
					icon: "skip_next"
					tooltip: "Next track"
					position: "end"
					variant: 0
					iconSize: 26
					Layout.fillWidth: true
					Layout.preferredWidth: 44
					Layout.minimumWidth: 30
					Layout.maximumWidth: 44
					implicitHeight: 40
					enabled: root.player && root.player.canGoNext
					onClicked: root.player.next()
				}
			}
			Item {
				Layout.fillWidth: true
			}
			Txt {
				text: root.player && root.player.lengthSupported ? root.fmt(root.player.length) : ""
				role: "label"
				color: Theme.outlineText
			}
		}
	}
}
