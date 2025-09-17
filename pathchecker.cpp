#include "pathchecker.h"
#include <QFileInfo>

PathChecker::PathChecker(QObject *parent) : QObject(parent) {}

bool PathChecker::pathExists(const QString &path)
{
    return QFileInfo::exists(path);
}

bool PathChecker::isFile(const QString &path)
{
    QFileInfo fileInfo(path);
    return fileInfo.exists() && fileInfo.isFile();
}

bool PathChecker::isDirectory(const QString &path)
{
    QFileInfo fileInfo(path);
    return fileInfo.exists() && fileInfo.isDir();
}

bool PathChecker::isReadable(const QString &path)
{
    QFileInfo fileInfo(path);
    return fileInfo.exists() && fileInfo.isReadable();
}

bool PathChecker::isWritable(const QString &path)
{
    QFileInfo fileInfo(path);
    return fileInfo.exists() && fileInfo.isWritable();
}

qint64 PathChecker::fileSize(const QString &path)
{
    QFileInfo fileInfo(path);
    return fileInfo.exists() ? fileInfo.size() : -1;
}
