import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

// Falling snow over one screen, click-through.
PanelWindow {
	id: root

	required property var modelData
	screen: modelData

	anchors {
		left: true
		top: true
		right: true
		bottom: true
	}
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	mask: Region {}

	WlrLayershell.namespace: "notch-snow"
	WlrLayershell.layer: WlrLayer.Overlay

	Repeater {
		model: Settings.snowAmount

		Rectangle {
			id: flake

			readonly property real size: 2 + Math.random() * 4
			readonly property real startX: Math.random() * root.width
			readonly property real drift: (Math.random() - 0.5) * 80
			readonly property int fall: 7000 + Math.random() * 9000

			width: size
			height: size
			radius: size / 2
			color: "white"
			opacity: 0.4 + size / 6 * 0.5
			x: startX
			y: progress * root.height

			// first fall starts at a random height so flakes fill the screen at once
			readonly property real progress: Math.random()

			SequentialAnimation on y {
				NumberAnimation {
					from: flake.progress * root.height
					to: root.height
					duration: flake.fall * (1 - flake.progress)
				}
				SequentialAnimation {
					loops: Animation.Infinite
					NumberAnimation {
						from: -flake.size
						to: root.height
						duration: flake.fall
					}
				}
			}
			SequentialAnimation on x {
				loops: Animation.Infinite
				NumberAnimation {
					to: flake.startX + flake.drift
					duration: 2500 + Math.random() * 2000
					easing.type: Easing.InOutSine
				}
				NumberAnimation {
					to: flake.startX - flake.drift
					duration: 2500 + Math.random() * 2000
					easing.type: Easing.InOutSine
				}
			}
		}
	}
}
