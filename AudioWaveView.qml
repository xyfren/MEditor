import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts
Item {
    id: root
    property int channel: 0

    property var getAmplitudePoint: null

    property int countSamples: 0
    property int duration: 0

    property bool isDataLoaded: false

    property real scaleX: 1.0

    property int visibleSamples: 0
    property int startSample: 0
    property real samplesPerPixel: visibleSamples / width

    property var step: 0
    function requestRedraw() {
        canvas.requestPaint()
    }

    // Функция для вычисления видимой области
    function getVisibleDuration() {
        return root.duration / root.scaleX
    }

    function getStartTime() {
        return 0 // Пока просто с начала, можно добавить прокрутку позже
    }

    function getOptimizedStep() {
        let visibleDuration = getVisibleDuration()
        let pixelsPerSecond = width / (visibleDuration / 1000)

        // Если меньше 2 пикселей в секунду, пропускаем точки
        if (pixelsPerSecond < 2) {
            return Math.max(1, Math.floor(2 / pixelsPerSecond))
        }
        return 1
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: false
        renderTarget: Canvas.Image

        onPaint: {
            if (root.isDataLoaded) {

                var ctx = getContext("2d")
                ctx.reset()
                ctx.antialiasing = false

                // Очистка фона
                ctx.fillStyle = "#ffffff"
                ctx.fillRect(0, 0, width, height)

                // Ось X
                ctx.strokeStyle = "#cccccc"
                ctx.lineWidth = 1
                ctx.beginPath()
                ctx.moveTo(0, height/2)
                ctx.lineTo(width, height/2)
                ctx.stroke()

                let centerY = height / 2
                let scaleY = height * 0.4

                // Вычисляем видимый диапазон времени
                let startTime = root.getStartTime()
                let visibleDuration = root.getVisibleDuration()
                let step = root.getOptimizedStep()

                // Сначала рисуем заливку
                ctx.fillStyle = "#99ccff"
                ctx.beginPath()
                ctx.moveTo(0, centerY)

                // Верхняя часть волны с оптимизацией
                for (let x = 0; x < width; x += step) {
                    let t = startTime + (x / width) * visibleDuration
                    let y = centerY + root.getAmplitudePoint(t * 1000, root.channel) * scaleY
                    ctx.lineTo(x, y)
                }

                // Завершаем до правого края
                if (width % step !== 0) {
                    let t = startTime + visibleDuration
                    let y = centerY + root.getAmplitudePoint(t * 1000, root.channel) * scaleY
                    ctx.lineTo(width, y)
                }

                ctx.lineTo(width, centerY)
                ctx.closePath()
                ctx.fill()

                // Затем рисуем контур
                ctx.strokeStyle = "#0066ff"
                ctx.lineWidth = 1
                ctx.beginPath()

                for (let x = 0; x < width; x += step) {
                    let t = startTime + (x / width) * visibleDuration
                    let y = centerY + root.getAmplitudePoint(t * 1000, root.channel) * scaleY

                    if (x === 0) {
                        ctx.moveTo(x, y)
                    } else {
                        ctx.lineTo(x, y)
                    }
                }

                // Завершаем до правого края
                if (width % step !== 0) {
                    let t = startTime + visibleDuration
                    let y = centerY + root.getAmplitudePoint(t * 1000, root.channel) * scaleY
                    ctx.lineTo(width, y)
                }

                ctx.stroke()

                // Отладочная информация
                ctx.fillStyle = "#000000"
                ctx.font = "10px Arial"
                ctx.fillText("Scale: " + root.scaleX.toFixed(2) +
                           " | Step: " + step +
                           " | Points: " + Math.ceil(width/step), 10, 20)
            }
        }
    }


}
