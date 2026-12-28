import QtQuick
import qs.config
import qs.services

// Text tag standing in for an app icon: a boxed 3-4 letter tag drawn in the icon's prevalent colour.
Item {
	id: root

	property string name
	// url of the icon (image://icon/..., file://... or a plain path); sampled for its colour
	property string iconSource
	property int length: 3
	property bool highlighted: false

	readonly property string tag: {
		const n = root.length;
		const words = (name || "").split(/[\s\-_.]+/).map(w => w.replace(/[^A-Za-z0-9]/g, "")).filter(w => w !== "");
		if (words.length === 0)
			return "?";
		const rest = words.slice(1, n).map(w => w[0]).join("");
		return (words[0].slice(0, Math.max(1, n - rest.length)) + rest).toUpperCase();
	}
	property var cached: TagColors.get(root.iconSource)
	onIconSourceChanged: cached = TagColors.get(root.iconSource)
	Connections {
		target: TagColors
		function onColorSet(src) {
			if (src === root.iconSource)
				root.cached = TagColors.get(src);
		}
	}
	readonly property color tagColor: cached !== undefined ? cached : sampler.item ? sampler.item.dominant : Theme.primary

	Rectangle {
		anchors.fill: parent
		anchors.margins: 1
		radius: Theme.r(8)
		color: Qt.alpha(root.tagColor, 0.12)
		border.width: 1
		border.color: Qt.alpha(root.tagColor, root.highlighted ? 0.9 : 0.5)
		Txt {
			anchors.centerIn: parent
			width: parent.width - 4
			horizontalAlignment: Text.AlignHCenter
			text: root.tag
			color: root.tagColor
			font.family: Theme.monoFamily
			font.weight: Font.Bold
			font.pixelSize: Math.round(root.height * (root.length > 3 ? 0.3 : 0.36))
			elide: Text.ElideNone
		}
	}

	// samples the icon into 16x16 pixels and finds its prevalent colour
	Loader {
		id: sampler
		active: root.cached === undefined
		sourceComponent: Canvas {
			id: cv
			width: 16
			height: 16
			opacity: 0
			renderTarget: Canvas.Image
			property color dominant: Theme.primary
			readonly property string src: root.iconSource.startsWith("/") ? "file://" + root.iconSource : root.iconSource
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
					nr += r * a;
					ng += g * a;
					nb += b * a;
					nw += a;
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
					w[k] += wt;
					R[k] += r * wt;
					G[k] += g * wt;
					Bl[k] += b * wt;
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
				TagColors.set(root.iconSource, c);
			}
		}
	}
}
