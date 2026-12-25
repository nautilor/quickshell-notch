import QtQuick
import qs.config
import qs.services
import qs.components

Visualizer {
	property var cfg: ({})
	readonly property bool shown: Media.playing
	visible: shown
	color: BarLayout.role(cfg.fg ?? "", Theme.primary)
	active: Media.playing
}
