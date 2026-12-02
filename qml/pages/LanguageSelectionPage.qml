import QtQuick 2.7
import "qrc:/NextCommon" as NextCommon

NextCommon.LanguagePage {
    property var appController

    appName: "NextFiles"
    languageOptions: [
        { "code": "", "label": i18n.tr("Follow system language"), "detail": i18n.tr("Default") },
        { "code": "en", "label": "English", "detail": i18n.tr("Built-in source language") },
        { "code": "sv", "label": "Svenska", "detail": i18n.tr("Initial translation") }
    ]
}
