pragma Singleton

import QtQuick
import Quickshell
import qs.services

// Material 3 Expressive tokens. Tonal roles are derived from one seed hue (Settings.hue),
// unless a colour scheme is selected (Settings.colorscheme), which supplies the colours instead.
Singleton {
	id: root

	readonly property real h: Settings.hue
	// terminal look for panels: selection is an inverted block, borders are 1px lines
	readonly property bool tuiUi: Settings.tuiUi
	readonly property var st: UiStyles.current
	// colour scheme / wallpaper colours win, then the style's own palette, else the hue-derived tonal palette
	readonly property var pal: Colorschemes.palette ?? UiStyles.palette
	function tone(s, l, hueShift) {
		return Qt.hsla((h + (hueShift || 0) + 1) % 1, s, l, 1);
	}

	// surface opacity (Settings): the notch takes it as is, cards on top fade less so text stays readable
	readonly property real opacity: Math.max(0.2, Math.min(1, Settings.surfaceOpacity))
	// foreground alpha of a hovered item that has no background to highlight
	readonly property real hoverAlpha: 0.6
	readonly property real cardOpacity: 1 - (1 - opacity) * 0.55

	// surfaces (the notch itself stays near-black so it merges with the screen edge); colour schemes give it a darker
	// shade of their background (shell), which keeps it apart from apps that use the background through Matugen
	readonly property color notchBase: pal ? (pal.shell ?? (Colorschemes.palette ? Colorschemes.mix(pal.notch, Qt.color("#000000"), Settings.shellDarkness) : pal.notch)) : tone(0.12, 0.035)
	readonly property color notchSolid: Settings.shellLightness > 0 && Colorschemes.palette ? Colorschemes.mix(notchBase, Qt.color("#ffffff"), Settings.shellLightness) : notchBase
	readonly property color notch: Qt.alpha(notchSolid, opacity)
	readonly property color surfaceContainerLow: Qt.alpha(pal ? pal.surfaceContainerLow : tone(0.18, 0.095), cardOpacity)
	readonly property color surfaceContainer: Qt.alpha(pal ? pal.surfaceContainer : tone(0.19, 0.135), cardOpacity)
	readonly property color surfaceContainerHigh: Qt.alpha(pal ? pal.surfaceContainerHigh : tone(0.2, 0.175), cardOpacity)
	readonly property color surfaceContainerHighest: Qt.alpha(pal ? pal.surfaceContainerHighest : tone(0.2, 0.22), cardOpacity)

	readonly property color primary: pal ? pal.primary : tone(0.55, 0.76)
	readonly property color primaryFg: pal ? pal.primaryFg : tone(0.65, 0.14)
	readonly property color primaryContainer: tuiUi ? primary : pal ? pal.primaryContainer : tone(0.45, 0.26)
	readonly property color primaryContainerFg: tuiUi ? primaryFg : pal ? pal.primaryContainerFg : tone(0.65, 0.88)

	readonly property color secondaryContainer: pal ? pal.secondaryContainer : tone(0.22, 0.28, 0.02)
	readonly property color secondaryContainerFg: pal ? pal.secondaryContainerFg : tone(0.35, 0.88, 0.02)

	readonly property color tertiary: pal ? pal.tertiary : tone(0.5, 0.79, 0.16)
	readonly property color tertiaryFg: pal ? pal.tertiaryFg : tone(0.6, 0.15, 0.16)
	readonly property color tertiaryContainer: pal ? pal.tertiaryContainer : tone(0.38, 0.28, 0.16)
	readonly property color tertiaryContainerFg: pal ? pal.tertiaryContainerFg : tone(0.6, 0.9, 0.16)

	readonly property color error: pal ? pal.error : "#f2b8b5"
	readonly property color errorFg: pal ? pal.errorFg : "#601410"
	readonly property color errorContainer: pal ? pal.errorContainer : "#8c1d18"
	readonly property color errorContainerFg: pal ? pal.errorContainerFg : "#f9dedc"

	readonly property color surfaceFg: pal ? pal.surfaceFg : tone(0.1, 0.92)
	readonly property color surfaceVariantFg: pal ? pal.surfaceVariantFg : tone(0.1, 0.74)
	// success (charging, connected, valid) and the dim layer behind modal windows
	readonly property color success: pal && pal.success ? pal.success : "#7bd88f"
	readonly property color scrim: "#000000"
	// overlay tints for icons/glass on arbitrary backgrounds (dock)
	readonly property color glassFill: Qt.rgba(1, 1, 1, 0.16)
	readonly property color glassStroke: Qt.rgba(1, 1, 1, 0.28)
	readonly property color outlineText: pal ? (pal.outlineText ?? Qt.alpha(pal.surfaceVariantFg, 0.8)) : tone(0.08, 0.62)
	readonly property color outline: pal ? pal.outline : tone(0.08, 0.48)
	readonly property color outlineVariant: tuiUi ? outline : pal ? pal.outlineVariant : tone(0.1, 0.25)

	// type
	// JetBrainsMono Nerd Font (proportional variant) for text and for the Material Design Icons glyphs
	readonly property string iconFont: "JetBrainsMono Nerd Font Propo"
	// monospace faces that suit a terminal look, in order of preference; only installed ones are offered.
	// Departure Mono has the dot-matrix look; the Nerd Font variants keep the icon glyphs working.
	readonly property var monoCandidates: ["Departure Mono", "DepartureMono Nerd Font Mono", "Terminess Nerd Font Mono", "Terminus", "Spleen", "Unscii", "Iosevka Term", "Iosevka Nerd Font Mono", "Hack Nerd Font Mono", "CaskaydiaMono Nerd Font Mono", "FiraCode Nerd Font Mono", "JetBrainsMono Nerd Font Mono", "DejaVu Sans Mono"]
	readonly property var monoChoices: monoCandidates.filter(f => Qt.fontFamilies().indexOf(f) >= 0)
	readonly property string monoFamily: monoChoices.indexOf(Settings.monoFontFamily) >= 0 ? Settings.monoFontFamily : monoChoices.length > 0 ? monoChoices[0] : "monospace"
	readonly property string font: Settings.monoFont ? monoFamily : UiStyles.font
	// editorial face for titles/headlines and mono face for labels; fall back to `font`
	readonly property string displayFont: Settings.monoFont ? monoFamily : UiStyles.displayFont !== "" ? UiStyles.displayFont : font
	readonly property string labelFont: Settings.monoFont ? monoFamily : UiStyles.monoFont !== "" ? UiStyles.monoFont : font
	// hard offset shadow distance in px (0: none)
	readonly property int hardShadow: st.shadow ?? 0

	// shape scale (multiplied by the style's shape factor)
	function r(n) {
		return Settings.squareCorners ? 0 : Math.round(n * st.shape);
	}
	// radius for a control of height h: a full pill, or a rounded rectangle in styles without pills
	function pillRadius(h) {
		return Settings.squareCorners ? 0 : st.pill ? h / 2 : Math.min(h / 2, st.ctl);
	}
	// a style may pin the four steps (st.radii) instead of scaling them
	readonly property int radiusSmall: Settings.squareCorners ? 0 : st.radii ? st.radii[0] : r(14)
	readonly property int radiusMedium: Settings.squareCorners ? 0 : st.radii ? st.radii[1] : r(22)
	readonly property int radiusLarge: Settings.squareCorners ? 0 : st.radii ? st.radii[2] : r(32)
	readonly property int radiusXLarge: Settings.squareCorners ? 0 : st.radii ? st.radii[3] : r(40)
	// connected button groups: big radius on the outer edge, small on the inner edges
	readonly property int radiusInner: st.shape > 0 && !Settings.squareCorners ? Math.max(3, r(8)) : 0
	// outline width of controls
	readonly property int controlBorder: tuiUi ? 1 : st.border
	// cards: filled normally, an outlined box in the terminal look
	readonly property color card: tuiUi ? "transparent" : surfaceContainer
	readonly property int cardBorder: tuiUi ? 1 : 0
	readonly property real pressScale: tuiUi ? 1 : st.press
	// keyboard focus ring: width and opacity of the accent outline
	readonly property int focusWidth: st.focusW ?? 2
	readonly property color focusColor: st.focusC ?? Qt.alpha(primary, st.focusA ?? 1)
	// soft drop shadow under round thumbs
	readonly property bool knobShadow: st.knobShadow ?? false
	// switch: size, inset of the thumb, check/close icon that grows on press (Expressive / Material only)
	readonly property bool fancySwitch: st.swIcons
	readonly property int switchW: st.sw[0]
	readonly property int switchH: st.sw[1]
	readonly property int switchInset: st.swInset
	// off state is an outlined, unfilled track
	readonly property bool switchHollow: st.swHollow ?? false
	readonly property bool switchWhiteKnob: st.swWhiteKnob
	// slider: "wave" (Expressive), "pill" (gapped handle) or "knob" (round thumb, solid track)
	readonly property string sliderKind: st.slider
	readonly property int sliderTrack: st.track
	readonly property int sliderKnob: st.knob

	// type scale (per style): label / body / title / headline
	readonly property int textLabel: st.text[0]
	readonly property int textBody: st.text[1]
	readonly property int textTitle: st.text[2]
	readonly property int textHeadline: st.text[3]

	// motion: emphasized easing + springs that overshoot slightly (the "expressive" feel)
	readonly property var emphasized: [0.2, 0.0, 0.0, 1.0, 1.0, 1.0]
	readonly property var emphasizedDecel: [0.05, 0.7, 0.1, 1.0, 1.0, 1.0]
	// Settings.reduceMotion: durations drop to 0 and springs become critically damped (no overshoot)
	readonly property bool reduceMotion: Settings.reduceMotion
	readonly property real motionScale: reduceMotion ? 0 : st.dur
	readonly property int durMicro: Math.round(100 * motionScale)
	readonly property int durShort: Math.round(150 * motionScale)
	readonly property int durMedium: Math.round(300 * motionScale)
	readonly property int durLong: Math.round(500 * motionScale)
	// delays that are interaction timing, not animation (hover-close, confirm window): not reduced
	readonly property int holdShort: 380
	readonly property int confirmWindow: 3000
	readonly property real springBouncy: reduceMotion ? 20 : st.spring
	readonly property real dampBouncy: reduceMotion ? 1 : st.damp
	// press feedback (scale on touch)
	readonly property real springPress: reduceMotion ? 20 : 5
	readonly property real dampPress: reduceMotion ? 1 : (st.pressDamp ?? 0.4)
	readonly property real springSoft: reduceMotion ? 20 : st.springSoft
	readonly property real dampSoft: reduceMotion ? 1 : st.dampSoft
	// sizes: hit targets and icon chips
	readonly property int targetCompact: 36
}
