import QtQuick
import qs.config
import qs.services
import qs.components

// One element of the lock screen, centred on a grid point. While the scene is being edited it can be
// dragged and snaps to the grid.
Item {
	id: slot

	required property var scene
	required property string slotId
	required property var cfg
	// fixed content (password element) or a delegate that is only created while the element is shown
	default property alias content: holder.data
	property Component delegate

	readonly property real sc: Math.max(0.3, cfg.scale) * scene.fit
	readonly property bool selected: scene.editing && scene.selected === slotId

	visible: slotId === "auth" || cfg.on === true
	width: holder.width * sc
	height: holder.height * sc
	x: scene.cellW * cfg.x - width / 2
	y: scene.cellH * cfg.y - height / 2
	z: selected ? 10 : 1

	Behavior on x {
		enabled: slot.scene.editing
		NumberAnimation { duration: 90; easing.type: Easing.OutCubic }
	}
	Behavior on y {
		enabled: slot.scene.editing
		NumberAnimation { duration: 90; easing.type: Easing.OutCubic }
	}

	Item {
		id: holder
		width: childrenRect.width
		height: childrenRect.height
		anchors.centerIn: parent
		scale: slot.sc
		enabled: !slot.scene.editing

		Loader {
			active: slot.visible && slot.delegate !== null
			sourceComponent: slot.delegate
		}
	}

	// edit chrome
	Rectangle {
		visible: slot.scene.editing
		anchors.fill: parent
		anchors.margins: -6 * slot.scene.handleScale
		radius: Settings.squareCorners ? 0 : 16 * slot.scene.handleScale
		color: slot.selected ? Qt.alpha(Theme.primary, 0.12) : "transparent"
		border.width: (slot.selected ? 3 : 2) * slot.scene.handleScale
		border.color: slot.selected ? Theme.primary : Theme.outline
	}

	MouseArea {
		visible: slot.scene.editing
		enabled: slot.scene.editing
		anchors.fill: parent
		anchors.margins: -6 * slot.scene.handleScale
		cursorShape: Qt.SizeAllCursor
		preventStealing: true
		property point off

		onPressed: m => {
			slot.scene.picked(slot.slotId);
			const p = mapToItem(slot.scene, m.x, m.y);
			off = Qt.point(p.x - slot.scene.cellW * slot.cfg.x, p.y - slot.scene.cellH * slot.cfg.y);
		}
		onPositionChanged: m => {
			if (!pressed)
				return;
			const p = mapToItem(slot.scene, m.x, m.y);
			slot.scene.moveTo(slot.slotId, p.x - off.x, p.y - off.y, slot.width, slot.height);
		}
	}
}
