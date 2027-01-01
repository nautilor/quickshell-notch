import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

Item {
	id: root

	property int page: 0
	// shown inside the standalone settings window (no "open in window" button)
	property bool inWindow: false
	// the Hyprland page only exists while Hyprland is the running compositor
	readonly property var pages: [
		{ id: "appearance", name: "Appearance", icon: "brightness_7" },
		{ id: "hyprland", name: "Hyprland", icon: "grid_view" },
		{ id: "terminal", name: "Terminal look", icon: "terminal" },
		{ id: "home", name: "Home", icon: "home" },
		{ id: "notch", name: "Notch", icon: "tune" },
		{ id: "bar", name: "Bar", icon: "web_asset" },
		{ id: "dock", name: "Dock", icon: "apps" },
		{ id: "wallpaper", name: "Wallpaper", icon: "image" },
		{ id: "lock", name: "Lock screen", icon: "lock" },
		{ id: "notifications", name: "Notifications", icon: "notifications" },
		{ id: "datetime", name: "Date & time", icon: "schedule" },
		{ id: "calendar", name: "Calendar", icon: "calendar_month" },
		{ id: "placement", name: "Placement", icon: "place" },
		{ id: "presets", name: "Presets", icon: "bookmark" }
	].filter(p => p.id !== "hyprland" || Compositor.isHyprland)
	readonly property string pageId: pages[Math.min(page, pages.length - 1)].id

	Component.onCompleted: {
		Colorschemes.reload();
		Wallpaper.reload();
	}

	// left pane: category list
	Flickable {
		id: sideFlick
		anchors.left: parent.left
		anchors.top: parent.top
		anchors.bottom: parent.bottom
		anchors.bottomMargin: root.inWindow ? 0 : 48
		width: 160
		contentHeight: sidebar.implicitHeight
		clip: true
		boundsBehavior: Flickable.StopAtBounds

	Column {
		id: sidebar
		width: sideFlick.width
		spacing: 4
		Repeater {
			model: root.pages
			Rectangle {
				id: navItem
				required property var modelData
				required property int index
				readonly property bool current: root.page === index
				width: sidebar.width
				height: 44
				radius: current ? Theme.radiusSmall : Theme.radiusMedium
				color: current ? Theme.primaryContainer : navArea.containsMouse ? Theme.surfaceContainerHigh : "transparent"
				Behavior on radius {
					NumberAnimation {
						duration: Theme.durShort
					}
				}
				Row {
					anchors.verticalCenter: parent.verticalCenter
					anchors.left: parent.left
					anchors.leftMargin: 14
					spacing: 10
					Icon {
						name: navItem.modelData.icon
						size: 20
						anchors.verticalCenter: parent.verticalCenter
						color: navItem.current ? Theme.primaryContainerFg : Theme.surfaceVariantFg
					}
					Txt {
						text: navItem.modelData.name
						anchors.verticalCenter: parent.verticalCenter
						font.weight: navItem.current ? Font.Medium : Font.Normal
						color: navItem.current ? Theme.primaryContainerFg : Theme.surfaceFg
					}
				}
				MouseArea {
					id: navArea
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: root.page = navItem.index
				}
			}
		}
	}
	}

	Btn {
		visible: !root.inWindow
		anchors.left: parent.left
		anchors.bottom: parent.bottom
		width: 160
		icon: "open_in_new"
		label: "Open in window"
		variant: 2
		onClicked: SettingsCtl.show()
	}

	Rectangle {
		id: divider
		anchors.left: sideFlick.right
		anchors.leftMargin: 8
		anchors.top: parent.top
		anchors.bottom: parent.bottom
		width: 1
		color: Theme.outlineVariant
	}

	// right pane: selected category
	Flickable {
		id: flick
		anchors.left: divider.right
		anchors.leftMargin: 12
		anchors.right: parent.right
		anchors.top: parent.top
		anchors.bottom: parent.bottom
		contentHeight: col.implicitHeight + 8
		clip: true
		boundsBehavior: Flickable.StopAtBounds

		Connections {
			target: root
			function onPageChanged() {
				flick.contentY = 0;
			}
		}

		ColumnLayout {
			id: col
			width: flick.width - 12
			spacing: 8

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "appearance"
				spacing: 8

				SectionLabel {
					text: "Appearance"
				}
				Item {
					id: accentWrap
					readonly property bool shown: Settings.colorscheme === "" && !Settings.wallpaperColors
					property real amount: shown ? 1 : 0
					Behavior on amount {
						NumberAnimation {
							duration: Theme.durMedium
							easing.type: Easing.OutCubic
						}
					}
					Layout.fillWidth: true
					Layout.preferredHeight: accentRow.implicitHeight * amount
					Layout.bottomMargin: -col.spacing * (1 - amount)
					visible: amount > 0
					clip: true
					opacity: amount
					SettingRow {
						id: accentRow
						width: parent.width
						y: -8 * (1 - accentWrap.amount)
						title: "Accent colour"
						subtitle: "Seed for the Material tonal palette"
						Repeater {
							model: [0.53, 0.6, 0.75, 0.92, 0.04, 0.12, 0.35]
							// fixed-size cell so the row never reflows while a swatch animates
							Item {
								id: cell
								required property real modelData
								readonly property bool current: Math.abs(Settings.hue - modelData) < 0.01
								Layout.preferredWidth: 36
								Layout.preferredHeight: 36
								Rectangle {
									anchors.centerIn: parent
									width: cell.current ? 32 : 26
									height: width
									radius: cell.current ? Theme.r(11) : Theme.pillRadius(width)
									color: Qt.hsla(cell.modelData, 0.55, 0.62, 1)
									border.width: cell.current ? 3 : 0
									border.color: Theme.surfaceFg
									Behavior on width {
										NumberAnimation {
											duration: Theme.durShort
											easing.type: Easing.OutBack
										}
									}
									Behavior on radius {
										NumberAnimation {
											duration: Theme.durShort
										}
									}
								}
								MouseArea {
									anchors.fill: parent
									cursorShape: Qt.PointingHandCursor
									onClicked: Settings.hue = cell.modelData
								}
							}
						}
					}
				}
				Item {
					id: schemeAccentWrap
					readonly property bool shown: Colorschemes.current !== null && !Settings.wallpaperColors
					property real amount: shown ? 1 : 0
					Behavior on amount {
						NumberAnimation {
							duration: Theme.durMedium
							easing.type: Easing.OutCubic
						}
					}
					Layout.fillWidth: true
					Layout.preferredHeight: schemeAccentRow.implicitHeight * amount
					Layout.bottomMargin: -col.spacing * (1 - amount)
					visible: amount > 0
					clip: true
					opacity: amount
					SettingRow {
						id: schemeAccentRow
						width: parent.width
						y: -8 * (1 - schemeAccentWrap.amount)
						title: "Scheme accent"
						subtitle: "Pick the accent from the colour scheme's palette"
						Flow {
							Layout.preferredWidth: 36 * Math.min(7, Colorschemes.current ? Colorschemes.current.accents.length : 1)
							Repeater {
								model: Colorschemes.current ? Colorschemes.current.accents : []
								Item {
									id: scell
									required property color modelData
									readonly property bool current: Colorschemes.accent ? String(Colorschemes.accent) === String(modelData) : String(Colorschemes.current.accents[0]) === String(modelData)
									width: 36
									height: 36
									Rectangle {
										anchors.centerIn: parent
										width: scell.current ? 32 : 26
										height: width
										radius: scell.current ? Theme.r(11) : Theme.pillRadius(width)
										color: scell.modelData
										border.width: scell.current ? 3 : 0
										border.color: Theme.surfaceFg
										Behavior on width {
											NumberAnimation {
												duration: Theme.durShort
												easing.type: Easing.OutBack
											}
										}
										Behavior on radius {
											NumberAnimation {
												duration: Theme.durShort
											}
										}
									}
									MouseArea {
										anchors.fill: parent
										cursorShape: Qt.PointingHandCursor
										onClicked: Settings.schemeAccent = String(scell.modelData)
									}
								}
							}
						}
					}
				}
				SettingRow {
					title: "Colour scheme"
					subtitle: (Colorschemes.current ? Colorschemes.current.name : "Accent") + " · your own .json files go in ~/.config/quickshell-notch/colorschemes/"
					Btn {
						icon: "chevron_right"
						tooltip: "Next"
						implicitWidth: 40
						implicitHeight: 40
						rotation: schemeWrap.expanded ? 270 : 90
						Behavior on rotation {
							NumberAnimation {
								duration: Theme.durMedium
								easing.type: Easing.OutCubic
							}
						}
						onClicked: schemeWrap.expanded = !schemeWrap.expanded
					}
				}
				Item {
					id: schemeWrap
					property bool expanded: false
					Layout.fillWidth: true
					Layout.preferredHeight: expanded ? schemeFlow.implicitHeight : 54
					clip: true
					Behavior on Layout.preferredHeight {
						NumberAnimation {
							duration: Theme.durMedium
							easing.type: Easing.OutCubic
						}
					}
					Flow {
						id: schemeFlow
						width: parent.width
						spacing: 8
						Repeater {
							model: [{
									id: "",
									name: "Accent",
									preview: [Theme.tone(0.18, 0.15), Qt.hsla(Settings.hue, 0.55, 0.76, 1), Qt.hsla((Settings.hue + 0.02) % 1, 0.35, 0.88, 1), Qt.hsla((Settings.hue + 0.16) % 1, 0.5, 0.79, 1)]
								}].concat(Colorschemes.schemes)
							Rectangle {
								id: chip
								required property var modelData
								readonly property bool current: Settings.colorscheme === modelData.id
								width: 150
								height: 54
								radius: current ? Theme.radiusSmall : Theme.radiusMedium
								color: current ? Theme.primaryContainer : Theme.surfaceContainerHigh
								Behavior on radius {
									NumberAnimation {
										duration: Theme.durShort
									}
								}
								Row {
									anchors.left: parent.left
									anchors.leftMargin: 12
									anchors.top: parent.top
									anchors.topMargin: 10
									spacing: 4
									Repeater {
										model: chip.modelData.preview
										Rectangle {
											required property color modelData
											width: 14
											height: 14
											radius: Theme.radiusInner
											color: modelData
											border.width: 1
											border.color: Theme.outlineVariant
										}
									}
								}
								Txt {
									anchors.left: parent.left
									anchors.right: parent.right
									anchors.bottom: parent.bottom
									anchors.margins: 12
									anchors.bottomMargin: 8
									text: chip.modelData.name
									role: "label"
									color: chip.current ? Theme.primaryContainerFg : Theme.surfaceVariantFg
								}
								MouseArea {
									anchors.fill: parent
									cursorShape: Qt.PointingHandCursor
									onClicked: {
										Settings.colorscheme = chip.modelData.id;
										Wallpaper.applyScheme(chip.modelData.id);
									}
								}
							}
						}
					}
				}
				SettingRow {
					title: "Matugen"
					subtitle: "Run matugen on every change: the wallpaper (when matching colours to it), else the colour scheme, else the accent. Needs matugen installed"
					Switch {
						checked: Settings.matugen
						onToggled: v => Settings.matugen = v
					}
				}
				SettingRow {
					title: "Transparency"
					subtitle: Math.round(Settings.surfaceOpacity * 100) + "% opaque · lower it, then add a compositor blur layer rule (see README)"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: (Settings.surfaceOpacity - 0.2) / 0.8
						onMoved: v => Settings.surfaceOpacity = Math.round((0.2 + v * 0.8) * 20) / 20
					}
				}
				SettingRow {
					title: "Shell darkness"
					subtitle: Math.round(Settings.shellDarkness * 100) + "% · how much darker the bar and notch are than the colour scheme background"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: Settings.shellDarkness / 0.9
						onMoved: v => Settings.shellDarkness = Math.round(v * 0.9 * 20) / 20
					}
				}
				SettingRow {
					title: "Shell lightness"
					subtitle: Math.round(Settings.shellLightness * 100) + "% · lightens the bar and notch toward white, after the darkness above"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: Settings.shellLightness / 0.9
						onMoved: v => Settings.shellLightness = Math.round(v * 0.9 * 20) / 20
					}
				}
				SettingRow {
					title: "Rounded screen corners"
					subtitle: "Round every corner of every screen"
					Switch {
						checked: Settings.screenCorners
						onToggled: v => Settings.screenCorners = v
					}
				}
				SettingRow {
					title: "Snowfall"
					subtitle: "Let it snow over every screen"
					Switch {
						checked: Settings.snow
						onToggled: v => Settings.snow = v
					}
				}
				SettingRow {
					visible: Settings.snow
					title: "Snow amount"
					subtitle: Settings.snowAmount + " flakes per screen"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: (Settings.snowAmount - 20) / 280
						onMoved: v => Settings.snowAmount = Math.round((20 + v * 280) / 10) * 10
					}
				}
			}
			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "hyprland"
				spacing: 8

				SectionLabel {
					text: "Hyprland"
				}
				SettingRow {
					title: "Control the window look"
					subtitle: "Set window rounding, borders and dimming from here, live. Off leaves your Hyprland config alone. Rounding follows Square corners"
					Switch {
						checked: Settings.hyprLook
						onToggled: v => Settings.hyprLook = v
					}
				}
				SettingRow {
					visible: Settings.hyprLook && !Settings.squareCorners
					title: "Window rounding"
					subtitle: Settings.windowRounding + " px"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: Settings.windowRounding / 24
						onMoved: v => Settings.windowRounding = Math.round(v * 24)
					}
				}
				SettingRow {
					visible: Settings.hyprLook
					title: "Inner gaps"
					subtitle: Settings.gapsIn + " px · between windows"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: Settings.gapsIn / 40
						onMoved: v => Settings.gapsIn = Math.round(v * 40)
					}
				}
				SettingRow {
					visible: Settings.hyprLook
					title: "Outer gaps"
					subtitle: Settings.gapsOut + " px · between windows and the screen edge"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: Settings.gapsOut / 80
						onMoved: v => Settings.gapsOut = Math.round(v * 80)
					}
				}
				SettingRow {
					visible: Settings.hyprLook
					title: "Window borders"
					subtitle: "Draw a border around windows"
					Switch {
						checked: Settings.windowBorders
						onToggled: v => Settings.windowBorders = v
					}
				}
				SettingRow {
					visible: Settings.hyprLook && Settings.windowBorders
					title: "Border width"
					subtitle: Settings.windowBorderSize + " px"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: (Settings.windowBorderSize - 1) / 5
						onMoved: v => Settings.windowBorderSize = 1 + Math.round(v * 5)
					}
				}
				SettingRow {
					visible: Settings.hyprLook
					title: "Dim inactive windows"
					subtitle: "Darken the windows that don't have focus"
					Switch {
						checked: Settings.dimInactive
						onToggled: v => Settings.dimInactive = v
					}
				}
				SettingRow {
					visible: Settings.hyprLook && Settings.dimInactive
					title: "Dim strength"
					subtitle: Math.round(Settings.dimStrength * 100) + "%"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: Settings.dimStrength
						onMoved: v => Settings.dimStrength = Math.round(v * 20) / 20
					}
				}
			}
			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "terminal"
				spacing: 8

				SectionLabel {
					text: "Terminal look"
				}
				SettingRow {
					title: "Terminal look"
					subtitle: "One switch for the TUI style: square corners, monospace font, text icons, terminal bar and panels, no motion"
					Switch {
						readonly property bool all: Settings.squareCorners && Settings.monoFont && Settings.textIcons && Settings.tuiBar && Settings.tuiUi && Settings.reduceMotion
						checked: all
						onToggled: v => {
							Settings.squareCorners = v;
							Settings.monoFont = v;
							Settings.textIcons = v;
							Settings.tuiBar = v;
							Settings.tuiUi = v;
							Settings.reduceMotion = v;
						}
					}
				}
				SettingRow {
					title: "Reduce motion"
					subtitle: "No bounce or fades, changes are instant"
					Switch {
						checked: Settings.reduceMotion
						onToggled: v => Settings.reduceMotion = v
					}
				}
				SettingRow {
					title: "Square corners"
					subtitle: "Disable the border radius on the notch, bar, dock and controls"
					Switch {
						checked: Settings.squareCorners
						onToggled: v => Settings.squareCorners = v
					}
				}
				SettingRow {
					title: "Monospace font"
					subtitle: "Use a monospace font for all text"
					Switch {
						checked: Settings.monoFont
						onToggled: v => Settings.monoFont = v
					}
				}
				SettingRow {
					visible: Settings.monoFont
					title: "Monospace family"
					subtitle: "Installed terminal fonts. Departure Mono gives a dot-matrix look"
					Flow {
						Layout.preferredWidth: 360
						spacing: 6
						Repeater {
							model: Theme.monoChoices
							Btn {
								required property string modelData
								label: modelData
								compact: true
								toggleable: true
								toggled: Theme.monoFamily === modelData
								onClicked: Settings.monoFontFamily = modelData
							}
						}
					}
				}
				SettingRow {
					title: "Text icons"
					subtitle: "Show bat, vol, mic... instead of icons in the bar"
					Switch {
						checked: Settings.textIcons
						onToggled: v => Settings.textIcons = v
					}
				}
				SettingRow {
					title: "Terminal panels"
					subtitle: "Inverted-block selection, [x] switches, [████░░] sliders, boxed tiles, upper-case titles"
					Switch {
						checked: Settings.tuiUi
						onToggled: v => Settings.tuiUi = v
					}
				}
				SettingRow {
					title: "Launcher text tags"
					subtitle: "The same tags in the Apps tab instead of icons"
					Switch {
						checked: Settings.launcherTextIcons
						onToggled: v => Settings.launcherTextIcons = v
					}
				}
				SettingRow {
					visible: Settings.launcherTextIcons
					title: "Tag length"
					subtitle: Settings.dockTextLength + " characters (shared with the dock)"
					Btn {
						label: "3"
						compact: true
						toggleable: true
						toggled: Settings.dockTextLength === 3
						onClicked: Settings.dockTextLength = 3
					}
					Btn {
						label: "4"
						compact: true
						toggleable: true
						toggled: Settings.dockTextLength === 4
						onClicked: Settings.dockTextLength = 4
					}
				}
				SettingRow {
					title: "Terminal bar"
					subtitle: "[2] for the active workspace, no workspace pills, a rule along the bar's inner edge"
					Switch {
						checked: Settings.tuiBar
						onToggled: v => Settings.tuiBar = v
					}
				}
			}
			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "home"
				spacing: 8

				SectionLabel {
					text: "Home"
				}
				SettingRow {
					title: "Home layout"
					subtitle: "Grid is editable; the others are fixed. All keep Wi-Fi, Bluetooth, power profile, tray and next event"
				}
				Flow {
					Layout.fillWidth: true
					spacing: 8
					Repeater {
						model: HomeStyles.list
						Rectangle {
							id: styleChip
							required property var modelData
							readonly property bool current: Settings.homeStyle === modelData.id
							width: 150
							height: 54
							radius: current ? Theme.radiusSmall : Theme.radiusMedium
							color: current ? Theme.primaryContainer : Theme.surfaceContainerHigh
							Behavior on radius {
								NumberAnimation {
									duration: Theme.durShort
								}
							}
							Row {
								anchors.centerIn: parent
								spacing: 8
								Icon {
									name: styleChip.modelData.icon
									size: 20
									anchors.verticalCenter: parent.verticalCenter
									color: styleChip.current ? Theme.primaryContainerFg : Theme.surfaceVariantFg
								}
								Txt {
									text: styleChip.modelData.name
									anchors.verticalCenter: parent.verticalCenter
									elide: Text.ElideNone
									role: "label"
									color: styleChip.current ? Theme.primaryContainerFg : Theme.surfaceVariantFg
								}
							}
							MouseArea {
								anchors.fill: parent
								cursorShape: Qt.PointingHandCursor
								onClicked: {
									HomeLayout.editing = false;
									Settings.homeStyle = styleChip.modelData.id;
								}
							}
						}
					}
				}
				SettingRow {
					title: "Date on Home tab"
					subtitle: "Show the date next to the clock in the header"
					Switch {
						checked: Settings.showDateHome
						onToggled: v => Settings.showDateHome = v
					}
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "notch"
				spacing: 8

				SectionLabel {
					text: "Notch"
				}
				SettingRow {
					title: "Open on hover"
					subtitle: "Otherwise click the notch or use IPC"
					Switch {
						checked: Settings.hoverOpen
						onToggled: v => Settings.hoverOpen = v
					}
				}
				SettingRow {
					title: "Home on hover or click"
					subtitle: "Hovering or clicking the notch always opens the Home tab"
					Switch {
						checked: Settings.homeOnHover
						onToggled: v => Settings.homeOnHover = v
					}
				}
				SettingRow {
					title: "Autohide"
					subtitle: "Slide the idle notch off screen; hover the top edge to bring it back"
					Switch {
						checked: Settings.autohide
						onToggled: v => Settings.autohide = v
					}
				}
				SettingRow {
					title: "Full bar"
					subtitle: "Stretch the idle notch along the whole screen edge; it still opens as a notch. Takes screen space unless Autohide is on"
					Switch {
						checked: Settings.fullBar
						onToggled: v => Settings.fullBar = v
					}
				}
				SettingRow {
					title: "Show on all screens"
					subtitle: "Otherwise only on the first screen"
					Switch {
						checked: Settings.allScreens
						onToggled: v => Settings.allScreens = v
					}
				}
				SettingRow {
					title: "Clock on closed notch"
					subtitle: "Show the time in the middle while idle"
					Switch {
						checked: Settings.showClock
						onToggled: v => Settings.showClock = v
					}
				}
				SettingRow {
					title: "Date on closed notch"
					subtitle: "Show the date in the middle while idle"
					Switch {
						checked: Settings.showDate
						onToggled: v => Settings.showDate = v
					}
				}
				SettingRow {
					title: "Battery on closed notch"
					subtitle: "Show the battery percentage while idle"
					Switch {
						checked: Settings.showBattery
						onToggled: v => Settings.showBattery = v
					}
				}
				SettingRow {
					title: "Built-in lock screen"
					subtitle: "Lock button uses this instead of hyprlock"
					Switch {
						checked: Settings.builtinLock
						onToggled: v => Settings.builtinLock = v
					}
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "notifications"
				spacing: 8

				SectionLabel {
					text: "Notifications"
				}
				SettingRow {
					title: "Do not disturb"
					subtitle: "Notifications are kept, but not shown"
					Switch {
						checked: Settings.dnd
						onToggled: v => Settings.dnd = v
					}
				}
				SettingRow {
					title: "Notification time"
					subtitle: (Settings.notifTimeout / 1000) + " seconds on the notch"
					Btn {
						icon: "remove"
						tooltip: "Remove"
						implicitWidth: 40
						implicitHeight: 40
						onClicked: Settings.notifTimeout = Math.max(2000, Settings.notifTimeout - 1000)
					}
					Btn {
						icon: "add"
						tooltip: "Add"
						implicitWidth: 40
						implicitHeight: 40
						onClicked: Settings.notifTimeout = Math.min(30000, Settings.notifTimeout + 1000)
					}
				}
				SettingRow {
					title: "Caffeine on"
					Field {
						implicitWidth: 300
						text: Settings.caffeineOnMessage
						onEdited: v => Settings.caffeineOnMessage = v
					}
				}
				SettingRow {
					title: "Caffeine off"
					Field {
						implicitWidth: 300
						text: Settings.caffeineOffMessage
						onEdited: v => Settings.caffeineOffMessage = v
					}
				}
				SettingRow {
					title: "Microphone live"
					Field {
						implicitWidth: 300
						text: Settings.micOnMessage
						onEdited: v => Settings.micOnMessage = v
					}
				}
				SettingRow {
					title: "Microphone muted"
					Field {
						implicitWidth: 300
						text: Settings.micOffMessage
						onEdited: v => Settings.micOffMessage = v
					}
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "datetime"
				spacing: 8

				SectionLabel {
					text: "Date and time"
				}
				SettingRow {
					title: "24-hour clock"
					Switch {
						checked: Settings.use24h
						onToggled: v => Settings.use24h = v
					}
				}
				SettingRow {
					title: "Week starts on Monday"
					Switch {
						checked: Settings.weekStartsMonday
						onToggled: v => {
							Settings.weekStartsMonday = v;
							Gcal.weekStart = Gcal.startOfWeek(Gcal.today);
							Gcal.refresh();
						}
					}
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "calendar"
				spacing: 8

				SectionLabel {
					text: "Calendar"
				}
				SettingRow {
					title: "Local calendar"
					subtitle: "Always available. Events are stored in ~/.config/quickshell-notch/calendar.json"
				}
				SettingRow {
					title: Gcal.authState === "ready" ? "Google Calendar connected" : "Google Calendar"
					subtitle: Gcal.authState === "ready" ? "Google events are shown next to your local ones" : Gcal.authState === "no-client" ? "Optional. Missing " + Gcal.clientFile : "Optional. Sign in to also show your Google events"
					Btn {
						visible: Gcal.authState === "ready"
						label: "Sign out"
						onClicked: Gcal.logout()
					}
					Btn {
						visible: Gcal.authState === "logged-out"
						label: Gcal.loggingIn ? "Waiting for browser…" : "Sign in"
						variant: 1
						enabled: !Gcal.loggingIn
						onClicked: Gcal.login()
					}
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "dock"
				spacing: 8

				SectionLabel {
					text: "Dock"
				}
				SettingRow {
					title: "Show dock"
					subtitle: "Pinned and running apps, plus the trash"
					Switch {
						checked: Settings.dockEnabled
						onToggled: v => Settings.dockEnabled = v
					}
				}
				SettingRow {
					title: "Position"
					subtitle: "Screen edge the dock is attached to"
				}
				EdgePicker {
					value: Settings.dockEdge
					onPicked: edge => Settings.dockEdge = edge
				}
				SettingRow {
					title: "Autohide"
					subtitle: "Slide the dock off screen; hover the edge to bring it back. Otherwise it reserves space"
					Switch {
						checked: Settings.dockAutohide
						onToggled: v => Settings.dockAutohide = v
					}
				}
				SettingRow {
					title: "Show on all screens"
					subtitle: "Otherwise only on the first screen"
					Switch {
						checked: Settings.dockAllScreens
						onToggled: v => Settings.dockAllScreens = v
					}
				}
				SettingRow {
					title: "Icon style"
					subtitle: "Recolour app icons, like macOS Tahoe"
				}
				Flow {
					Layout.fillWidth: true
					spacing: 8
					Repeater {
						model: [{ id: "default", name: "Default", icon: "palette" }, { id: "dark", name: "Dark", icon: "dark_mode" }, { id: "tinted", name: "Tinted", icon: "format_color_fill" }, { id: "mono", name: "Mono", icon: "contrast" }, { id: "clear", name: "Clear", icon: "blur_on" }]
						Rectangle {
							id: iconChip
							required property var modelData
							readonly property bool current: Settings.dockIconStyle === modelData.id
							width: 92
							height: 64
							radius: current ? Theme.radiusSmall : Theme.radiusMedium
							color: current ? Theme.primaryContainer : Theme.surfaceContainerHigh
							border.width: Theme.controlBorder
							border.color: Theme.outlineVariant
							Behavior on color {
								ColorAnimation {
									duration: Theme.durShort
								}
							}
							Behavior on radius {
								NumberAnimation {
									duration: Theme.durShort
								}
							}
							Column {
								anchors.centerIn: parent
								spacing: 4
								Icon {
									anchors.horizontalCenter: parent.horizontalCenter
									name: iconChip.modelData.icon
									size: 22
									color: iconChip.current ? Theme.primaryContainerFg : Theme.surfaceFg
								}
								Txt {
									anchors.horizontalCenter: parent.horizontalCenter
									text: iconChip.modelData.name
									role: "label"
									color: iconChip.current ? Theme.primaryContainerFg : Theme.surfaceFg
								}
							}
							MouseArea {
								anchors.fill: parent
								cursorShape: Qt.PointingHandCursor
								onClicked: Settings.dockIconStyle = iconChip.modelData.id
							}
						}
					}
				}
				SettingRow {
					title: "Icon shape"
					subtitle: "Tile behind each icon. Running apps accentuate the shape (squircle squares up, cookie and clover deepen). Original keeps icons as they are"
				}
				Flow {
					Layout.fillWidth: true
					spacing: 8
					Repeater {
						model: [{ id: "original", name: "Original" }, { id: "squircle", name: "Squircle" }, { id: "circle", name: "Circle" }, { id: "cookie", name: "Cookie" }, { id: "clover", name: "Clover" }]
						Rectangle {
							id: shapeChip
							required property var modelData
							readonly property bool current: Settings.dockIconShape === modelData.id
							width: 92
							height: 76
							radius: current ? Theme.radiusSmall : Theme.radiusMedium
							color: current ? Theme.primaryContainer : Theme.surfaceContainerHigh
							border.width: Theme.controlBorder
							border.color: Theme.outlineVariant
							Behavior on color {
								ColorAnimation {
									duration: Theme.durShort
								}
							}
							Behavior on radius {
								NumberAnimation {
									duration: Theme.durShort
								}
							}
							Column {
								anchors.centerIn: parent
								spacing: 4
								Item {
									anchors.horizontalCenter: parent.horizontalCenter
									width: 36
									height: 36
									ShapeTile {
										visible: shapeChip.modelData.id !== "original"
										anchors.fill: parent
										kind: shapeChip.modelData.id
										morph: shapeChip.current ? 1 : 0
										fillColor: shapeChip.current ? Theme.primary : Theme.surfaceContainerHighest
									}
									Icon {
										visible: shapeChip.modelData.id === "original"
										anchors.centerIn: parent
										name: "web_asset"
										size: 22
										color: shapeChip.current ? Theme.primaryContainerFg : Theme.surfaceFg
									}
								}
								Txt {
									anchors.horizontalCenter: parent.horizontalCenter
									text: shapeChip.modelData.name
									role: "label"
									color: shapeChip.current ? Theme.primaryContainerFg : Theme.surfaceFg
								}
							}
							MouseArea {
								anchors.fill: parent
								cursorShape: Qt.PointingHandCursor
								onClicked: Settings.dockIconShape = shapeChip.modelData.id
							}
						}
					}
				}
				SettingRow {
					visible: Settings.dockIconStyle === "tinted"
					title: "Tint colour"
					subtitle: "Accent used to recolour the icons"
					Repeater {
						model: [{ id: "primary", c: Theme.primary }, { id: "secondary", c: Theme.secondaryContainerFg }, { id: "tertiary", c: Theme.tertiary }, { id: "wallpaper", c: Wallpaper.palette ? Wallpaper.palette.primary : Theme.surfaceContainerHighest, icon: "image" }, { id: "custom", c: Qt.color(Settings.dockIconColor).valid ? Settings.dockIconColor : Theme.primary, icon: "colorize" }]
						Rectangle {
							id: tintDot
							required property var modelData
							width: 32
							height: 32
							radius: Settings.dockIconTint === modelData.id ? Theme.r(10) : Theme.r(16)
							color: modelData.c
							border.width: Settings.dockIconTint === modelData.id ? 3 : 0
							border.color: Theme.surfaceFg
							Behavior on radius {
								NumberAnimation {
									duration: Theme.durShort
								}
							}
							Icon {
								visible: tintDot.modelData.icon !== undefined
								anchors.centerIn: parent
								name: tintDot.modelData.icon ?? ""
								size: 16
								color: Theme.surfaceFg
							}
							MouseArea {
								anchors.fill: parent
								cursorShape: Qt.PointingHandCursor
								onClicked: Settings.dockIconTint = tintDot.modelData.id
							}
						}
					}
				}
				SettingRow {
					visible: Settings.dockIconStyle === "tinted" && Settings.dockIconTint === "custom"
					title: "Custom colour"
					subtitle: "Hex value, e.g. #ff6b81"
					Field {
						implicitWidth: 140
						text: Settings.dockIconColor
						onEdited: v => {
							const c = v.trim().startsWith("#") ? v.trim() : "#" + v.trim();
							if (/^#([0-9a-fA-F]{6})$/.test(c))
								Settings.dockIconColor = c;
						}
					}
				}
				SettingRow {
					visible: Settings.dockIconStyle === "tinted" && Settings.dockIconTint === "wallpaper"
					title: "Wallpaper colour"
					subtitle: Settings.wallpaper === "" ? "Pick a wallpaper on the Wallpaper page first (needs ImageMagick)" : Wallpaper.palette ? "Extracted from the current wallpaper" : "Extracting…"
				}
				SettingRow {
					visible: Settings.dockIconStyle === "tinted"
					title: "Tint brightness"
					subtitle: Math.round(Settings.dockTintShadow * 100) + "% · how bright the dark parts of the icon stay"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: Settings.dockTintShadow / 0.8
						onMoved: v => Settings.dockTintShadow = Math.round(v * 0.8 * 100) / 100
					}
				}
				SettingRow {
					visible: Settings.dockIconStyle === "tinted"
					title: "Tint contrast"
					subtitle: Settings.dockTintContrast.toFixed(1) + "× · separation between light and dark parts"
					WavySlider {
						Layout.preferredWidth: 180
						wavy: false
						value: (Settings.dockTintContrast - 0.5) / 2
						onMoved: v => Settings.dockTintContrast = Math.round((0.5 + v * 2) * 10) / 10
					}
					Btn {
						icon: "restart_alt"
						tooltip: "Restart alt"
						implicitWidth: 40
						implicitHeight: 40
						onClicked: {
							Settings.dockTintShadow = 0.28;
							Settings.dockTintContrast = 1.5;
						}
					}
				}
				SettingRow {
					title: "Text tags"
					subtitle: "Show a short tag (FIR, VSC) in the icon's main colour instead of the icon"
					Switch {
						checked: Settings.dockTextIcons
						onToggled: v => Settings.dockTextIcons = v
					}
				}
				SettingRow {
					visible: Settings.dockTextIcons
					title: "Tag length"
					subtitle: Settings.dockTextLength + " characters"
					Btn {
						label: "3"
						compact: true
						toggleable: true
						toggled: Settings.dockTextLength === 3
						onClicked: Settings.dockTextLength = 3
					}
					Btn {
						label: "4"
						compact: true
						toggleable: true
						toggled: Settings.dockTextLength === 4
						onClicked: Settings.dockTextLength = 4
					}
				}
				SettingRow {
					title: "Icon size"
					subtitle: Settings.dockIconSize + " px"
					Btn {
						icon: "remove"
						tooltip: "Remove"
						implicitWidth: 40
						implicitHeight: 40
						onClicked: Settings.dockIconSize = Math.max(28, Settings.dockIconSize - 4)
					}
					Btn {
						icon: "add"
						tooltip: "Add"
						implicitWidth: 40
						implicitHeight: 40
						onClicked: Settings.dockIconSize = Math.min(72, Settings.dockIconSize + 4)
					}
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "wallpaper"
				spacing: 8

				SectionLabel {
					text: "Wallpaper"
				}
				SettingRow {
					title: "Wallpaper follows colour scheme"
					subtitle: Settings.wallpaperCustom ? "Custom wallpaper picked: scheme changes leave it alone. Toggle to go back to the scheme's own" : "Picking a colour scheme also sets its bundled wallpaper. Picking one below makes it custom"
					Switch {
						checked: Settings.schemeWallpaper && !Settings.wallpaperCustom
						onToggled: v => {
							Settings.schemeWallpaper = v;
							Settings.wallpaperCustom = false;
							if (v)
								Wallpaper.applyScheme(Settings.colorscheme);
						}
					}
				}
				SettingRow {
					title: "Solid colour wallpaper"
					subtitle: "Fill the desktop with the theme's shell colour, like the TUI lock screen. Follows colour scheme changes"
					Switch {
						checked: Settings.solidWallpaper
						onToggled: v => Settings.solidWallpaper = v
					}
				}
				SettingRow {
					title: "Match colours to wallpaper"
					subtitle: "Generate the theme from the chosen wallpaper. Replaces the accent and colour scheme"
					Switch {
						checked: Settings.wallpaperColors
						onToggled: v => Settings.wallpaperColors = v
					}
				}
				SettingRow {
					title: "Tint the background"
					subtitle: "Use a dark shade of the wallpaper colour instead of near-black"
					enabled: Settings.wallpaperColors
					opacity: enabled ? 1 : 0.5
					Switch {
						checked: Settings.wallpaperTintBg
						onToggled: v => Settings.wallpaperTintBg = v
					}
				}
				SettingRow {
					title: "Wallpaper folder"
					subtitle: "~/Pictures/Wallpapers · " + Wallpaper.files.length + " images"
					Btn {
						icon: "refresh"
						tooltip: "Refresh"
						implicitWidth: 40
						implicitHeight: 40
						onClicked: Wallpaper.reload()
					}
				}
				Flow {
					Layout.fillWidth: true
					spacing: 6
					visible: Wallpaper.folders.length > 0
					Repeater {
						model: [""].concat(Wallpaper.folders)
						Btn {
							required property string modelData
							compact: true
							label: modelData === "" ? "All" : modelData
							toggleable: true
							toggled: Wallpaper.folderFilter === modelData
							toggledRadius: 14
							onClicked: Wallpaper.folderFilter = modelData
						}
					}
				}
				// decoding every thumbnail is costly, so the grid is only filled while this page is shown
				Flow {
					id: thumbs
					Layout.fillWidth: true
					spacing: 8
					readonly property int columns: 3
					Repeater {
						model: root.pageId === "wallpaper" ? Wallpaper.filtered : []
						Item {
							id: thumb
							required property var modelData
							readonly property bool current: Settings.wallpaper === modelData.path
							width: Math.floor((thumbs.width - (thumbs.columns - 1) * thumbs.spacing) / thumbs.columns)
							height: Math.round(width * 0.62)
							RoundedImage {
								anchors.fill: parent
								radius: thumb.current ? Theme.radiusSmall : Theme.radiusMedium
								source: "file://" + thumb.modelData.path
								Behavior on radius {
									NumberAnimation {
										duration: Theme.durShort
									}
								}
							}
							Rectangle {
								anchors.fill: parent
								radius: thumb.current ? Theme.radiusSmall : Theme.radiusMedium
								color: "transparent"
								border.width: thumb.current ? 3 : area.containsMouse ? 2 : 0
								border.color: thumb.current ? Theme.primary : Theme.outline
							}
							MouseArea {
								id: area
								anchors.fill: parent
								hoverEnabled: true
								cursorShape: Qt.PointingHandCursor
								onClicked: Wallpaper.apply(thumb.modelData.path)
							}
						}
					}
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "bar"
				spacing: 8

				SectionLabel {
					text: "Full bar"
				}
				SettingRow {
					title: "Full bar"
					subtitle: "Stretch the idle notch along the whole screen edge; it still opens as a notch. Takes screen space unless Autohide is on"
					Switch {
						checked: Settings.fullBar
						onToggled: v => Settings.fullBar = v
					}
				}
				SettingRow {
					title: "Height"
					subtitle: "Thickness of the bar in pixels"
					Btn {
						icon: "remove"
						tooltip: "Remove"
						compact: true
						iconSize: 18
						onClicked: Settings.barHeight = Math.max(28, Settings.barHeight - 2)
					}
					Txt {
						width: 44
						height: 34
						horizontalAlignment: Text.AlignHCenter
						verticalAlignment: Text.AlignVCenter
						text: Settings.barHeight
						font.weight: Font.Bold
					}
					Btn {
						icon: "add"
						tooltip: "Add"
						compact: true
						iconSize: 18
						onClicked: Settings.barHeight = Math.min(72, Settings.barHeight + 2)
					}
				}
				SettingRow {
					title: "Item backgrounds"
					subtitle: "Show a pill behind each bar item. Off leaves icons and text bare"
					Switch {
						checked: Settings.barPills
						onToggled: v => Settings.barPills = v
					}
				}
				SettingRow {
					title: "No padding"
					subtitle: "Items hug their content and the bar runs edge to edge, like a terminal status line"
					Switch {
						checked: Settings.barFlush
						onToggled: v => Settings.barFlush = v
					}
				}
				SettingRow {
					title: "Status line preset"
					subtitle: "No item backgrounds, no padding, 16 px gap, 28 px tall. Then bracket or bold items below, and give one a colour for a mode tag"
					Btn {
						label: "Apply"
						compact: true
						onClicked: {
							Settings.barPills = false;
							Settings.barFlush = true;
							Settings.barGap = 16;
							Settings.barHeight = 28;
						}
					}
				}
				SettingRow {
					title: "Item gap"
					subtitle: "Space between bar items in pixels. Auto is wider with backgrounds, tighter without"
					Btn {
						label: "Auto"
						compact: true
						toggleable: true
						toggled: Settings.barGap < 0
						onClicked: Settings.barGap = -1
					}
					Btn {
						icon: "remove"
						tooltip: "Remove"
						compact: true
						iconSize: 18
						onClicked: Settings.barGap = Math.max(0, Settings.barGapEff - 1)
					}
					Txt {
						width: 44
						height: 34
						horizontalAlignment: Text.AlignHCenter
						verticalAlignment: Text.AlignVCenter
						text: Settings.barGapEff
						font.weight: Font.Bold
					}
					Btn {
						icon: "add"
						tooltip: "Add"
						compact: true
						iconSize: 18
						onClicked: Settings.barGap = Math.min(40, Settings.barGapEff + 1)
					}
				}
				SectionLabel {
					text: "Items"
				}
				BarEditor {
					Layout.fillWidth: true
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "placement"
				spacing: 8

				SectionLabel {
					text: "Notch and home"
				}
				SettingRow {
					title: "Notch position"
					subtitle: "Where the idle notch sits and where Home opens"
				}
				PlacementPicker {
					value: Settings.notchEdge + ":" + Settings.notchAlign
					onPicked: v => {
						const p = v.split(":");
						Settings.notchEdge = p[0];
						Settings.notchAlign = p[1];
					}
				}

				SectionLabel {
					text: "When opened with a shortcut"
				}
				Repeater {
					model: [{ id: "apps", name: "Application launcher" }, { id: "clipboard", name: "Clipboard manager" }, { id: "calendar", name: "Calendar" }, { id: "notifications", name: "Notifications" }, { id: "power", name: "Power menu" }, { id: "record", name: "Screen recorder" }, { id: "settings", name: "Settings" }, { id: "popup", name: "Notification popup" }]
					ColumnLayout {
						id: ctx
						required property var modelData
						property bool expanded: false
						readonly property string stored: (Settings.placements || {})[modelData.id] || ""
						Layout.fillWidth: true
						spacing: 8
						SettingRow {
							title: ctx.modelData.name
							subtitle: ctx.stored === "" ? "Same as notch" : Settings.placementLabel(ctx.stored)
							Btn {
								icon: "chevron_right"
								tooltip: "Next"
								implicitWidth: 40
								implicitHeight: 40
								rotation: ctx.expanded ? 270 : 90
								Behavior on rotation {
									NumberAnimation {
										duration: Theme.durMedium
										easing.type: Easing.OutCubic
									}
								}
								onClicked: ctx.expanded = !ctx.expanded
							}
						}
						PlacementPicker {
							visible: ctx.expanded
							allowInherit: true
							value: ctx.stored
							onPicked: v => Settings.setPlacement(ctx.modelData.id, v)
						}
					}
				}
			}

			Loader {
				Layout.fillWidth: true
				active: root.pageId === "lock"
				visible: active
				sourceComponent: LockEditor {}
			}

			ColumnLayout {
				Layout.fillWidth: true
				visible: root.pageId === "presets"
				spacing: 8

				SectionLabel {
					text: "Presets"
				}
				SettingRow {
					title: "Save current settings"
					subtitle: "Style, colours, layout, bar, dock, wallpaper and the rest. Saving under an existing name overwrites it"
				}
				RowLayout {
					Layout.fillWidth: true
					spacing: 8
					Field {
						id: presetName
						Layout.fillWidth: true
						icon: "bookmark"
						placeholder: "Preset name"
						onAccepted: saveBtn.clicked()
					}
					Btn {
						id: saveBtn
						icon: "save"
						label: "Save"
						variant: 1
						onClicked: {
							if (Presets.save(presetName.text))
								presetName.text = "";
						}
					}
				}
				SectionLabel {
					text: "Saved"
				}
				Txt {
					visible: Presets.names.length === 0
					text: "No presets yet"
					color: Theme.surfaceVariantFg
				}
				Repeater {
					model: Presets.names
					ColumnLayout {
						id: pr
						required property string modelData
						readonly property bool current: Presets.active === modelData
						property bool renaming: false
						property bool confirmDelete: false
						Layout.fillWidth: true
						spacing: 8
						Timer {
							running: pr.confirmDelete
							interval: 3000
							onTriggered: pr.confirmDelete = false
						}
						SettingRow {
							title: pr.modelData
							subtitle: pr.current ? "Active" : ""
							Btn {
								icon: "check"
								label: "Apply"
								variant: pr.current ? 1 : 0
								onClicked: Presets.apply(pr.modelData)
							}
							Btn {
								icon: "save"
								tooltip: "Save"
								implicitWidth: 40
								implicitHeight: 40
								iconSize: 18
								onClicked: Presets.save(pr.modelData)
							}
							Btn {
								icon: "edit"
								tooltip: "Edit"
								implicitWidth: 40
								implicitHeight: 40
								iconSize: 18
								toggleable: true
								toggled: pr.renaming
								onClicked: {
									pr.renaming = !pr.renaming;
									renameField.text = pr.modelData;
									if (pr.renaming)
										renameField.forceFocus();
								}
							}
							Btn {
								icon: pr.confirmDelete ? "check" : "delete"
								variant: pr.confirmDelete ? 3 : 2
								implicitWidth: 40
								implicitHeight: 40
								iconSize: 18
								onClicked: {
									if (pr.confirmDelete)
										Presets.remove(pr.modelData);
									else
										pr.confirmDelete = true;
								}
							}
						}
						Field {
							id: renameField
							Layout.fillWidth: true
							visible: pr.renaming
							icon: "edit"
							placeholder: "New name"
							onAccepted: {
								if (Presets.rename(pr.modelData, text))
									pr.renaming = false;
							}
						}
					}
				}
				Txt {
					text: "Save button on a row overwrites it with the current settings"
					role: "label"
					color: Theme.surfaceVariantFg
				}
			}
		}
	}
}
