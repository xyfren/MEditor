#ifndef PATHCHECKER_H
#define PATHCHECKER_H
#include <QObject>
#include <QtQmlIntegration/qqmlintegration.h>
#include <QtQml/qqml.h>

class PathChecker : public QObject
{
    Q_OBJECT
    QML_ELEMENT
public:
    explicit PathChecker(QObject *parent = nullptr);

    Q_INVOKABLE bool pathExists(const QString &path);
    Q_INVOKABLE bool isFile(const QString &path);
    Q_INVOKABLE bool isDirectory(const QString &path);
    Q_INVOKABLE bool isReadable(const QString &path);
    Q_INVOKABLE bool isWritable(const QString &path);
    Q_INVOKABLE qint64 fileSize(const QString &path);
};

#endif // PATHCHECKER_H
