import QtQuick
import qs.config
import qs.services
import qs.components

// Recording, caffeine, muted microphone and do-not-disturb indicators.
BarCapsule {
	id: root
	readonly property bool shown: Recorder.recording || Caffeine.active || Mic.muted || Settings.dnd
	visible: shown
	padding: 11

	Row {
	anchors.verticalCenter: parent.verticalCenter
	spacing: 8

	Icon {
		visible: Recorder.recording
		name: "fiber_manual_record"
		size: 18
		fill: 1
		color: root.fgOr(Theme.error)
		anchors.verticalCenter: parent.verticalCenter
	}
	Icon {
		visible: Caffeine.active
		name: "coffee"
		size: 18
		fill: 1
		color: root.fgOr(Theme.tertiary)
		anchors.verticalCenter: parent.verticalCenter
	}
	Icon {
		visible: Mic.muted
		name: "mic_off"
		size: 18
		fill: 1
		color: root.fgOr(Theme.error)
		anchors.verticalCenter: parent.verticalCenter
	}
	Icon {
		visible: Settings.dnd
		name: "notifications_off"
		size: 18
		fill: 1
		color: root.fgOr(Theme.surfaceVariantFg)
		anchors.verticalCenter: parent.verticalCenter
	}
}
}
