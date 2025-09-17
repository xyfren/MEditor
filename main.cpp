#include <QtQml/QQmlEngine>
#include <QtQml/QQmlApplicationEngine>
#include <QApplication>
#include <QStringConverter>
#include <QScreen>
#include <QSurfaceFormat>
#include <audiomodel.h>
#include <pathchecker.h>
#include <boost/math/interpolators/cubic_b_spline.hpp>
int main(int argc, char *argv[])
{
    setlocale(LC_ALL, "");
    QApplication a(argc, argv);
    qputenv("QSG_RHI_BACKEND", "opengl");

    QQmlApplicationEngine engine;
    qWarning() << "App Run";
    qmlRegisterType<AudioModel>("audiomodel", 1, 0, "AudioModel");
    qmlRegisterType<PathChecker>("pathchecker", 1, 0, "PathChecker");

    engine.load(QUrl(QStringLiteral("qrc:/AppWindow.qml")));
    // engine.loadFromModule("audiomodel", "window");  // Для модуля


    if (engine.rootObjects().isEmpty()){
        qWarning() << "rootObjects is empty";
        return -1;
    }
    // exit(0);
    return a.exec();
}
