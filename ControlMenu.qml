import QtQuick 2.15
import QtQuick.Layouts
import QtQuick.Controls

Item {
    id: root
    property bool inSelectedField: false
    signal play()
    signal stop()
    signal pause()
    signal toFieldBegining()
    Rectangle{
        anchors.fill: parent
        color: "grey"
        RowLayout{
            anchors.centerIn: parent
            spacing: 10
            Button{
                id: playButton
                text: "Play"
                onClicked:{
                    root.play()
                }
            }
            Button {
                id:pauseButton
                text: "Pause"
                onClicked:{
                    root.pause()
                }
            }
            Button {
                id:stopButton
                text: "Stop"
                onClicked:{
                    if (root.inSelectedField){
                        root.toFieldBegining()
                    }
                    else{
                        root.stop()
                    }
                }

            }
        }
    }
}
