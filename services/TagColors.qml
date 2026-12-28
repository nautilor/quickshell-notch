pragma Singleton

import QtQuick
import Quickshell

// Prevalent colour of app icons, sampled once per icon by AppTag and reused afterwards, so reopening the
// launcher does not re-sample every icon.
Singleton {
	id: root

	property var map: ({})
	signal colorSet(string src)

	function get(src) {
		return root.map[src];
	}
	function set(src, c) {
		root.map[src] = c;
		root.colorSet(src);
	}
}
