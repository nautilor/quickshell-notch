import QtQuick
import qs.config
import qs.services

// Small icon (+ optional label) button used by the full bar.
Rectangle {
	id: root

	// per-item config of the full bar; cfg.bg / cfg.fg override the idle colours
	property var cfg: ({})
	readonly property bool bgOff: !Settings.barPills || !!(cfg && cfg.bg)
	readonly property color fgIdle: { const c = BarLayout.role(cfg ? cfg.fg : "", fg); return bgOff && mouse.containsMouse ? Qt.alpha(c, Theme.hoverAlpha) : c; }
	readonly property color bgIdle: BarLayout.role(cfg ? cfg.bg : "", Settings.barPills ? Theme.surfaceContainerHigh : "transparent")
	property string icon
	property string label
	property color fg: Theme.surfaceVariantFg
	property bool active: false
	signal clicked

	// an icon starting with "/" or "file:" is an image file (png, svg, ...) instead of a Material symbol name
	readonly property bool isImage: icon.startsWith("/") || icon.startsWith("file:")
	// anything else that is not a Material symbol name is drawn as text (emoji, Nerd Font glyph, a letter, ...)
	readonly property bool isText: icon !== "" && !isImage && Glyphs.get(icon) === ""

	// per-item text style (see BarLayout.styleFields)
	readonly property bool bold: !!(cfg && cfg.bold)
	readonly property bool bracket: !!(cfg && cfg.bracket)

	implicitHeight: 32
	// no visible background: hug the content
	readonly property bool tight: !Settings.barPills && !(cfg && cfg.bg)
	implicitWidth: BarLayout.padOf(cfg) >= 0 ? row.implicitWidth + BarLayout.padOf(cfg) * 2 : Settings.barFlush ? row.implicitWidth : tight ? Math.max(22, row.implicitWidth + (label !== "" ? 10 : 4)) : Math.max(32, row.implicitWidth + (label !== "" ? 24 : 14))
	radius: mouse.pressed ? Theme.radiusInner : active ? Theme.r(12) : Theme.pillRadius(height)
	color: active ? Theme.primaryContainer : mouse.containsMouse && !bgOff ? Theme.surfaceContainerHighest : bgIdle
	Behavior on radius {
		SpringAnimation {
			spring: Theme.springBouncy
			damping: Theme.dampBouncy
			epsilon: 0.25
		}
	}
	Behavior on color {
		ColorAnimation {
			duration: Theme.durShort
		}
	}

	Row {
		id: row
		anchors.centerIn: parent
		spacing: root.bracket ? 4 : 6
		Txt {
			visible: root.bracket
			text: "["
			font.weight: root.bold ? Font.Bold : Font.DemiBold
			elide: Text.ElideNone
			color: root.active ? Theme.primaryContainerFg : root.fgIdle
			anchors.verticalCenter: parent.verticalCenter
		}
		Image {
			visible: root.isImage
			width: 18
			height: 18
			fillMode: Image.PreserveAspectFit
			asynchronous: true
			sourceSize: Qt.size(36, 36)
			source: root.isImage ? (root.icon.startsWith("/") ? "file://" + root.icon : root.icon) : ""
			anchors.verticalCenter: parent.verticalCenter
		}
		Icon {
			dropBesideLabel: false
			visible: root.icon !== "" && !root.isImage && !root.isText
			name: root.icon
			size: 18
			fill: root.active ? 1 : 0
			color: root.active ? Theme.primaryContainerFg : root.fgIdle
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			visible: root.isText
			text: root.icon
			font.family: Theme.iconFont
			font.pixelSize: 18
			elide: Text.ElideNone
			color: root.active ? Theme.primaryContainerFg : root.fgIdle
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			visible: root.label !== ""
			text: root.label
			role: "body"
			font.weight: root.bold ? Font.Bold : Font.DemiBold
			elide: Text.ElideNone
			color: root.active ? Theme.primaryContainerFg : root.fgIdle
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			visible: root.bracket
			text: "]"
			font.weight: root.bold ? Font.Bold : Font.DemiBold
			elide: Text.ElideNone
			color: root.active ? Theme.primaryContainerFg : root.fgIdle
			anchors.verticalCenter: parent.verticalCenter
		}
	}

	MouseArea {
		id: mouse
		anchors.fill: parent
		hoverEnabled: true
		cursorShape: Qt.PointingHandCursor
		onClicked: root.clicked()
	}
}
