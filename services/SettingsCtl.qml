pragma Singleton

import QtQuick
import Quickshell
import qs.services

// State of the centered settings window (same idea as NetCtl).
Singleton {
	id: root

	property bool open: false
	// screen the window is shown on ("" = any)
	property string screen: ""

	function show() {
		screen = Compositor.focusedScreen;
		NotchCtl.close();
		open = true;
	}
	function close() {
		open = false;
	}
	function toggle() {
		if (open)
			close();
		else
			show();
	}
}
