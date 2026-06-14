import QtQuick 2.7
import Qt.labs.settings 1.0

Item {
    id: controller
    property bool loading: false
    property string statusText: i18n.tr("Select an account to load root Files/WebDAV entries.")
    property string accountAvatarUrl: accountSettings.avatarUrl || ""
    property var entries: []
    property string activeAccountKey: ""

    Settings {
        id: accountSettings
        category: "account"
        property int accountId: 0
        property string displayName: ""
        property string providerId: ""
        property string serviceId: ""
        property string serverUrl: ""
        property string avatarUrl: ""

        onAccountIdChanged: controller.handleAccountChanged()
        onProviderIdChanged: controller.handleAccountChanged()
        onServiceIdChanged: controller.handleAccountChanged()
        onServerUrlChanged: controller.handleAccountChanged()
    }

    AccountSessionAdapter {
        id: session
        onAuthenticated: {
            controller.accountAvatarUrl = avatarUrl(serverUrl, userName)
            if (controller.accountAvatarUrl.length > 0) {
                accountSettings.avatarUrl = controller.accountAvatarUrl
            }
            controller.activeAccountKey = controller.accountKey()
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
        session.setAccount(accountSettings.accountId, accountSettings.providerId, accountSettings.serviceId, accountSettings.serverUrl)
        var key = accountKey()
        if (key !== activeAccountKey) {
            clearAccountData()
            activeAccountKey = key
        }
        loading = true
        statusText = i18n.tr("Loading...")
        session.authenticate()
    }

    function applyAccountSelection(accountId, displayName, providerId, serviceId, serverUrl, avatarUrl) {
        accountSettings.accountId = accountId
        accountSettings.displayName = displayName || ""
        accountSettings.providerId = providerId || ""
        accountSettings.serviceId = serviceId || ""
        accountSettings.serverUrl = serverUrl || ""
        accountSettings.avatarUrl = avatarUrl || ""
        session.setAccount(accountSettings.accountId, accountSettings.providerId, accountSettings.serviceId, accountSettings.serverUrl)
        clearAccountData()
        activeAccountKey = accountKey()
        refreshTimer.restart()
    }

    function handleAccountChanged() {
        var key = accountKey()
        if (key === activeAccountKey) {
            return
        }

        clearAccountData()
        activeAccountKey = key
        if (accountSettings.accountId > 0 && accountSettings.serviceId.length > 0 && accountSettings.serverUrl.length > 0) {
            refreshTimer.restart()
        }
    }

    function clearAccountData() {
        entries = []
        accountAvatarUrl = accountSettings.avatarUrl || ""
        loading = false
        statusText = accountSettings.accountId > 0
            ? i18n.tr("Account changed. Refreshing...")
            : i18n.tr("Select an account to load root Files/WebDAV entries.")
    }

    function accountKey() {
        return String(accountSettings.accountId)
            + "|" + String(accountSettings.providerId || "")
            + "|" + String(accountSettings.serviceId || "")
            + "|" + String(accountSettings.serverUrl || "")
    }

    function avatarUrl(serverUrl, userName) {
        if (!serverUrl || !userName) return ""
        return String(serverUrl).replace(/\/+$/, "") + "/index.php/avatar/" + encodeURIComponent(userName) + "/64"
    }

    Timer {
        id: refreshTimer
        interval: 150
        repeat: false
        onTriggered: controller.refresh()
    }

    Component.onCompleted: {
        activeAccountKey = accountKey()
        session.setAccount(accountSettings.accountId, accountSettings.providerId, accountSettings.serviceId, accountSettings.serverUrl)
        refresh()
    }
}
