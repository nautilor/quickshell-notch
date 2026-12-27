import QtQuick
import qs.config

// Single-line text field in a rounded container.
Rectangle {
	id: root

	property alias text: input.text
	property string placeholder
	property string icon
	property alias input: input

	signal accepted
	signal edited(string value)

	implicitHeight: 44
	radius: Theme.pillRadius(height)
	color: Theme.tuiUi ? "transparent" : Theme.surfaceContainerHigh
	border.width: input.activeFocus ? Theme.focusWidth : Theme.controlBorder
	border.color: input.activeFocus ? (Theme.tuiUi ? Theme.primary : Theme.focusColor) : Theme.outlineVariant

	// terminal look: a shell prompt instead of the leading icon
	Txt {
		id: prompt
		visible: Theme.tuiUi && root.icon === ""
		text: ">"
		color: Theme.primary
		font.family: Theme.monoFamily
		anchors.left: parent.left
		anchors.leftMargin: 14
		anchors.verticalCenter: parent.verticalCenter
	}
	Icon {
		id: leading
		visible: root.icon !== ""
		name: root.icon
		size: 20
		color: Theme.surfaceVariantFg
		anchors.left: parent.left
		anchors.leftMargin: 14
		anchors.verticalCenter: parent.verticalCenter
	}

	TextInput {
		id: input
		anchors.left: leading.visible ? leading.right : prompt.visible ? prompt.right : parent.left
		anchors.leftMargin: leading.visible ? 10 : prompt.visible ? 8 : 16
		anchors.right: parent.right
		anchors.rightMargin: 16
		anchors.verticalCenter: parent.verticalCenter
		color: Theme.surfaceFg
		selectionColor: Theme.primaryContainer
		selectedTextColor: Theme.primaryContainerFg
		font.family: Theme.font
		font.pixelSize: Theme.textTitle
		clip: true
		selectByMouse: true
		onAccepted: root.accepted()
		onTextEdited: root.edited(text)

		Txt {
			visible: input.text === "" && !input.preeditText
			text: root.placeholder
			color: Theme.outlineText
			role: "title"
			anchors.verticalCenter: parent.verticalCenter
		}
	}

	function forceFocus() {
		input.forceActiveFocus();
	}
}
