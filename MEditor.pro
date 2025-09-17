QT += quick multimedia
greaterThan(QT_MAJOR_VERSION, 4): QT += widgets
CONFIG += c++17 cmdline
# CONFIG -= qml_debug

# CONFIG += qmltypes

# QML_IMPORT_MAJOR_VERSION = 1

# CONFIG += qmltypes
# QML_IMPORT_NAME = audiomodel
# QML_IMPORT_MAJOR_VERSION = 1


INCLUDEPATH += $$PWD/lame/include
INCLUDEPATH += $$PWD/opus/include
INCLUDEPATH += $$PWD/Boost/math/include

LIBS += -L$$PWD/lame/lib -llibmp3lame
LIBS += -L$$PWD/opus/build/ -lopus

# win32 {
    # QMAKE_POST_LINK += copy /Y \"$$PWD/lame/lib/libmp3lame.dll\" \"$$OUT_PWD/\"
# }

# You can make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0

SOURCES += \
        audiomodel.cpp \
        interpolator.cpp \
        main.cpp \
        pathchecker.cpp

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

DISTFILES += \
    AppWindow.qml \
    AudioWaveView.qml \
    ControlMenu.qml \
    Editor.qml \
    FileDropArea.qml \
    SelectionField.qml \
    EditorContextMenu.qml \
    SaveDialogWindow.qml \
    LoadingOverlay.qml

RESOURCES += \
    qml.qrc

HEADERS += \
    ISaveStrategy.h \
    audiomodel.h \
    interpolator.h \
    pathchecker.h
