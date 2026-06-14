import QtQuick 2.7
import Lomiri.Components 1.3
import "backend"

MainView {
    id: root
    objectName: "mainView"
    applicationName: "nextfiles.cloudsite"
    automaticOrientation: true

    width: desktopLarge ? units.gu(90) : units.gu(85)
    height: desktopLarge ? units.gu(120) : units.gu(80)

    Component.onCompleted: {
        if (desktopDarkMode) {
            theme.name = "Ubuntu.Components.Themes.SuruDark"
        }
    }

    AppController {
        id: appController
        appName: "NextFiles"
        appDescription: "Native but simple Ubuntu Touch client for Nextcloud Files."
        apiNote: "Root Files/WebDAV listing proof of concept is implemented. Full file browsing, upload and sync are not implemented yet."
    }

    PageStack {
        id: pageStack
        anchors.fill: parent

        Component.onCompleted: push(Qt.resolvedUrl("pages/HomePage.qml"), {
            "appController": appController
        })
    }
}
