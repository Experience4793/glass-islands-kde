import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory { name: i18n("Appearance"); icon: "preferences-desktop-theme"; source: "ConfigAppearance.qml" }
    ConfigCategory { name: i18n("Sources"); icon: "network-server"; source: "ConfigSources.qml" }
}
