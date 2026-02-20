#include "Notifier.h"
#include <QProcess>

Notifier::Notifier(QObject *parent) : QObject(parent)
{
}

void Notifier::notify(const QString &title, const QString &message)
{
#ifdef Q_OS_LINUX
    QProcess::startDetached("notify-send", QStringList() << title << message);
#endif //Q_OS_LINUX
}
