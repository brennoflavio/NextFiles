import QtQuick 2.7
import QtQuick.Layouts 1.3
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3
import Qt.labs.settings 1.0
import UTControls 1.0
import "qrc:/NextCommon" as NextCommon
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

    Settings {
        id: viewSettings
        category: "view"
        property string sortMode: "name-asc"
    }

    function openPage(url) {
        drawerOpen = false
        pageStack.push(Qt.resolvedUrl(url), {"appController": appController})
    }

    function updateFilteredEntries() {
        var query = String(searchQuery || "").toLowerCase()
        var source = dataController.entries || []
        var result = []
        for (var i = 0; i < source.length; ++i) {
            var entry = source[i]
            var text = String(entry.title || "") + " " + String(entry.subtitle || "") + " " + String(entry.detail || "")
            if (query.length === 0 || text.toLowerCase().indexOf(query) >= 0) {
                result.push(entry)
            }
        }
        var mode = viewSettings.sortMode
        result.sort(function(a, b) {
            if (a.isFolder !== b.isFolder) return a.isFolder ? -1 : 1
            if (mode === "modified-desc") {
                var diff = (Date.parse(b.modified) || 0) - (Date.parse(a.modified) || 0)
                if (diff !== 0) return diff
            }
            var byName = String(a.title || "").toLowerCase().localeCompare(String(b.title || "").toLowerCase())
            return mode === "name-desc" ? -byName : byName
        })
        filteredEntries = result
    }

    function setSortMode(mode) {
        viewSettings.sortMode = mode
        updateFilteredEntries()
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

        contents: Item {
            anchors.fill: parent

            NextCommon.MainTopBar {
                searchText: page.searchQuery
                searchPlaceholder: i18n.tr("Search")
                filterIconKind: "sort"
                filterActive: viewSettings.sortMode !== "name-asc"
                statusKind: page.statusIconKind()
                statusColor: page.statusAccentColor()
                statusAnimating: dataController.loading
                avatarUrl: dataController.accountAvatarUrl
                accountInitial: page.accountInitial
                onMenuClicked: page.drawerOpen = true
                onSearchChanged: page.searchQuery = text
                onClearSearchClicked: page.searchQuery = ""
                onFilterClicked: PopupUtils.open(sortDialog)
                onStatusClicked: PopupUtils.open(statusDetailsDialog)
                onAccountClicked: page.openPage("AccountSelectionPage.qml")
            }
        }
    }

    Component {
        id: sortDialog

        Dialog {
            id: dialog
            title: i18n.tr("Sort")

            AppButton {
                text: i18n.tr("Name (A-Z)")
                variant: viewSettings.sortMode === "name-asc" ? "primary" : "normal"
                onClicked: { page.setSortMode("name-asc"); PopupUtils.close(dialog) }
            }
            AppButton {
                text: i18n.tr("Name (Z-A)")
                variant: viewSettings.sortMode === "name-desc" ? "primary" : "normal"
                onClicked: { page.setSortMode("name-desc"); PopupUtils.close(dialog) }
            }
            AppButton {
                text: i18n.tr("Newest first")
                variant: viewSettings.sortMode === "modified-desc" ? "primary" : "normal"
                onClicked: { page.setSortMode("modified-desc"); PopupUtils.close(dialog) }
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
                delegate: Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: units.gu(7)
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

            EmptyState {
                Layout.fillWidth: true
                Layout.topMargin: units.gu(4)
                visible: page.filteredEntries.length === 0 && !dataController.loading
                iconName: page.searchQuery.length > 0 ? "find" : "folder-symbolic"
                title: page.searchQuery.length > 0 ? i18n.tr("No matching items") : i18n.tr("This folder is empty.")
            }
        }
    }

    Rectangle { anchors.fill: parent; color: "#000000"; opacity: page.drawerOpen ? 0.36 : 0; visible: page.drawerOpen; z: 8; MouseArea { anchors.fill: parent; onClicked: page.drawerOpen = false } }
    NextCommon.DrawerShell {
        id: drawer
        anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
        visible: page.drawerOpen
        z: 9
        appName: appController.appName
        bottomItems: [
            {"label": i18n.tr("Language"), "page": "LanguageSelectionPage.qml"},
            {"label": i18n.tr("Account"), "page": "AccountSelectionPage.qml"},
            {"label": i18n.tr("Settings"), "page": "SettingsPage.qml"},
            {"label": i18n.tr("About"), "page": "AboutPage.qml"}
        ]
        onCloseClicked: page.drawerOpen = false
        onBottomItemClicked: page.openPage(pageUrl)
    }
}
