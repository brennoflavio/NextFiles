import QtQuick 2.7
import "qrc:/NextCommon" as NextCommon

NextCommon.AboutPage {
    property var appController

    appName: appController ? appController.appName : "NextFiles"
    appVersion: typeof nextfilesAppVersion !== "undefined" ? nextfilesAppVersion : "development"
    appDescription: appController ? appController.appDescription : ""
    logoSource: "qrc:/assets/logo.svg"
}
