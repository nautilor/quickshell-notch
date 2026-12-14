import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Google-Calendar-style week view: overlapping events share the column width side by side.
Item {
	id: root

	readonly property real hourH: 46
	readonly property real gutter: 46
	property var selectedEvent: null
	// day column an event is being dragged out of; kept above its neighbours so the event stays visible over them
	property int dragCol: -1
	property date now: new Date()

	readonly property var days: {
		const out = [];
		for (let i = 0; i < 7; i++)
			out.push(Gcal.addDays(Gcal.weekStart, i));
		return out;
	}

	Timer {
		interval: 30000
		running: root.visible
		repeat: true
		onTriggered: root.now = new Date()
	}

	function readableOn(c) {
		const col = Qt.color(c);
		return (0.299 * col.r + 0.587 * col.g + 0.114 * col.b) > 0.58 ? "#1b1b1f" : "#ffffff";
	}

	function scrollToNow() {
		const target = Math.max(0, ((Gcal.sameDay(Gcal.today, root.now) && Gcal.weekStart <= root.now && root.now < Gcal.addDays(Gcal.weekStart, 7)) ? root.now.getHours() - 1 : 8) * hourH);
		grid.contentY = Math.min(target, Math.max(0, grid.contentHeight - grid.height));
	}

	// a failed drag-move has no editor open to show its error
	Connections {
		target: Gcal
		function onEditFinished(ok, message) {
			if (!ok && !editor.visible)
				Gcal.error = message;
		}
	}

	Component.onCompleted: {
		Gcal.today = new Date();
		Qt.callLater(scrollToNow);
	}

	// fetch after the open animation settles so the result does not rebuild the grid mid-transition
	Timer {
		interval: 450
		running: true
		onTriggered: Gcal.refresh(false)
	}

	// ---- week view ----
	ColumnLayout {
		anchors.fill: parent
		spacing: 6

		RowLayout {
			Layout.fillWidth: true
			spacing: 6

			Txt {
				text: {
					const a = Gcal.weekStart, b = Gcal.addDays(a, 6);
					return a.getMonth() === b.getMonth() ? Qt.formatDate(a, "MMMM yyyy") : Qt.formatDate(a, "MMM") + " – " + Qt.formatDate(b, "MMM yyyy");
				}
				role: "headline"
				font.weight: Font.Bold
				Layout.fillWidth: true
			}
			Txt {
				visible: Gcal.error !== ""
				text: Gcal.error
				color: Theme.error
				role: "label"
			}
			LoadingIndicator {
				running: Gcal.loading
				size: 20
				color: Theme.primary
			}
			Btn {
				icon: "chevron_left"
				tooltip: "Previous"
				variant: 2
				implicitWidth: 38
				implicitHeight: 38
				onClicked: Gcal.shiftWeek(-1)
			}
			Btn {
				label: "Today"
				implicitHeight: 38
				onClicked: {
					Gcal.goToday();
					root.scrollToNow();
				}
			}
			Btn {
				icon: "chevron_right"
				tooltip: "Next"
				variant: 2
				implicitWidth: 38
				implicitHeight: 38
				onClicked: Gcal.shiftWeek(1)
			}
			Btn {
				icon: "refresh"
				tooltip: "Refresh"
				variant: 2
				implicitWidth: 38
				implicitHeight: 38
				onClicked: Gcal.refresh()
			}
		}

		// day headers
		Row {
			Layout.fillWidth: true
			Layout.preferredHeight: 48
			Item {
				width: root.gutter
				height: 1
			}
			Repeater {
				model: root.days
				Item {
					required property date modelData
					readonly property bool isToday: Gcal.sameDay(modelData, root.now)
					width: (parent.width - root.gutter) / 7
					height: 48
					Column {
						anchors.centerIn: parent
						spacing: 2
						Txt {
							anchors.horizontalCenter: parent.horizontalCenter
							text: Qt.formatDate(modelData, "ddd").toUpperCase()
							role: "label"
							font.weight: Font.Medium
							color: isToday ? Theme.primary : Theme.surfaceVariantFg
						}
						Rectangle {
							width: 30
							height: 30
							radius: isToday ? Theme.r(15) : Theme.r(10)
							color: isToday ? Theme.primary : "transparent"
							anchors.horizontalCenter: parent.horizontalCenter
							Txt {
								anchors.centerIn: parent
								text: modelData.getDate()
								role: "title"
								font.weight: Font.Bold
								color: isToday ? Theme.primaryFg : Theme.surfaceFg
							}
						}
					}
				}
			}
		}

		// all-day strip
		Row {
			id: allDayRow
			Layout.fillWidth: true
			readonly property int rows: {
				let m = 0;
				for (const d of root.days)
					m = Math.max(m, Gcal.allDayOf(d).length);
				return Math.min(m, 3);
			}
			Layout.preferredHeight: rows > 0 ? rows * 22 + 4 : 0
			visible: rows > 0
			Item {
				width: root.gutter
				height: 1
				Txt {
					anchors.right: parent.right
					anchors.rightMargin: 8
					text: "all‑day"
					role: "label"
					color: Theme.outlineText
				}
			}
			Repeater {
				model: root.days
				Column {
					id: adCol
					required property date modelData
					readonly property var list: Gcal.allDayOf(modelData)
					width: (parent.width - root.gutter) / 7
					spacing: 2
					Repeater {
						model: adCol.list.slice(0, 3)
						Rectangle {
							required property var modelData
							width: adCol.width - 4
							x: 2
							height: 20
							radius: Theme.radiusInner
							color: modelData.color
							Txt {
								anchors.fill: parent
								anchors.leftMargin: 6
								anchors.rightMargin: 4
								verticalAlignment: Text.AlignVCenter
								text: modelData.title
								role: "label"
								font.weight: Font.Medium
								color: root.readableOn(modelData.color)
							}
							MouseArea {
								anchors.fill: parent
								onClicked: root.selectedEvent = modelData
							}
						}
					}
				}
			}
		}

		// hour grid
		Rectangle {
			Layout.fillWidth: true
			Layout.fillHeight: true
			radius: Theme.radiusMedium
			color: Theme.surfaceContainerLow
			clip: true

			Flickable {
				id: grid
				anchors.fill: parent
				contentWidth: width
				contentHeight: 24 * root.hourH + 16
				boundsBehavior: Flickable.StopAtBounds
				clip: true

				Item {
					id: sheet
					width: grid.width
					height: grid.contentHeight

					// hour lines + labels
					Repeater {
						model: 24
						Item {
							required property int index
							y: 8 + index * root.hourH
							width: sheet.width
							height: 1
							Txt {
								x: 0
								width: root.gutter - 8
								y: -8
								horizontalAlignment: Text.AlignRight
								visible: index > 0
								text: Settings.use24h ? String(index).padStart(2, "0") + ":00" : (index % 12 === 0 ? 12 : index % 12) + (index < 12 ? " AM" : " PM")
								role: "label"
								color: Theme.outlineText
							}
							Rectangle {
								x: root.gutter
								width: sheet.width - root.gutter
								height: 1
								color: Theme.outlineVariant
								opacity: 0.6
							}
						}
					}

					// day columns
					Row {
						x: root.gutter
						y: 8
						width: sheet.width - root.gutter
						height: 24 * root.hourH

						Repeater {
							model: root.days

							Item {
								id: col
								required property date modelData
								required property int index
								readonly property bool isToday: Gcal.sameDay(modelData, root.now)
								readonly property var laid: Gcal.layoutFor(modelData)
								width: parent.width / 7
								height: parent.height
								z: root.dragCol === index ? 10 : 0

								Rectangle {
									anchors.fill: parent
									color: Theme.primary
									opacity: col.isToday ? 0.06 : 0
								}
								Rectangle {
									width: 1
									height: parent.height
									color: Theme.outlineVariant
									opacity: 0.6
								}

								// click an empty slot to create an event there
								MouseArea {
									anchors.fill: parent
									onClicked: mouse => {
										const h = Math.floor(mouse.y / root.hourH);
										const start = new Date(col.modelData.getFullYear(), col.modelData.getMonth(), col.modelData.getDate(), h, 0);
										editor.open(null, start);
									}
								}

								Repeater {
									model: col.laid

									Rectangle {
										id: evBox
										required property var modelData
										readonly property var ev: modelData.ev
										// overlapping events cascade like Google Calendar: each later one is shifted right
										// and drawn over the previous, so every title stays readable; clicking one brings it to the front
										readonly property real full: col.width - 4
										readonly property real step: modelData.lanes > 1 ? Math.min(full * 0.28, full * 0.6 / (modelData.lanes - 1)) : 0
										x: 2 + modelData.lane * step
										width: full - modelData.lane * step - 2
										z: dragging || (root.selectedEvent && root.selectedEvent.id === ev.id) ? 100 : modelData.lane
										y: modelData.sm / 60 * root.hourH + 1
										height: Math.max(18, (modelData.em - modelData.sm) / 60 * root.hourH - 2)
										radius: Theme.radiusInner
										color: ev.color
										opacity: dragging ? 0.85 : 1
										// drag to move in time (15 min steps) and between days, like Google Calendar
										readonly property bool canDrag: ev.canEdit === true && !ev.allDay
										readonly property real snapPx: root.hourH / 4
										property bool dragging: false
										property real dragDx: 0
										property real dragDy: 0
										readonly property int dayDelta: Math.round(dragDx / col.width)
										readonly property int minuteDelta: Math.round(dragDy / snapPx) * 15
										function shifted(d) {
											const r = new Date(d);
											r.setDate(r.getDate() + dayDelta);
											r.setMinutes(r.getMinutes() + minuteDelta);
											return r;
										}
										readonly property date movedStart: shifted(ev.s)
										readonly property date movedEnd: shifted(ev.e)
										transform: Translate {
											x: Math.round(evBox.dragDx / col.width) * col.width
											y: Math.round(evBox.dragDy / evBox.snapPx) * evBox.snapPx
										}
										border.width: root.selectedEvent && root.selectedEvent.id === ev.id ? 2 : modelData.lanes > 1 ? 1 : 0
										border.color: root.selectedEvent && root.selectedEvent.id === ev.id ? Theme.surfaceFg : Theme.surfaceContainerLow
										clip: true

										Rectangle {
											anchors.fill: parent
											radius: parent.radius
											color: "white"
											opacity: evArea.containsMouse ? 0.15 : 0
										}
										Column {
											anchors.fill: parent
											anchors.margins: 4
											anchors.leftMargin: 6
											spacing: 0
											Txt {
												width: parent.width
												text: evBox.ev.title
												role: "label"
												font.weight: Font.Bold
												color: root.readableOn(evBox.ev.color)
											}
											Txt {
												width: parent.width
												visible: evBox.height > 34 || evBox.dragging
												text: evBox.dragging ? Qt.formatTime(evBox.movedStart, "hh:mm") + " – " + Qt.formatTime(evBox.movedEnd, "hh:mm") : Qt.formatTime(evBox.ev.s, "hh:mm")
												role: "label"
												color: root.readableOn(evBox.ev.color)
												opacity: 0.85
											}
										}
										MouseArea {
											id: evArea
											anchors.fill: parent
											hoverEnabled: true
											preventStealing: evBox.canDrag
											property point press
											property bool moved: false
											onPressed: m => {
												press = evArea.mapToItem(sheet, m.x, m.y);
												moved = false;
											}
											onPositionChanged: m => {
												if (!pressed || !evBox.canDrag)
													return;
												const p = evArea.mapToItem(sheet, m.x, m.y);
												if (!evBox.dragging && Math.abs(p.x - press.x) < 6 && Math.abs(p.y - press.y) < 6)
													return;
												evBox.dragging = true;
												moved = true;
												root.dragCol = col.index;
												evBox.dragDx = p.x - press.x;
												evBox.dragDy = p.y - press.y;
											}
											onReleased: {
												if (!evBox.dragging)
													return;
												const changed = evBox.dayDelta !== 0 || evBox.minuteDelta !== 0;
												const ns = evBox.movedStart, ne = evBox.movedEnd;
												evBox.dragging = false;
												evBox.dragDx = 0;
												evBox.dragDy = 0;
												root.dragCol = -1;
												if (changed)
													Gcal.saveEvent({
														id: evBox.ev.id,
														calendarId: evBox.ev.calendarId,
														title: evBox.ev.title,
														location: evBox.ev.location || "",
														allDay: false,
														start: Gcal.iso(ns) + "T" + Gcal.fmtTime(ns),
														end: Gcal.iso(ne) + "T" + Gcal.fmtTime(ne)
													});
											}
											onClicked: {
												if (moved) {
													moved = false;
													return;
												}
												root.selectedEvent = evBox.ev;
											}
										}
									}
								}

								// now indicator
								Rectangle {
									visible: col.isToday
									y: (root.now.getHours() * 60 + root.now.getMinutes()) / 60 * root.hourH - 1
									width: parent.width
									height: 2
									color: Theme.error
									Rectangle {
										width: 10
										height: 10
										radius: Theme.radiusInner
										x: -5
										y: -4
										color: Theme.error
									}
								}
							}
						}
					}
				}
			}

			// floating create button, bottom right like Google Calendar
			Item {
				id: fab
				anchors.right: parent.right
				anchors.bottom: parent.bottom
				anchors.margins: 14
				width: fabRow.implicitWidth + 32
				height: 52
				scale: fabArea.pressed ? 0.94 : 1
				Behavior on scale {
					SpringAnimation {
						spring: Theme.springPress
						damping: Theme.dampPress
						epsilon: 0.002
					}
				}
				Rectangle {
					anchors.fill: parent
					radius: fabArea.pressed ? Theme.r(12) : Theme.r(18)
					color: Theme.primaryContainer
					Behavior on radius {
						NumberAnimation {
							duration: Theme.durShort
						}
					}
					Rectangle {
						anchors.fill: parent
						radius: parent.radius
						color: Theme.primaryContainerFg
						opacity: fabArea.containsMouse ? 0.1 : 0
					}
				}
				Row {
					id: fabRow
					anchors.centerIn: parent
					spacing: 8
					Icon {
						name: "add"
						size: 24
						color: Theme.primaryContainerFg
						anchors.verticalCenter: parent.verticalCenter
					}
					Txt {
						text: "Create"
						font.weight: Font.Medium
						elide: Text.ElideNone
						color: Theme.primaryContainerFg
						anchors.verticalCenter: parent.verticalCenter
					}
				}
				MouseArea {
					id: fabArea
					anchors.fill: parent
					hoverEnabled: true
					cursorShape: Qt.PointingHandCursor
					onClicked: {
						const n = new Date();
						n.setMinutes(0, 0, 0);
						n.setHours(n.getHours() + 1);
						editor.open(null, n);
					}
				}
			}

			// event details
			Rectangle {
				id: detail
				visible: root.selectedEvent !== null
				anchors.bottom: parent.bottom
				anchors.left: parent.left
				anchors.leftMargin: 14
				anchors.bottomMargin: 14
				width: Math.min(parent.width - fab.width - 44, 460)
				height: detailCol.implicitHeight + 24
				radius: Theme.radiusMedium
				color: Theme.surfaceContainerHighest

				Rectangle {
					width: 6
					height: parent.height - 20
					radius: 3
					x: 10
					anchors.verticalCenter: parent.verticalCenter
					color: root.selectedEvent ? root.selectedEvent.color : "transparent"
				}
				Column {
					id: detailCol
					anchors.left: parent.left
					anchors.leftMargin: 28
					anchors.right: parent.right
					anchors.rightMargin: 84
					anchors.verticalCenter: parent.verticalCenter
					spacing: 2
					Txt {
						width: parent.width
						text: root.selectedEvent ? root.selectedEvent.title : ""
						role: "title"
						font.weight: Font.Bold
					}
					Txt {
						width: parent.width
						text: root.selectedEvent ? Qt.formatDate(root.selectedEvent.s, "dddd d MMMM") + " · " + Gcal.timeLabel(root.selectedEvent) : ""
						color: Theme.surfaceVariantFg
						role: "label"
					}
					Txt {
						width: parent.width
						visible: root.selectedEvent && root.selectedEvent.location !== ""
						text: root.selectedEvent ? "📍 " + root.selectedEvent.location : ""
						color: Theme.surfaceVariantFg
						role: "label"
					}
					Txt {
						width: parent.width
						text: root.selectedEvent ? root.selectedEvent.calendar : ""
						color: Theme.outlineText
						role: "label"
					}
				}
				Row {
					anchors.top: parent.top
					anchors.right: parent.right
					anchors.margins: 6
					spacing: 2
					Btn {
						visible: root.selectedEvent && root.selectedEvent.canEdit
						icon: "edit"
						tooltip: "Edit"
						variant: 2
						iconSize: 18
						compact: true
						onClicked: editor.open(root.selectedEvent, null)
					}
					Btn {
						icon: "close"
						tooltip: "Close"
						variant: 2
						iconSize: 18
						compact: true
						onClicked: root.selectedEvent = null
					}
				}
			}
		}
	}

	EventEditor {
		id: editor
		visible: false
		anchors.fill: parent
		onClosed: {
			visible = false;
			root.selectedEvent = null;
		}
	}
}
