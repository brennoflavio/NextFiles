import QtQuick 2.7
import QtQuick.Layouts 1.3
import Lomiri.Components 1.3
Page { id: page; property var appController; header: PageHeader { title: i18n.tr("Account") }
    ColumnLayout { anchors { fill: parent; topMargin: page.header.height + units.gu(2); leftMargin: units.gu(2); rightMargin: units.gu(2); bottomMargin: units.gu(2) }; spacing: units.gu(1.2)
        Label { Layout.fillWidth: true; text: i18n.tr("Ubuntu Touch Online Accounts only"); font.bold: true }
        Label { Layout.fillWidth: true; text: i18n.tr("The production app will use an existing Nextcloud or ownCloud account configured in Ubuntu Touch System Settings > Accounts. In-app username/password login is intentionally excluded."); wrapMode: Text.WordWrap }
        Label { Layout.fillWidth: true; text: i18n.tr("Account discovery and authorization will follow the proven NextNotes/NextNews pattern, using runtime-only credentials and minimal AppArmor permissions."); wrapMode: Text.WordWrap; opacity: 0.8 }
        Item { Layout.fillHeight: true }
    }
}
