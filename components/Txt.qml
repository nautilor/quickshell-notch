import QtQuick
import qs.config

// role: "label" | "body" | "title" | "headline" (M3 type scale). Explicit font.* still wins.
Text {
	property string role: "body"

	color: Theme.surfaceFg
	font.family: role === "headline" || role === "title" ? Theme.displayFont : role === "label" ? Theme.labelFont : Theme.font
	font.pixelSize: role === "headline" ? Theme.textHeadline : role === "title" ? Theme.textTitle : role === "label" ? Theme.textLabel : Theme.textBody
	font.capitalization: Theme.tuiUi && (role === "headline" || role === "title") ? Font.AllUppercase : Font.MixedCase
	font.weight: role === "headline" || role === "title" ? Theme.st.titleWeight : Font.Normal
	elide: Text.ElideRight
	renderType: Text.NativeRendering
}
