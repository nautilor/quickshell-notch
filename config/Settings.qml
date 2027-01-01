pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Persistent user settings, stored as JSON in ~/.config/quickshell-notch/settings.json.
// Usage data goes to ~/.local/state/quickshell-notch/state.json, so that settings.json only changes
// when a setting does (it may be tracked in dotfiles).
Singleton {
	id: root

	readonly property string configDir: Quickshell.env("HOME") + "/.config/quickshell-notch"
	readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell-notch"

	property alias hue: adapter.hue
	property alias colorscheme: adapter.colorscheme
	property alias schemeAccent: adapter.schemeAccent
	property alias surfaceOpacity: adapter.surfaceOpacity
	property alias shellDarkness: adapter.shellDarkness
	property alias shellLightness: adapter.shellLightness
	property alias reduceMotion: adapter.reduceMotion
	property alias squareCorners: adapter.squareCorners
	property alias hyprLook: adapter.hyprLook
	property alias windowRounding: adapter.windowRounding
	property alias windowBorders: adapter.windowBorders
	property alias gapsIn: adapter.gapsIn
	property alias gapsOut: adapter.gapsOut
	property alias windowBorderSize: adapter.windowBorderSize
	property alias dimInactive: adapter.dimInactive
	property alias dimStrength: adapter.dimStrength
	property alias monoFont: adapter.monoFont
	property alias monoFontFamily: adapter.monoFontFamily
	property alias textIcons: adapter.textIcons
	property alias tuiBar: adapter.tuiBar
	property alias tuiUi: adapter.tuiUi
	property alias builtinLock: adapter.builtinLock
	property alias lockPam: adapter.lockPam
	property alias lockPamDir: adapter.lockPamDir
	property alias lockWallpaper: adapter.lockWallpaper
	property alias lockAvatar: adapter.lockAvatar
	property alias lockLayout: adapter.lockLayout
	property alias weatherLocation: adapter.weatherLocation
	property alias weatherFahrenheit: adapter.weatherFahrenheit
	property alias hoverOpen: adapter.hoverOpen
	property alias dnd: adapter.dnd
	property alias homeLayout: adapter.homeLayout
	property alias homeStyle: adapter.homeStyle
	property alias homeOnHover: adapter.homeOnHover
	property alias screenCorners: adapter.screenCorners
	property alias snow: adapter.snow
	property alias snowAmount: adapter.snowAmount
	property alias cornerRadius: adapter.cornerRadius
	property alias autohide: adapter.autohide
	property alias fullBar: adapter.fullBar
	property alias barLayout: adapter.barLayout
	property alias barHeight: adapter.barHeight
	property alias barPills: adapter.barPills
	property alias barGap: adapter.barGap
	property alias barFlush: adapter.barFlush
	// gap between full bar items in pixels (auto: 8 with pills, 2 without)
	readonly property int barGapEff: barGap >= 0 ? barGap : barPills ? 8 : 2
	property alias notifTimeout: adapter.notifTimeout
	property alias screenName: adapter.screenName
	property alias allScreens: adapter.allScreens
	property alias weekStartsMonday: adapter.weekStartsMonday
	property alias use24h: adapter.use24h
	property alias showClock: adapter.showClock
	property alias showDate: adapter.showDate
	property alias showBattery: adapter.showBattery
	property alias showDateHome: adapter.showDateHome
	property alias caffeineOnMessage: adapter.caffeineOnMessage
	property alias caffeineOffMessage: adapter.caffeineOffMessage
	property alias micOnMessage: adapter.micOnMessage
	property alias micOffMessage: adapter.micOffMessage
	property alias notchEdge: adapter.notchEdge
	property alias notchAlign: adapter.notchAlign
	property alias placements: adapter.placements
	property alias dockEnabled: adapter.dockEnabled
	property alias dockEdge: adapter.dockEdge
	property alias dockAutohide: adapter.dockAutohide
	property alias dockAllScreens: adapter.dockAllScreens
	property alias dockIconSize: adapter.dockIconSize
	property alias dockPinned: adapter.dockPinned
	property alias dockIcons: adapter.dockIcons
	property alias dockIconStyle: adapter.dockIconStyle
	property alias dockIconShape: adapter.dockIconShape
	property alias dockTextIcons: adapter.dockTextIcons
	property alias dockTextLength: adapter.dockTextLength
	property alias launcherTextIcons: adapter.launcherTextIcons
	property alias dockIconTint: adapter.dockIconTint
	property alias dockIconColor: adapter.dockIconColor
	property alias dockTintShadow: adapter.dockTintShadow
	property alias dockTintContrast: adapter.dockTintContrast
	property alias wallpaper: adapter.wallpaper
	property alias wallpaperColors: adapter.wallpaperColors
	property alias schemeWallpaper: adapter.schemeWallpaper
	property alias wallpaperCustom: adapter.wallpaperCustom
	property alias wallpaperTintBg: adapter.wallpaperTintBg
	property alias solidWallpaper: adapter.solidWallpaper
	property alias matugen: adapter.matugen
	property alias recordDir: adapter.recordDir
	property alias recordEncoder: adapter.recordEncoder
	property alias launchCounts: stateAdapter.launchCounts

	// "edge:align" the notch sits at when it opens for `ctx` (a tab id, "popup", or "" for the notch itself)
	function placementFor(ctx) {
		const p = ctx ? (placements || {})[ctx] : "";
		return p ? p : notchEdge + ":" + notchAlign;
	}

	function placementLabel(p) {
		const [edge, align] = p.split(":");
		const side = { top: "Top", bottom: "Bottom", left: "Left", right: "Right" }[edge];
		const vertical = edge === "left" || edge === "right";
		const al = align === "start" ? (vertical ? "top" : "left") : align === "end" ? (vertical ? "bottom" : "right") : "";
		return al === "" ? side : side + " · " + al + " corner";
	}

	function setPlacement(ctx, value) {
		const m = Object.assign({}, placements || {});
		if (value === "")
			delete m[ctx];
		else
			m[ctx] = value;
		placements = m;
	}

	// pristine values of the preset keys, captured before settings.json is read: a preset that predates a
	// setting resets that setting to its default instead of leaving whatever is set now
	property var defaults: ({})
	readonly property var presetKeys: ["hue", "colorscheme", "schemeAccent", "surfaceOpacity", "shellDarkness", "shellLightness", "squareCorners", "hyprLook", "windowRounding", "gapsIn", "gapsOut", "windowBorders", "windowBorderSize", "dimInactive", "dimStrength", "reduceMotion", "barPills", "barGap", "barFlush", "dockIconShape", "dockTextIcons", "dockTextLength", "launcherTextIcons", "monoFont", "monoFontFamily", "textIcons", "tuiBar", "tuiUi", "builtinLock", "lockPam", "lockPamDir", "lockWallpaper", "lockAvatar", "lockLayout", "weatherLocation", "weatherFahrenheit", "hoverOpen", "homeLayout", "homeStyle", "homeOnHover", "screenCorners", "snow", "snowAmount", "cornerRadius", "autohide", "fullBar", "barLayout", "barHeight", "notifTimeout", "weekStartsMonday", "use24h", "showClock", "showDate", "showBattery", "showDateHome", "caffeineOnMessage", "caffeineOffMessage", "micOnMessage", "micOffMessage", "notchEdge", "notchAlign", "placements", "dockEnabled", "dockEdge", "dockAutohide", "dockAllScreens", "dockIconSize", "dockPinned", "dockIcons", "dockIconStyle", "dockIconTint", "dockIconColor", "dockTintShadow", "dockTintContrast", "wallpaper", "wallpaperCustom", "schemeWallpaper", "wallpaperColors", "wallpaperTintBg", "solidWallpaper", "recordDir", "recordEncoder"]
	Component.onCompleted: {
		const d = {};
		for (const k of presetKeys)
			d[k] = JSON.parse(JSON.stringify(root[k] === undefined ? null : root[k]));
		defaults = d;
	}

	property bool dirReady: false
	// launch counts used to live in settings.json: read from there once to seed state.json
	property bool settingsRead: false
	property var legacyCounts: ({})

	Process {
		running: true
		command: ["mkdir", "-p", root.configDir, root.stateDir]
		onExited: root.dirReady = true
	}

	// Coalesce writes: changing many settings at once (a preset) must not write and reload
	// the file once per key, or the reloads clobber keys that were not saved yet.
	Timer {
		id: writeTimer
		interval: 60
		onTriggered: file.writeAdapter()
	}

	FileView {
		id: file
		path: root.dirReady ? root.configDir + "/settings.json" : ""
		watchChanges: true
		onFileChanged: {
			if (!writeTimer.running)
				reload();
		}
		onAdapterUpdated: writeTimer.restart()
		onLoaded: {
			if (root.settingsRead)
				return;
			try {
				root.legacyCounts = JSON.parse(text()).launchCounts || {};
			} catch (e) {}
			root.settingsRead = true;
		}
		onLoadFailed: error => {
			if (error === FileViewError.FileNotFound)
				writeAdapter();
			root.settingsRead = true;
		}

		adapter: JsonAdapter {
			id: adapter

			property real hue: 0.53
			// screen edge the notch is attached to: "top" | "bottom" | "left" | "right"
			property string notchEdge: "top"
			// position along that edge: "start" (left / top corner), "center" or "end" (right / bottom corner)
			property string notchAlign: "center"
			// where the notch opens for a tab or the notification popup ("edge:align"); missing = same as the notch
			// keys: tab ids (apps, clipboard, calendar, notifications, power, record, settings) and "popup"
			property var placements: ({})
			// wallpaper chosen from ~/Pictures/Wallpapers; with wallpaperColors the theme is generated from it
			property string wallpaper: ""
			property bool wallpaperColors: false
			// picking a colour scheme also sets its bundled wallpaper (wallpapers/<scheme id>.jpg), unless wallpaperCustom
			property bool schemeWallpaper: true
			// the current wallpaper was picked by hand: colour scheme changes leave it alone
			property bool wallpaperCustom: false
			// with wallpaperColors: tint the near-black background with the wallpaper colour
			property bool wallpaperTintBg: false
			// desktop wallpaper is a flat fill of the theme's shell colour (like the TUI lock screen)
			property bool solidWallpaper: false
			// run matugen (accent / colour scheme / wallpaper as the source) whenever the theme changes
			property bool matugen: false
			// dock
			property bool dockEnabled: true
			property string dockEdge: "bottom"
			property bool dockAutohide: false
			property bool dockAllScreens: false
			property int dockIconSize: 44
			// desktop entry ids, in dock order
			property var dockPinned: []
			// per-app custom icon: desktop entry id / app id -> icon theme name or image path
			property var dockIcons: ({})
			// icon look: default | dark | tinted | mono | clear
			property string dockIconStyle: "default"
			// tile shape behind the icons: original (no tile unless the style needs one) | circle | squircle | cookie | clover
			property string dockIconShape: "original"
			// dock: a short text tag (FIR, VSC) in the icon's dominant colour instead of the icon
			property bool dockTextIcons: false
			// 3 or 4 characters per tag
			property int dockTextLength: 3
			// application launcher (Apps tab): the same text tags instead of icons; length follows dockTextLength
			property bool launcherTextIcons: false
			// tint of the "tinted" style: primary | secondary | tertiary | wallpaper | custom
			property string dockIconTint: "primary"
			// tinted style: brightness of the darkest parts (0 - 0.8) and contrast of the glyph (0.5 - 2.5)
			property real dockTintShadow: 0.28
			property real dockTintContrast: 1.5
			// colour used when dockIconTint is "custom"
			property string dockIconColor: "#8ab4f8"
			// id (file name without .json) of a colour scheme; empty = tonal palette from hue
			property string colorscheme: ""
			// accent picked from the colour scheme's own colours (hex); empty = the scheme's primary
			property string schemeAccent: ""
			// 0.2 - 1: opacity of the notch, bar and dock surfaces; below 1 they can be blurred with a Hyprland layerrule
			property real surfaceOpacity: 1.0
			// 0 - 0.9: how far the bar and notch fill of a colour scheme is darkened toward black, so they stand out from apps using the scheme's background
			property real shellDarkness: 0.5
			// 0 - 0.9: after darkening, how far the shell fill is lightened toward white (light bars, status-line looks)
			property real shellLightness: 0.0
			// no springs, overshoot or fades: state changes are instant
			property bool reduceMotion: false
			// square off every border radius (notch, bar, dock, controls)
			property bool squareCorners: false
			// Hyprland only: drive the window look live from here (off = leave the Hyprland config alone)
			property bool hyprLook: false
			// window corner radius in px when square corners are off
			property int windowRounding: 10
			// gaps between windows and between windows and the screen edge, in px
			property int gapsIn: 0
			property int gapsOut: 0
			property bool windowBorders: true
			property int windowBorderSize: 2
			property bool dimInactive: false
			// 0 - 1: how dark inactive windows get
			property real dimStrength: 0.3
			// monospace font for all text
			property bool monoFont: false
			// family used by the monospace font; empty = the first installed one of Theme.monoChoices
			property string monoFontFamily: ""
			// bar icons drawn as short text (bat, vol, mic) where a text form exists
			property bool textIcons: false
			// terminal-style bar: [bracketed] active workspace, no workspace pills, a rule along the bar's inner edge
			property bool tuiBar: false
			// terminal-style panels: inverted-block selection, [x] switches, text slider bars, boxed tiles, upper-case titles
			property bool tuiUi: false
			// built-in lock screen: used by the Power tab and `notch lock`
			property bool builtinLock: true
			// PAM service used to check the password (must exist in /etc/pam.d)
			property string lockPam: "hyprlock"
			// folder holding the PAM service file; empty = /etc/pam.d
			property string lockPamDir: ""
			property string lockWallpaper: ""
			property string lockAvatar: ""
			// lock screen elements: {clock|auth|weather|media|events: {on, x, y, style, scale, ...}}; empty = defaults (see LockLayout)
			property var lockLayout: ({})
			// weather widget: place name, or empty to guess from the IP address
			property string weatherLocation: ""
			property bool weatherFahrenheit: false
			property bool hoverOpen: true
			property bool dnd: false
			// customised Home dashboard: {v: 1, items: [...]}; empty = built-in default
			property var homeLayout: ({})
			// Home layout: "grid" (editable widgets), "control" (Control Center tiles) or "strip" (one wide row)
			property string homeStyle: "grid"
			property bool homeOnHover: true
			property bool screenCorners: true
			property bool snow: false
			property int snowAmount: 80
			property real cornerRadius: 20
			property bool autohide: false
			// idle notch stretches along the whole edge as a bar; it still opens as a notch
			property bool fullBar: false
			// items of the full bar: {v: 1, left: [...], center: [...], right: [...]}; empty = default
			property var barLayout: ({})
			// thickness of the full bar in pixels
			property int barHeight: 44
			// tonal background pill behind full bar items
			property bool barPills: true
			// gap between full bar items in pixels; -1 = automatic
			property int barGap: -1
			// no padding: bar items hug their content and the bar runs edge to edge, like a terminal status line
			property bool barFlush: false
			property int notifTimeout: 5000
			property string screenName: ""
			property bool allScreens: false
			property bool weekStartsMonday: true
			property bool use24h: true
			property bool showClock: false
			property bool showDate: false
			property bool showBattery: false
			property bool showDateHome: false
			property string caffeineOnMessage: "Caffeine on · staying awake"
			property string caffeineOffMessage: "Caffeine off"
			property string micOnMessage: "Microphone live"
			property string micOffMessage: "Microphone muted"
			// folder for screen recordings; empty = ~/Videos/Recordings
			property string recordDir: ""
			// screen recording encoder: "auto" (NVENC on NVIDIA GPUs, else CPU) or "cpu"
			property string recordEncoder: "auto"
		}
	}

	FileView {
		// after settings.json, so the old counts are known if state.json has to be created
		path: root.settingsRead ? root.stateDir + "/state.json" : ""
		onAdapterUpdated: writeAdapter()
		onLoadFailed: error => {
			if (error === FileViewError.FileNotFound) {
				stateAdapter.launchCounts = root.legacyCounts;
				writeAdapter();
			}
		}

		adapter: JsonAdapter {
			id: stateAdapter

			property var launchCounts: ({})
		}
	}
}
