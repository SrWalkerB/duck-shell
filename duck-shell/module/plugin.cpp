#include <QtQml/qqmlextensionplugin.h>
extern void qml_register_types_Duck();
class DuckPlugin : public QQmlEngineExtensionPlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlEngineExtensionInterface_iid)
public:
    explicit DuckPlugin(QObject *parent = nullptr) : QQmlEngineExtensionPlugin(parent) { volatile auto keep = &qml_register_types_Duck; Q_UNUSED(keep); }
};
#include "plugin.moc"
