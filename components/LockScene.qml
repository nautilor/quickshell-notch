import QtQuick
import qs.config
import qs.services
import qs.components

// The configurable part of the lock screen: clock, password, weather, music and events, each centred on a
// point of a snapping grid (LockLayout). With `editing` the elements can be dragged; the parent stores the
// result from `moved`. Purely visual: typing and authentication live in AuthScreen.
Item {
	id: root

	property var layout: ({})
	property bool editing: false
	property string selected: ""
	// editing chrome is drawn 1 / (preview scale) times larger so it stays visible in a shrunken preview
	property real handleScale: 1

	property string name
	property string avatar
	property string prompt: "Password"
	property string buffer
	property bool busy: false
	property string error
	property int failures: 0
	property bool waiting: false
	// extra rows inside the password element (greeter pickers)
	default property alias extra: auth.extra

	signal moved(string id, int x, int y)
	signal picked(string id)
	signal submitted

	readonly property real cellW: width / LockLayout.cols
	readonly property real cellH: height / LockLayout.rows
	// shrink everything on small screens
	readonly property real fit: Math.min(1, height / 820, width / 460)

	function moveTo(id, cx, cy, w, h) {
		const hw = w / 2 / cellW, hh = h / 2 / cellH;
		let gx = Math.round(cx / cellW), gy = Math.round(cy / cellH);
		const minX = Math.ceil(hw), maxX = Math.floor(LockLayout.cols - hw);
		const minY = Math.ceil(hh), maxY = Math.floor(LockLayout.rows - hh);
		gx = minX <= maxX ? Math.max(minX, Math.min(maxX, gx)) : Math.round(LockLayout.cols / 2);
		gy = minY <= maxY ? Math.max(minY, Math.min(maxY, gy)) : Math.round(LockLayout.rows / 2);
		const cur = LockLayout.resolve(layout, id);
		if (cur.x !== gx || cur.y !== gy)
			moved(id, gx, gy);
	}

	// grid points
	Repeater {
		model: root.editing ? (LockLayout.cols + 1) * (LockLayout.rows + 1) : 0
		Rectangle {
			required property int index
			readonly property int gx: index % (LockLayout.cols + 1)
			readonly property int gy: Math.floor(index / (LockLayout.cols + 1))
			width: (gx % 4 === 0 && gy % 2 === 0 ? 6 : 3) * root.handleScale
			height: width
			radius: width / 2
			x: gx * root.cellW - width / 2
			y: gy * root.cellH - height / 2
			color: Theme.outline
			opacity: 0.55
		}
	}

	LockSlot {
		id: clockSlot
		scene: root
		slotId: "clock"
		cfg: LockLayout.resolve(root.layout, "clock")
		delegate: Component {
			LockClock {
				style: clockSlot.cfg.style
				showDate: clockSlot.cfg.date !== false
			}
		}
	}
	LockSlot {
		id: weatherSlot
		scene: root
		slotId: "weather"
		cfg: LockLayout.resolve(root.layout, "weather")
		delegate: Component {
			LockWeather {
				style: weatherSlot.cfg.style
			}
		}
	}
	LockSlot {
		id: mediaSlot
		scene: root
		slotId: "media"
		cfg: LockLayout.resolve(root.layout, "media")
		delegate: Component {
			LockMedia {
				style: mediaSlot.cfg.style
			}
		}
	}
	LockSlot {
		id: eventsSlot
		scene: root
		slotId: "events"
		cfg: LockLayout.resolve(root.layout, "events")
		delegate: Component {
			LockEvents {
				style: eventsSlot.cfg.style
			}
		}
	}
	LockSlot {
		id: authSlot
		scene: root
		slotId: "auth"
		cfg: LockLayout.resolve(root.layout, "auth")
		LockAuth {
			id: auth
			style: authSlot.cfg.style
			name: root.name
			avatar: root.avatar
			prompt: root.prompt
			buffer: root.buffer
			busy: root.busy
			error: root.error
			failures: root.failures
			waiting: root.waiting
			onSubmitted: root.submitted()
		}
	}
}
