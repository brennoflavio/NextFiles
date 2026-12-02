import QtQuick 2.7
import "qrc:/NextCommon" as NextCommon

NextCommon.AccountPage {
    id: page

    property var appController

    appName: "NextFiles"
    logPrefix: "NextFiles"
    appApplicationId: "nextfiles.cloudsite_nextfiles"
    nextcloudServiceId: "nextfiles.cloudsite_nextfiles_nextcloud"
    owncloudServiceId: "nextfiles.cloudsite_nextfiles_owncloud"

    onAccountAuthorized: function(accountId, displayName, providerId, serviceId, serverUrl, avatarUrl) {
        if (page.appController && page.appController.accountChanged) {
            page.appController.accountChanged(accountId, displayName, providerId, serviceId, serverUrl, avatarUrl)
        }
    }
}
