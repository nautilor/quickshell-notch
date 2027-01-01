pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Wallpaper picker (images from ~/Pictures/Wallpapers, set with awww) and, optionally,
// a colour palette derived from the chosen image (needs ImageMagick).
Singleton {
	id: root

	readonly property string dir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
	// [{path, name, folder}] folder = first sub-directory under dir, "" for files directly inside it
	property var files: []
	readonly property var folders: Array.from(new Set(files.map(f => f.folder).filter(f => f !== ""))).sort()
	property string folderFilter: ""
	readonly property var filtered: folderFilter === "" ? files : files.filter(f => f.folder === folderFilter)
	// palette of Theme roles generated from Settings.wallpaper, or null
	property var pixels: []
	// the dock's tinted icons can use the wallpaper colour even when the theme does not
	readonly property bool needsColors: Settings.wallpaperColors || Settings.dockIconTint === "wallpaper"
	readonly property var palette: pixels.length > 0 ? paletteFrom(pixels, Settings.wallpaperTintBg) : null

	function reload() {
		if (!scan.running)
			scan.running = true;
	}

	readonly property string bundledDir: Quickshell.shellDir + "/wallpapers"
	readonly property string userDir: Settings.configDir + "/wallpapers"
	property string schemePending: ""

	// wallpaper for a colour scheme: <id>.(jpg|jpeg|png|webp) in ~/.config/quickshell-notch/wallpapers/ (wins)
	// or in the bundled wallpapers/ folder. Skipped when a custom wallpaper was picked
	function applyScheme(id) {
		if (id === "" || !Settings.schemeWallpaper || Settings.wallpaperCustom)
			return;
		schemePending = id;
		resolve.running = false;
		resolve.running = true;
	}

	// picked by hand: from now on colour schemes leave it alone until "Match wallpaper to scheme" is toggled again
	function apply(path) {
		Settings.wallpaperCustom = true;
		Settings.wallpaper = path;
		Settings.lockWallpaper = path;
		show(path);
		if (needsColors)
			extract(path);
	}

	function solidHex() {
		const c = Theme.notchSolid;
		const h = v => Math.round(v * 255).toString(16).padStart(2, "0");
		return h(c.r) + h(c.g) + h(c.b);
	}

	function show(path) {
		if (Settings.solidWallpaper) {
			showSolid();
			return;
		}
		Quickshell.execDetached(["sh", "-c", 'command -v awww >/dev/null || exit 1; awww query >/dev/null 2>&1 || { awww-daemon & disown; sleep 0.4; }; awww img "$1" --transition-type=fade --transition-duration=0.5', "sh", path]);
		if (Compositor.isNiri)
			showOverview(path);
	}

	// flat fill of the theme colour, on the main and (niri) overview daemons
	function showSolid() {
		Quickshell.execDetached(["sh", "-c", 'command -v awww >/dev/null || exit 1; awww query >/dev/null 2>&1 || { awww-daemon & disown; sleep 0.4; }; awww clear "$1"; awww query --namespace overview >/dev/null 2>&1 && awww clear --namespace overview "$1"; exit 0', "sh", solidHex()]);
	}

	// niri overview backdrop: a blurred, dimmed copy on a second awww daemon (namespace "overview"),
	// which a niri layer-rule places within the backdrop
	function showOverview(path) {
		Quickshell.execDetached(["sh", "-c", 'command -v awww >/dev/null && command -v magick >/dev/null || exit 1; d="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell-notch/overview"; mkdir -p "$d"; out="$d/$(stat -Lc "%n %Y" "$1" | cksum | cut -d" " -f1).jpg"; [ -f "$out" ] || { magick "$1[0]" -resize "960x960^>" -blur 0x10 -fill black -colorize 25% "$out.$$.jpg" && mv "$out.$$.jpg" "$out"; } || exit 1; awww query --namespace overview >/dev/null 2>&1 || { awww-daemon --namespace overview & disown; sleep 0.4; }; awww img --namespace overview "$out" --transition-type=fade --transition-duration=0.5', "sh", path]);
	}

	// ---- colours ----
	property string pending: ""
	property string started: ""

	function extract(path) {
		pending = path;
		if (!magick.running) {
			started = path;
			magick.running = true;
		}
	}

	function hueDist(a, b) {
		const d = Math.abs(a - b) % 1;
		return Math.min(d, 1 - d);
	}

	// pixels: ["#rrggbb", ...]  ->  palette for Colorschemes.build
	function paletteFrom(pixels, tintBg) {
		const BINS = 24;
		const bins = [];
		for (let i = 0; i < BINS; i++)
			bins.push({ w: 0, s: 0, sin: 0, cos: 0 });
		let total = 0;
		for (const px of pixels) {
			const c = Qt.color(px);
			const l = c.hslLightness;
			const s = c.hslSaturation;
			if (c.hslHue < 0 || l < 0.08 || l > 0.95)
				continue;
			const w = s * (1 - Math.abs(2 * l - 1));
			const b = bins[Math.min(BINS - 1, Math.floor(c.hslHue * BINS))];
			b.w += w;
			b.s += s * w;
			b.sin += Math.sin(c.hslHue * 2 * Math.PI) * w;
			b.cos += Math.cos(c.hslHue * 2 * Math.PI) * w;
			total += w;
		}
		const hueOf = b => ((Math.atan2(b.sin, b.cos) / (2 * Math.PI)) + 1) % 1;
		// strongest hues that are not neighbours of one another
		const picks = [];
		const order = bins.map((b, i) => i).sort((x, y) => bins[y].w - bins[x].w);
		for (const i of order) {
			if (bins[i].w <= 0 || picks.length >= 3)
				break;
			if (picks.every(p => hueDist(hueOf(bins[i]), hueOf(bins[p])) > 0.1))
				picks.push(i);
		}
		const grey = pixels.length === 0 || total / pixels.length < 0.03 || picks.length === 0;
		const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
		const h1 = grey ? 0.6 : hueOf(bins[picks[0]]);
		const s1 = grey ? 0.05 : bins[picks[0]].s / bins[picks[0]].w;
		const sat = grey ? 0.06 : clamp(s1, 0.4, 0.8);
		const h2 = picks.length > 1 ? hueOf(bins[picks[1]]) : (h1 + 0.04) % 1;
		const h3 = picks.length > 2 ? hueOf(bins[picks[2]]) : (h1 + 0.16) % 1;
		const col = (h, s, l) => String(Qt.hsla(h, s, l, 1));
		// near-black background, or a dark shade of the wallpaper's own colour
		const tint = grey ? 0.04 : tintBg ? clamp(s1 * 0.6, 0.18, 0.45) : Math.min(0.22, s1 * 0.4);
		const bgL = tintBg ? 0.13 : 0.06;
		const notchL = tintBg ? 0.09 : 0.035;
		return Colorschemes.build("wallpaper", {
			name: "Wallpaper",
			background: col(h1, tint, bgL),
			shell: col(h1, tint * 0.8, notchL),
			foreground: col(h1, grey ? 0.03 : 0.1, 0.92),
			primary: col(h1, sat, 0.74),
			secondary: col(h2, grey ? 0.05 : clamp(sat * 0.7, 0.3, 0.6), 0.72),
			tertiary: col(h3, grey ? 0.05 : clamp(sat * 0.8, 0.35, 0.7), 0.74)
		}).palette;
	}

	Component.onCompleted: {
		if (Settings.wallpaper !== "" && needsColors)
			extract(Settings.wallpaper);
		if (Settings.wallpaper !== "" || Settings.solidWallpaper)
			restore.start();
	}

	// let the session's own wallpaper setup run first
	Timer {
		id: restore
		interval: 2000
		onTriggered: root.show(Settings.wallpaper)
	}

	// keep the flat fill in step with the theme
	Timer {
		id: solidSync
		interval: 300
		onTriggered: if (Settings.solidWallpaper)
			root.showSolid()
	}
	Connections {
		target: Theme
		function onNotchSolidChanged() {
			solidSync.restart();
		}
	}

	Connections {
		target: Settings
		function onSolidWallpaperChanged() {
			if (Settings.solidWallpaper)
				root.showSolid();
			else if (Settings.wallpaper !== "")
				root.show(Settings.wallpaper);
		}
		function onWallpaperColorsChanged() {
			if (root.needsColors && Settings.wallpaper !== "" && root.pixels.length === 0)
				root.extract(Settings.wallpaper);
		}
		function onDockIconTintChanged() {
			if (root.needsColors && Settings.wallpaper !== "" && root.pixels.length === 0)
				root.extract(Settings.wallpaper);
		}
	}

	Process {
		id: magick
		command: ["sh", "-c", 'f="$1[0]"; magick "$f" -resize 48x48! -alpha off -depth 8 txt:- 2>/dev/null || convert "$f" -resize 48x48! -alpha off -depth 8 txt:-', "sh", root.pending]
		stdout: StdioCollector {
			onStreamFinished: {
				const pixels = [];
				for (const line of text.split("\n")) {
					const m = line.match(/^\d+,\d+:.*?(#[0-9A-Fa-f]{6})/);
					if (m)
						pixels.push(m[1]);
				}
				if (pixels.length > 0)
					root.pixels = pixels;
			}
		}
		onExited: {
			// the wallpaper changed while this one was being read
			if (root.pending !== root.started) {
				root.started = root.pending;
				running = true;
			}
		}
	}

	Process {
		id: resolve
		command: ["sh", "-c", 'for d in "$2" "$3"; do for e in jpg jpeg png webp; do [ -f "$d/$1.$e" ] && { echo "$d/$1.$e"; exit 0; }; done; done', "sh", root.schemePending, root.userDir, root.bundledDir]
		stdout: StdioCollector {
			onStreamFinished: {
				const path = text.trim();
				if (path === "" || Settings.wallpaperCustom || Settings.colorscheme !== root.schemePending)
					return;
				Settings.wallpaper = path;
				Settings.lockWallpaper = path;
				root.show(path);
				if (root.needsColors)
					root.extract(path);
			}
		}
	}

	Process {
		id: scan
		running: true
		command: ["sh", "-c", 'mkdir -p "$1"; find -L "$1" -type f \\( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" -o -iname "*.bmp" -o -iname "*.gif" \\) | sort', "sh", root.dir]
		stdout: StdioCollector {
			onStreamFinished: {
				const out = [];
				for (const path of text.split("\n")) {
					if (path === "")
						continue;
					const rel = path.slice(root.dir.length + 1);
					const slash = rel.indexOf("/");
					out.push({ path: path, name: rel.slice(rel.lastIndexOf("/") + 1).replace(/\.[^.]*$/, ""), folder: slash < 0 ? "" : rel.slice(0, slash) });
				}
				root.files = out;
			}
		}
	}
}
