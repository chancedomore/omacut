import QtQuick
import QtQuick.Controls

// Format and quality choices before the save dialog opens. The XDG portal's
// SaveFile dialog can't be relied on to render choice widgets (Folio's does
// not), so the app asks here and only hands the portal the destination path.
Rectangle {
    id: dialog
    anchors.fill: parent
    color: "#cc000000"
    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true
    readonly property int forward: LayoutMirroring.enabled ? -1 : 1

    property var scaleHeights: []
    property bool gif: false
    property int scaleHeight: 0
    property int gifFps: 15
    readonly property var frameRates: [15, 12, 10, 8, 5]
    signal accepted(bool gif, int scaleHeight, int gifFps)
    signal dismissed()

    component FocusButton: DialogButton {
        property var ownerDialog
        Keys.onLeftPressed: ownerDialog.stepFocus(this, -ownerDialog.forward)
        Keys.onRightPressed: ownerDialog.stepFocus(this, ownerDialog.forward)
        Keys.onUpPressed: ownerDialog.stepFocus(this, -1)
        Keys.onDownPressed: ownerDialog.stepFocus(this, 1)
        Keys.onTabPressed: ownerDialog.stepFocus(this, 1)
        Keys.onBacktabPressed: ownerDialog.stepFocus(this, -1)
    }

    function buttons() {
        var list = [mp4Button, gifButton]
        if (dialog.gif) {
            for (var f = 0; f < fpsRepeater.count; ++f)
                list.push(fpsRepeater.itemAt(f))
        }
        if (dialog.scaleHeights.length > 0) {
            list.push(originalButton)
            for (var i = 0; i < qualityRepeater.count; ++i)
                list.push(qualityRepeater.itemAt(i))
        }
        list.push(cancelButton, exportButton)
        return list
    }
    function focusButton(index) {
        var list = buttons(), count = list.length
        list[((index % count) + count) % count].forceActiveFocus()
    }
    function stepFocus(item, delta) {
        focusButton(buttons().indexOf(item) + delta)
    }
    onVisibleChanged: if (visible) {
        gif = false;
        scaleHeight = 0;
        gifFps = 15;
        focusButton(buttons().length - 1);
    }

    MouseArea {
        anchors.fill: parent
        onClicked: dialog.dismissed()
    }

    DialogPanel {
        anchors.centerIn: parent
        width: column.width + 64
        height: column.height + 48

        // Clicks on the panel stay on it.
        MouseArea { anchors.fill: parent }

        Column {
            id: column
            anchors.centerIn: parent
            spacing: 10

            Label {
                text: qsTr("Export")
                color: "white"
                font.pixelSize: 16
                font.weight: Font.DemiBold
                bottomPadding: 6
            }
            Label {
                text: qsTr("Format")
                color: "#d6d6da"
                font.pixelSize: 13
            }
            Row {
                spacing: 10
                FocusButton {
                    id: mp4Button
                    objectName: "exportFormatMp4"
                    ownerDialog: dialog
                    text: qsTr("MP4 video")
                    mnemonic: "M"
                    primary: !dialog.gif
                    onClicked: dialog.gif = false
                }
                FocusButton {
                    id: gifButton
                    objectName: "exportFormatGif"
                    ownerDialog: dialog
                    text: qsTr("GIF animation")
                    mnemonic: "G"
                    primary: dialog.gif
                    onClicked: dialog.gif = true
                }
            }
            Label {
                visible: dialog.gif
                text: qsTr("Frame rate")
                color: "#d6d6da"
                font.pixelSize: 13
                topPadding: 4
            }
            Row {
                visible: dialog.gif
                spacing: 10
                Repeater {
                    id: fpsRepeater
                    model: dialog.frameRates
                    FocusButton {
                        required property var modelData
                        required property int index
                        ownerDialog: dialog
                        objectName: "exportFps" + modelData
                        text: modelData + " fps"
                        primary: dialog.gifFps === Number(modelData)
                        onClicked: dialog.gifFps = Number(modelData)
                    }
                }
            }
            Label {
                visible: dialog.scaleHeights.length > 0
                text: qsTr("Quality")
                color: "#d6d6da"
                font.pixelSize: 13
                topPadding: 4
            }
            Row {
                visible: dialog.scaleHeights.length > 0
                spacing: 10
                FocusButton {
                    id: originalButton
                    objectName: "exportQualityOriginal"
                    ownerDialog: dialog
                    text: qsTr("Original")
                    mnemonic: "O"
                    primary: dialog.scaleHeight === 0
                    onClicked: dialog.scaleHeight = 0
                }
                Repeater {
                    id: qualityRepeater
                    model: dialog.scaleHeights
                    FocusButton {
                        required property var modelData
                        required property int index
                        ownerDialog: dialog
                        objectName: "exportQuality" + modelData
                        text: modelData + "p"
                        primary: dialog.scaleHeight === Number(modelData)
                        onClicked: dialog.scaleHeight = Number(modelData)
                    }
                }
            }
            Row {
                anchors.right: parent.right
                spacing: 10
                FocusButton {
                    id: cancelButton
                    objectName: "exportCancel"
                    ownerDialog: dialog
                    text: qsTr("Cancel")
                    mnemonic: "C"
                    onClicked: dialog.dismissed()
                }
                FocusButton {
                    id: exportButton
                    objectName: "exportConfirm"
                    ownerDialog: dialog
                    text: qsTr("Export")
                    mnemonic: "E"
                    primary: true
                    onClicked: dialog.accepted(dialog.gif, dialog.scaleHeight, dialog.gifFps)
                }
            }
        }
    }
}
