import QtQuick
import qs.config

// M3 Expressive slider in the style of end-4/dots-hyprland: the played part is a sine wave
// (flat when `wavy` is off), the rest is a thin rounded track, and the handle is a tall pill
// with a gap to both sides that shrinks while pressed.
Item {
	id: root

	property real value: 0
	property bool wavy: true
	// no waves when corners are squared off
	readonly property bool waveSquare: Settings.squareCorners
	readonly property bool waving: wavy && !Settings.squareCorners && Theme.sliderKind === "wave"
	property bool animateWave: true
	property bool interactive: true
	property real waveAmplitude: 3
	property real waveLength: 22
	property real lineWidth: Theme.sliderTrack
	readonly property bool pressed: mouse.pressed
	readonly property bool knob: Theme.sliderKind === "knob"
	readonly property real handleGap: knob ? 0 : 6

	signal moved(real value)

	implicitHeight: 24

	// phase drifts while the wave is visible; paused or flat bars cost nothing
	property real phase: 0
	NumberAnimation on phase {
		running: root.waving && root.animateWave && root.visible && root.value > 0
		from: 0
		to: Math.PI * 2
		duration: 1600
		loops: Animation.Infinite
	}
	property real amp: waving ? waveAmplitude * (pressed ? 0.4 : 1) : 0
	Behavior on amp {
		NumberAnimation {
			duration: Theme.durMedium
			easing.type: Easing.BezierSpline
			easing.bezierCurve: Theme.emphasized
		}
	}

	readonly property real clamped: Math.max(0, Math.min(1, value))
	readonly property real handleX: clamped * (width - handleW) + handleW / 2
	readonly property real handleW: knob ? Theme.sliderKnob : pressed ? 2 : 4

	// remaining track
	Rectangle {
		visible: !Theme.tuiUi
		x: root.knob ? root.handleX : root.handleX + root.handleW / 2 + root.handleGap
		width: Math.max(0, root.width - x)
		height: root.lineWidth
		radius: Settings.squareCorners ? 0 : height / 2
		anchors.verticalCenter: parent.verticalCenter
		color: Theme.surfaceContainerHighest
	}

	// played wave
	Canvas {
		id: wave
		visible: !Theme.tuiUi
		anchors.fill: parent
		renderTarget: Canvas.Image
		onPaint: {
			const ctx = getContext("2d");
			ctx.reset();
			const end = root.knob ? root.handleX : root.handleX - root.handleW / 2 - root.handleGap;
			if (end <= 0)
				return;
			const mid = height / 2;
			ctx.lineWidth = root.lineWidth;
			ctx.lineCap = Settings.squareCorners ? "butt" : "round";
			ctx.lineJoin = "round";
			ctx.strokeStyle = Theme.primary;
			ctx.beginPath();
			const k = 2 * Math.PI / root.waveLength;
			for (let x = 0; x <= end; x += 2) {
				// fade the wave in from the left so the cap starts flat
				const f = Math.min(1, x / 12);
				const y = mid + Math.sin(x * k + root.phase) * root.amp * f;
				if (x === 0)
					ctx.moveTo(x + root.lineWidth / 2, y);
				else
					ctx.lineTo(x + root.lineWidth / 2, y);
			}
			ctx.stroke();
		}
		Connections {
			target: root
			function onPhaseChanged() {
				wave.requestPaint();
			}
			function onAmpChanged() {
				wave.requestPaint();
			}
			function onValueChanged() {
				wave.requestPaint();
			}
			function onWaveSquareChanged() {
				wave.requestPaint();
			}
			function onWidthChanged() {
				wave.requestPaint();
			}
		}
	}

	// handle
	Rectangle {
		visible: root.knob && Theme.knobShadow && !Theme.tuiUi
		x: root.handleX - width / 2
		y: parent.height / 2 - height / 2 + 1.5
		width: root.handleW
		height: root.handleW
		radius: width / 2
		color: Qt.rgba(0, 0, 0, 0.35)
	}
	Rectangle {
		visible: !Theme.tuiUi
		x: root.handleX - width / 2
		width: root.handleW
		height: root.knob ? root.handleW : root.pressed ? 22 : 20
		radius: Settings.squareCorners ? 0 : width / 2
		anchors.verticalCenter: parent.verticalCenter
		color: root.knob && Theme.switchWhiteKnob ? "#ffffff" : Theme.primary
		border.width: root.knob && Theme.controlBorder > 0 ? 3 : 0
		border.color: Theme.surfaceContainerHigh
		Behavior on width {
			NumberAnimation {
				duration: Theme.durShort
			}
		}
		Behavior on height {
			NumberAnimation {
				duration: Theme.durShort
			}
		}
	}

	// terminal look: [████░░░░]
	TextMetrics {
		id: cell
		font.family: Theme.font
		font.pixelSize: Theme.textBody
		text: "█"
	}
	Text {
		visible: Theme.tuiUi
		anchors.verticalCenter: parent.verticalCenter
		readonly property int cells: Math.max(4, Math.floor(root.width / Math.max(1, cell.advanceWidth)) - 2)
		readonly property int filled: Math.round(root.clamped * cells)
		textFormat: Text.StyledText
		font.family: Theme.font
		font.pixelSize: Theme.textBody
		color: Theme.outline
		text: "[<font color='" + Theme.primary + "'>" + "█".repeat(filled) + "</font>" + "░".repeat(cells - filled) + "]"
	}

	MouseArea {
		id: mouse
		anchors.fill: parent
		enabled: root.interactive
		cursorShape: Qt.PointingHandCursor
		function at(m) {
			return Math.max(0, Math.min(1, m.x / width));
		}
		onPressed: m => root.moved(at(m))
		onPositionChanged: m => {
			if (pressed)
				root.moved(at(m));
		}
	}
}
