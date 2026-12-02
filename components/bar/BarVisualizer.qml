import QtQuick
import qs.services
import qs.components

Visualizer {
	property var cfg: ({})
	readonly property bool shown: Media.playing
	visible: shown
	active: Media.playing
}
