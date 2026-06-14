import QtQuick 2.7
import QtQuick.Layouts 1.3
import Lomiri.Components 1.3

Page {
    id: page

    property var appController
    property bool drawerOpen: false

    function openPage(url) {
        drawerOpen = false
        pageStack.push(Qt.resolvedUrl(url), {
            "appController": appController
        })
    }

    header: PageHeader {
        title: appController.appName

        leadingActionBar.actions: [
            Action {
                text: i18n.tr("Menu")
                iconName: "navigation-menu"
                onTriggered: page.drawerOpen = true
            }
        ]

        trailingActionBar.actions: [
            Action {
                text: i18n.tr("Account")
                iconName: "account"
                onTriggered: page.openPage("AccountSelectionPage.qml")
            }
        ]
    }

    Flickable {
        anchors {
            fill: parent
            topMargin: page.header.height
        }
        contentWidth: width
        contentHeight: contentColumn.height + units.gu(3)
        clip: true

        ColumnLayout {
            id: contentColumn

            width: parent.width
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: units.gu(2)
            }
            spacing: units.gu(1.4)

            Image {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: units.gu(12)
                Layout.preferredHeight: units.gu(12)
                source: "qrc:/assets/logo.svg"
                fillMode: Image.PreserveAspectFit
            }

            Label {
                Layout.fillWidth: true
                text: appController.appName
                fontSize: "x-large"
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
            }

            Label {
                Layout.fillWidth: true
                text: appController.appDescription
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: theme.palette.normal.base
            }

            Label {
                Layout.fillWidth: true
                text: i18n.tr("Foundation status")
                font.bold: true
            }

            Label {
                Layout.fillWidth: true
                text: appController.apiNote
                wrapMode: Text.WordWrap
                opacity: 0.8
            }

            Label {
                Layout.fillWidth: true
                text: i18n.tr("This scaffold intentionally contains only the Ubuntu Touch project foundation. API, cache, sync, and editing behavior will be implemented after researching the Android reference app and the official Nextcloud APIs.")
                wrapMode: Text.WordWrap
                opacity: 0.8
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: page.drawerOpen ? 0.36 : 0
        visible: page.drawerOpen
        z: 8

        MouseArea {
            anchors.fill: parent
            onClicked: page.drawerOpen = false
        }
    }

    Rectangle {
        id: drawer
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
        }
        width: Math.min(parent.width * 0.78, units.gu(44))
        color: theme.palette.normal.background
        border.width: 1
        border.color: theme.palette.normal.base
        visible: page.drawerOpen
        z: 9

        ColumnLayout {
            anchors {
                fill: parent
                margins: units.gu(2)
            }
            spacing: units.gu(1)

            Label {
                Layout.fillWidth: true
                text: appController.appName
                fontSize: "x-large"
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                Layout.fillWidth: true
                text: i18n.tr("Nextcloud account")
                font.bold: true
                opacity: 0.72
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("Account")
                onClicked: page.openPage("AccountSelectionPage.qml")
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: theme.palette.normal.base }

            Label {
                Layout.fillWidth: true
                text: i18n.tr("App")
                font.bold: true
                opacity: 0.72
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("Settings")
                onClicked: page.openPage("SettingsPage.qml")
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("Language")
                onClicked: page.openPage("LanguageSelectionPage.qml")
            }

            Button {
                Layout.fillWidth: true
                text: i18n.tr("About")
                onClicked: page.openPage("AboutPage.qml")
            }

            Item { Layout.fillHeight: true }
        }
    }
}
