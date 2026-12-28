import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.components

// Expanded notch: tab bar + the active tab.
Item {
	id: root

	property bool active: false
	property bool stickyBefore: false

	// narrowest the header can be without the tab bar running into the status icons
	implicitWidth: NotchCtl.clean ? 0 : tabBar.width + status.width + 6 + 8 + 32

	readonly property var tabDefs: [
		{ id: "home", icon: "home", label: "Home" },
		{ id: "apps", icon: "apps", label: "Apps" },
		{ id: "clipboard", icon: "content_paste", label: "Clipboard" },
		{ id: "calendar", icon: "calendar_month", label: "Calendar" },
		{ id: "notifications", icon: "notifications", label: "Alerts" },
		{ id: "power", icon: "power_settings_new", label: "Power" },
		{ id: "record", icon: "videocam", label: "Record" },
		{ id: "settings", icon: "tune", label: "Settings" }
	]

	// tonal track behind the tab pills
	Rectangle {
		visible: !NotchCtl.clean
		x: tabBar.x - 4
		y: tabBar.y - 4
		width: tabBar.width + 8
		height: tabBar.height + 8
		radius: Theme.pillRadius(height)
		color: Theme.tuiUi ? "transparent" : Theme.surfaceContainer
		border.width: Theme.tuiUi ? 1 : 0
		border.color: Theme.outline
	}

	Row {
		id: tabBar
		visible: !NotchCtl.clean
		anchors.top: parent.top
		anchors.topMargin: 12
		anchors.left: parent.left
		anchors.leftMargin: 10
		spacing: 4

		Repeater {
			model: root.tabDefs

			Item {
				id: tabItem
				required property var modelData
				readonly property bool current: NotchCtl.tab === modelData.id

				height: 38
				// resting width: wide enough for a text icon, 38 for a glyph
				readonly property real base: Math.max(38, tabIcon.width + 16)
				// with text icons the selected tab shows only its name, not "home Home"
				readonly property bool nameOnly: current && Settings.textIcons
				width: nameOnly ? label.implicitWidth + 24 : current ? base + label.implicitWidth + 14 : base

				Behavior on width {
					SpringAnimation {
						spring: Theme.springBouncy
						damping: Theme.dampBouncy
						epsilon: 0.5
					}
				}

				Rectangle {
					anchors.fill: parent
					radius: Theme.pillRadius(height)
					color: tabItem.current ? Theme.primaryContainer : "transparent"
					Behavior on color {
						ColorAnimation {
							duration: Theme.durShort
						}
					}
					Rectangle {
						anchors.fill: parent
						radius: parent.radius
						color: Theme.surfaceFg
						opacity: tabMouse.pressed ? 0.12 : tabMouse.containsMouse ? 0.08 : 0
					}
				}

				Icon {
					id: tabIcon
					dropBesideLabel: false
					visible: !tabItem.nameOnly
					x: (tabItem.base - width) / 2
					anchors.verticalCenter: parent.verticalCenter
					name: tabItem.modelData.icon
					size: 22
					fill: tabItem.current ? 1 : 0
					color: tabItem.current ? Theme.primaryContainerFg : Theme.surfaceVariantFg
				}
				Txt {
					id: label
					anchors.left: tabItem.nameOnly ? parent.left : tabIcon.right
					anchors.leftMargin: tabItem.nameOnly ? 12 : 6
					anchors.verticalCenter: parent.verticalCenter
					text: tabItem.modelData.label
					role: "title"
					font.weight: Font.DemiBold
					color: Theme.primaryContainerFg
					opacity: tabItem.current ? 1 : 0
					elide: Text.ElideNone
					Behavior on opacity {
						NumberAnimation {
							duration: Theme.durShort
						}
					}
				}

				// unread badge on the alerts tab
				Rectangle {
					visible: tabItem.modelData.id === "notifications" && Notifs.count > 0 && !tabItem.current
					width: 8
					height: 8
					radius: 4
					color: Theme.tertiary
					x: tabItem.base - 12
					y: 6
				}

				MouseArea {
					id: tabMouse
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: NotchCtl.tab = tabItem.modelData.id
				}
			}
		}
	}

	// right side of the header: clock, battery, pin
	Row {
		id: status
		visible: !NotchCtl.clean
		anchors.right: parent.right
		anchors.rightMargin: 8
		anchors.verticalCenter: tabBar.verticalCenter
		spacing: 10

		Icon {
			visible: Caffeine.active && !(NotchCtl.tab === "home" && HomeStyles.isGrid && HomeLayout.editing)
			name: "coffee"
			size: 18
			fill: 1
			color: Theme.tertiary
			anchors.verticalCenter: parent.verticalCenter
		}
		Icon {
			visible: Mic.muted && !(NotchCtl.tab === "home" && HomeStyles.isGrid && HomeLayout.editing)
			name: "mic_off"
			size: 18
			fill: 1
			color: Theme.error
			anchors.verticalCenter: parent.verticalCenter
		}
		Row {
			visible: Battery.present && !(NotchCtl.tab === "home" && HomeStyles.isGrid && HomeLayout.editing)
			spacing: 2
			anchors.verticalCenter: parent.verticalCenter
			Icon {
				name: Battery.icon
				size: 18
				fill: 1
				color: Battery.color
				anchors.verticalCenter: parent.verticalCenter
			}
			Txt {
				text: Battery.percent + "%"
				role: "label"
				color: Battery.color
				anchors.verticalCenter: parent.verticalCenter
			}
		}
		Txt {
			visible: Settings.showDateHome && NotchCtl.tab === "home" && !HomeLayout.editing
			text: Qt.formatDate(clock.now, "dddd d MMMM")
			color: Theme.surfaceVariantFg
			anchors.verticalCenter: parent.verticalCenter
		}
		Txt {
			id: clock
			visible: !(NotchCtl.tab === "home" && HomeStyles.isGrid && HomeLayout.editing)
			property date now: new Date()
			text: Qt.formatTime(now, Settings.use24h ? "HH:mm" : "h:mm AP")
			role: "title"
			font.weight: Font.Medium
			color: Theme.surfaceVariantFg
			anchors.verticalCenter: parent.verticalCenter
			Timer {
				interval: 10000
				running: root.active
				repeat: true
				triggeredOnStart: true
				onTriggered: clock.now = new Date()
			}
		}
		// Home dashboard editing
		Btn {
			visible: NotchCtl.tab === "home" && HomeStyles.isGrid && HomeLayout.editing
			icon: "add"
			label: "Add"
			variant: 1
			compact: true
			anchors.verticalCenter: parent.verticalCenter
			onClicked: HomeLayout.panel = HomeLayout.panel === "add" ? "" : "add"
		}
		Btn {
			visible: NotchCtl.tab === "home" && HomeStyles.isGrid && HomeLayout.editing
			icon: "restart_alt"
			label: "Reset"
			compact: true
			anchors.verticalCenter: parent.verticalCenter
			onClicked: HomeLayout.reset()
		}
		Btn {
			visible: NotchCtl.tab === "home" && HomeStyles.isGrid
			icon: HomeLayout.editing ? "check" : "edit"
			label: HomeLayout.editing ? "Done" : ""
			variant: HomeLayout.editing ? 1 : 2
			iconSize: 18
			implicitWidth: HomeLayout.editing ? 84 : 34
			compact: true
			anchors.verticalCenter: parent.verticalCenter
			onClicked: {
				HomeLayout.editing = !HomeLayout.editing;
				HomeLayout.panel = "";
				// keep the notch open while editing, then go back to how it was opened
				if (HomeLayout.editing) {
					root.stickyBefore = NotchCtl.sticky;
					NotchCtl.sticky = true;
				} else {
					NotchCtl.sticky = root.stickyBefore;
				}
			}
		}
		Btn {
			icon: "push_pin"
			tooltip: "Pin"
			variant: 2
			toggleable: true
			toggled: NotchCtl.sticky
			iconSize: 18
			compact: true
			anchors.verticalCenter: parent.verticalCenter
			onClicked: NotchCtl.sticky = !NotchCtl.sticky
		}
	}

	Loader {
		id: tabLoader
		anchors.top: NotchCtl.clean ? parent.top : tabBar.bottom
		anchors.topMargin: NotchCtl.clean ? 18 : 16
		anchors.left: parent.left
		anchors.right: parent.right
		anchors.bottom: parent.bottom
		anchors.bottomMargin: 18
		anchors.leftMargin: 6
		anchors.rightMargin: 6
		active: root.active
		asynchronous: true
		source: {
			switch (NotchCtl.tab) {
			case "apps":
				return "tabs/AppsTab.qml";
			case "clipboard":
				return "tabs/ClipboardTab.qml";
			case "calendar":
				return "tabs/CalendarTab.qml";
			case "notifications":
				return "tabs/NotificationsTab.qml";
			case "power":
				return "tabs/PowerTab.qml";
			case "record":
				return "tabs/RecordTab.qml";
			case "settings":
				return "tabs/SettingsTab.qml";
			default:
				return "tabs/HomeTab.qml";
			}
		}
		onLoaded: if (item && item.focusInput)
			item.focusInput()
	}
}
