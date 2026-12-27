import QtQuick
import qs.config

// Text in the monospace family regardless of the font setting; for terminal-style lock screen elements.
Txt {
	font.family: Theme.monoFamily
	elide: Text.ElideNone
}
