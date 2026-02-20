#pragma once
#ifndef NOTIFIER_H
#define NOTIFIER_H
#include <QObject>

class Notifier : public QObject
{
    Q_OBJECT
    public:
    explicit Notifier(QObject *parent = nullptr);

    Q_INVOKABLE void notify(const QString &title, const QString &message);
};

#endif // NOTIFIER_H
