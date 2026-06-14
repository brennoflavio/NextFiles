#include <QFile>
#include <QGuiApplication>
#include <QHash>
#include <QQuickView>
#include <QQmlContext>
#include <QSettings>
#include <QString>

namespace {
QString localeForLanguageCode(const QString &languageCode)
{
    static const QHash<QString, QString> localeMap = {
        {QStringLiteral("en"), QStringLiteral("C.UTF-8")},
        {QStringLiteral("sv"), QStringLiteral("sv_SE.UTF-8")},
    };
    return localeMap.value(languageCode, QString());
}

bool desktopFlagFromFile(const QString &fileName, const QString &key)
{
    QFile file(QStringLiteral(".clickable/") + fileName);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return false;
    }

    while (!file.atEnd()) {
        const QString line = QString::fromUtf8(file.readLine()).trimmed();
        if (line == key + QStringLiteral("=1") || line == key + QStringLiteral("=\"1\"")) {
            return true;
        }
    }
    return false;
}
}

int main(int argc, char *argv[])
{
    const bool desktopLarge = qEnvironmentVariableIsSet("CLICKABLE_DESKTOP_MODE");

    QSettings appSettings(QStringLiteral("nextfiles.cloudsite"), QStringLiteral("nextfiles.cloudsite"));
    const QString languageCode = appSettings.value(QStringLiteral("languageCode")).toString();
    if (!languageCode.isEmpty()) {
        const QString localeName = localeForLanguageCode(languageCode);
        if (!localeName.isEmpty()) {
            qputenv("LANGUAGE", languageCode.toUtf8());
            qputenv("LANG", localeName.toUtf8());
        }
    }

    if (desktopLarge) {
        qputenv("QT_AUTO_SCREEN_SCALE_FACTOR", "0");
        qputenv("QT_SCALE_FACTOR", "2");
        qputenv("QT_FONT_DPI", "192");
        qputenv("GRID_UNIT_PX", "24");
    }

    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("nextfiles.cloudsite"));

    const bool desktopDarkMode = desktopLarge
        && !qEnvironmentVariableIsSet("NEXTFILES_DESKTOP_LIGHT_MODE");

    QQuickView view;
    view.rootContext()->setContextProperty(QStringLiteral("desktopLarge"), desktopLarge);
    view.rootContext()->setContextProperty(QStringLiteral("desktopDarkMode"), desktopDarkMode);
    view.setSource(QUrl(QStringLiteral("qrc:/Main.qml")));
    view.setResizeMode(QQuickView::SizeRootObjectToView);
    if (desktopLarge) {
        view.resize(QSize(1080, 1600));
    }
    view.show();

    qInfo("NextFiles desktopLarge=%s desktopDarkMode=%s",
        desktopLarge ? "true" : "false",
        desktopDarkMode ? "true" : "false");

    return app.exec();
}
