import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
    id:wnd
    property var sizeH: 400
    property var sizeW: 900


    width: sizeW
    height: sizeH

    visible: true
    title: "MEditor"

    Component.onCompleted:{
        // dropArea.onAudioDroped("C:\\Users\\mikha\\Desktop\\voice.wav");
    }

    menuBar: MenuBar {
        contentWidth:100
        contentHeight:20
        padding: 0
        Menu {
            leftPadding: 0
            rightPadding: 0
            topPadding: 0
            bottomPadding: 0
            topMargin: -2
            spacing: 0
            overlap: 1
            title: "Файл"
            MenuItem {
                topPadding: 0
                bottomPadding: 0
                text: "Закрыть файл"
                onTriggered:{
                    wnd.closeFile();
                }
            }
        }
        delegate: MenuBarItem {
                id: menuBarItem
                implicitWidth: 50
                implicitHeight: 20
                contentItem: Text {
                    text: menuBarItem.text
                    font: menuBarItem.font
                    opacity: enabled ? 1.0 : 0.3
                    color: "black"
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }

                background: Rectangle {
                    radius: 2
                    implicitWidth: 50
                    implicitHeight: 10
                    opacity: enabled ? 1 : 0.3
                    color: menuBarItem.highlighted ? "light grey" : "transparent"
                }
            }
    }

    FileDropArea{
        id:dropArea
        anchors.fill: parent

    }
    LoadingOverlay{
        id:loadingRect
        anchors.fill: parent
        z: 100;

    }


    Editor{
        id: editor
        anchors.fill:parent
    }


    Connections {
        target: dropArea
        function onAudioDroped(audioPath) {
            dropArea.visible = false;
            editor.visible = true;
            loadingRect.running = true;
            console.log("Audio droped: " + audioPath)
            editor.setAudio(audioPath)
            // audioModel.play()
        }
    }
    Connections {
        target: editor
        function onDecodeFinished() {
            loadingRect.running = false;

        }
        function onActivateLoading(){
            console.log("act");
            loadingRect.running = true;
        }
        function onDisableLoading(){
            console.log("dis");
            loadingRect.running = false;
        }
    }

    function closeFile() {
        editor.closeFile();
        dropArea.visible = true;
        editor.visible = false;
    }



}

