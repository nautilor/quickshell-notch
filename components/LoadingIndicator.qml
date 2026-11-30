import QtQuick
import QtQuick.Shapes
import qs.config

// M3 Expressive loading indicator: a solid shape that spins and morphs through cookie, squircle, clover and
// circle while something is in progress. For short waits of unknown length (scans, syncs, connecting).
// Reduce motion: the shape stays still and only pulses its opacity.
Item {
	id: root

	property real size: 20
	property color color: Theme.primary
	property bool running: true

	implicitWidth: size
	implicitHeight: size
	visible: running

	// [n, lobe depth, lobe count] of the shapes it passes through
	readonly property var forms: [[2, 0.1, 9], [4, 0, 0], [2, 0.2, 4], [2, 0, 0], [3, 0.08, 7]]
	readonly property bool animate: running && visible && !Theme.reduceMotion
	property real phase: 0

	NumberAnimation on phase {
		running: root.animate
		from: 0
		to: root.forms.length
		duration: root.forms.length * 600
		loops: Animation.Infinite
	}
	RotationAnimator on rotation {
		running: root.animate
		from: 0
		to: 360
		duration: 2400
		loops: Animation.Infinite
	}
	SequentialAnimation on opacity {
		running: root.running && root.visible && Theme.reduceMotion
		loops: Animation.Infinite
		NumberAnimation {
			to: 0.4
			duration: 700
		}
		NumberAnimation {
			to: 1
			duration: 700
		}
	}

	function radiusAt(f, c, sn, t) {
		let r = Math.pow(Math.pow(Math.abs(c), f[0]) + Math.pow(Math.abs(sn), f[0]), -1 / f[0]);
		if (f[1] > 0)
			r *= 1 - f[1] * (0.5 - 0.5 * Math.cos(f[2] * t));
		return r;
	}

	readonly property var points: {
		const n = forms.length;
		const i = Math.floor(phase) % n;
		const u = phase - Math.floor(phase);
		const e = u * u * (3 - 2 * u);
		const a = forms[i];
		const b = forms[(i + 1) % n];
		const s = Math.min(width, height) / 2 - 0.5;
		const count = 48;
		const pts = [];
		for (let k = 0; k <= count; k++) {
			const t = 2 * Math.PI * (k % count) / count;
			const c = Math.cos(t);
			const sn = Math.sin(t);
			const r = radiusAt(a, c, sn, t) * (1 - e) + radiusAt(b, c, sn, t) * e;
			pts.push(Qt.point(width / 2 + s * r * c, height / 2 + s * r * sn));
		}
		return pts;
	}

	Accessible.role: Accessible.ProgressBar
	Accessible.name: "Loading"

	Shape {
		anchors.fill: parent
		preferredRendererType: Shape.CurveRenderer
		ShapePath {
			fillColor: root.color
			strokeWidth: -1
			PathPolyline {
				path: root.points
			}
		}
	}
}
