// AnimatedLoading.qml
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: root

    property bool running: false
    property color backgroundColor: "#bfffffff"
    property color spinnerColor: "#3F51B5"
    property int spinnerSize: 64
    property int segmentCount: 8
    property real segmentLength: 0.6 // длина сегмента (0-1)

    visible: running
    anchors.fill: parent

    // Полупрозрачный фон
    Rectangle {
        anchors.fill: parent
        color: root.backgroundColor
    }

    // Контейнер для кружка
    Item {
        id: spinnerContainer
        anchors.centerIn: parent
        width: root.spinnerSize
        height: root.spinnerSize

        // Создаем несколько сегментов
        Repeater {
            id: segmentsRepeater
            model: root.segmentCount

            Rectangle {
                id: segment
                property int segmentIndex: index
                property real segmentOpacity: 1.0 - (index / root.segmentCount) * 0.8

                width: root.spinnerSize
                height: 3
                color: root.spinnerColor
                opacity: segmentOpacity
                antialiasing: true

                transform: [
                    // Позиционируем сегмент по радиусу
                    Translate {
                        x: -width / 2
                        y: -root.spinnerSize / 2 + 2
                    },
                    // Поворачиваем каждый сегмент
                    Rotation {
                        origin.x: width / 2
                        origin.y: root.spinnerSize / 2
                        angle: (360 / root.segmentCount) * index
                    }
                ]
            }
        }

        // Анимация вращения
        RotationAnimation on rotation {
            from: 0
            to: 360
            duration: 1500
            loops: Animation.Infinite
            running: root.running
        }

        // Дополнительная анимация пульсации
        ScaleAnimator {
            target: spinnerContainer
            from: 0.9
            to: 1.1
            duration: 800
            loops: Animation.Infinite
            running: root.running
            easing.type: Easing.InOutQuad
        }
    }

    // Блокирует события мыши
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
    }
}
