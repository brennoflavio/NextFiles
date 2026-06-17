import QtQuick 2.7
import Qt.labs.settings 1.0

Item {
    id: controller
    property bool loading: false
    property string statusText: i18n.tr("Select an account to load root Files/WebDAV entries.")
    property string syncStateText: i18n.tr("No account")
    property string syncStateColor: "#b37a2a"
    property string accountAvatarUrl: accountSettings.avatarUrl || ""
    property var entries: []
    property string currentPath: ""
    property string titleText: i18n.tr("Files")
    property string activeAccountKey: ""
    property bool applyingAccountSelection: false

    Settings {
        id: accountSettings
        category: "account"
        property int accountId: 0
        property string displayName: ""
        property string providerId: ""
        property string serviceId: ""
        property string serverUrl: ""
        property string avatarUrl: ""

        onAccountIdChanged: if (!controller.applyingAccountSelection) controller.handleAccountChanged()
        onProviderIdChanged: if (!controller.applyingAccountSelection) controller.handleAccountChanged()
        onServiceIdChanged: if (!controller.applyingAccountSelection) controller.handleAccountChanged()
        onServerUrlChanged: if (!controller.applyingAccountSelection) controller.handleAccountChanged()
    }

    AccountSessionAdapter {
        id: session
        onAuthenticated: {
            controller.accountAvatarUrl = avatarUrl(serverUrl, userName)
            if (controller.accountAvatarUrl.length > 0) {
                accountSettings.avatarUrl = controller.accountAvatarUrl
            }
            controller.activeAccountKey = controller.accountKey()
            api.loadPath(serverUrl, userName, secret, controller.currentPath)
        }
        onFailed: {
            controller.loading = false
            controller.statusText = message
            controller.syncStateText = i18n.tr("Authentication failed")
            controller.syncStateColor = "#b37a2a"
        }
    }

    FilesApiClient {
        id: api
        onLoaded: {
            controller.currentPath = path
            controller.entries = entries
            controller.titleText = path.length > 0 ? path.replace(/\/+$/, "") : i18n.tr("Files")
            controller.loading = false
            controller.statusText = entries.length > 0 ? i18n.tr("Loaded %1 item(s).").arg(entries.length) : i18n.tr("No items found.")
            controller.syncStateText = i18n.tr("Up to date")
            controller.syncStateColor = "#5a8f3c"
        }
        onFailed: {
            controller.loading = false
            controller.statusText = message
            controller.syncStateText = i18n.tr("Sync failed")
            controller.syncStateColor = "#b37a2a"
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
        syncStateText = i18n.tr("Syncing")
        syncStateColor = "#2c7fb8"
        session.authenticate()
    }

    function openFolder(path) {
        currentPath = path || ""
        refresh()
    }

    function goUp() {
        var clean = String(currentPath || "").replace(/\/+$/, "")
        if (clean.length === 0) {
            return
        }
        var slash = clean.lastIndexOf("/")
        currentPath = slash >= 0 ? clean.substring(0, slash + 1) : ""
        refresh()
    }

    function applyAccountSelection(accountId, displayName, providerId, serviceId, serverUrl, avatarUrl) {
        applyingAccountSelection = true
        accountSettings.accountId = accountId
        accountSettings.displayName = displayName || ""
        accountSettings.providerId = providerId || ""
        accountSettings.serviceId = serviceId || ""
        accountSettings.serverUrl = serverUrl || ""
        accountSettings.avatarUrl = avatarUrl || ""
        applyingAccountSelection = false

        session.setAccount(accountId, providerId || "", serviceId || "", serverUrl || "")
        clearAccountData()
        activeAccountKey = accountKeyFor(accountId, providerId, serviceId, serverUrl)
        refreshTimer.restart()
    }

    function handleAccountChanged() {
        if (applyingAccountSelection) {
            return
        }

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
        currentPath = ""
        titleText = i18n.tr("Files")
        accountAvatarUrl = accountSettings.avatarUrl || ""
        loading = false
        statusText = accountSettings.accountId > 0
            ? i18n.tr("Account changed. Refreshing...")
            : i18n.tr("Select an account to load root Files/WebDAV entries.")
        syncStateText = accountSettings.accountId > 0
            ? i18n.tr("Refreshing")
            : i18n.tr("No account")
        syncStateColor = "#b37a2a"
    }

    function accountKey() {
        return accountKeyFor(accountSettings.accountId, accountSettings.providerId, accountSettings.serviceId, accountSettings.serverUrl)
    }

    function accountKeyFor(accountId, providerId, serviceId, serverUrl) {
        return String(accountId)
            + "|" + String(providerId || "")
            + "|" + String(serviceId || "")
            + "|" + String(serverUrl || "")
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
