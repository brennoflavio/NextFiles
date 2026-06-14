import QtQuick 2.7
import Qt.labs.settings 1.0

Item {
    id: controller
    property bool loading: false
    property string statusText: i18n.tr("Select an account to load root Files/WebDAV entries.")
    property string accountAvatarUrl: accountSettings.avatarUrl || ""
    property var entries: []

    Settings {
        id: accountSettings
        category: "account"
        property int accountId: 0
        property string displayName: ""
        property string providerId: ""
        property string serviceId: ""
        property string serverUrl: ""
        property string avatarUrl: ""
    }

    AccountSessionAdapter {
        id: session
        onAuthenticated: {
            controller.accountAvatarUrl = avatarUrl(serverUrl, userName)
            if (controller.accountAvatarUrl.length > 0) {
                accountSettings.avatarUrl = controller.accountAvatarUrl
            }
            api.loadRoot(serverUrl, userName, secret)
        }
        onFailed: {
            controller.loading = false
            controller.statusText = message
        }
    }

    FilesApiClient {
        id: api
        onLoaded: {
            controller.entries = entries
            controller.loading = false
            controller.statusText = entries.length > 0 ? i18n.tr("Loaded %1 item(s).").arg(entries.length) : i18n.tr("No items found.")
        }
        onFailed: {
            controller.loading = false
            controller.statusText = message
        }
    }

    function refresh() {
        loading = true
        statusText = i18n.tr("Loading...")
        session.authenticate()
    }

    function avatarUrl(serverUrl, userName) {
        if (!serverUrl || !userName) return ""
        return String(serverUrl).replace(/\/+$/, "") + "/index.php/avatar/" + encodeURIComponent(userName) + "/64"
    }

    Component.onCompleted: refresh()
}
