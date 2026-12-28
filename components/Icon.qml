import QtQuick
import qs.config

// Material Design Icons glyph from JetBrainsMono Nerd Font, addressed by Material-style name (see Glyphs.qml).
Text {
	id: root

	property string name
	property real size: 22
	property real fill: 0
	property int weight: 400

	// terminal look: every icon has a short text form (Settings.textIcons); unknown names fall back to their first word
	readonly property var texts: ({
		"add": "+", "remove": "-", "close": "x", "clear_all": "clr", "check": "ok", "check_circle": "ok",
		"chevron_left": "<", "chevron_right": ">", "arrow_back": "<-", "arrow_forward": "->",
		"vpn": "vpn", "lan": "lan", "info": "i", "access_point": "ap", "open_in_new": "open", "bluetooth_connect": "bt",
		"block": "no", "send": "snd", "videocam": "cam", "stop": "stop", "fiber_manual_record": "rec", "fullscreen": "full",
		"web_asset": "win", "monitor_multiple": "mon", "monitor": "mon", "dashboard": "dash", "terminal": ">_",
		"extension": "ext", "touch_app": "tap", "folder": "dir", "description": "doc", "language": "lang", "link": "lnk",
		"mail": "mail", "star": "*", "favorite": "fav", "photo_camera": "shot", "settings": "cfg", "memory": "mem",
		"ram": "ram", "speed": "spd", "thermostat": "tmp", "lightbulb": "lit", "headphones": "hp", "download": "dl",
		"upload": "ul", "tray": "tray", "widgets": "wdg", "rocket": "run", "gamepad": "game", "cloud": "cld",
		"sunny": "sun", "timer": "tmr", "drag": "::", "resize": "rsz", "edit": "edit", "visibility_off": "hide",
		"delete": "del", "delete_sweep": "clr", "save": "save", "bookmark": "mark", "place": "loc", "schedule": "time",
		"apps": "apps", "balance": "bal", "bedtime": "zzz", "bluetooth": "bt", "bluetooth_disabled": "bt:off",
		"bolt": "pwr", "brightness_5": "br-", "brightness_7": "br+", "calendar_month": "cal", "coffee": "caf",
		"content_paste": "paste", "eco": "eco", "event": "evt", "event_busy": "busy", "home": "home", "image": "img",
		"lock": "lock", "login": "in", "logout": "out", "mic": "mic", "mic_off": "mic", "music_note": "mus",
		"music_off": "mus:off", "notes": "note", "notifications": "ntf", "notifications_active": "ntf!",
		"notifications_off": "dnd", "notifications_paused": "dnd", "pause": "||", "play_arrow": ">",
		"power_settings_new": "pwr", "push_pin": "pin", "refresh": "rfr", "restart_alt": "rst", "search": "find",
		"skip_next": ">>", "skip_previous": "<<", "sync": "sync", "tune": "cfg", "volume_down": "vol",
		"volume_up": "vol", "volume_mute": "vol", "volume_off": "mute", "wifi": "wifi", "wifi_off": "wifi:off",
		"battery_full": "bat", "battery_5_bar": "bat", "battery_4_bar": "bat", "battery_3_bar": "bat",
		"battery_1_bar": "bat", "battery_charging_full": "bat+"
	})
	function textFor(n) {
		if (!n)
			return "";
		return texts[n] ?? n.split("_")[0].slice(0, 4);
	}
	readonly property string label: Settings.textIcons ? textFor(name) : ""
	readonly property bool asText: label !== ""

	// text icons: an icon next to a visible text label of its own ("home Home") would only repeat it, so it is dropped.
	// Set false where the label is shown only sometimes (the tab strip).
	property bool dropBesideLabel: true
	property bool twin: false
	readonly property bool dropped: asText && dropBesideLabel && twin
	function scanSiblings() {
		let found = false;
		if (parent && asText && dropBesideLabel) {
			const kids = parent.children;
			for (let i = 0; i < kids.length; i++) {
				const c = kids[i];
				if (c !== root && c.name === undefined && c.text !== undefined && c.visible && c.opacity > 0 && String(c.text).length > 0 && c.width > 0) {
					found = true;
					break;
				}
			}
		}
		twin = found;
	}
	Component.onCompleted: if (asText)
		Qt.callLater(scanSiblings)
	onAsTextChanged: Qt.callLater(scanSiblings)
	onParentChanged: if (asText)
		Qt.callLater(scanSiblings)
	onVisibleChanged: if (asText)
		Qt.callLater(scanSiblings)
	// siblings may be created after this icon, or get their text later
	Timer {
		interval: 250
		running: Settings.textIcons && root.dropBesideLabel
		repeat: false
		onTriggered: root.scanSiblings()
	}

	text: dropped ? "" : asText ? label : Glyphs.get(name)
	color: Theme.surfaceFg
	font.family: asText ? Theme.font : Theme.iconFont
	font.pixelSize: asText ? Math.max(11, Math.round(size * 0.72)) : size
	horizontalAlignment: Text.AlignHCenter
	verticalAlignment: Text.AlignVCenter
	width: dropped ? 0 : asText ? Math.ceil(metrics.advanceWidth) : size
	height: size

	// measured separately: a Text's own implicitWidth depends on its width and loops
	TextMetrics {
		id: metrics
		font: root.font
		text: root.label
	}

	Behavior on fill {
		NumberAnimation {
			duration: Theme.durMedium
			easing.type: Easing.BezierSpline
			easing.bezierCurve: Theme.emphasized
		}
	}
	Behavior on color {
		ColorAnimation {
			duration: Theme.durShort
		}
	}
}
