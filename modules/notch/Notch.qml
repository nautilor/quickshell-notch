import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services
import qs.components

PanelWindow {
	id: win

	required property var modelData
	screen: modelData

	// the shared open state only applies to the screen it was opened on
	readonly property bool isOpen: NotchCtl.open && (NotchCtl.screen === "" || NotchCtl.screen === screen.name)

	// where the notch is attached: "edge:align". The idle notch and the Home tab use the notch placement,
	// tabs opened with their shortcut and the notification popup can use their own.
	readonly property string wanted: mode === "open" ? Settings.placementFor(NotchCtl.openedAs) : mode === "notif" ? Settings.placementFor("popup") : Settings.placementFor("")
	// the placement actually in use; when `wanted` changes the notch first shrinks away where it is,
	// then re-attaches at the new place and grows from there, so it never seems to travel across the screen
	property string applied: Settings.placementFor("")
	property bool moving: false
	readonly property string edge: applied.split(":")[0]
	readonly property string align: applied.split(":")[1] ?? "center"
	onWantedChanged: {
		if (wanted === applied && !moving)
			return;
		moving = true;
		moveTimer.restart();
	}
	Timer {
		id: moveTimer
		interval: 170
		onTriggered: {
			win.applied = win.wanted;
			win.moving = false;
		}
	}
	readonly property bool vertical: edge === "left" || edge === "right"
	// "start" / "end" put the notch in a corner, attached to both of its screen edges
	readonly property bool corner: align !== "center"
	readonly property bool cornerRight: edge === "right" || (!vertical && align === "end")
	readonly property bool cornerBottom: edge === "bottom" || (vertical && align === "end")
	// full-bar mode: the bar is always there, popups (home, launcher, OSD, notifications) hang below it
	readonly property bool fullBar: Settings.fullBar
	// idle in full-bar mode: the notch itself is not shown, only the bar
	readonly property bool barIdle: fullBar && mode === "idle"
	// the bar stays on the idle placement's edge; popups follow their own placement settings and
	// are pushed below the bar only when they hang from the same edge
	readonly property string barEdge: Settings.placementFor("").split(":")[0]
	readonly property bool barVertical: barEdge === "left" || barEdge === "right"
	readonly property real barOff: fullBar && edge === barEdge ? Settings.barHeight : 0
	readonly property bool barShown: fullBar && !hidden
	onBarShownChanged: NotchCtl.setBar(screen.name, barShown)
	Component.onCompleted: NotchCtl.setBar(screen.name, barShown)

	// the window covers the whole screen (the mask keeps it click-through) so moving the notch
	// is only a change of position inside it, never a re-anchoring of the layer surface
	anchors.top: true
	anchors.bottom: true
	anchors.left: true
	anchors.right: true
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	mask: Region {
		item: hit
		Region {
			item: barHit
		}
		Region {
			item: outside
		}
	}

	WlrLayershell.namespace: "notch"
	// idle full bar sits on the Top layer like the dock, so true fullscreen windows cover it;
	// anything else (popups, open notch, idle notch) stays on Overlay
	WlrLayershell.layer: barIdle ? WlrLayer.Top : WlrLayer.Overlay
	WlrLayershell.keyboardFocus: isOpen ? (NotchCtl.keyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand) : WlrKeyboardFocus.None

	// ---- state ----
	readonly property string mode: isOpen ? "open" : (Notifs.peek ? "notif" : (Hud.active ? "hud" : "idle"))
	readonly property var sizes: ({
			"home": HomeStyles.isGrid ? [HomeLayout.gridW + 76, HomeLayout.gridH + 76] : [HomeStyles.current.w, HomeStyles.current.h],
			"apps": [640, 410],
			"clipboard": [700, 430],
			"calendar": [920, 580],
			"notifications": [660, 400],
			"power": [600, 260],
			"settings": [820, 560]
		})
	readonly property var openSize: sizes[NotchCtl.tab] ?? sizes.home

	// size of the content area (inside the ears)
	readonly property real contentW: {
		switch (mode) {
		case "open":
			// never narrower than the header needs (the tab bar grows with the selected tab)
			return Math.max(openSize[0] - 2 * topR, openView.implicitWidth + 16);
		case "notif":
			return peek.implicitWidth + 12;
		case "hud":
			return Math.max(hudView.implicitWidth + 16, 250 - 2 * topR);
		default:
			if (barIdle)
				return 0;
			return vertical ? closedView.implicitHeight : closedView.implicitWidth;
		}
	}
	readonly property real contentH: {
		switch (mode) {
		case "open":
			// without the header the tab needs less height
			return openSize[1] - (NotchCtl.clean ? 40 : 0);
		case "notif":
			return peek.implicitHeight + 8;
		case "hud":
			return hudView.implicitHeight;
		default:
			if (barIdle)
				return 0;
			return vertical ? closedView.implicitWidth : closedView.implicitHeight;
		}
	}
	// the ears sit at both ends of the edge the notch hangs from; in a corner there is one on each attached edge
	readonly property real targetW: moving ? (vertical ? 4 : 80) : corner ? contentW + topR : vertical ? contentW : contentW + 2 * topR
	readonly property real targetH: moving ? (vertical ? 80 : 4) : corner ? contentH + topR : vertical ? contentH + 2 * topR : contentH
	readonly property real topR: moving || barIdle ? 0 : Theme.r(mode === "open" ? 24 : mode === "idle" ? 8 : 16)
	readonly property real botR: moving || barIdle ? 0 : Theme.r(mode === "open" ? 34 : mode === "idle" ? 14 : 26)

	// position along the edge for an item of the given size; in a corner it also clears a bar on the other edge
	function alongX(w) {
		return align === "start" ? (fullBar && barEdge === "left" ? Settings.barHeight : 0) : align === "end" ? width - w - (fullBar && barEdge === "right" ? Settings.barHeight : 0) : (width - w) / 2;
	}
	function alongY(h) {
		return align === "start" ? (fullBar && barEdge === "top" ? Settings.barHeight : 0) : align === "end" ? height - h - (fullBar && barEdge === "bottom" ? Settings.barHeight : 0) : (height - h) / 2;
	}

	// ---- open/close by hover ----
	Timer {
		id: openTimer
		interval: 140
		onTriggered: if (hover.hovered && Settings.hoverOpen && !win.isOpen && win.mode !== "notif") {
			NotchCtl.screen = win.screen.name;
			NotchCtl.openedAs = "";
			if (Settings.homeOnHover)
				NotchCtl.tab = "home";
			NotchCtl.open = true;
		}
	}
	Timer {
		id: closeTimer
		interval: 380
		onTriggered: if (!hover.hovered && win.isOpen && !NotchCtl.sticky)
			NotchCtl.open = false
	}

	// ---- autohide: slide the idle notch off the top edge, leaving a thin hover strip ----
	property bool hidden: false
	readonly property bool wantHidden: Settings.autohide && mode === "idle" && !hover.hovered
	onWantHiddenChanged: {
		if (wantHidden)
			hideTimer.restart();
		else
			hidden = false;
	}
	Timer {
		id: hideTimer
		interval: 900
		onTriggered: win.hidden = win.wantHidden
	}

	// input mask: the popup shape plus a small forgiving margin (just a strip while hidden)
	Item {
		id: hit
		visible: !win.barIdle
		width: win.barIdle ? 0 : win.vertical ? (win.hidden ? 6 : stage.width + 8) : stage.width + 20
		height: win.barIdle ? 0 : win.vertical ? stage.height + 20 : (win.hidden ? 6 : stage.height + 8)
		x: win.edge === "left" ? win.barOff : win.edge === "right" ? win.width - width - win.barOff : win.alongX(width)
		y: win.edge === "top" ? win.barOff : win.edge === "bottom" ? win.height - height - win.barOff : win.alongY(height)
	}
	// input mask of the full bar
	Item {
		id: barHit
		width: !win.fullBar ? 0 : win.barVertical ? (win.hidden ? 6 : Settings.barHeight) : win.width
		height: !win.fullBar ? 0 : win.barVertical ? win.height : (win.hidden ? 6 : Settings.barHeight)
		x: win.barEdge === "right" ? win.width - width : 0
		y: win.barEdge === "bottom" ? win.height - height : 0
	}

	// click-outside dismissal; armed shortly after opening so the initial focus change does not trigger it
	property bool grabArmed: false
	Timer {
		id: armTimer
		interval: 400
		onTriggered: win.grabArmed = true
	}
	Connections {
		target: NotchCtl
		function onOpenChanged() {
			win.grabArmed = false;
			if (win.isOpen)
				armTimer.restart();
		}
	}
	readonly property bool dismissable: grabArmed && isOpen && NotchCtl.sticky
	LazyLoader {
		active: Compositor.isHyprland

		HyprlandFocusGrab {
			windows: [win]
			active: win.dismissable
			onCleared: NotchCtl.close()
		}
	}
	// other compositors have no focus grab: while open, the whole screen takes input and a click outside closes
	Item {
		id: outside
		width: !Compositor.isHyprland && win.dismissable ? win.width : 0
		height: width > 0 ? win.height : 0

		MouseArea {
			anchors.fill: parent
			acceptedButtons: Qt.AllButtons
			onClicked: NotchCtl.close()
		}
	}

	FocusScope {
		anchors.fill: parent
		focus: true
		Keys.onEscapePressed: NotchCtl.close()

		// on the root of the scene so hover stays true over child items with their own mouse areas
		HoverHandler {
			id: hover
			onHoveredChanged: {
				if (hovered)
					openTimer.restart();
				else
					closeTimer.restart();
			}
		}

		// full bar: always present in full-bar mode, popups hang below it
		Item {
			id: barStage
			readonly property real thick: Settings.barHeight
			property real slide: win.hidden ? 4 - thick : 0
			visible: win.fullBar
			width: win.barVertical ? thick : win.width
			height: win.barVertical ? win.height : thick
			x: win.barEdge === "left" ? slide : win.barEdge === "right" ? win.width - width - slide : 0
			y: win.barEdge === "top" ? slide : win.barEdge === "bottom" ? win.height - height - slide : 0
			opacity: 1
			Behavior on opacity {
				NumberAnimation {
					duration: Theme.durMicro
				}
			}
			Behavior on slide {
				SpringAnimation {
					spring: Theme.springSoft
					damping: Theme.dampSoft
					epsilon: 0.5
				}
			}

			Rectangle {
				anchors.fill: parent
				color: Theme.notch
			}
			// terminal look: a 1px rule along the inner edge of the bar
			Rectangle {
				visible: Settings.tuiBar
				color: Theme.outlineVariant
				readonly property real w: 1
				width: win.barVertical ? w : parent.width
				height: win.barVertical ? parent.height : w
				x: win.barEdge === "left" ? parent.width - w : 0
				y: win.barEdge === "top" ? parent.height - w : 0
			}

			BarContent {
				anchors.centerIn: parent
				width: (win.barVertical ? barStage.height : barStage.width) - (Settings.barFlush ? 0 : 32)
				height: barStage.thick
				rotation: win.barEdge === "left" ? -90 : win.barEdge === "right" ? 90 : 0
			}

			// clicking an empty part of the bar opens the notch explicitly
			MouseArea {
				anchors.fill: parent
				enabled: win.mode === "idle"
				z: -1
				onClicked: {
					if (Settings.homeOnHover)
						NotchCtl.tab = "home";
					NotchCtl.show(undefined, win.screen.name);
				}
			}
		}

		Item {
			id: stage
			// how far the notch is pushed off its edge while autohidden
			property real slide: win.hidden ? 4 - (win.vertical ? width : height) + (win.corner ? tr : 0) : 0
			x: win.edge === "left" ? slide + win.barOff : win.edge === "right" ? win.width - width - slide - win.barOff : win.alongX(width)
			y: win.edge === "top" ? slide + win.barOff : win.edge === "bottom" ? win.height - height - slide - win.barOff : win.alongY(height)
			width: win.targetW
			height: win.targetH
			opacity: win.moving || win.barIdle ? 0 : 1
			Behavior on opacity {
				NumberAnimation {
					duration: Theme.durMicro
				}
			}

			Behavior on slide {
				SpringAnimation {
					spring: Theme.springSoft
					damping: Theme.dampSoft
					epsilon: 0.5
				}
			}

			Behavior on width {
				SpringAnimation {
					spring: Theme.springBouncy
					damping: Theme.dampBouncy
					epsilon: 0.5
				}
			}
			Behavior on height {
				SpringAnimation {
					spring: Theme.springBouncy
					damping: Theme.dampBouncy
					epsilon: 0.5
				}
			}

			property real tr: win.topR
			property real br: win.botR
			Behavior on tr {
				NumberAnimation {
					duration: Theme.durMedium
					easing.type: Easing.BezierSpline
					easing.bezierCurve: Theme.emphasized
				}
			}
			Behavior on br {
				NumberAnimation {
					duration: Theme.durMedium
					easing.type: Easing.BezierSpline
					easing.bezierCurve: Theme.emphasized
				}
			}

			// notch silhouette: concave ears where it meets the screen edge, rounded far corners.
			// Drawn as a top notch (or a top-left corner notch) in a (lw x lh) frame, then mapped onto the chosen edge.
			Shape {
				id: silhouette
				readonly property real lw: win.vertical ? stage.height : stage.width
				readonly property real lh: win.vertical ? stage.width : stage.height
				// depth of the body; in a corner the ear on the side edge reaches past it
				readonly property real depth: win.corner ? lh - stage.tr : lh
				// the end corner is the start corner mirrored along the edge
				readonly property matrix4x4 mirror: win.align === "end" ? Qt.matrix4x4(-1, 0, 0, lw, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) : Qt.matrix4x4()
				readonly property matrix4x4 onEdge: win.edge === "bottom" ? Qt.matrix4x4(1, 0, 0, 0, 0, -1, 0, lh, 0, 0, 1, 0, 0, 0, 0, 1) : win.edge === "left" ? Qt.matrix4x4(0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) : win.edge === "right" ? Qt.matrix4x4(0, -1, 0, lh, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) : Qt.matrix4x4()
				width: lw
				height: lh
				transformOrigin: Item.TopLeft
				transform: Matrix4x4 {
					matrix: silhouette.onEdge.times(silhouette.mirror)
				}
				preferredRendererType: Shape.CurveRenderer

				ShapePath {
					fillColor: Theme.notch
					strokeWidth: -1
					startX: 0
					startY: 0

					PathLine {
						x: 0
						y: win.corner ? silhouette.lh : 0
					}
					PathArc {
						x: stage.tr
						y: win.corner ? silhouette.depth : stage.tr
						radiusX: stage.tr
						radiusY: stage.tr
						direction: PathArc.Clockwise
					}
					PathLine {
						x: stage.tr
						y: win.corner ? silhouette.depth : silhouette.depth - stage.br
					}
					PathArc {
						x: win.corner ? stage.tr : stage.tr + stage.br
						y: silhouette.depth
						radiusX: win.corner ? 0 : stage.br
						radiusY: win.corner ? 0 : stage.br
						direction: PathArc.Counterclockwise
					}
					PathLine {
						x: silhouette.lw - stage.tr - stage.br
						y: silhouette.depth
					}
					PathArc {
						x: silhouette.lw - stage.tr
						y: silhouette.depth - stage.br
						radiusX: stage.br
						radiusY: stage.br
						direction: PathArc.Counterclockwise
					}
					PathLine {
						x: silhouette.lw - stage.tr
						y: stage.tr
					}
					PathArc {
						x: silhouette.lw
						y: 0
						radiusX: stage.tr
						radiusY: stage.tr
						direction: PathArc.Clockwise
					}
					PathLine {
						x: 0
						y: 0
					}
				}
			}

			// swallow clicks on empty parts of the open notch
			MouseArea {
				anchors.fill: parent
				enabled: outside.width > 0
				acceptedButtons: Qt.AllButtons
				z: -1
			}

			// content area (inside the ears)
			Item {
				id: content
				x: win.corner ? (win.cornerRight ? stage.tr : 0) : win.vertical ? 0 : stage.tr
				y: win.corner ? (win.cornerBottom ? stage.tr : 0) : win.vertical ? stage.tr : 0
				width: win.corner ? stage.width - stage.tr : win.vertical ? stage.width : stage.width - 2 * stage.tr
				height: win.corner ? stage.height - stage.tr : win.vertical ? stage.height - 2 * stage.tr : stage.height
				clip: true

				ClosedContent {
					id: closedView
					// on a side edge the idle pill is rotated to run along the edge
					anchors.centerIn: parent
					width: (win.vertical ? content.height : content.width) - 20
					height: win.vertical ? content.width : content.height
					rotation: win.edge === "left" ? -90 : win.edge === "right" ? 90 : 0
					opacity: win.mode === "idle" && !win.fullBar ? 1 : 0
					visible: opacity > 0.01
					Behavior on opacity {
						NumberAnimation {
							duration: Theme.durShort
						}
					}
				}

				HudContent {
					id: hudView
					anchors.fill: parent
					opacity: win.mode === "hud" ? 1 : 0
					visible: opacity > 0.01
					Behavior on opacity {
						NumberAnimation {
							duration: Theme.durShort
						}
					}
				}

				PeekContent {
					id: peek
					anchors.fill: parent
					anchors.leftMargin: 8
					anchors.rightMargin: 8
					opacity: win.mode === "notif" ? 1 : 0
					visible: opacity > 0.01
					Behavior on opacity {
						NumberAnimation {
							duration: Theme.durShort
						}
					}
				}

				OpenContent {
					id: openView
					anchors.fill: parent
					anchors.leftMargin: 8
					anchors.rightMargin: 8
					opacity: win.mode === "open" ? 1 : 0
					visible: opacity > 0.01
					active: visible
					Behavior on opacity {
						NumberAnimation {
							duration: win.mode === "open" ? Theme.durMedium : Theme.durShort
						}
					}
				}
			}

			// clicking the idle notch opens it explicitly
			MouseArea {
				anchors.fill: parent
				enabled: win.mode !== "open" && win.mode !== "notif" && !win.fullBar
				onClicked: {
					if (Settings.homeOnHover)
						NotchCtl.tab = "home";
					NotchCtl.show(undefined, win.screen.name);
				}
				z: -1
			}
		}
	}
}
