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

	// flakes are placed relative to the window, which has no size yet when it first appears
	Repeater {
		model: root.width > 0 && root.height > 0 ? Settings.snowAmount : 0

		Rectangle {
			id: flake

			readonly property real size: 2 + Math.random() * 4
			readonly property real baseX: Math.random()
			readonly property real drift: (Math.random() - 0.5) * 80
			readonly property int fall: 7000 + Math.random() * 9000
			// fall progress 0..1; starts at a random height so flakes fill the screen at once
			property real t: Math.random()
			property real sway: 0

			width: size
			height: size
			radius: size / 2
			color: "white"
			opacity: 0.4 + size / 6 * 0.5
			x: baseX * root.width + sway
			y: t * (root.height + size) - size

			SequentialAnimation on t {
				NumberAnimation {
					to: 1
					duration: flake.fall * (1 - flake.t)
				}
				SequentialAnimation {
					loops: Animation.Infinite
					NumberAnimation {
						from: 0
						to: 1
						duration: flake.fall
					}
				}
			}
			SequentialAnimation on sway {
				loops: Animation.Infinite
				NumberAnimation {
					to: flake.drift
					duration: 2500 + Math.random() * 2000
					easing.type: Easing.InOutSine
				}
				NumberAnimation {
					to: -flake.drift
					duration: 2500 + Math.random() * 2000
					easing.type: Easing.InOutSine
				}
			}
		}
	}
}
