import QtQuick 2.7
import QtQuick.Layouts 1.3
import Qt.labs.settings 1.0
import Lomiri.Components 1.3
import "qrc:/NextCommon" as NextCommon

NextCommon.SettingsShell {
    id: page

    property var appController

    title: i18n.tr("Settings")

    Settings {
        id: appSettings
        property bool syncWhileActive: true
        property bool syncOnStartup: true
    }

    NextCommon.SettingsCard {
        Label {
            Layout.fillWidth: true
            text: i18n.tr("Sync")
            font.bold: true
        }

        CheckBox {
            text: i18n.tr("Sync while app is active")
            checked: appSettings.syncWhileActive
            onCheckedChanged: appSettings.syncWhileActive = checked
        }

        CheckBox {
            text: i18n.tr("Sync on startup")
            checked: appSettings.syncOnStartup
            onCheckedChanged: appSettings.syncOnStartup = checked
        }
    }

    Label {
        Layout.fillWidth: true
        text: i18n.tr("These settings are placeholders until the app-specific API, cache, and sync controller are implemented.")
        wrapMode: Text.WordWrap
        opacity: 0.72
    }
}
