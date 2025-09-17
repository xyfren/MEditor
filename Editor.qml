import QtQuick 2.15
import QtQuick.Layouts
import QtQuick.Controls
import audiomodel


Item {
    function closeFile(){
        audioModel.closeFile();
    }

    function setAudio(audioPath){
        audioModel.filePath = audioPath;
    }

    signal decodeFinished()
    signal activateLoading()
    signal disableLoading()

    id: root
    visible:false


    AudioModel {
        id: audioModel
    }

    property var channelCount: 0
    property var countSamples: 0
    property var duration: 0
    property bool isDataLoaded: false
    property bool inSelectedField: false

    ColumnLayout{
        anchors.fill: parent
        spacing: 0
        // Rectangle{
        //     Layout.fillWidth: true
        //     Layout.fillHeight: true
        //     color: "white"
        // }
        Slider{
            id: time
            Layout.fillWidth: true
            implicitHeight: 20
            snapMode: Slider.SnapAlways
            orientation: Qt.Horizontal

            from:0
            to:root.countSamples
            stepSize: 1
            z: 2

            handle: Rectangle {
                    antialiasing: false
                    x: time.leftPadding + time.visualPosition * (time.availableWidth - width)
                    y: time.topPadding + time.availableHeight / 2 - height / 2

                    implicitWidth: 16
                    implicitHeight: 20
                    color: "skyblue"
                    border.color: "#4faaff"

                    Rectangle
                    {
                        antialiasing: true
                        x: 8
                        y: parent.implicitHeight

                        width: 1
                        height: column.height

                        color: "red"

                    }
               }
            // Behavior on value {
            //     NumberAnimation {
            //         duration: 1 // продолжительность анимации в ms
            //         easing.type: Easing.InOutQuad // тип сглаживания
            //     }
            // }
        }
        Item{
            id:workField
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin:8
            Layout.rightMargin:8

            property real minScale: 1
            property real maxScale: 1000.0
            property real scaleX: 1
            ColumnLayout {
                id: column
                anchors.fill: parent
                spacing: 0
                Repeater{
                    id: waveRepeater
                    model: root.channelCount
                    AudioWaveView{
                        id:awv
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        channel: modelData

                        countSamples: root.countSamples
                        duration: root.duration
                        isDataLoaded: root.isDataLoaded
                        scaleX: workField.scaleX

                        getAmplitudePoint: function(time,channel) {
                            return audioModel.getAmplitudePoint(time,channel)
                        }
                    }
                }
                // Функции для управления масштабом

                // Обработка колесика мыши для масштабирования
            }

            function zoomIn() {
                workField.scaleX = Math.min(workField.maxScale, workField.scaleX * 1.2)
                requestRedrawForAll()
            }

            function zoomOut() {
                workField.scaleX = Math.max(workField.minScale, workField.scaleX / 1.2)
                requestRedrawForAll()
            }

            function requestRedrawForAll() {
                for (var i = 0; i < waveRepeater.count; i++) {
                    var waveView = waveRepeater.itemAt(i)
                    if (waveView) {
                        waveView.requestRedraw()
                    }
                }
            }

            // MouseArea {
            //     anchors.fill: parent
            //     onWheel: {
            //         if (wheel.angleDelta.y > 0) {
            //             workField.zoomIn()
            //         } else {
            //             workField.zoomOut()
            //         }
            //     }
            // }

            SelectionField{
                id: selectionField
                anchors.fill: parent

                onStartSelectionChanged:{
                    if (!resizing && !audioModel.isPlaying){
                        var newPos = startSelection/width*root.duration;
                        audioModel.handleSliderMoved(newPos);
                        time.value = newPos;
                    }
                }
                onContextMenuCall:{
                    dynamicContextMenu.popup()
                }
            }
            EditorContextMenu{
                id: dynamicContextMenu
            }

            Connections {
                target: dynamicContextMenu
                property var startPos: selectionField.startSelection/selectionField.width*root.duration;
                property var endPos: selectionField.endSelection/selectionField.width*root.duration;
                function onSaveSelectionAs() {
                    console.log("hello")
                    saveDialog.visible = true;
                }
                function onCutSelection(){
                    // audioModel.cutAudio(startPos,endPos);
                }
            }
            Connections{
                target:saveDialog
                property var startPos: selectionField.startSelection/selectionField.width*root.duration;
                property var endPos: selectionField.endSelection/selectionField.width*root.duration;
                function onSave(filePath,fileName,fileFormat) {
                    console.log("hello")
                    saveDialog.visible = true;
                    root.activateLoading();
                    audioModel.saveAudio(startPos,endPos, filePath+fileName+"."+fileFormat,fileFormat);
                    console.log("Файл "+ filePath + fileName +"."+ fileFormat + " сохранён.")
                    root.disableLoading();
                }
            }
        }

        ControlMenu{
            id:controlMenu
            Layout.fillWidth: true
            implicitHeight: 30

            inSelectedField: root.inSelectedField
        }
    }

    Connections{
        target:controlMenu
        function onPlay(){
            audioModel.play()
            console.log("played")
        }

        function onPause(){
            audioModel.pause()
            // console.log("paused")
        }

        function onStop(){
            audioModel.stop()
            // console.log("stoped")
        }
        function onToFieldBegining(){
            var newPos = selectionField.startSelection/selectionField.width*root.duration;
            audioModel.handleSliderMoved(newPos);
            time.value = newPos;
            audioModel.pause()
        }


    }

    Connections{
        target:audioModel
        function onWaveformChanged(duration,samples,channels){
            root.countSamples = samples;
            root.channelCount = channels;
            root.duration = duration;

            time.to = duration;

            root.isDataLoaded = true;
            workField.requestRedrawForAll()
            root.decodeFinished();
        }
        function onPlaybackStateChanged(playing){
            if (playing == 1){
                console.log("Состояние: ИГРАЕТ")
            }
            else if (playing == 2){
                console.log("Состояние: НА ПАУЗЕ")
            }
            else {
                console.log("Состояние: ОСТАНОВЛЕНО")
            }
        }
        function onIsPlayingChanged(playing){
            if (playing ){
                console.log("Воспроизводится")
            }
            else {
                console.log("Не воспроизводится")
            }
        }
        function onPositionChanged(position){
            // console.log("Позиция(Секунды):", position/1000)
            if (selectionField.startSelection / selectionField.width < time.value/root.duration   &&
                time.value/root.duration < selectionField.endSelection / selectionField.width){
                if (!root.inSelectedField){
                    root.inSelectedField = true;
                }
            }
            else {
                root.inSelectedField = false;
            }

            if (!selectionField.sizing && selectionField.selected && root.inSelectedField && position/root.duration > selectionField.endSelection/selectionField.width){
                var newPos = selectionField.startSelection/selectionField.width*root.duration;
                audioModel.handleSliderMoved(newPos);
                time.value = newPos;
            }
            else {
                time.value = position;
            }
        }

    }
    property bool prevPlayingState: false
    property var newTimePosition: 0
    Connections{
        target:time
        function onMoved(){
            // console.log(time.value)
            root.newTimePosition= time.value
        }
        function onPressedChanged(){
            if (time.pressed){
                if (audioModel.isPlaying){
                    root.prevPlayingState = true;
                }
                else{
                    root.prevPlayingState = false;
                }
                audioModel.pause()
            }
            else{
                audioModel.handleSliderMoved(root.newTimePosition);
                if (prevPlayingState){
                    audioModel.play()
                }
            }
        }
    }

    SaveDialogWindow{
        id:saveDialog
        visible:false
    }

}
