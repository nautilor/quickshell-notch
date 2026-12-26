import QtQuick
import QtQuick.Shapes
import qs.config

// Filled outline in one of the dock's icon shapes. `morph` (0 - 1) moves from the resting form to the
// active one. The active form is always the same shape, only more pronounced (a squircle squares up,
// cookie and clover lobes deepen), so the silhouette never turns into a different shape. The circle has no
// active form.
// Shapes are polar curves: a superellipse (exponent n) with optional lobes (scallops) cut into it.
Item {
	id: root

	// circle | squircle | cookie | clover
	property string kind: "squircle"
	// 0 = resting, 1 = active (running / pressed); animated with a soft spring
	property real morph: 0
	property color fillColor: Theme.surfaceContainerHigh
	property color strokeColor: "transparent"
	property real strokeWidth: 0

	Behavior on morph {
		SpringAnimation {
			spring: Theme.springSoft
			damping: Theme.dampSoft
			epsilon: 0.005
		}
	}

	// [n, lobe depth, lobe count] for the resting and the active form
	function params(kind, active) {
		switch (kind) {
		case "circle":
			return [2, 0, 0];
		case "cookie":
			return active ? [2, 0.13, 9] : [2, 0.06, 9];
		case "clover":
			return active ? [2, 0.2, 4] : [2, 0.12, 4];
		default:
			return active ? [5.5, 0, 0] : [4, 0, 0];
		}
	}

	readonly property var points: {
		const a = params(kind, false);
		const b = params(kind, true);
		const m = morph;
		const n = Math.max(1.8, a[0] + (b[0] - a[0]) * m);
		const depth = Math.max(0, a[1] + (b[1] - a[1]) * m);
		const lobes = a[2];
		const s = Math.min(width, height) / 2 - strokeWidth / 2;
		const cx = width / 2;
		const cy = height / 2;
		const count = 96;
		const pts = [];
		for (let i = 0; i <= count; i++) {
			const t = 2 * Math.PI * (i % count) / count;
			const c = Math.cos(t);
			const sn = Math.sin(t);
			let r = Math.pow(Math.pow(Math.abs(c), n) + Math.pow(Math.abs(sn), n), -1 / n);
			if (depth > 0)
				r *= 1 - depth * (0.5 - 0.5 * Math.cos(lobes * t));
			pts.push(Qt.point(cx + s * r * c, cy + s * r * sn));
		}
		return pts;
	}

	// a style with square corners draws a plain rectangle instead of the polar shape
	readonly property bool sharp: Theme.st.shape === 0 || Settings.squareCorners

	Rectangle {
		visible: root.sharp
		anchors.fill: parent
		color: root.fillColor
		border.width: root.strokeWidth
		border.color: root.strokeColor
	}

	Shape {
		visible: !root.sharp
		anchors.fill: parent
		preferredRendererType: Shape.CurveRenderer
		ShapePath {
			fillColor: root.fillColor
			strokeColor: root.strokeColor
			strokeWidth: root.strokeWidth > 0 ? root.strokeWidth : -1
			PathPolyline {
				path: root.points
			}
		}
	}
}
