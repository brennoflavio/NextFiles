import QtQuick 2.7
import QtQuick.Layouts 1.3
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3
import QtGraphicalEffects 1.0
import Qt.labs.settings 1.0
import "../backend"

Page {
    id: page
    property var appController
    property bool drawerOpen: false
    property string searchQuery: ""
    property var filteredEntries: []
    readonly property string accountInitial: accountSettings.displayName.length > 0
        ? accountSettings.displayName.charAt(0).toUpperCase()
        : "?"

    Settings {
        id: accountSettings
        category: "account"
        property string displayName: ""
    }

    function openPage(url) {
        drawerOpen = false
        pageStack.push(Qt.resolvedUrl(url), {"appController": appController})
    }

    function updateFilteredEntries() {
        var query = String(searchQuery || "").toLowerCase()
        var source = dataController.entries || []
        if (query.length === 0) {
            filteredEntries = source
            return
        }

        var result = []
        for (var i = 0; i < source.length; ++i) {
            var entry = source[i]
            var text = String(entry.title || "") + " " + String(entry.subtitle || "") + " " + String(entry.detail || "")
            if (text.toLowerCase().indexOf(query) >= 0) {
                result.push(entry)
            }
        }
        filteredEntries = result
    }

    onSearchQueryChanged: updateFilteredEntries()

    function statusIconKind() {
        if (dataController.loading) {
            return "syncing"
        }
        if (dataController.syncStateText === i18n.tr("Up to date")) {
            return "synced"
        }
        return "warning"
    }

    function statusAccentColor() {
        if (dataController.loading) {
            return "#2c7fb8"
        }
        return dataController.syncStateColor
    }

    function statusDetailsText() {
        var parts = []
        if (dataController.statusText.length > 0) {
            parts.push(dataController.statusText)
        }
        if (dataController.syncStateText.length > 0) {
            parts.push(i18n.tr("Sync: %1").arg(dataController.syncStateText))
        }
        return parts.length > 0 ? parts.join("\n") : i18n.tr("No status message.")
    }

    header: PageHeader {
        id: header
        title: ""

        contents: RowLayout {
            anchors {
                fill: parent
                leftMargin: units.gu(1)
                rightMargin: units.gu(1)
            }
            spacing: units.gu(0.75)

            Button {
                Layout.preferredWidth: units.gu(5)
                Layout.preferredHeight: units.gu(5)
                text: "\u2630"
                onClicked: page.drawerOpen = true
            }

            TextField {
                id: searchField
                Layout.fillWidth: true
                placeholderText: i18n.tr("Search")
                text: page.searchQuery
                onTextChanged: page.searchQuery = text
            }

            Button {
                Layout.preferredWidth: units.gu(5)
                Layout.preferredHeight: units.gu(5)
                text: "\u2715"
                visible: searchField.text.length > 0
                onClicked: {
                    searchField.text = ""
                    page.searchQuery = ""
                }
            }

            Button {
                Layout.preferredWidth: units.gu(5)
                Layout.preferredHeight: units.gu(5)
                iconName: "reload"
                onClicked: dataController.refresh()
            }

            Rectangle {
                Layout.preferredWidth: units.gu(5)
                Layout.preferredHeight: units.gu(5)
                radius: units.gu(2.5)
                color: "transparent"
                border.width: 2
                border.color: page.statusAccentColor()

                Item {
                    id: statusIcon
                    anchors.centerIn: parent
                    width: units.gu(2.8)
                    height: units.gu(2.8)

                    RotationAnimation on rotation {
                        from: 0
                        to: 360
                        duration: 900
                        loops: Animation.Infinite
                        running: dataController.loading
                    }

                    Connections {
                        target: dataController
                        onLoadingChanged: {
                            if (!dataController.loading) {
                                statusIcon.rotation = 0
                            }
                        }
                    }

                    Canvas {
                        id: statusCanvas
                        anchors.fill: parent
                        property string paintColor: page.statusAccentColor()
                        onPaintColorChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            var w = width
                            var h = height
                            var s = Math.min(w, h)
                            ctx.clearRect(0, 0, w, h)
                            ctx.strokeStyle = paintColor
                            ctx.fillStyle = paintColor
                            ctx.lineWidth = Math.max(2.4, s * 0.13)
                            ctx.lineCap = "round"
                            ctx.lineJoin = "round"

                            if (page.statusIconKind() === "syncing") {
                                ctx.beginPath()
                                ctx.arc(w / 2, h / 2, s * 0.35, Math.PI * 0.15, Math.PI * 1.55, false)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(w * 0.77, h * 0.30)
                                ctx.lineTo(w * 0.82, h * 0.52)
                                ctx.lineTo(w * 0.62, h * 0.45)
                                ctx.stroke()
                            } else if (page.statusIconKind() === "synced") {
                                ctx.beginPath()
                                ctx.moveTo(w * 0.22, h * 0.54)
                                ctx.lineTo(w * 0.42, h * 0.72)
                                ctx.lineTo(w * 0.78, h * 0.28)
                                ctx.stroke()
                            } else {
                                ctx.beginPath()
                                ctx.arc(w / 2, h / 2, s * 0.36, 0, Math.PI * 2, false)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(w / 2, h * 0.26)
                                ctx.lineTo(w / 2, h * 0.58)
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.arc(w / 2, h * 0.75, s * 0.035, 0, Math.PI * 2, false)
                                ctx.fill()
                            }
                        }

                        Connections {
                            target: dataController
                            onLoadingChanged: statusCanvas.requestPaint()
                            onSyncStateTextChanged: statusCanvas.requestPaint()
                            onSyncStateColorChanged: statusCanvas.requestPaint()
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: PopupUtils.open(statusDetailsDialog)
                }
            }

            Rectangle {
                Layout.preferredWidth: units.gu(5)
                Layout.preferredHeight: units.gu(5)
                radius: units.gu(2.5)
                color: "#2c7fb8"
                border.width: 1
                border.color: "#7a7a7a"

                Image {
                    id: accountAvatarSource
                    anchors.fill: parent
                    source: dataController.accountAvatarUrl
                    fillMode: Image.PreserveAspectCrop
                    visible: false
                }

                Rectangle {
                    id: accountAvatarMask
                    anchors.fill: parent
                    radius: width / 2
                    visible: false
                }

                OpacityMask {
                    anchors.fill: parent
                    source: accountAvatarSource
                    maskSource: accountAvatarMask
                    visible: accountAvatarSource.status === Image.Ready
                }

                Label {
                    anchors.centerIn: parent
                    text: page.accountInitial
                    color: "white"
                    font.bold: true
                    visible: accountAvatarSource.status !== Image.Ready
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: page.openPage("AccountSelectionPage.qml")
                }
            }
        }
    }

    Component {
        id: statusDetailsDialog

        Dialog {
            id: dialog
            title: i18n.tr("Sync status")
            text: page.statusDetailsText()

            Button {
                text: i18n.tr("Refresh")
                enabled: !dataController.loading
                onClicked: {
                    PopupUtils.close(dialog)
                    dataController.refresh()
                }
            }

            Button {
                text: i18n.tr("Close")
                onClicked: PopupUtils.close(dialog)
            }
        }
    }

    FilesController {
        id: dataController
        onEntriesChanged: page.updateFilteredEntries()
    }

    Connections {
        target: appController
        onAccountChanged: dataController.applyAccountSelection(accountId, displayName, providerId, serviceId, serverUrl, avatarUrl)
    }

    Flickable {
        anchors { fill: parent; topMargin: page.header.height }
        contentWidth: width
        contentHeight: contentColumn.height + units.gu(3)
        clip: true

        ColumnLayout {
            id: contentColumn
            width: parent.width
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: units.gu(2) }
            spacing: units.gu(1.2)

            RowLayout {
                Layout.fillWidth: true
                spacing: units.gu(1)
                Image { Layout.preferredWidth: units.gu(6); Layout.preferredHeight: units.gu(6); source: dataController.accountAvatarUrl.length > 0 ? dataController.accountAvatarUrl : "qrc:/assets/logo.svg"; fillMode: Image.PreserveAspectFit }
                ColumnLayout {
                    Layout.fillWidth: true
                    Label { Layout.fillWidth: true; text: appController.appName; fontSize: "x-large"; font.bold: true; elide: Text.ElideRight }
                    Label { Layout.fillWidth: true; text: appController.appDescription; wrapMode: Text.WordWrap; maximumLineCount: 2; opacity: 0.8 }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: theme.palette.normal.base }
            RowLayout {
                Layout.fillWidth: true
                spacing: units.gu(1)
                Button {
                    Layout.preferredWidth: units.gu(5)
                    Layout.preferredHeight: units.gu(4)
                    text: "\u2039"
                    visible: dataController.currentPath.length > 0
                    onClicked: dataController.goUp()
                }
                Label {
                    Layout.fillWidth: true
                    text: dataController.titleText
                    font.bold: true
                    elide: Text.ElideRight
                }
            }

            Repeater {
                model: page.filteredEntries
                delegate: ListItem {
                    height: units.gu(7)
                    Rectangle {
                        anchors { fill: parent; margins: units.gu(0.35) }
                        radius: units.gu(0.7)
                        color: theme.palette.normal.background
                        border.width: 1
                        border.color: theme.palette.normal.base
                    }
                    RowLayout {
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: units.gu(1) }
                        spacing: units.gu(1)
                        Label {
                            Layout.preferredWidth: units.gu(3)
                            text: modelData.isFolder ? "\u25b8" : "\u2022"
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            opacity: modelData.isFolder ? 0.95 : 0.55
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: units.gu(0.2)
                            Label { Layout.fillWidth: true; text: modelData.title || i18n.tr("Untitled"); font.bold: true; elide: Text.ElideRight }
                            Label { Layout.fillWidth: true; text: [modelData.subtitle || "", modelData.detail || "", modelData.modified || ""].filter(function(v) { return String(v).length > 0 }).join(" - "); textSize: Label.Small; opacity: 0.72; elide: Text.ElideRight }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: modelData.isFolder
                        onClicked: dataController.openFolder(modelData.path)
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                visible: page.filteredEntries.length === 0 && dataController.currentPath.length > 0 && !dataController.loading && page.searchQuery.length === 0
                text: i18n.tr("This folder is empty.")
                wrapMode: Text.WordWrap
                opacity: 0.72
            }

            Label {
                Layout.fillWidth: true
                visible: page.filteredEntries.length === 0 && !dataController.loading && (page.searchQuery.length > 0 || dataController.currentPath.length === 0)
                text: page.searchQuery.length > 0 ? i18n.tr("No matching items") : appController.apiNote
                wrapMode: Text.WordWrap
                opacity: 0.72
            }
        }
    }

    Rectangle { anchors.fill: parent; color: "#000000"; opacity: page.drawerOpen ? 0.36 : 0; visible: page.drawerOpen; z: 8; MouseArea { anchors.fill: parent; onClicked: page.drawerOpen = false } }
    Rectangle {
        id: drawer
        anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
        width: Math.min(parent.width * 0.78, units.gu(44))
        color: theme.palette.normal.background
        border.width: 1
        border.color: theme.palette.normal.base
        visible: page.drawerOpen
        z: 9
        ColumnLayout {
            anchors { fill: parent; margins: units.gu(2) }
            spacing: units.gu(1)
            Label { Layout.fillWidth: true; text: appController.appName; fontSize: "x-large"; font.bold: true; elide: Text.ElideRight }
            Label { Layout.fillWidth: true; text: i18n.tr("Nextcloud account"); font.bold: true; opacity: 0.72 }
            Button { Layout.fillWidth: true; text: i18n.tr("Account"); onClicked: page.openPage("AccountSelectionPage.qml") }
            Rectangle { Layout.fillWidth: true; height: 1; color: theme.palette.normal.base }
            Label { Layout.fillWidth: true; text: i18n.tr("App"); font.bold: true; opacity: 0.72 }
            Button { Layout.fillWidth: true; text: i18n.tr("Settings"); onClicked: page.openPage("SettingsPage.qml") }
            Button { Layout.fillWidth: true; text: i18n.tr("Language"); onClicked: page.openPage("LanguageSelectionPage.qml") }
            Button { Layout.fillWidth: true; text: i18n.tr("About"); onClicked: page.openPage("AboutPage.qml") }
            Item { Layout.fillHeight: true }
        }
    }
}
