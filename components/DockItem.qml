import QtQuick
import QtQuick.Effects
import Quickshell
import qs.config
import qs.services

// One dock slot: app icon (with running dot), separator, "add" button or trash.
Item {
	id: root

	required property var info
	property real size: 44
	property bool vertical: false
	property string edge: "bottom"
	// pointer position along the dock axis (in the parent's coordinates), -1 when not hovering
	property real mouseAxis: -1
	property bool menuOpen: false

	readonly property real cell: size + 14
	readonly property string iconStyle: Settings.dockIconStyle
	readonly property bool styled: iconStyle !== "default" && (info.type === "app" || info.type === "folder")
	// icon tile: any style other than "default" needs one, and so does any shape other than "original"
	readonly property string shape: Settings.dockIconShape
	readonly property bool shaped: (info.type === "app" || info.type === "folder") && (styled || shape !== "original")
	// artwork inset per side (fraction of the icon size): round shapes cut the corners of a square icon,
	// so they need more room than the squircle
	readonly property real inset: shape === "circle" ? 0.2 : shape === "cookie" ? 0.2 : shape === "clover" ? 0.23 : 0.14
	readonly property bool running: info.type === "app" && info.windows.length > 0
	readonly property color tintColor: {
		const t = Settings.dockIconTint;
		if (t === "custom")
			return Qt.color(Settings.dockIconColor).valid ? Settings.dockIconColor : Theme.primary;
		if (t === "wallpaper")
			return Wallpaper.palette ? Wallpaper.palette.primary : Theme.primary;
		return t === "tertiary" ? Theme.tertiary : t === "secondary" ? Theme.secondaryContainerFg : Theme.primary;
	}
	// text tag instead of the icon: first letters of the name, or the initials of a multi-word name
	readonly property bool textMode: Settings.dockTextIcons && (info.type === "app" || info.type === "folder")
	readonly property string tag: {
		const n = Settings.dockTextLength;
		const words = (info.name || "").split(/[\s\-_.]+/).map(w => w.replace(/[^A-Za-z0-9]/g, "")).filter(w => w !== "");
		if (words.length === 0)
			return "?";
		const rest = words.slice(1, n).map(w => w[0]).join("");
		return (words[0].slice(0, Math.max(1, n - rest.length)) + rest).toUpperCase();
	}
	readonly property real along: info.type === "sep" ? 14 : info.type === "widget" ? info.cells * cell - 6 : cell
	readonly property real center: (vertical ? y : x) + along / 2
	readonly property real bump: dragging ? 0.6 : mouseAxis < 0 || info.type === "sep" || info.type === "widget" ? 0 : Math.max(0, 1 - Math.abs(mouseAxis - center) / (cell * 2.2))
	readonly property real zoom: 1 + 0.45 * bump
	readonly property bool hovered: area.containsMouse
	readonly property string label: info.type === "app" ? info.name : info.type === "folder" ? info.name : info.type === "add" ? "Add app" : info.type === "trash" ? (Dock.trashCount > 0 ? "Trash (" + Dock.trashCount + ")" : "Trash") : ""

	// pinned apps can be dragged along the dock; the parent decides the new slot from the final offset
	property real dragOffset: 0
	property bool dragging: false
	property bool moved: false
	// slide out of the way (in px along the axis) while another icon is dragged past
	property real shift: 0
	Behavior on shift {
		NumberAnimation {
			duration: Theme.durShort
			easing.type: Easing.OutCubic
		}
	}

	signal clicked
	signal dragMoved(real offset)
	signal dragReleased(real offset)
	signal middleClicked
	signal menuRequested
	signal filesDropped(var paths)

	width: vertical ? cell : along
	height: vertical ? along : cell
	z: dragging ? 20 : hovered ? 10 : 0
	transform: Translate {
		x: root.vertical ? 0 : root.dragOffset + root.shift
		y: root.vertical ? root.dragOffset + root.shift : 0
	}

	// separator
	Rectangle {
		visible: root.info.type === "sep"
		anchors.centerIn: parent
		width: root.vertical ? root.cell * 0.6 : 2
		height: root.vertical ? 2 : root.cell * 0.6
		radius: 1
		color: Theme.outlineVariant
	}

	// dock widget (media, clock, ...): sits above the mouse area, so its own controls get the clicks while the
	// rest of the tile still drags / opens the context menu through the area underneath
	Loader {
		id: widgetLoader
		z: 1
		active: root.info.type === "widget"
		anchors.centerIn: parent
		width: root.width - 8
		height: root.cell - 6
		source: root.info.type === "widget" ? root.info.source : ""
		onLoaded: item.cfg = root.info.cfg
	}

	// icon; grows towards the inside of the screen
	Item {
		id: icon
		visible: root.info.type !== "sep" && root.info.type !== "widget"
		anchors.centerIn: parent
		width: root.size
		height: root.size
		scale: root.zoom
		transformOrigin: root.edge === "top" ? Item.Top : root.edge === "bottom" ? Item.Bottom : root.edge === "left" ? Item.Left : Item.Right
		Behavior on scale {
			NumberAnimation {
				duration: Theme.durMicro
			}
		}

		// recoloured icons (Tahoe-style): a tile behind the artwork, which is desaturated and tinted
		// the tile accentuates its own shape while the app is running or pressed
		ShapeTile {
			visible: root.shaped && !root.textMode
			anchors.fill: parent
			kind: root.shape === "original" ? "squircle" : root.shape
			morph: root.running || area.pressed ? 1 : 0
			fillColor: root.iconStyle === "clear" ? Theme.glassFill : root.iconStyle === "default" ? Theme.surfaceContainerHigh : Qt.darker(Theme.surfaceContainerHigh, 1.25)
			strokeColor: Theme.glassStroke
			strokeWidth: root.iconStyle === "clear" ? 1 : 0
		}
		// text tag mode: a boxed tag coloured like the icon
		Rectangle {
			visible: root.textMode
			anchors.fill: parent
			anchors.margins: 1
			radius: Theme.r(8)
			color: Qt.alpha(tagColor, 0.12)
			border.width: 1
			border.color: Qt.alpha(tagColor, root.running ? 0.9 : 0.5)
			readonly property color tagColor: sampler.item ? sampler.item.dominant : Theme.primary
			Txt {
				anchors.centerIn: parent
				width: parent.width - 4
				horizontalAlignment: Text.AlignHCenter
				text: root.tag
				color: parent.tagColor
				font.family: Theme.monoFamily
				font.weight: Font.Bold
				font.pixelSize: Math.round(root.size * (Settings.dockTextLength > 3 ? 0.3 : 0.36))
				elide: Text.ElideNone
			}
		}
		// samples the icon into 16x16 pixels and finds its prevalent colour
		Loader {
			id: sampler
			active: root.textMode
			sourceComponent: Canvas {
				id: cv
				width: 16
				height: 16
				opacity: 0
				renderTarget: Canvas.Image
				property color dominant: Theme.primary
				readonly property string src: {
					const u = Dock.iconSource(root.info.key, root.info.icon);
					return u.startsWith("/") ? "file://" + u : u;
				}
				function load() {
					if (src !== "")
						loadImage(src);
				}
				Component.onCompleted: load()
				onSrcChanged: load()
				onImageLoaded: requestPaint()
				onPaint: {
					if (!isImageLoaded(src))
						return;
					const ctx = getContext("2d");
					ctx.clearRect(0, 0, 16, 16);
					ctx.drawImage(src, 0, 0, 16, 16);
					const d = ctx.getImageData(0, 0, 16, 16).data;
					const B = 12;
					const w = new Array(B).fill(0), R = new Array(B).fill(0), G = new Array(B).fill(0), Bl = new Array(B).fill(0);
					let total = 0, nr = 0, ng = 0, nb = 0, nw = 0;
					for (let i = 0; i < d.length; i += 4) {
						const a = d[i + 3] / 255;
						if (a < 0.2)
							continue;
						const r = d[i] / 255, g = d[i + 1] / 255, b = d[i + 2] / 255;
						const mx = Math.max(r, g, b), mn = Math.min(r, g, b);
						const sat = mx > 0 ? (mx - mn) / mx : 0;
						total += a;
						nr += r * a; ng += g * a; nb += b * a; nw += a;
						if (sat < 0.25 || mx < 0.15)
							continue;
						let h;
						if (mx === r)
							h = ((g - b) / (mx - mn) + 6) % 6;
						else if (mx === g)
							h = (b - r) / (mx - mn) + 2;
						else
							h = (r - g) / (mx - mn) + 4;
						const k = Math.min(B - 1, Math.floor(h / 6 * B));
						const wt = a * sat * sat * mx;
						w[k] += wt; R[k] += r * wt; G[k] += g * wt; Bl[k] += b * wt;
					}
					let best = 0;
					for (let k = 1; k < B; k++)
						if (w[k] > w[best])
							best = k;
					let c;
					// a mostly grey / black / white icon has no hue to speak of: use its average
					if (total === 0)
						c = Qt.color(Theme.primary);
					else if (w[best] < total * 0.04)
						c = Qt.rgba(nr / nw, ng / nw, nb / nw, 1);
					else
						c = Qt.rgba(R[best] / w[best], G[best] / w[best], Bl[best] / w[best], 1);
					// readable on the dark shell
					if (c.hslLightness < 0.6)
						c = Qt.hsla(Math.max(0, c.hslHue), c.hslSaturation, 0.62, 1);
					dominant = c;
				}
			}
		}
		Image {
			id: appImg
			visible: (root.info.type === "app" || root.info.type === "folder") && !root.textMode
			anchors.fill: parent
			anchors.margins: root.shaped ? root.size * root.inset : 0
			sourceSize: Qt.size(root.size * 2, root.size * 2)
			asynchronous: true
			source: root.info.type === "app" || root.info.type === "folder" ? Dock.iconSource(root.info.key, root.info.icon) : ""
			layer.enabled: root.styled
			layer.effect: root.iconStyle === "tinted" ? tintEffect : otherEffect
		}
		Component {
			id: tintEffect
			ShaderEffect {
				property color tint: root.tintColor
				property real shadow: Settings.dockTintShadow
				property real contrast: Settings.dockTintContrast
				fragmentShader: Qt.resolvedUrl("../shaders/tint.frag.qsb")
			}
		}
		Component {
			id: otherEffect
			MultiEffect {
				saturation: root.iconStyle === "dark" ? -0.15 : -1
				brightness: root.iconStyle === "dark" ? -0.3 : root.iconStyle === "mono" ? 0.1 : 0.15
				contrast: root.iconStyle === "dark" ? 0 : 0.2
				opacity: root.iconStyle === "clear" ? 0.85 : 1
			}
		}
		ShapeTile {
			visible: root.info.type === "add" || root.info.type === "trash"
			anchors.fill: parent
			kind: root.shape === "original" ? "squircle" : root.shape
			morph: drop.containsDrag ? 1 : 0
			fillColor: drop.containsDrag ? Theme.primaryContainer : Theme.surfaceContainerHigh
			Icon {
				anchors.centerIn: parent
				name: root.info.type === "add" ? "add" : Dock.trashCount > 0 ? "delete_sweep" : "delete"
				size: root.size * 0.55
				color: drop.containsDrag ? Theme.primaryContainerFg : Theme.surfaceVariantFg
			}
		}
	}

	// running indicator, on the screen-edge side of the slot
	Rectangle {
		visible: root.running
		width: 5
		height: 5
		radius: 2.5
		color: Theme.primary
		x: root.vertical ? (root.edge === "left" ? 1 : root.width - width - 1) : (root.width - width) / 2
		y: root.vertical ? (root.height - height) / 2 : (root.edge === "top" ? 1 : root.height - height - 1)
	}

	// name bubble on the inner side
	Rectangle {
		id: tip
		visible: root.hovered && !root.menuOpen && !root.dragging && root.label !== "" && !(root.info.type === "app" && root.info.windows.length > 0)
		width: tipText.implicitWidth + 20
		height: tipText.implicitHeight + 12
		radius: height / 2
		color: Theme.surfaceContainerHigh
		readonly property real reach: root.size * root.zoom + 8
		x: root.vertical ? (root.edge === "left" ? (root.cell - root.size) / 2 + reach : (root.cell + root.size) / 2 - reach - width) : (root.width - width) / 2
		y: root.vertical ? (root.height - height) / 2 : (root.edge === "top" ? (root.cell - root.size) / 2 + reach : (root.cell + root.size) / 2 - reach - height)
		Txt {
			id: tipText
			anchors.centerIn: parent
			text: root.label
			role: "label"
			elide: Text.ElideNone
		}
	}

	DropArea {
		id: drop
		anchors.fill: parent
		enabled: root.info.type === "trash"
		keys: ["text/uri-list"]
		onDropped: d => {
			const paths = d.urls.map(u => decodeURIComponent(u.toString().replace(/^file:\/\//, "")));
			if (paths.length > 0)
				root.filesDropped(paths);
		}
	}

	// Widgets contain their own mouse areas that would swallow the press, so dragging them uses a handler:
	// it watches passively and only takes over once the pointer actually moves.
	DragHandler {
		id: widgetDrag
		enabled: root.info.type === "widget"
		target: null
		acceptedButtons: Qt.LeftButton
		onTranslationChanged: {
			if (!active)
				return;
			const d = root.vertical ? translation.y : translation.x;
			if (root.dragging || Math.abs(d) > 8) {
				root.dragging = true;
				root.moved = true;
				root.dragOffset = d;
				root.dragMoved(d);
			}
		}
		onActiveChanged: {
			if (!active && root.dragging) {
				const d = root.dragOffset;
				root.dragging = false;
				root.dragOffset = 0;
				root.dragReleased(d);
			}
		}
	}

	MouseArea {
		id: area
		anchors.fill: parent
		enabled: root.info.type !== "sep"
		hoverEnabled: true
		acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
		cursorShape: Qt.PointingHandCursor
		property real pressAxis: 0
		function axisOf(m) {
			const p = area.mapToItem(root.parent, m.x, m.y);
			return root.vertical ? p.y : p.x;
		}
		onPressed: m => {
			pressAxis = axisOf(m);
			root.moved = false;
		}
		onPositionChanged: m => {
			if (!pressed || !root.info.pinned || root.info.type === "widget" || !(pressedButtons & Qt.LeftButton))
				return;
			const d = axisOf(m) - pressAxis;
			if (root.dragging || Math.abs(d) > 8) {
				root.dragging = true;
				root.moved = true;
				root.dragOffset = d;
				root.dragMoved(d);
			}
		}
		onReleased: {
			if (root.dragging) {
				const d = root.dragOffset;
				root.dragging = false;
				root.dragOffset = 0;
				root.dragReleased(d);
			}
		}
		onClicked: m => {
			if (root.moved) {
				root.moved = false;
				return;
			}
			if (m.button === Qt.RightButton)
				root.menuRequested();
			else if (m.button === Qt.MiddleButton)
				root.middleClicked();
			else
				root.clicked();
		}
	}
}
