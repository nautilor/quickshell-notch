import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Settings page body for the lock screen: a live preview where the elements are dragged onto a snapping
// grid, and the options of the selected element.
GridLayout {
	id: root

	// floating window: preview on the left, options on the right
	property bool wide: false
	property string selected: "clock"
	readonly property var cfg: LockLayout.resolve(Settings.lockLayout, selected)
	readonly property var type: LockLayout.types[selected]

	columns: wide ? 2 : 1
	columnSpacing: 20
	rowSpacing: 8

	ColumnLayout {
		Layout.fillWidth: true
		Layout.alignment: Qt.AlignTop
		spacing: 8

	RowLayout {
		visible: !root.wide
		Layout.fillWidth: true
		SectionLabel {
			Layout.fillWidth: true
			text: "Lock screen"
		}
		Btn {
			icon: "open_in_new"
			tooltip: "Open in window"
			variant: 2
			iconSize: 18
			compact: true
			onClicked: LockLayout.openEditor()
		}
	}
	Txt {
		Layout.fillWidth: true
		text: "Drag the elements to place them; they snap to the grid. Click one to change its look."
		role: "label"
		color: Theme.surfaceVariantFg
		wrapMode: Text.WordWrap
		elide: Text.ElideNone
	}

	// preview: the real lock screen elements on a 1920x1080 stage, shrunk to fit
	Rectangle {
		id: frame
		Layout.fillWidth: true
		Layout.preferredHeight: width * 9 / 16
		radius: Theme.radiusMedium
		color: Theme.notchSolid
		clip: true

		Image {
			anchors.fill: parent
			source: Settings.lockWallpaper !== "" ? "file://" + Settings.lockWallpaper : ""
			fillMode: Image.PreserveAspectCrop
			asynchronous: true
			sourceSize.width: 640
		}
		Rectangle {
			anchors.fill: parent
			color: Qt.alpha(Theme.notchSolid, Settings.lockWallpaper !== "" ? 0.6 : 0)
		}

		Item {
			id: stage
			width: 1920
			height: 1080
			scale: frame.width / 1920
			transformOrigin: Item.TopLeft

			LockScene {
				anchors.fill: parent
				layout: Settings.lockLayout
				editing: true
				selected: root.selected
				handleScale: 1 / stage.scale
				name: LockCtl.fullName
				avatar: Settings.lockAvatar
				onMoved: (id, x, y) => LockLayout.patch(id, { x: x, y: y })
				onPicked: id => root.selected = id
			}
		}
	}

	}

	ColumnLayout {
		Layout.preferredWidth: root.wide ? 340 : -1
		Layout.fillWidth: !root.wide
		Layout.alignment: Qt.AlignTop
		spacing: 8

	SectionLabel {
		text: "Presets"
	}
	Flow {
		Layout.fillWidth: true
		spacing: 8
		Repeater {
			model: LockLayout.presets
			Rectangle {
				id: pc
				required property var modelData
				width: 116
				height: 98
				radius: Theme.radiusMedium
				color: pcArea.containsMouse ? Theme.surfaceContainerHighest : Theme.surfaceContainerHigh

				// thumbnail: each element as a block at its place on the grid
				Rectangle {
					id: thumb
					x: 8
					y: 8
					width: parent.width - 16
					height: width * 9 / 16
					radius: 6
					color: Theme.notchSolid
					clip: true
					Repeater {
						model: LockLayout.order
						Rectangle {
							required property string modelData
							readonly property var c: LockLayout.resolve(LockLayout.presetLayout(pc.modelData.id), modelData)
							readonly property var fp: LockLayout.footprint(modelData, c.style)
							visible: modelData === "auth" || c.on
							width: fp[0] * c.scale / LockLayout.cols * thumb.width
							height: fp[1] * c.scale / LockLayout.rows * thumb.height
							x: c.x / LockLayout.cols * thumb.width - width / 2
							y: c.y / LockLayout.rows * thumb.height - height / 2
							radius: 2
							color: modelData === "clock" ? Theme.primary : modelData === "auth" ? Theme.outline : modelData === "weather" ? Theme.secondary : modelData === "media" ? Theme.tertiary : Theme.tertiaryContainerFg
							opacity: 0.9
						}
					}
				}
				Txt {
					anchors.bottom: parent.bottom
					anchors.bottomMargin: 6
					anchors.horizontalCenter: parent.horizontalCenter
					text: pc.modelData.name
					role: "label"
				}
				MouseArea {
					id: pcArea
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: LockLayout.applyPreset(pc.modelData.id)
				}
			}
		}
	}

	// which element the options below belong to
	Flow {
		Layout.fillWidth: true
		spacing: 8
		Repeater {
			model: LockLayout.order
			Btn {
				required property string modelData
				readonly property var t: LockLayout.types[modelData]
				icon: t.icon
				label: t.title
				iconSize: 18
				toggleable: true
				toggled: root.selected === modelData
				implicitHeight: 38
				opacity: LockLayout.resolve(Settings.lockLayout, modelData).on ? 1 : 0.55
				onClicked: root.selected = modelData
			}
		}
	}

	SettingRow {
		visible: root.selected !== "auth"
		title: "Show " + root.type.title.toLowerCase()
		subtitle: root.selected === "events" ? "Anyone at the screen can read your events" : root.selected === "weather" ? "Needs a network connection" : ""
		Switch {
			checked: root.cfg.on
			onToggled: v => LockLayout.patch(root.selected, { on: v })
		}
	}

	SectionLabel {
		text: "Style"
	}
	Flow {
		Layout.fillWidth: true
		spacing: 8
		Repeater {
			model: root.type.styles
			Btn {
				required property var modelData
				label: modelData.name
				toggleable: true
				toggled: root.cfg.style === modelData.id
				implicitHeight: 38
				onClicked: LockLayout.patch(root.selected, { style: modelData.id })
			}
		}
	}

	SettingRow {
		title: "Size"
		subtitle: Math.round(root.cfg.scale * 100) + "%"
		Btn {
			icon: "remove"
			tooltip: "Smaller"
			compact: true
			iconSize: 18
			onClicked: LockLayout.patch(root.selected, { scale: Math.max(0.6, Math.round((root.cfg.scale - 0.1) * 10) / 10) })
		}
		Btn {
			icon: "add"
			tooltip: "Larger"
			compact: true
			iconSize: 18
			onClicked: LockLayout.patch(root.selected, { scale: Math.min(1.6, Math.round((root.cfg.scale + 0.1) * 10) / 10) })
		}
	}

	SettingRow {
		visible: root.selected === "clock"
		title: "Show date"
		Switch {
			checked: root.cfg.date !== false
			onToggled: v => LockLayout.patch("clock", { date: v })
		}
	}

	SettingRow {
		visible: root.selected === "weather"
		title: "Location"
		subtitle: "Empty = guessed from your IP address"
		Field {
			implicitWidth: 220
			text: Settings.weatherLocation
			placeholder: "City"
			onEdited: v => Settings.weatherLocation = v
		}
	}
	SettingRow {
		visible: root.selected === "weather"
		title: "Fahrenheit"
		Switch {
			checked: Settings.weatherFahrenheit
			onToggled: v => Settings.weatherFahrenheit = v
		}
	}

	Btn {
		icon: "restart_alt"
		label: "Reset layout"
		variant: 2
		onClicked: LockLayout.reset()
	}
	}
}
