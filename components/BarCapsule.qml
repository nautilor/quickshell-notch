import QtQuick
import qs.config
import qs.services

// Tonal pill that groups the content of one full-bar widget (end-4 style).
Rectangle {
	id: root

	default property alias content: holder.data
	// per-item config of the full bar; cfg.bg / cfg.fg override the colours
	property var cfg: ({})
	readonly property bool customBg: !!(cfg && cfg.bg)
	// without a visible background, hovering fades the foreground instead
	readonly property bool fgHover: hoverable && hovered && (!Settings.barPills || customBg)
	function fgOr(def) {
		const c = BarLayout.role(cfg ? cfg.fg : "", def);
		return fgHover ? Qt.alpha(c, Theme.hoverAlpha) : c;
	}
	property real padding: 12
	// per-item text style (see BarLayout.styleFields); items read bold in their own labels
	readonly property bool bold: !!(cfg && cfg.bold)
	readonly property bool bracket: !!(cfg && cfg.bracket)
	readonly property real edge: BarLayout.padOf(cfg) >= 0 ? BarLayout.padOf(cfg) : Settings.barFlush ? 0 : tight ? Math.round(padding * 0.4) : padding
	property bool hoverable: false
	property bool hovered: false
	property color fill: Theme.surfaceContainerHigh

	implicitHeight: 32
	// no visible background: hug the content
	readonly property bool tight: !Settings.barPills && !customBg
	implicitWidth: holder.childrenRect.width + edge * 2 + (bracket ? lb.implicitWidth + rb.implicitWidth : 0)
	radius: Theme.pillRadius(height)
	border.width: Settings.barPills && !customBg ? Theme.controlBorder : 0
	border.color: Theme.outlineVariant
	color: customBg ? BarLayout.role(cfg.bg, fill) : !Settings.barPills ? "transparent" : hoverable && hovered ? Theme.surfaceContainerHighest : fill
	Behavior on color {
		ColorAnimation {
			duration: Theme.durShort
		}
	}

	Txt {
		id: lb
		visible: root.bracket
		text: "["
		font.weight: root.bold ? Font.Bold : Font.DemiBold
		color: root.fgOr(Theme.surfaceVariantFg)
		elide: Text.ElideNone
		anchors.right: holder.left
		anchors.verticalCenter: parent.verticalCenter
	}
	Txt {
		id: rb
		visible: root.bracket
		text: "]"
		font.weight: root.bold ? Font.Bold : Font.DemiBold
		color: root.fgOr(Theme.surfaceVariantFg)
		elide: Text.ElideNone
		anchors.left: holder.right
		anchors.verticalCenter: parent.verticalCenter
	}

	Item {
		id: holder
		anchors.centerIn: parent
		width: childrenRect.width
		height: parent.height
	}
}
