import QtQuick 2.7
import QtQuick.Layouts 1.3
import Lomiri.Components 1.3
Page { id: page; property var appController; header: PageHeader { title: appController.appName; trailingActionBar.actions: [ Action { text: i18n.tr("Account"); iconName: "account"; onTriggered: pageStack.push(Qt.resolvedUrl("AccountSelectionPage.qml"), { "appController": appController }) }, Action { text: i18n.tr("Language"); iconName: "preferences-desktop-locale"; onTriggered: pageStack.push(Qt.resolvedUrl("LanguageSelectionPage.qml")) }, Action { text: i18n.tr("About"); iconName: "info"; onTriggered: pageStack.push(Qt.resolvedUrl("AboutPage.qml"), { "appController": appController }) } ] }
    Flickable { anchors { fill: parent; topMargin: page.header.height }; contentWidth: width; contentHeight: contentColumn.height + units.gu(3); clip: true
        ColumnLayout { id: contentColumn; width: parent.width; anchors { left: parent.left; right: parent.right; top: parent.top; margins: units.gu(2) }; spacing: units.gu(1.4)
            Image { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: units.gu(12); Layout.preferredHeight: units.gu(12); source: "qrc:/assets/logo.svg"; fillMode: Image.PreserveAspectFit }
            Label { Layout.fillWidth: true; text: appController.appName; fontSize: "x-large"; font.bold: true; horizontalAlignment: Text.AlignHCenter }
            Label { Layout.fillWidth: true; text: appController.appDescription; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter }
            Rectangle { Layout.fillWidth: true; height: 1; color: theme.palette.normal.base }
            Label { Layout.fillWidth: true; text: i18n.tr("Foundation status"); font.bold: true }
            Label { Layout.fillWidth: true; text: appController.apiNote; wrapMode: Text.WordWrap; opacity: 0.8 }
            Label { Layout.fillWidth: true; text: i18n.tr("This scaffold intentionally contains only the Ubuntu Touch project foundation. API, cache, sync, and editing behavior will be implemented after researching the Android reference app and the official Nextcloud APIs."); wrapMode: Text.WordWrap; opacity: 0.8 }
        }
    }
}
