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

	signal moved(string id, real x, real y)
	signal picked(string id)
	signal submitted
	signal cleared

	readonly property real cellW: width / LockLayout.cols
	readonly property real cellH: height / LockLayout.rows
	// shrink everything on small screens
	readonly property real fit: Math.min(1, height / 820, width / 460)

	// Snap one axis. p: centre in grid units, half: half the element size, max: grid size.
	// The centre snaps to the fine step; an edge that lands near a grid line sticks to it instead.
	function snapAxis(p, half, max) {
		if (half * 2 >= max)
			return max / 2;
		const step = LockLayout.step, stick = 0.15;
		const snap = v => Math.round(v / step) * step;
		const lo = half, hi = max - half;
		let best = Math.max(lo, Math.min(hi, snap(p)));
		let bd = stick;
		for (const c of [snap(p - half) + half, snap(p + half) - half]) {
			const d = Math.abs(c - p);
			if (d < bd && c >= lo - 1e-6 && c <= hi + 1e-6) {
				best = c;
				bd = d;
			}
		}
		return Math.round(best * 100) / 100;
	}

	function moveTo(id, cx, cy, w, h) {
		const gx = snapAxis(cx / cellW, w / 2 / cellW, LockLayout.cols);
		const gy = snapAxis(cy / cellH, h / 2 / cellH, LockLayout.rows);
		const cur = LockLayout.resolve(layout, id);
		if (cur.x !== gx || cur.y !== gy)
			moved(id, gx, gy);
	}

	// centre guides
	Rectangle {
		visible: root.editing
		x: root.width / 2 - width / 2
		width: 2 * root.handleScale
		height: root.height
		color: Theme.primary
		opacity: 0.25
	}
	Rectangle {
		visible: root.editing
		y: root.height / 2 - height / 2
		height: 2 * root.handleScale
		width: root.width
		color: Theme.primary
		opacity: 0.25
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
			radius: Settings.squareCorners ? 0 : width / 2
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
			onCleared: root.cleared()
		}
	}
}
